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

## 2. Execution entry point

`scripts/init_hunt.py --pattern <pattern>` initializes a hunt workspace.

In Phase 1, the Agent executes CodeQL queries directly via `codeql query run`. In Phase 4+, `scripts/run_hunt.py` will be the sole supported entry point for formal evidence. Until then, all formal results must pass `scripts/validate_hunt.py`.

## 3. Stage protocol

Stages: `P0 → R0 → Q0 → Q1 → Q2 → Q3 → Q4a → Q4b → Q5 → A6 → V7`

Each stage produces a `stage-*.yaml` recording execution metadata. See `schemas/canonical-model.yaml` for field definitions. Per-candidate evidence is tracked separately in `candidates/*.yaml` via `evidence_chain` (E0-E5).

Details: `references/stage-contracts.md`.

### P0 — Preflight
Prove: CLI, packs, DB, and smoke queries are usable. (Phase 2 adds capability probing.)

### R0 — Text Recall
Prove: text-layer source/sink/guard inventory exists. Use grep/rg. Label `E0`.

### Q0 — Seed Recall
Prove: seed is in the DB. Use AST semantic anchors. If Q0 fails, diagnose extraction.

### Q1 — Source/Sink Inventory (Recall)
Prove: all sources and sinks enumerated. Establishes the candidate set. Candidates do NOT silently disappear in later stages. Label `E1`.

### Q2 — Local Flow (Proof)
Prove: source's value reaches the sink. Decision tree: `localFlow` → `localTaint` → variable-access (degraded). Label `E2`.

### Q3 — Guard Proof (Proof)
Prove: no effective guard, OR guard proven safe. Primary: `GuardCondition.controls()` via IRGuards. Supplementary: `Dominance.strictlyDominates()`. Diagnostic: AST sameCaseBlock. Fallback: line-proximity (heuristic only). Label `E3`.

### Q4a — Boundary Evidence
Prove: source from attacker-controlled trust boundary. Label `E4a`.

### Q4b — Path Proof (optional)
Prove: complete source→sink path via CodeQL global flow. Label `E4b`.

### Q5 — Completeness Challenge
Prove: the current source/sink/guard model has no gaps. Adversarial check, not a summary. (Phase 3 fully implements this.)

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

**Classification rule:** E3 via line-proximity → max `static_candidate` (NOT `high_confidence_static`).

Details: `references/evidence-levels.md`.

## 5. Query budget

1. `codeql query compile --check-only` FIRST. API errors must not reach DB execution.
2. Data-flow queries: pass on test DB before real DB.
3. On real DB: scope to files/functions first, then enable flow.
4. Same query timed out → do NOT retry unchanged. Change scope or method.
5. Degraded stages: record `fallback_reason` and `limitations` in stage YAML.
6. (Phase 2 adds relation-scale profiling and capability-based method selection.)

Details: `references/budget-protocol.md`.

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

Run `scripts/validate_hunt.py <hunt_dir>`. **Validator must pass before "iteration complete".** Degraded completion is allowed but must be labeled `analysis_maturity: degraded`.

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
  capabilities.yaml          (Phase 2)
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
- `scripts/init_hunt.py` — initialize a hunt workspace with a pattern profile
- `scripts/generate_schemas.py` — generate JSON schemas from canonical-model
- `scripts/validate_hunt.py` — validate hunt completion
- `scripts/convert_to_rawissues.py` — convert candidates to G2D-Sec RawIssue JSON
- `schemas/canonical-model.yaml` — single source of truth for all field definitions
- `references/codeql-compat/` — smoke queries (compile-verified API reference)
- `references/stage-contracts.md`, `references/budget-protocol.md`, `references/evidence-levels.md` — protocol details
