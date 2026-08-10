# C/C++ query playbook

## Q2 flow decision tree (MUST follow this order)

> **First pick the correct SOURCE NODE** (asDefiningArgument vs asExpr — see "Source node
> selection" above). The flow algorithm choice below only matters after the source node is right.
> On direct transmission both localFlow and localTaint hit; they diverge only on derived flow.

```
1. DataFlow::localFlow(src, sink)
   - Value-preserving: assignments, field accesses, casts that preserve value
   - Use for most bug patterns (IPC key → cache operation, length → copy, etc.)
   - On direct transmission localFlow and localTaint BOTH hit (each ~30s on a small DB)
   ↓ misses known positive

2. TaintTracking::localTaint(src, sink)
   - Adds non-value-preserving steps (arithmetic, string conversion)
   - Upgrade when localFlow misses a confirmed POSITIVE (not just a count change)
   - More expensive; times out on giant switch functions in 110M build DBs
   - Direct-transmission candidates: localTaint is sufficient (broader coverage)
   ↓ times out

3. Variable-access tracing (DEGRADED)
   - Check if same Variable appears as source arg and sink arg
   - Misses: struct fields (target.id), cast wrapping (static_cast), multi-hop
   - Record as status=degraded with fallback_reason and limitations
```

**Scope: per-pair vs full-function is scale-dependent, not a fallback.** On a small
(none-mode) DB per-pair ≈ full-function in runtime — use either. On giant switch functions
(e.g. `OnRemoteRequest`, 2000–3300 lines, hundreds of cases), per-pair pinning is REQUIRED
even with few pairs — a SINGLE pair can still time out at 30min on a 110M build DB. Pin by
semantic proximity (DB-independent), not absolute line numbers (which drift between DBs).

## QL pitfalls

### Diagnostic queries must live inside a qlpack

A bare `.ql` file in `/tmp/` (or anywhere outside a qlpack declaring `codeql/cpp-all`)
fails compile-check with `Could not locate a dbscheme` / `could not resolve module cpp`.
Diagnostic/ad-hoc queries MUST be placed inside the hunt workspace's `queries/`
directory (already a qlpack — `init_hunt.py` copies `qlpack.yml` +
`codeql-pack.lock.yml` there), or run with `codeql query run --search-path=<qlpack-dir>`
only if the qlpack resolves `codeql/cpp-all`. The workspace `queries/` is the
canonical location; `init_hunt.py --auto-locate-seed` writes its locate query there
for exactly this reason.

### No `if-then-else` expressions in `select`

QL conditional expressions cannot appear directly as a `select` column — a query
like `select ..., (if exists(...) then "GUARDED" else "UNGUARDED")` fails with
`expected a term but found an expression`. Split into TWO queries — one with the
`exists(...)` condition (GUARDED set) and one with `not exists(...)` (UNGUARDED
set) — or build the column with string concatenation / a predicate that returns a
string. The q3-guard / q3-verify-guarded pair is the canonical split form.

## API reference: use smoke queries, not text

All API examples are in `references/codeql-compat/2.26.1-cpp-all-12.0.0/` as compile-verified `.ql` files. Copy and modify these instead of writing from memory. Each file is checked with `codeql query compile --check-only`.

## Recommended order

1. Record `codeql version`, resolved packs, database language, source revision, and extraction mode.
2. Inspect exact AST and resolved targets around the seed.
3. Build a syntax-only Q0/Q1 query.
4. Add `DataFlow::localFlow` first; upgrade to `TaintTracking::localTaint` only if localFlow misses.
5. Model guards with `IRGuards` and control-flow dominance.
6. Relate equivalent expressions with value numbering when syntax equality is insufficient.
7. Add global flow and project-specific models last (Q4b only).

## API conventions (cpp-all 12.0.0)

- Call resolution: `FunctionCall.getTarget().getName()` — `FunctionCall` is preferred over `Call` for resolved targets
- Node creation: `DataFlow::exprNode(expr)` — do NOT cast `Expr` to `DataFlow::Node`
- Node to Expr: `node.asExpr()` — reverse conversion (the value of the expression itself)
- Reference-output node: `n.asDefiningArgument() = fc.getArgument(i)` — for a call that WRITES an
  argument by non-const reference (e.g. `ReadUint64(uint64_t& v)`). This tracks the post-call
  OUTPUT value (the attacker-controlled write), NOT the pre-call input. See `smoke_as_defining_argument.ql`.
- Local flow: `DataFlow::localFlow(DataFlow::Node, DataFlow::Node)` or `DataFlow::localExprFlow(Expr, Expr)`
- Local taint: `TaintTracking::localTaint(DataFlow::Node, DataFlow::Node)` or `TaintTracking::localExprTaint(Expr, Expr)`
- Global path: `DataFlow::ConfigSig` + `DataFlow::Global<Config>` + `import Flow::PathGraph` + `flowPath`
- Guards: `import semmle.code.cpp.controlflow.IRGuards` — `GuardCondition` class
- Legacy `semmle.code.cpp.dataflow.*` (non-`.new`) is deprecated; warnings pollute `.expected`

## Source node selection (per-pattern semantics) — asDefiningArgument vs asExpr

The source `DataFlow::Node` depends on HOW the source API exposes the attacker value,
not on localFlow-vs-localTaint. Picking the wrong node joins a different (wrong) value
even when the count looks identical.

| Source API shape | Correct source node | Wrong node (do NOT use) |
|------------------|----------------------|--------------------------|
| Reference-output: `ReadUint64(uint64_t& v)` writes `v` by non-const ref | `n.asDefiningArgument() = fc.getArgument(0)` — tracks the WRITTEN output value | `asExpr()`/`exprNode(fc)` — tracks the pre-call INPUT (stale) value |
| Return-value: `ptr = ReadRaw(len)` returns the value | `DataFlow::exprNode(fc)` / `fc.asExpr()` — the call's return value | (n/a — no reference write) |

**Count cannot distinguish them:** `asExpr` and `asDefiningArgument` both return count=1 for
the same direct-transmission pair, because both nodes join. The distinction is SEMANTIC: only
`asDefiningArgument` is the security-relevant (post-call attacker output) source for
reference-output APIs.

**On direct transmission both localFlow and localTaint hit** (both ~30s on a small DB). Do NOT
misread a localFlow miss as a source/sink modeling regression before checking the source node
API. The two algorithms only diverge on derived/transformed flow (arithmetic, casts, field
access).

## Performance anti-patterns

| Anti-pattern | Fix |
|-------------|-----|
| `where A and B or C` (or precedence) | Use `in [...]` list syntax |
| `getUnderlyingType().getName() = "uint64_t"` | Returns "unsigned long long"; use function name or parameter position |
| `Expr.(DataFlow::Node)` cast | Use `DataFlow::exprNode(expr)` |
| Function-level guard exclusion in switch-case | Use case-block scope via `SwitchCase.getAStmt+()` (NOT `getEnclosingStmt+` — self-loop, returns 0); line-proximity is hint only |
| `@kind path-problem` without `import PathGraph` | MUST import `Flow::PathGraph` |
| Broad regex matching many functions | Use exact names or `in [...]` list |
| Unscoped dataflow on large DB | Scope to `getBaseName() in [...]` first |

## Compile in layers

Use this debugging ladder instead of writing a large query at once:

1. Select the exact seed AST node.
2. Select all candidate sources/controllers.
3. Select all candidate sinks independently.
4. Add local flow and confirm the seed path.
5. Add one guard idiom.
6. Add project-specific flow steps or global flow.
7. Convert to `@kind path-problem` only after ordinary results are stable.

Before joining flow, keep two diagnostic queries:

```text
source inventory -> every intended source plus resolution evidence
sink inventory   -> every intended sink plus use-shape evidence
```

This distinguishes missing extraction or call resolution from missing flow.

If a flow query returns nothing, inspect source and sink sets separately. Use partial flow to find where propagation stops; do not immediately add unconstrained flow steps.

## Useful exploratory questions

- What CodeQL class represents the seed sink: `FunctionCall`, `ArrayExpr`, overloaded `operator[]`, pointer dereference, or API argument?
- Does `getTarget()` resolve the relevant call?
- Is the source a return value, receiver, input argument, or out parameter?
- Is the controller a field, call return, `size()`, parameter, or derived arithmetic expression?
- Is propagation local to one function?
- Which CFG block contains the sink?
- Which condition truly proves the lower or upper bound?
- Are the checked container and accessed container the same semantic value?

## Query evolution

### Q0: exact seed

Use exact location-independent semantic anchors when possible: qualified function, enclosing type, relevant field, and sink kind. A file regex is acceptable only as a temporary coverage check.

### Q1: dangerous structure

Examples:

```text
A.size() controls i; B[i] is evaluated; A and B differ
derived count controls i; C[i] is evaluated
pointer comes from A; length comes from B or an independent count
deserialized count controls resize, allocation, copy, or loop bound
```

Return multiple evidence columns during exploration rather than only the sink.

Describe same-function results as co-occurrence. They are useful for Q1 recall but do not prove that the source controls the sink.

### Q2: local flow

Use value-preserving flow for assignments and expressions. Use taint when arithmetic transformations should remain relevant. Avoid global taint until a local query recalls the seed and produces understandable evidence.

Prefer the library to manual patterns such as “one `AssignExpr` from the source and one `VariableAccess` at the sink.” Such patterns miss declaration initializers, aliases, and multiple hops.

### Q3: guards

A safety predicate should encode all of:

```text
guard controls sink
checked bound corresponds to final index/length
checked object corresponds to accessed object
comparison direction and off-by-one relation are valid
no relevant mutation invalidates the proof
```

Treat `empty()`, `size()`, `min`, early return, assertion, and helper validators as separate idioms learned from actual results.

For multi-container invariants, validate the complete relation. A check on `A.size()` does not prove `B[i]` safe, and individual upper bounds do not prove a product or sum fits `C`.

### Q3 guard analysis (updated: IRGuards primary)

> **IRGuards is viable on a small (none-mode) DB** — it completes in ~1min with
> `testIsTrue=true` on a small DB. IRGuards only dies on giant build DBs (110M +
> 2000-line `OnRemoteRequest`). Default to IRGuards on small DBs; fall back to AST
> `sameCaseBlock` only when the DB is giant.

#### Primary method: GuardCondition.controls()

```ql
import semmle.code.cpp.controlflow.IRGuards

// Find GuardConditions that control the sink's basic block
from GuardCondition gc, BasicBlock sinkBlock, boolean testIsTrue
where gc.controls(sinkBlock, testIsTrue)
select gc, sinkBlock, testIsTrue
```

`GuardCondition.controls(BasicBlock controlled, boolean testIsTrue)` holds if
all paths to `controlled` go via the `testIsTrue` edge. This proves the sink
is only reachable when the guard evaluates to a specific value.

**`testIsTrue` is a discriminator — you MUST decode and report it.** `testIsTrue=true`
means the sink is on the guard's TRUE (safe) branch; `testIsTrue=false` means the sink
sits on the guard's FAILURE branch (guard does NOT protect it — false positive). A query
returns count=0 precisely when the guard controls the wrong branch. A result with
`testIsTrue=false` is NOT a proven-safe guard.

#### Supplementary: Dominance

```ql
import semmle.code.cpp.controlflow.Dominance

// Prove all paths to sink go through guard
strictlyDominates(guardBlock, sinkBlock)
```

#### Production Q3 = set-difference (not per-candidate not-exists)

To find unguarded candidates at scale, do NOT run `not exists effectiveGuard(...)` per
candidate — on a giant DB a SINGLE pair's `not exists` times out at 30min.
Instead use a **set-difference**:

1. `exists(GuardCondition gc | effectiveGuard(src, sink, gc))` → the PROVEN-GUARDED set G
   (releasing the guard line is only marginally more expensive than pinning it).
2. Full candidate set C − G = the UNRESOLVED set U (disposition=unresolved, no proven guard).
3. U are the unguarded candidates — no per-candidate `not exists` needed.

Per-candidate `not exists` is viable ONLY on a small DB for single-point recheck
(~2min on a small DB); it must NOT be the default strategy.

#### When IRGuards is unavailable (giant build DB only)

Fall back to:
1. AST sameCaseBlock via `SwitchCase.getAStmt+()` (case_scope_diag.qll) — diagnostic, not proof.
   Do NOT use `getEnclosingStmt+()` (self-loop, returns 0 on all DBs).
2. Line-proximity — heuristic only, classification max=static_candidate

### Q4: global path

Define narrow sources and sinks first. Add flow summaries for project wrappers and barriers for successful validation or fail-closed returns. Produce a path query when reviewers need reachability evidence.

**Global flow is viable on a small (none-mode) DB** — it completes in ~1min with ~8 results;
`flowPath` path-problem overhead is negligible (~1min). On a full-build DB global flow is dead
(times out at ~30min).

**Known limitation — deep multi-hop indirect flow.** Default `DataFlow::Global` reaches 1-hop
cross-function wrappers but does NOT reach deep chains like
stub→wrapper→`rs_image_base`→`RSImageCache`. Modeling these requires
`isAdditionalFlowStep` / field-store / virtual-dispatch modeling — beyond the default method.

## Running an exploratory query

```bash
codeql version
codeql resolve qlpacks

codeql query run \
  --database="$DB" \
  --output="$OUT/query.bqrs" \
  path/to/Query.ql

codeql bqrs decode \
  "$OUT/query.bqrs" \
  --format=csv \
  --output="$OUT/query.csv"
```

Record the CLI and query-pack versions with the output.

For a stable test pack:

```bash
codeql pack install path/to/test-pack
codeql test run --learn path/to/test-or-directory
# Inspect the generated .expected file.
codeql test run path/to/test-or-directory
```

Keep query tests in a dedicated test pack with `extractor: cpp`. Include a negative case where an unrelated source and sink merely occur in the same function.

When queries and tests are sibling packs in a generated hunt workspace, run from the workspace root with `--search-path=.` so the test pack can resolve the source query pack.

For interpreted SARIF, add valid query metadata and run the query or suite with `codeql database analyze`. Do not require production metadata during rapid Q0/Q1 development when `query run` is sufficient.

## Triage discipline

Do not add a filter from a single false positive unless it expresses a reusable safety proof or explicit scope boundary. Keep test, third-party, and generated findings as labels during exploration; exclude them only in the CI-oriented query when policy requires it.

Use a stable result identity based on repository revision, normalized file path, start line, sink kind, and root invariant. This makes result deltas auditable when message text or selected columns change.

## Existing-query failure patterns

- A dereference class is declared but never used by the final query.
- A read and write API are grouped as the same untrusted source role.
- A query description claims flow while the code checks only co-occurrence or one assignment.
- File and line anchors survive into generalized queries.
- A template-definition cast is mistaken for a list of proven concrete instantiations.
- An absent class field is treated as proof even though the type definition was not extracted.
- A dependency lock is empty despite a declared `cpp-all` dependency.
- A `*reinterpret_cast<T*>(x)` sink is matched only via `PointerDereferenceExpr.getOperand() = cast`, which holds in AST-preserving extractions (build-mode=none) but fails on real compiled builds where the cast is elided and the deref operand is the cast's inner operand. Make the deref relation robust: also accept `deref.getOperand() = cast.getExpr()` co-located by start line.
- A test `.expected` contains only deprecation-warning lines and the test still passes green, hiding a query that returns zero results. Prevent this by using the non-deprecated `.new.*` local API (no warnings) and by committing a canonical `.expected` with the expected positive rows so a zero-result regression fails the contract instead of matching an empty/warnings-only learned file.

Read `query-review-checklist.md` before accepting or repairing any of these patterns.
