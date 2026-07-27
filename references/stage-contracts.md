# Stage Contracts

Each stage must prove a specific fact. This document defines the fact, allowed methods, required artifacts, and validation criteria for each stage.

## P0 — Preflight

| Item | Value |
|------|-------|
| Proves | CLI, packs, DB, and smoke queries are usable |
| Methods | `codeql version`, `codeql resolve packs`, read DB YAML, `codeql query compile --check-only` on smoke queries |
| Artifacts | `seed.yaml`, stage-P0.yaml |
| Validation | All smoke queries in `references/codeql-compat/` compile-check pass |
| On failure | Stop. Diagnose CLI/pack/DB issues before proceeding |

## R0 — Text Recall

| Item | Value |
|------|-------|
| Proves | Text-layer inventory of sources, sinks, guards, sibling APIs exists |
| Methods | grep, rg, glob, subagent exploration |
| Artifacts | stage-R0.yaml (with result_count = number of text matches) |
| Evidence | Candidates found here get `E0` in evidence_chain |
| Note | grep+CodeQL hybrid is a first-class strategy, not a fallback. Use grep for broad recall; CodeQL for precise verification |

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

## Q3 — Guard Proof

| Item | Value |
|------|-------|
| Proves | No effective guard blocks the sink, OR a guard exists and is proven safe |
| PRIMARY method | `GuardCondition.controls(sinkBlock, testIsTrue)` via IRGuards — proves sink only reachable when guard holds |
| SUPPLEMENTARY | `Dominance.strictlyDominates(guardBlock, sinkBlock)` — all paths to sink go through guard |
| DIAGNOSTIC | AST `sameCaseBlock` (case_scope_diag.qll) — diagnostic only, not a proof |
| FALLBACK | Line-proximity — heuristic only, classification max=static_candidate |
| Requirements | Guard checks the SAME semantic value that reaches the sink; guard blocks (break/return) the failure branch |
| Artifacts | `queries/high-confidence/q3-*.ql`, `results/q3.csv`, stage-Q3.yaml |
| Evidence | Candidates with no effective guard get `E3` with method indicating proof level |
| Confidence | IRGuards/Dominance=proof; AST sameCaseBlock=bounded; line-proximity=heuristic |

## Q4a — Boundary Evidence

| Item | Value |
|------|-------|
| Proves | Source comes from an attacker-controlled trust boundary |
| Methods | AST (source is in IPC stub / Parcel read / deserialization), call-slice, project knowledge model |
| Artifacts | stage-Q4a.yaml |
| Evidence | Candidates with confirmed trust boundary get `E4a` |

## Q4b — Path Proof (optional, expensive)

| Item | Value |
|------|-------|
| Proves | Complete source→sink path via CodeQL global flow |
| Methods | `DataFlow::ConfigSig` (isSource, isSink) + `DataFlow::Global<Config>` + `import Flow::PathGraph` + `flowPath` + `@kind path-problem` |
| Required | MUST import `PathGraph` — without it, no path edges are generated |
| Select | `select sink.getNode(), source, sink, "message"` — 4 columns for path-problem |
| Artifacts | `queries/high-confidence/q4-*.ql`, `results/q4.bqrs`, stage-Q4b.yaml |
| Evidence | Candidates with CodeQL path get `E4b` |
| Only attempt | After Q2 localFlow succeeds on scoped candidates. On large DBs, scope isSource/isSink to specific files |

## Q5 — Semantic Expansion

| Item | Value |
|------|-------|
| Proves | Sibling APIs with same ownership semantics are enumerated |
| Methods | grep + AST + type/member shape. Review semantics before adding as source/sink |
| Artifacts | stage-Q5.yaml, sibling-inventory (in ledger or separate file) |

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
