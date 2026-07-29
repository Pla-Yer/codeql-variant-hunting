---
name: codeql-variant-hunt
description: Turn a confirmed vulnerability or bug into staged, tested CodeQL variant-analysis queries; review and repair custom QL; run searches; explain result deltas; triage candidates; and hand off evidence for validation. Use for CodeQL variant hunting from a known issue or patch, custom query-pack development, source-to-sink or guard modeling, C/C++ memory-safety searches, and pattern-based variant analysis.
---

# CodeQL Variant Hunt — Core Protocol

Treat the known issue as a semantic seed and regression oracle. Produce reviewable candidates, never vulnerability claims from query matches alone.

## 1. Pattern profile selection

Each hunt uses a **pattern profile** from `patterns/<pattern>/`. A profile contains the vulnerability semantics: seed schema, source/sink/guard model, Q0-Q5 queries, and test packs.

Available profiles:
- `patterns/raw-byte-dereference/` — raw-byte read → unsafe pointer dereference
- `patterns/ipc-ownership-guard/` — IPC Parcel uint64 read → cache operation with missing ownership guard

Select the profile whose source/sink/guard model matches the known issue. If none fits, the hunt cannot proceed — request a new profile.

Read `patterns/<pattern>/profile.md` for the pattern's semantics before starting.

## 2. Execution entry point and environment

### Entry points
- `scripts/run_hunt.py` — the orchestrator and sole supported entry point for formal evidence. Subcommands: `init`, `probe`, `profile`, `execute`, `validate`, `export`. `run_hunt.py init` delegates to `scripts/init_hunt.py`; `run_hunt.py execute` compile-checks → runs with budget → decodes → writes stage YAML.
- `scripts/init_hunt.py` — initialize a hunt workspace from a pattern profile (`--pattern <pattern>`); used directly for one-off workspace creation.
- `scripts/init_cpp_hunt.py` — alternate initializer for auditable C++ raw-read-to-dereference hunts (distinct pack scaffolding).

Direct `codeql` CLI calls are for diagnostics/query development only. All formal results must pass `run_hunt.py execute` then `run_hunt.py validate`. [src: F2; scripts/ inventory; run_hunt.py module docstring]

### DB + environment requirements
1. **qlpack, not bare .ql.** Queries MUST run inside a qlpack declaring `codeql/cpp-all` (e.g. `patterns/<pattern>/qlpack.yml` has `dependencies: { codeql/cpp-all: "*" }`). A bare `.ql` run directly fails with `import cpp` / `import semmle.code...` unresolved. Run via `run_hunt.py execute` (resolves the qlpack) or `codeql query run --search-path=<qlpack-dir>`. [src: recipe §1, §2, §12.8; Module 2 qlpack]
2. **Use a small none-mode/build-mode DB.** Default to a subsystem-class DB (~1–5M LoC, e.g. a graphic_2d none-mode DB). The 110M full-OH build DB is a **DataFlow dead zone**: `DataFlow`-import materialization times out — do NOT attempt `localTaint`/`IRGuards`/`DataFlow::Global` on it (biopsy `E0-build` 600s+1800s timeout, `E1-build-def` 900s timeout; stress-test T1–T4 all 30min timeout, 0 results). AST-level queries still complete on it (`E8c-v2-build` 52s/749). [src: recipe §1, §10, §12.8]
3. **Always pass `--ram=32768` (32G).** Harmless on small DBs and leaves headroom for `IRGuards`/`DataFlow::Global`. 32G is NOT a silver bullet — it does NOT make the 110M build DB viable (`E0-build` 1800s+default-RAM still timed out; `E2-rosen-32G` count unchanged). [src: recipe §2, §12.8]

## 3. Stage protocol

Stages: `P0 → R0 → Q0 → Q1 → Q2 → Q3 → Q4a → Q4b → Q5 → A6 → V7`

Each stage produces a `stage-*.yaml` recording execution metadata. See `schemas/canonical-model.yaml` for field definitions. Per-candidate evidence is tracked separately in `candidates/*.yaml` via `evidence_chain` (E0-E5).

Details: `references/stage-contracts.md`.

### P0 — Preflight
Prove: CLI, packs, DB, smoke queries, AND **database capabilities** are usable. Capability probing (`scripts/probe_capabilities.py`) is MANDATORY in P0 — run it on the real target function, not deferred. Deferring cost 2×8min timeouts in the IPC hunt (IRGuards was only discovered unviable on the 110M build DB at Q3, after burning the budget). [src: stage-contracts P0; F3; run-record §6.2]

### R0 — Text Recall
Prove: text-layer source/sink/guard inventory exists. Use grep/rg. Label `E0`.

### Q0 — Seed Recall
Prove: seed is in the DB. Use AST semantic anchors. If Q0 fails, diagnose extraction.

### Q1 — Source/Sink Inventory (Recall)
Prove: all sources and sinks enumerated. Establishes the candidate set. Candidates do NOT silently disappear in later stages. Label `E1`.

### Q2 — Local Flow (Proof)
Prove: source's value reaches the sink. Decision tree: `localFlow` → `localTaint` → variable-access (degraded). Label `E2`.

### Q3 — Guard Proof (Proof)
Prove: no effective guard, OR guard proven safe. Primary: `GuardCondition.controls()` via IRGuards. Supplementary: `Dominance.strictlyDominates()`. Diagnostic: AST sameCaseBlock via `SwitchCase.getAStmt+()` (NOT `getEnclosingStmt+` — self-loop on the base `Stmt` class, returns 0 on all DBs). Fallback: line-proximity (heuristic only). Label `E3`.

**Production Q3 = set-difference, not per-candidate `not exists`.** Compute the proven-guarded set G via `exists(GuardCondition gc | effectiveGuard(src, sink, gc))`, then full candidate set C − G = unresolved set U — avoid running `not exists effectiveGuard` per candidate. A SINGLE pair's `not exists` times out at 30min on a giant build DB (stress-test T3b); per-candidate `not exists` is viable only on a small DB for single-point recheck (`E6-6-seed-notexists` 104s). On a small DB + 32G, IRGuards `effectiveGuard` runs ~49–51s. Decode `GuardCondition.controls(sinkBlock, testIsTrue)` — the boolean discriminates safe vs unsafe branch: `true`=sink on safe branch, `false`=sink on guard's failure branch (not proven-safe). [src: recipe §6, §6.4, §12.2, §12.5, §12.6]

### Q4a — Boundary Evidence
Prove: source from attacker-controlled trust boundary. Label `E4a`.

### Q4b — Path Proof (optional)
Prove: complete source→sink path via CodeQL global flow. Label `E4b`.

### Q5 — Completeness Challenge
Prove: the current source/sink/guard model has no gaps. Adversarial check via q5a–q5e sub-queries, not a summary. [src: stage-contracts Q5]

### A6 — Assemble
Prove: all results deduplicated, classified, with evidence_chain. Reconcile candidate count.

### V7 — Validate
Prove: `scripts/validate_hunt.py` passes.

## 4. Evidence levels and confidence

| Level | Meaning | Confidence | Max classification |
|-------|---------|------------|-------------------|
| E0 | Text match (grep) | — | inventory_only |
| E1 | AST confirmed | — | exploratory |
| E2 | Local flow proven | proof (localFlow/localTaint) / bounded (variable_access) | high_confidence_static / static_candidate |
| E3 | No effective guard | proof (IRGuards) / heuristic (line_proximity) | high_confidence_static / static_candidate |
| E4a | Untrusted boundary confirmed | — | (adds to E2+E3) |
| E4b | CodeQL path proven | proof | path_confirmed |
| E5 | Runtime PoC | confirmed | confirmed |

**Classification mapping** (minimum accumulated evidence per class — the FLOOR; [src: evidence-levels.md:137-147]):

| Classification | Minimum evidence |
|---------------|-----------------|
| inventory_only | E0 |
| exploratory | E1 |
| static_candidate | E2 |
| supported_static | E2 + E3 |
| high_confidence_static | E2 + E3 + E4a |
| path_confirmed | E4b |
| confirmed | E5 |

`supported_static` = E2(proof) + E3(proof) with NO E4a — the class between `static_candidate` and `high_confidence_static`: a fully-proven flow + guard candidate whose trust boundary is not yet confirmed. The realized class is the highest where BOTH the evidence floor AND every-method confidence ceiling hold. [src: evidence-levels.md:53-77; Module 6; F1]

**Classification rule:** E3 via line-proximity → max `static_candidate` (NOT `high_confidence_static`).

Details: `references/evidence-levels.md`.

## 5. Query budget

1. `codeql query compile --check-only` FIRST. API errors must not reach DB execution.
2. Data-flow queries: pass on test DB before real DB.
3. On real DB: scope to files/functions first, then enable flow.
4. Same query timed out → do NOT retry unchanged. Change scope or method.
5. Degraded stages: record `fallback_reason` and `limitations` in stage YAML.
6. Before Q2, run relation-scale profiling (`scripts/profile_relation_scale.py`) and use the P0 capability matrix to select flow/guard methods. [src: budget-protocol "Relation-scale profiling"; stage-contracts P0]

**Source-node semantics (pick per-pattern FIRST, before localFlow-vs-localTaint):**
- Reference-output APIs (`ReadUint64(uint64_t& out)` — writes the attacker value via out-param) → source node = `n.asDefiningArgument() = fc.getArgument(0)`. Do NOT use `asExpr()`/`exprNode(fc)` — that tracks the pre-call stale input value (both hit on direct transmission, count cannot distinguish; only `asDefiningArgument` is security-relevant). [src: recipe §4, §12.4; Module 2 smoke_as_defining_argument]
- Return-value APIs (raw-byte read returning the value) → source node = `asExpr()` / `DataFlow::exprNode(fc)`.

**Case-scope AST traversal:** use `SwitchCase.getAStmt+()` ("a statement belonging under this switch case"). Do NOT use `getEnclosingStmt+()` — it is a self-loop on the base `Stmt` class (`result=this`), returns 0 on all DBs. [src: recipe §8, §12.1; Module 1A]

**On timeout/compile-failed/error: record `result_count: unknown` (NOT 0).** A timeout means evaluation did not complete — `0` conflates "no results" with "did not finish". Use `status: timeout` + `result_count: unknown`; degraded completion is allowed with `analysis_maturity: degraded`. [src: budget-protocol "Stage YAML auto-generation"; recipe M5; Module 4; Module 6 schema]

Details: `references/budget-protocol.md`, `references/cpp-query-playbook.md`.

## 6. Candidate tracking and disposition

- Q1/R0 establishes the candidate set — all source-sink pairs in scope.
- Q2/Q3/Q4 only PROMOTE or DEMOTE evidence — candidates never silently disappear.
- Each candidate has a final disposition:
  - `promoted` — E2(proof) + E3(proof) + E4a all achieved
  - `unresolved` — partial evidence, needs runtime validation
  - `excluded_with_proof` — guard proven safe (E3 achieved, guard effective)
  - `unsupported_by_database` — capability unavailable

CodeQL discovery alone must NOT promote to `confirmed`.

## 7. Completion

Run `scripts/validate_hunt.py <hunt_dir>` (or `run_hunt.py validate`). **Validator must pass before "iteration complete".** Degraded completion is allowed but must be labeled `analysis_maturity: degraded`; timed-out/failed stages record `result_count: unknown` (NOT 0). [src: budget-protocol "Stage YAML auto-generation"; Module 4; Module 6 schema]

## 8. Prohibitions

- Do NOT declare "iteration complete" before validator passes.
- Do NOT confuse evidence levels (grep-only ≠ flow-confirmed).
- Do NOT retry a timed-out query unchanged.
- Do NOT call a static candidate a vulnerability.
- Do NOT use line-proximity as Q3 proof (it is a heuristic only).
- Do NOT add `@kind path-problem` without importing `PathGraph`.
- Do NOT modify pattern profile semantics during a hunt — request a new profile.

## 9. Workspace structure

```text
hunt/
  seed.yaml
  stage-P0.yaml ... stage-A6.yaml
  validation-report.yaml
  capabilities.yaml          (P0)
  queries/
    q0/
    exploratory/
    high-confidence/
  results/
  candidates/
  templates/                 (not counted as candidates)
  tests/
```

## 10. Assets and scripts

- `patterns/<pattern>/` — pattern profiles (profile.yaml, profile.md, queries, tests)
- `templates/` — variant-candidate.yaml, variant-seed.yaml, hunt-ledger.yaml
- `scripts/run_hunt.py` — orchestrator (sole entry point for formal evidence); subcommands init/probe/profile/execute/validate/export
- `scripts/init_hunt.py` — initialize a hunt workspace with a pattern profile
- `scripts/init_cpp_hunt.py` — alternate initializer for C++ raw-read-to-dereference hunts
- `scripts/probe_capabilities.py` — generate the P0 capability matrix
- `scripts/profile_relation_scale.py` — relation-scale profiling before Q2
- `scripts/run_query_with_budget.py` — compile-check → run → decode → stage YAML (used by `run_hunt.py execute`)
- `scripts/generate_schemas.py` — generate JSON schemas from canonical-model
- `scripts/validate_hunt.py` — validate hunt completion
- `scripts/convert_to_rawissues.py` — convert candidates to G2D-Sec RawIssue JSON
- `schemas/canonical-model.yaml` — single source of truth for all field definitions
- `references/codeql-compat/` — smoke queries (compile-verified API reference)
- `references/stage-contracts.md`, `references/budget-protocol.md`, `references/evidence-levels.md` — protocol details
