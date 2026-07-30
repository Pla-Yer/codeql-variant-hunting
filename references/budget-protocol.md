# Query Budget and Degradation Protocol

## Principles

1. API errors must not reach DB execution — compile-check first.
2. Data-flow queries must pass on test DB before real DB.
3. Same query timed out → do NOT retry unchanged.
4. Degraded stages must be explicitly labeled with fallback_reason and limitations.
5. **Same-DB `codeql query run` must be SEQUENTIAL, never parallel.** CodeQL's IMB disk cache allows only one evaluator per DB at a time; a second concurrent run fails with `cache directory is already locked by another running process`. If a prior run was killed and left a stale lock, clear it first: `rm -f <db>/db-cpp/default/cache/.lock`. `probe_capabilities.py` and `run_query_with_budget.py` clear this lock before each run; ad-hoc `codeql query run` calls must clear it manually.

## Execution ladder

```
1. codeql query compile --check-only <query.ql>
   ├─ FAIL → fix API, retry
   └─ PASS ↓

2. Run on test DB (small, known expected results)
   ├─ FAIL → fix query logic, retry
   └─ PASS ↓

3. Run on real DB with file/function scope
   ├─ result_count abnormal (0 or huge) → diagnose source/sink sets
   ├─ TIMEOUT → go to step 4
   └─ OK → decode results, record stage YAML ↓

4. On timeout:
   a. Do NOT retry the same query unchanged
   b. Narrow scope (file list, function list, fewer sources/sinks)
   c. Downgrade method (localTaint → localFlow → variable-access)
   d. Record fallback_reason and limitations in stage YAML
   e. Set status=degraded
```

## Q2 flow method selection

> **The real discriminator is the SOURCE NODE, not localFlow-vs-localTaint.** Pick the source
> node per the API's output semantics FIRST (see cpp-query-playbook.md "Source node
> selection"): `asDefiningArgument` for reference-output calls (`ReadUint64(uint64_t&)`),
> `exprNode(fc)`/`asExpr()` for return-value calls. A wrong source node joins a different value
> even when the count looks right.

**For value-preserving assignments** (var = source; sink(var)):
1. `DataFlow::localFlow(src, sink)` — value-preserving, faster, preferred.

**For reference-parameter writes** (ReadUint64(uint64_t& v), ReadInt32, etc.):
1. Use `n.asDefiningArgument() = fc.getArgument(0)` as the source node — it tracks the
   post-call OUTPUT value the call wrote (the attacker-controlled value). Do NOT use
   `asExpr()`/`exprNode(fc)` — that tracks the pre-call INPUT (stale) value.
2. On direct transmission, **both `localFlow` and `localTaint` hit** once the source node is
   `asDefiningArgument` (both complete in ~30s on a small DB). The earlier
   "localFlow does NOT handle reference parameter writes" observation was a source-NODE symptom
   (wrong node), not a flow-algorithm limitation.
3. If localTaint/localFlow times out: fall back to variable-access tracing.

The distinction: `asExpr` and `asDefiningArgument` both return count=1 for the same pair — count
cannot distinguish them; the distinction is semantic (only asDefiningArgument tracks the attacker's
written output).

## Compile-check (mandatory before DB execution)

```bash
codeql query compile --check-only --additional-packs=<pack> <query.ql>
```

This is fast (seconds) and catches API errors without touching the DB. All smoke queries in `references/codeql-compat/` must pass this check.

## Large DB guidance (>10M LoC)

1. Run lightweight AST queries (Q0/Q1) first to confirm extraction and narrow candidates.
2. Scope Q2 to specific files: `getEnclosingFunction().getLocation().getFile().getBaseName() in ["file1.cpp", "file2.cpp"]`
3. **Pick the source node per-pattern FIRST** (asDefiningArgument vs asExpr — see
   "Q2 flow method selection" above): both localFlow and localTaint hit on direct
   transmission once the source node is correct.
   - Value-preserving assignments → `DataFlow::localFlow` (faster)
   - Reference-parameter writes → `asDefiningArgument` source node + `localTaint` (broader)
4. If `localTaint` times out (>10 min): fall back to variable-access tracing. Document as degraded Q2.
5. Do NOT attempt `DataFlow::Global<Config>` (global flow) unless local flow succeeded on scoped candidates.
6. Use `--threads=0` for multi-core evaluation.

## Relation-scale profiling (D3)

The true cost driver is not DB size but **relation scale**:

```
source_count × sink_count × function_control_flow_complexity
```

Before Q2, profile each target function using:

```bash
python3 scripts/profile_relation_scale.py --db <db> --output profiling.yaml
```

The profiling query (`references/capability-probes/profile_relation_scale.ql`) counts per function:
- `statement_count` — total statements
- `source_count` — source API calls (e.g., ReadUint64)
- `sink_count` — sink API calls (e.g., cache operations)
- `pair_upper_bound` — source × sink (worst-case Cartesian product)
- `switch_case_count` — switch case blocks

### Decision matrix

> **Giant switch functions override the matrix.** A 2000–3300-line `OnRemoteRequest` with
> hundreds of cases can have pair≤20 and STILL time out at 30min per pair on a 110M build DB.
> For giant switch functions, use per-pair regardless of pair count. The
> matrix below assumes normal-sized functions.

| pair_upper_bound | Recommended Q2 method | Rationale |
|-----------------|----------------------|-----------|
| ≤ 20 (normal fn) | Full-function `localTaint` | Small enough for single-pass evaluation |
| ≤ 20 (giant switch fn) | Per-pair `localTaint` | CFG dominance explodes on huge switch; pair count is not the driver |
| 21–100 | Per-pair `localTaint` | Fix one source + one sink per evaluation to avoid Cartesian explosion |
| > 100 | `variable_access` (skip localTaint) | Too expensive; use degraded fallback directly |
| Any timeout | Partial flow to locate break | Use `DataFlow::PartialFlowGraph` to find where propagation stops |

### Per-pair localTaint strategy — scale-dependent, not a fallback

Per-pair is a SCALE strategy, not merely a fallback for high pair counts. On a small
(none-mode) DB per-pair ≈ full-function in runtime — use either. On giant switch functions
per-pair is REQUIRED even with few pairs. Pin by semantic proximity (DB-independent), not
absolute line numbers (which drift between DBs of different extraction modes).

When `21 < pair ≤ 100` (or any giant switch function), scope each localTaint evaluation to a
single source-sink pair:

```ql
// Fix one source and one sink
from FunctionCall source, FunctionCall sink
where
  source.getLocation().getStartLine() = <specific_line> and
  sink.getLocation().getStartLine() = <specific_line> and
  TaintTracking::localTaint(
    DataFlow::exprNode(source.getArgument(0)),
    DataFlow::exprNode(sink.getArgument(0))
  )
```

This avoids the Cartesian product explosion that causes full-function localTaint to time out.

### Partial flow debugging

When `localTaint` returns 0 or times out, use partial flow to locate where propagation stops:

```ql
import semmle.code.cpp.dataflow.new.DataFlow

// Partial flow reveals propagation without running the full query
from DataFlow::Node src, DataFlow::Node mid
where
  DataFlow::localFlow(src, mid)
  // Check how far the source propagates
select mid, "partial flow reached: " + mid.toString()
```

Partial flow is much cheaper than full localTaint because it doesn't try to reach the sink — it just shows where the source value travels. Use it to:
1. Confirm the source is extracted correctly
2. Find the last reachable node from the source
3. Identify whether the gap is a cast, field access, or call boundary

## Performance anti-patterns

| Anti-pattern | Problem | Fix |
|-------------|---------|-----|
| `where A and B or C` | `or` binds as `(A and B) or C`, creating Cartesian product | Use `in [...]` list syntax |
| Broad regex on function name | Matches 40+ unrelated functions | Use exact names or `in [...]` list |
| `getUnderlyingType().getName() = "uint64_t"` | Returns "unsigned long long" (typedef resolved) | Use function name or parameter position |
| `Expr.(DataFlow::Node)` cast | Incompatible types | Use `DataFlow::exprNode(expr)` |
| Function-level guard exclusion in switch-case | Excludes all cases if any has a guard | Use case-block scope or line-proximity (as hint only) |
| `@kind path-problem` without `import PathGraph` | Warning, no path edges | MUST import `Flow::PathGraph` |

## Stage YAML auto-generation

When `scripts/run_query_with_budget.py` is available, it auto-generates stage YAML from query execution:

```yaml
# Auto-generated by run_query_with_budget.py
stage: Q2
status: complete          # or degraded if fallback used
method: localFlow
scope: file-level
runtime_seconds: 120
result_count: 6
timeout: false            # on timeout: status=timeout, result_count=unknown (NOT 0)
artifacts:
  - queries/exploratory/q2-local-flow.ql
  - results/q2.csv
# Agent fills in:
fallback_reason: null     # or "localTaint timed out, fell back to..."
limitations: []           # or ["misses field access", ...]
```

**On timeout, `result_count` is `unknown`, not 0.** A timeout means evaluation did not complete;
recording 0 conflates "no results" with "did not finish" and hides the true state. Use
`status: timeout` + `result_count: unknown`.

Agent only needs to fill `status`, `fallback_reason`, and `limitations`. Method/scope/runtime/timeout/result_count/artifacts are auto-captured.
