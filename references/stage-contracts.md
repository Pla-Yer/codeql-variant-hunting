# Stage Contracts

Each stage must prove a specific fact. This document defines the fact, allowed methods, required artifacts, and validation criteria for each stage.

## P0 — Preflight

| Item | Value |
|------|-------|
| Proves | CLI, packs, DB, smoke queries, and **database capabilities** are usable |
| Methods | `codeql version`, `codeql resolve packs`, read DB YAML, `codeql query compile --check-only` on smoke queries, **`scripts/probe_capabilities.py`** |
| Artifacts | `seed.yaml`, `stage-P0.yaml`, **`capabilities.yaml`** |
| Validation | All smoke queries compile-check PASS; capability matrix generated |
| On failure | Stop. Diagnose CLI/pack/DB issues before proceeding |
| Capability matrix | `capabilities.yaml` records per-capability status (supported/unsupported/timeout). Subsequent stages read this to select implementation methods. |
| **Mandatory in P0** | Capability probing MUST run in P0, NOT be deferred to Q2/Q3. Deferring IRGuards/localTaint probing can waste the budget — the agent may only discover IRGuards is unviable on the 110M build DB at Q3, after burning timeouts. Probe on the REAL target function — if a probe times out, mark the capability `unsupported` and select the fallback method immediately. |

### Capability probing

Run `scripts/probe_capabilities.py --db <db> --output capabilities.yaml` to generate the capability matrix:

| Capability | Probe | What it tests |
|-----------|-------|---------------|
| `switch_case_scope` | `probe_switchcase_scope.ql` | Can `SwitchCase.getAStmt+()` enumerate statements under a case? (NOT `getEnclosingStmt+` — self-loop, returns 0) |
| `local_taint_seed` | `probe_localtaint_seed.ql` | Can localTaint complete on OnRemoteRequest? |
| `resolved_call_target_rate` | `probe_resolved_call_rate.ql` | What % of FunctionCall.getTarget() resolves? |
| `irguards_dominance` | `probe_irguards_dominance.ql` | Does GuardCondition.controls() produce results? |
| `field_output_flow` | `probe_field_output_flow.ql` | Does localTaint trace through reference+field? |
| `path_query_actual` | `probe_path_query_actual.ql` | Does a global path query produce real paths? |

### Relation-scale profiling (before Q2)

Run `scripts/profile_relation_scale.py --db <db> --output profiling.yaml` to profile target functions:

| Metric | What it counts |
|--------|---------------|
| `source_count` | Source API calls per function |
| `sink_count` | Sink API calls per function |
| `pair_upper_bound` | source × sink (worst-case) |
| `switch_case_count` | Switch case blocks per function |
| `recommended_q2_method` | full_localTaint / per_pair_localTaint / variable_access |

The decision matrix is documented in `references/budget-protocol.md`.

## R0 — Text Recall

| Item | Value |
|------|-------|
| Proves | Text-layer inventory of sources, sinks, guards, sibling APIs exists |
| Methods | grep, rg, glob, subagent exploration |
| Artifacts | stage-R0.yaml (with result_count = number of text matches) |
| Evidence | Candidates found here get `E0` in evidence_chain |
| Note | grep+CodeQL hybrid is a first-class strategy, not a fallback. Use grep for broad recall; CodeQL for precise verification |

## S1a — Sibling Shape Inventory

| Item | Value |
|------|-------|
| Proves | All same-shape source/sink callsites in discovery scope are enumerated (recall) |
| Methods | AST shape query (`isSiblingShapeCandidate`); NO classification |
| Artifacts | `queries/s1a-*.ql`, `results/s1a.csv`, stage-S1a.yaml |
| Evidence | None (discovery, not proof) |
| Preconditions | P0 path-format probe passed; scope canaries present |
| On failure | S1b blocked (status=blocked, blocked_by=S1a) |

## S1b-query — Sibling Callsite Classifier

| Item | Value |
|------|-------|
| Proves | Every S1a candidate classified keep/drop/unknown with reason |
| Methods | Three-state receiver + IPC-entry + read-family + sink co-occurrence |
| Artifacts | `queries/s1b-*.ql`, `results/s1b.csv`, stage-S1b.yaml status=query_complete |
| Evidence | None |
| Invariants | C1a = C1b (candidate-set equality); functional classification |

## S1b-materialize — Atomic Model Materialization

| Item | Value |
|------|-------|
| Proves | Generated model matches exactly S1b keep callsites |
| Methods | `scripts/materialize_sibling_model.py` (validate→generate→compile→probe→atomic replace) |
| Artifacts | `workspace/queries/SiblingModel.qll`, `results/sibling-model-manifest.json`, stage-S1b.yaml status=complete |
| On compile fail | status=compile_failed; install none() stub; archive prior under diagnostics/ |
| On invariant/probe fail | status=error; install none() stub |

## Q0 — Seed Recall

| Item | Value |
|------|-------|
| Proves | Seed and fixed oracle functions are present in the DB |
| Methods | AST query using function name, enclosing type, or sink kind. File/line only as temporary coverage oracle |
| Gates | Compile against installed libraries; find vulnerable seed; miss fixed seed; independently enumerate sources and sinks |
| Artifacts | `queries/q0/*.ql`, `results/q0*.csv`, stage-Q0.yaml |
| On failure | Stop. Diagnose extraction or modeling |

## Q1 — Source/Sink Inventory (Recall)

| Item | Value |
|------|-------|
| Proves | All relevant sources and sinks enumerated — establishes the CANDIDATE SET |
| Methods | AST/name/shape query (`FunctionCall.getTarget().getName()`) |
| Recall principle | Rules are permissive — candidates do NOT silently disappear in later stages |
| Scope | File-level recommended: `getEnclosingFunction().getLocation().getFile().getBaseName() in [...]` |
| Artifacts | `queries/exploratory/q1-*.ql`, `results/q1.csv`, stage-Q1.yaml |
| Evidence | All inventory items get `E1` in evidence_chain |
| Disposition | All Q1 candidates enter the candidate set with disposition=unresolved |

## Q2 — Local Flow

| Item | Value |
|------|-------|
| Proves | Source's semantic value reaches the sink within a function |
| Decision tree | 1. `DataFlow::localFlow(src, sink)` — value-preserving (PREFERRED) |
|              | 2. `TaintTracking::localTaint(src, sink)` — if localFlow misses known positive |
|              | 3. Variable-access tracing — DEGRADED fallback only |
| API | `import semmle.code.cpp.dataflow.new.DataFlow` (and `.TaintTracking` for taint) |
| Source | `DataFlow::exprNode(fc.getArgument(0))` — convert Expr to Node |
| Sink | Same conversion, or use `DataFlow::localExprFlow(Expr, Expr)` directly |
| Artifacts | `queries/exploratory/q2-*.ql`, `results/q2.csv`, stage-Q2.yaml |
| Evidence | Matched candidates get `E2` |
| Degraded | If localTaint times out: record `fallback_reason`, use variable-access, document limitations (misses field access, cast, multi-hop) |
| Disposition | Q2 only PROMOTES evidence (E2) — candidates do NOT disappear if E2 is not achieved |

## Q3 — Guard Proof

| Item | Value |
|------|-------|
| Proves | No effective guard blocks the sink, OR a guard exists and is proven safe |
| PRIMARY method | `GuardCondition.controls(sinkBlock, testIsTrue)` via IRGuards — proves sink only reachable when guard holds |
| SUPPLEMENTARY | `Dominance.strictlyDominates(guardBlock, sinkBlock)` — all paths to sink go through guard |
| DIAGNOSTIC | AST `sameCaseBlock` (case_scope_diag.qll) — diagnostic only, not a proof. Uses `SwitchCase.getAStmt+()` for unwrapped case bodies, plus a nearest-preceding-case-label model for `{}`-wrapped bodies (`case X: { ... }`) where `getAStmt+` returns 0. Do NOT use `getEnclosingStmt+()` (self-loop, returns 0 on all DBs). |
| FALLBACK | Line-proximity — heuristic only, classification max=static_candidate |
| Requirements | Guard checks the SAME semantic value that reaches the sink; guard blocks (break/return) the failure branch |
| Artifacts | `queries/high-confidence/q3-guard.ql` (UNGUARDED set, `not exists effectiveGuard`) + `queries/high-confidence/q3-verify-guarded.ql` (GUARDED set, `exists effectiveGuard`), `results/q3.csv`, stage-Q3.yaml |
| Evidence | Candidates with no effective guard get `E3` (method=IRGuards/Dominance/IRGuards_dominance). Candidates proven guarded also get `E3` (guard effective) → disposition=excluded_with_proof |
| Confidence | IRGuards/Dominance=proof; AST sameCaseBlock=bounded; line-proximity=heuristic |
| Scoping | q3-guard.ql and q3-verify-guarded.ql both use localTaint pairing (asDefiningArgument source → sink arg), IDENTICAL to Q2 — so every Q2-proven pair is in scope. Do NOT use variable-access pairing (narrower; silently drops pairs whose args are not the same Variable, leaving guard status indeterminate). |
| Production strategy | **Set-difference, NOT per-candidate `not exists`.** Compute the proven-guarded set G (q3-verify-guarded.ql, `exists effectiveGuard`) and the unguarded set U (q3-guard.ql, `not exists effectiveGuard`). C − G = U covers all Q2 pairs with no indeterminate residue. A SINGLE pair's `not exists` times out at 30min on a giant build DB; per-candidate `not exists` is viable only on a small DB for single-point recheck. |
| **result_count** | **Q3 result_count = total guard determinations = |U| (unguarded via q3-guard.ql) + |G| (guarded via q3-verify-guarded.ql).** NOT just the unguarded count. Both classes carry E3, so `candidates-with-E3` can legitimately exceed the unguarded-only count — the validator treats E3 cross-count overflow as a WARNING, not an error. Record the source of each class in stage-Q3 `notes`. |
| testIsTrue | `GuardCondition.controls(sinkBlock, testIsTrue)` boolean MUST be decoded: `true`=sink on safe branch, `false`=sink on guard's failure branch (not a proven-safe guard). |
| Disposition | Q3 only PROMOTES evidence (E3) — candidates do NOT disappear if E3 is not achieved. UNGUARDED → unresolved/promoted path; GUARDED (guard effective) → disposition=excluded_with_proof |

## Q4a — Boundary Evidence

| Item | Value |
|------|-------|
| Proves | Source comes from an attacker-controlled trust boundary |
| Methods | AST (source is in IPC stub / Parcel read / deserialization), call-slice, project knowledge model |
| Artifacts | stage-Q4a.yaml |
| Evidence | Candidates with confirmed trust boundary get `E4a` |
| Disposition | Q4a only PROMOTES evidence (E4a) — candidates do NOT disappear if E4a is not achieved |

## Q4b — Path Proof (optional, expensive)

| Item | Value |
|------|-------|
| Proves | Complete source→sink path via CodeQL global flow |
| Methods | `DataFlow::ConfigSig` (isSource, isSink) + `DataFlow::Global<Config>` + `import Flow::PathGraph` + `flowPath` + `@kind path-problem` |
| Required | MUST import `PathGraph` — without it, no path edges are generated |
| Select | `select sink.getNode(), source, sink, "message"` — 4 columns for path-problem |
| Artifacts | `queries/high-confidence/q4-*.ql`, `results/q4.bqrs`, stage-Q4b.yaml |
| Evidence | Candidates with CodeQL path get `E4b` |
| Only attempt | After Q2 localFlow succeeds on scoped candidates. On large DBs, scope isSource/isSink to specific files. Viable on a small (none-mode) DB (~1min, ~8 results); DEAD on a full-build DB (times out at ~30min). Deep multi-hop chains (e.g. stub→wrapper→`rs_image_base`→`RSImageCache`) are NOT reached by default `DataFlow::Global` — needs `isAdditionalFlowStep` modeling. |
| Disposition | Q4b is optional — only adds E4b. If not achieved, candidate stays at current disposition |

## Q5 — Completeness Challenge

| Item | Value |
|------|-------|
| Proves | The current source/sink/guard model has no gaps — adversarial check, not a summary |
| Methods | 5 sub-queries (q5a-q5e) that challenge the model |
| Artifacts | `patterns/<pattern>/q5a-*.ql` through `q5e-*.ql`, `results/q5.csv`, stage-Q5.yaml |
| Evidence | Q5 results are inventory additions, not evidence promotion |

### Q5 sub-queries

| Query | What it challenges |
|-------|-------------------|
| q5a-unclassified-sinks | Calls with ReadUint64'd arg NOT in sink list — missed sinks |
| q5b-unknown-consumers | Functions accepting uint64_t called from stubs — unrecognized cache classes |
| q5c-guard-asymmetry | Same sink guarded in one stub but not another — missing guards |
| q5d-alternative-flow-shapes | Source→sink via field/cast/alias — shapes Q2 may miss |
| q5e-new-stub-discovery | IPC stubs outside target file list — uncovered entry points |

### Q5 delta report format

```yaml
model_coverage:
  sinks_covered: <count from isCacheOperationCall>
  sinks_potentially_missing: <count from q5a>
  guard_asymmetries: <count from q5c>
  unmodeled_flow_shapes: <count from q5d>
  new_stubs_discovered: <count from q5e>
recommendations:
  - "Add <function> to sink list (found in q5a)"
  - "Add guard to <file>:<line> (found in q5c — guarded in <other_file>)"
```

## A6 — Assemble

| Item | Value |
|------|-------|
| Proves | All results deduplicated, classified, written to candidate YAMLs with evidence_chain |
| Methods | Manual assembly or deterministic script |
| Artifacts | `candidates/*.yaml`, stage-A6.yaml (result_count = candidate count) |
| Validation | Candidate count must match A6 result_count |

## V7 — Validate

| Item | Value |
|------|-------|
| Proves | Hunt artifacts are complete and consistent |
| Methods | `scripts/validate_hunt.py <hunt_dir>` |
| Artifacts | `validation-report.yaml` |
| On failure | Fix identified issues. Do NOT output "iteration complete" |
