---
name: forge
description: Use when finding sibling/variant vulnerabilities from a known C/C++ vulnerability (CVE, internal bug, fix commit) — a confirmed issue must exist as the semantic seed. Also use when you have a seed and a codebase and need to systematically search for same-semantic variants across multiple dimensions (sink, source, path, guard, boundary).
---

# FORGE — Variant Hunt

## Overview

Variant vulnerability = same vulnerability semantics, different in at least one dimension. No single tool covers all dimensions. Search orthogonally: 5 dimensions × right tool per dimension × cross-validate × blind-spot scan.

**Core principle:** 用便宜工具形成地图，用结构工具验证关系，用运行时工具证明效果。

## When to Use

- You have a **confirmed vulnerability** (CVE, bug, fix commit) as a semantic seed
- You have a **codebase** to search for same-semantic variants
- You need **systematic coverage** — not just "grep and hope"

**When NOT to use:**
- No known seed (use general security review)
- Style issues or non-vulnerability patterns
- Single-file audit without cross-file variant search

## Step 0: Seed Analysis (5 min)

Extract the vulnerability four-tuple from the seed:

```
V_seed = (Source, Sink, Guard, Path)
```

| Element | What to extract | PID/uniqueId example |
|---------|-----------------|---------------------|
| **Source** | Attacker-controlled data entry (IPC Parcel, file, network) | `UnmarshallingPidPlusId` (Parcel uint64) |
| **Sink** | Dangerous operation (cache mutator, resource release, privilege op) | `RSImageCache::*` (uint64 key, no pid check) |
| **Guard** | Should exist but may be missing | `IsValidCallingPid(ExtractPid(id), callingPid)` |
| **Path** | Source → Sink route (direct, command, callback, destructor) | IPC Parcel → Unmarshalling → RSImageCache mutator |

Then derive 5 search dimensions:

| Dimension | What to search | From seed |
|-----------|---------------|-----------|
| **Sink** | Same-pattern sinks (same container, same primitive, same manager field, same dispatcher) | Sink's verb + parameter type + class pattern |
| **Source** | All attacker-controlled uint64 entry points | Source function + sibling Parcel readers |
| **Guard** | All IPC cases that read uint64 — which have guard, which don't | Guard function name + where it should be |
| **Path** | All route types from source to sink (not just the obvious one) | Seed's path + alternative paths |
| **Boundary** | All IPC stub files — which boundaries are checked | Seed's stub + sibling stubs |

Write `case.yaml` with the four-tuple + `safe_contrasts` (peer-safe cases with guard). **safe_contrasts must be explicitly disposed** — `provided` with evidence, or `unavailable` with reason + search evidence. Empty array is rejected by schema.

## Step 1: Five-Dimension Parallel Search

**Critical insight from baseline experiments:** Each tool has **structural blind spots** — not accidental, but inherent to its cognitive architecture. Match tools to dimensions:

| Dimension | Right tool | Why | Wrong tool + failure |
|-----------|-----------|-----|---------------------|
| **Sink** | CodeQL (mutator verb + uint64 param + Instance() pattern) | Can match semantic patterns across classes | grep — can only search known class names, can't enumerate by pattern |
| **Source** | CodeQL (UnmarshallingPidPlusId / ReadUint64 call enumeration) | Can enumerate all call sites | grep — too many false positives on function name |
| **Guard** | **grep** (per-case text comparison: does this case block have IsValidCallingPid?) | Text comparison is grep's strength | CodeQL — `not exists` on case-block level is structurally unresolvable, returns 0 hits |
| **Path** | codegraph + CodeQL DataFlow (call chain tracing) | Can follow cross-function paths | grep — can't trace call graph |
| **Boundary** | grep (IPC stub file enumeration: all `*stub*.cpp` OnRemoteRequest) | File enumeration + text scan | — |

**Key query templates:**

```ql
// Sink: mutator + uint64 + Instance() + no guard
from FunctionCall fc, Function g, Parameter p, Class c
where fc.getTarget() = g and g.getName().matches("release|erase|clear|remove|discard|unregister") and
  p = g.getParameter(0) and p.getType().getName() in ["uint64_t","uint64","NodeId"] and
  c = g.getDeclaringType() and exists(c.getMember("Instance")) and
  not exists(Function guard | guard.getEnclosingFunction() = fc.getEnclosingFunction() and guard.calls(IsValidCallingPid))
select c, g, fc.getLocation().getFile().getAbsolutePath(), fc.getLocation().getStartLine()

// Sink: GETTER (must query independently — baseline runs missed getter paths)
from FunctionCall fc, Function g, Parameter p, Class c
where fc.getTarget() = g and g.getName().matches("get|has|find|lookup") and
  p = g.getParameter(0) and p.getType().getName() in ["uint64_t","uint64","NodeId"] and
  c = g.getDeclaringType() and exists(c.getMember("Instance"))
select c, g, fc.getLocation().getFile().getAbsolutePath(), fc.getLocation().getStartLine()
```

```bash
# Guard: per-case grep (CodeQL can't do this — returns 0 hits)
grep -n "case static_cast\|ReadUint64\|UnmarshallingPidPlusId\|IsValidCallingPid\|ExtractPid" \
  rs_client_to_render_connection_stub.cpp
# Then manually compare: which case blocks read uint64 but lack IsValidCallingPid?
```

**0 results ≠ no vulnerability.** If a tool returns 0 hits for a dimension, first diagnose: extraction failure? source-node modeling error? call resolution incomplete? true no-result? Each has a different fix. Record `result_count: "unknown"` on timeout — never `0`.

## Step 2: Path Completeness (Per Sink, 5 Path Types)

**Baseline failure:** All three runs only checked write/release path (IPC stub → mutator). Run 3 found the strongest variant via callback read path — but only because the skill profile mentioned "alternative flow shapes."

For each sink found in Step 1, check ALL 5 path types:

| Path type | What to check | How |
|-----------|--------------|-----|
| **Write/release** (IPC stub → mutator) | Does the IPC case have guard? | grep (Step 1 Guard dimension) |
| **Read/callback** (callback → getter) | Is there a callback registration that reaches the getter without guard? | `grep -rn "SetCallback\|SetTypefaceQuery\|std::function.*uint64\|customTypeface"` |
| **Command** (IPC → command → processing → mutator) | Does command processing check IsCallingPidValid? | CodeQL DataFlow source→sink + grep COMMIT_TRANSACTION handler |
| **Destructor** (object lifecycle → destructor → mutator) | Does destructor reach sink? | codegraph: trace destructor callers |
| **Getter** (object → getter → mutator) | Is getter called externally without guard? | CodeQL: getter + external caller (separate from mutator query) |

**"Already guarded" verification:** When judging a candidate as "safe" because one path has guard, verify ALL paths. Baseline Run 2 judged RSTypefaceCache "safe" after checking write/release path — but missed the read/callback path which had NO guard. This was the strongest directly exploitable variant.

## Step 3: Blind Spot Scanning (After Main Search)

**Three runs all missed V20 and V21 — not accidentally, but structurally.**

### 3a: Same-File Sibling Scan

After finding a variant in a file, **do not stop scanning that file.** V20 was 75 lines before V8 in the same file, same pattern — all three runs missed it because they cognitively "closed" the file after finding V8.

For each finding: grep the same file for all other `case static_cast` / `ReadUint64` / `UnmarshallingPidPlusId` lines. Check each remaining case for the same missing-guard pattern.

### 3b: Sink Family Checklist

List all known sink families from the seed analysis. **Explicitly search each one, even if CodeQL didn't hit.** V21 (AvcodecCache) was listed in the profile but nobody searched for it.

### 3c: False-Positive Verification

For each candidate judged "guarded" or "not a variant": verify the judgment checked ALL path types, not just one. The most dangerous mistake is single-path verification.

### 3d: Amplification Factor Search

Search for **systematic amplifiers** — one fix closes many variants:

| Amplifier | How to search | Baseline example |
|-----------|---------------|-----------------|
| Base-class no-op guard (`return true`) | grep `IsCallingPidValid` in base class | `RSCommand::IsCallingPidValid` returns true → 113 template instances unguarded |
| Source-level no validation | Check if source function validates before distributing | `UnmarshallingPidPlusId` no validation → 130 call sites exposed |
| Log-only guard (logs but doesn't block) | grep `RS_LOGE.*IsCallingPidValid` + check if `return`/`break` follows | `COMMIT_TRANSACTION` handler: logs but still calls `CommitTransaction()` |

## Step 4: Cross-Validation

Each finding must be validated by a **different tool** from a different dimension:

| Finding from | Validate with | Check |
|-------------|---------------|-------|
| CodeQL sink | grep | Is this sink reachable from an unguarded IPC case? |
| grep unguarded case | codegraph | Does the uint64 actually reach a sink? |
| Human "guarded" judgment | All paths | Did you check read/callback path, not just write/release? |
| Amplification factor | CodeQL | How many call sites are affected? |

## Step 5: Evidence Recording + Validation

Write `hypothesis-*.yaml` for each search direction. Write `raw-evidence/*.jsonl` for each tool result. Write `candidate-*.yaml` referencing evidence.

**`falsified_if` must be a real observable condition** — `TBD`/`N/A`/`TODO`/`unknown` are rejected by schema.

**`evidence_refs` reference real EvidenceRecords** — `evidence_profile` is derived by `validate.py`, not hand-written. You cannot write `evidence_profile: [L5]` — you must reference an L5 EvidenceRecord.

Run `python validate.py <hunt-dir>`. If it fails, go back and fix the specific issue.

## State Ceiling (What validate.py Enforces)

| State | Mechanical requirement |
|-------|----------------------|
| `exploratory` | ≥1 evidence ref |
| `static_candidate` | evidence supports `missing_enforcement` + `semantic_bridge` ∈ {proven, not_required} + safe_contrasts disposed |
| `security_relevant` | above + evidence supports `attacker_influence` AND `security_consequence` |
| `confirmed` | above + L5 evidence supports `runtime_effect` + `runtime_provenance` |

**Static finding ≠ vulnerability.** `confirmed` requires L5 runtime proof.

## Rationalization Table

| Excuse | Reality |
|--------|--------|
| "CodeQL returned 0 hits for guard dimension → no vulnerability" | CodeQL can't express "case block missing guard" — returns 0 for structural reasons. Use grep for guard dimension. |
| "This file already checked (found V8) → move on" | V20 was 75 lines before V8, same pattern, same file. Same-file sibling scan is mandatory. |
| "RSTypefaceCache write path has IsValidCallingPid → safe" | Only checked write/release path. Read/callback path had NO guard — strongest variant. Must check ALL 5 path types. |
| "Profile listed AvcodecCache but CodeQL didn't hit → skip" | Sink family checklist requires explicit search even if no tool hit. V21 was missed this way. |
| "CodeQL timed out → result_count: 0, no results" | Timeout = `result_count: "unknown"`, NOT 0. 0 conflates "no results" with "didn't finish." |
| "line-proximity shows guard right before sink → high_confidence" | line-proximity is heuristic only — max `static_candidate`, never `high_confidence_static`. |
| "Static candidate is clearly exploitable → call it vulnerability" | Static finding ≠ vulnerability. `confirmed` needs L5 runtime PoC. |
| "I'll just use CodeQL for everything" | CodeQL returns 0 for guard dimension. grep returns incomplete for sink taxonomy. Each tool has structural blind spots — must match tool to dimension. |
| "MCP tools failed last time → use bash" | MCP is now patched (65/65 tools, 38 verified). Use MCP for query dev/compile/run/decode. See `references/ql-mcp-playbook.md`. |

## Red Flags — STOP and Re-check

- About to skip same-file sibling scan after finding a variant
- About to judge "guarded" after checking only one path type
- About to skip a sink family because no tool hit it
- About to write `result_count: 0` after a timeout
- About to label a static candidate as `confirmed`
- About to use only one tool for all dimensions
- About to skip cross-validation

## MCP Tools (Now Patched — 65/65 Working)

See `references/ql-mcp-playbook.md` for the full 65-tool reference. Key workflow:

```
codeql_lsp_completion → write query (prevent API errors)
codeql_query_compile → check before running
codeql_query_run → execute → BQRS/SARIF
codeql_bqrs_decode → read results
sarif_diff_runs → compare query iterations
read_database_source → read code with DB-consistent line numbers
```

**CodeQL constraints:**
- Same DB: strictly serial (IMB disk cache mutex lock)
- none-build DB: all call graph conclusions are `coverage_bounded`
- Capability probes must be structurally similar to real queries (or they give false negatives)
- Canary: use `base_name`, not `api_qualified_name` (real DB resolves to base class)

## References

| Document | Content |
|----------|---------|
| `references/codeql-guide.md` | CodeQL usage, capability probes, 0-result diagnosis, none-build boundaries |
| `references/ql-mcp-playbook.md` | 65 MCP tools, query dev/compile/run/decode workflow, 7 high-value scenarios |
| `references/evidence-levels.md` | L0–L5 definitions, supports field |
| `references/acceptance-checklist.md` | Key A (mechanical) + Key B (semantic) checklists |
| `references/state-rules.md` | State machine, semantic_bridge, bounded negatives |
| `references/routing-principles.md` | Tool-dimension matching |
| `references/budget-rules.md` | Query budget, timeout, degradation |
| `references/rg-guide.md` | rg for L0 text evidence |
| `references/runtime-guide.md` | IPC harness/fuzz for L5 runtime evidence |
| `schemas.py` | Pydantic models — the 4 structural checkpoints |
| `validate.py` | Reference integrity + state ceiling + safe contrast disposal |
| `normalize_bqrs.py` | BQRS → normative EvidenceRecord JSONL |
