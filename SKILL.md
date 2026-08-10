---
name: codeql-variant-hunt
description: Use when finding sibling/variant vulnerabilities from a known C/C++ vulnerability, bug, or fix (CVE, internal bug, patch) via CodeQL against a pre-built database — a confirmed issue must exist as the semantic seed. Also use when triaging query matches into evidence-backed candidates, explaining result deltas, reviewing/repairing custom QL, or handing off candidates for validation.
---

# CodeQL Variant Hunt — Core Protocol

## Overview

Treat the known issue as a semantic seed and regression oracle. Produce reviewable candidates, never vulnerability claims from query matches alone. Each hunt runs a fixed stage protocol (P0 → … → V7) against a pattern profile, accumulating evidence levels (E0–E5) that bound the maximum classification of every candidate.

## When to Use

Use this skill when you have a **confirmed vulnerability, bug, or patch** to serve as a semantic seed and want to find sibling variants via CodeQL.

Symptoms/situations that trigger it:
- A known C/C++ issue (CVE, internal bug, fix commit) needing variant/sibling-bug analysis
- Custom CodeQL query-pack development for source→sink or guard modeling
- Memory-safety searches (raw-byte dereference, IPC ownership-guard, etc.)
- Need to triage query matches into evidence-backed candidates and hand off for validation

**When NOT to use:**
- No known issue/patch seed exists — variant hunting needs a semantic seed; use general security review instead
- General code review or style issues unrelated to a specific vulnerability pattern
- No matching profile in `patterns/<pattern>/` — the hunt cannot proceed; build/request a new profile first (§1)

## 1. Pattern profile selection

Each hunt uses a **pattern profile** from `patterns/<pattern>/`. A profile contains the vulnerability semantics: seed schema, source/sink/guard model, Q0-Q5 queries, and test packs.

A profile MAY declare an optional `sibling_discovery` block (`profile.yaml`: `enabled`, `scope`/`challenge_scope` repo-relative path patterns, `entry_contract`, `queries` inventory/classify/challenge, `shape_library`, `known_canaries`). When enabled, the S1a/S1b stages (§3) enumerate same-shape sibling source/sink APIs and materialize exactly the kept callsites into a generated `SiblingModel.qll` that Q1 imports (`isSiblingSourceCall`/`isSiblingSinkCall`). When absent/disabled, a `none()` stub is installed and the hunt is seed-only.

Available profiles:
- `patterns/raw-byte-dereference/` — raw-byte read → unsafe pointer dereference
- `patterns/ipc-ownership-guard/` — IPC Parcel uint64 read → cache operation with missing ownership guard

Select the profile whose source/sink/guard model matches the known issue. If none fits, the hunt cannot proceed — request a new profile.

Read `patterns/<pattern>/profile.md` for the pattern's semantics before starting.

## 2. Execution entry point and environment

### Entry points
- `scripts/run_hunt.py` — the orchestrator and sole supported entry point for formal evidence. Subcommands: `init`, `probe`, `profile`, `execute`, `validate`, `export`. `run_hunt.py init` delegates to `scripts/init_hunt.py`; `run_hunt.py execute` compile-checks → runs with budget → decodes → writes stage YAML (for `--stage S1b` writes `status: query_complete` + `materialization_status: pending`; materialization is a separate step below). `execute` forwards `--ram` (default 32768) to `codeql query run` via `codeql_resource_args` (before the `--` separator).
- `scripts/init_hunt.py` — initialize a hunt workspace from a pattern profile (`--pattern <pattern>`); used directly for one-off workspace creation. Supports `--auto-locate-seed` (runs an AST query on `--database` to find the seed's real line, avoiding build-vs-DB line drift) and `--sink` to disambiguate among multiple source-API calls in a multi-case stub. When the profile has `sibling_discovery.enabled`, init copies `SiblingIdentity.qll` (L0 generic), generates `SiblingScope.qll` (from the profile scope block), and synthesizes a `none()` `SiblingModel.qll` stub into `workspace/queries/` so Q1's `import SiblingModel` resolves pre-S1.
- `scripts/materialize_sibling_model.py` — (S1b) atomic materialization: validate S1a/S1b artifacts → generate callsite-exact `SiblingModel.qll` → compile-check → atomic replace + manifest. Run after `run_hunt.py execute --stage S1b`; S1b is `complete` ONLY after this script exits 0.
- `scripts/run_spec_api_smoke.py` + `references/sibling-discovery/smoke_spec_apis.ql` — P0 spec/API smoke gate (compile-checks every CodeQL API the spec uses; mandatory before S1a for an enabled profile). `references/sibling-discovery/scope_path_format_probe.ql` asserts raw `getRelativePath()` format (no leading `/`) before S1a.
Direct `codeql` CLI calls are for diagnostics/query development only. All formal results must pass `run_hunt.py execute` then `run_hunt.py validate`.

### DB + environment requirements
1. **qlpack, not bare .ql.** Queries MUST run inside a qlpack declaring `codeql/cpp-all` (e.g. `patterns/<pattern>/qlpack.yml` has `dependencies: { codeql/cpp-all: "*" }`). A bare `.ql` run directly fails with `import cpp` / `import semmle.code...` unresolved. Run via `run_hunt.py execute` (resolves the qlpack) or `codeql query run --search-path=<qlpack-dir>`. **Diagnostic/ad-hoc queries must be placed inside the hunt workspace `queries/` dir** (already a qlpack — `init_hunt.py` copies `qlpack.yml` + `codeql-pack.lock.yml` there); a bare `.ql` in `/tmp` fails compile-check. See `references/cpp-query-playbook.md` §"QL pitfalls".
2. **Use a small none-mode/build-mode DB.** Default to a subsystem-class DB (~1–5M LoC, e.g. a graphic_2d none-mode DB). The full-OH build DB (~110M LoC) is a **DataFlow dead zone**: `DataFlow`-import materialization times out — do NOT attempt `localTaint`/`IRGuards`/`DataFlow::Global` on it; even per-pair scoped queries time out at 30min with 0 results. AST-level queries still complete (~1 min).
3. **Always pass `--ram=32768` (32G).** Harmless on small DBs and leaves headroom for `IRGuards`/`DataFlow::Global`. 32G is NOT a silver bullet — it does NOT make a full-build DB viable for taint queries.

## 3. Stage protocol

Stages: `P0 → R0 → S1a → S1b → Q0 → Q1 → Q2 → Q3 → Q4a → Q4b → Q5 → A6 → V7`

Each stage produces a `stage-*.yaml` recording execution metadata. See `schemas/canonical-model.yaml` for field definitions. Per-candidate evidence is tracked separately in `candidates/*.yaml` via `evidence_chain` (E0-E5).

**S1 (sibling discovery) is OPTIONAL per profile** — runs only when `profile.yaml` declares `sibling_discovery.enabled: true` (see §1). When absent/disabled, S1a/S1b are `not_applicable`/omitted and a `none()` `SiblingModel.qll` stub is installed so Q1 still compiles. S1 produces NO evidence (E0–E5 unchanged); kept siblings become Q1 candidates and receive E1 at Q1.

Details: `references/stage-contracts.md`.

### P0 — Preflight
Prove: CLI, packs, DB, smoke queries, AND **database capabilities** are usable. Capability probing (`scripts/probe_capabilities.py`) is MANDATORY in P0 — run it on the real target function, not deferred. Deferring risks discovering a capability is unviable only at Q3, after burning the query budget. `probe_capabilities.py` supports `--probes <subset>` + `--resume` (skip already-completed probes) so 6 probes can run in batches within a single command timeout. Seed line drifts between build-tree source and the target DB — use `init_hunt.py --auto-locate-seed` (or run the pattern's q1-cooccurrence.ql on the DB to read the real line) BEFORE init.

### R0 — Text Recall
Prove: text-layer source/sink/guard inventory exists. Use grep/rg. Label `E0`. R0 grep may use the build/source tree (line numbers are REFERENCE-ONLY — they drift across extraction modes/revisions); the seed line for init MUST come from a target-DB query (see P0 `--auto-locate-seed`).

### S1a — Sibling Shape Inventory (recall, optional)
Prove: all same-shape source/sink callsites in the profile's `sibling_discovery.scope` are enumerated (pure structural recall — NO classification). Uses `patterns/<pattern>/SiblingShapes.qll` `isSiblingShapeCandidate` over `isSiblingDiscoveryScope`; emits total-string identity fields (`SiblingIdentity.qll` helpers) so Python can compute canonical `candidate_key`/`api_key`. Output: `results/s1a.csv` + `stage-S1a.yaml`. **Compile-check via mirror-qlpack** (co-locate a stub `SiblingScope.qll` + `SiblingIdentity.qll` with the pattern `.qll` — bare `--search-path` does NOT resolve cross-pack imports). On S1a failure → S1b `blocked`. AST-level (no DataFlow) so viable on a build DB.

### S1b — Sibling Classifier + Atomic Materialize (precision, optional)
Two phases:
- **S1b-query** — classify EVERY S1a candidate (`candidate_set == S1a` invariant I1) as `keep`/`drop`/`unknown` with a granular `reason_code` over the SAME `Scope ∩ Shape` set. Source classifier: IPC-entry override + Parcel read-family target + three-state receiver (input/known_non_input/unsupported); sink classifier: co-occurrence with a kept source. Output: `results/s1b.csv` + `stage-S1b.yaml status=query_complete`.
- **S1b-materialize** — `scripts/materialize_sibling_model.py <hunt_dir>`: validate I1 + functional classification + candidate-key uniqueness → generate a **callsite-exact** `SiblingModel.qll` (one `matchesCandidate_<hex>` clause per kept callsite; NO API-global matching) → compile-check → atomic `os.replace` + manifest (`model_hash`/`input_csv_hash`) → `stage-S1b.yaml status=complete`. On any failure: install the `none()` stub (archived prior under `diagnostics/`), write `compile_failed`/`error`. The I3 invariant (generated matches == S1b keep set) is enforced at VALIDATION time by `check_q1_sibling_subset_s1b_keep` (the materializer's `_semantic_probe` is defense-in-depth).

Run order: `run_hunt.py execute --stage S1a` → `run_hunt.py execute --stage S1b` → `materialize_sibling_model.py <hunt_dir>` (separate step; `execute` writes `query_complete`/`materialization_status: pending` for S1b, NOT `complete`). See `references/stage-contracts.md` §S1a/§S1b.

### Q0 — Seed Recall
Prove: seed is in the DB. Use AST semantic anchors. If Q0 fails, diagnose extraction.

### Q1 — Source/Sink Inventory (Recall)
Prove: all sources and sinks enumerated. Establishes the candidate set. Candidates do NOT silently disappear in later stages. Label `E1`.

### Q2 — Local Flow (Proof)
Prove: source's value reaches the sink. Decision tree: `localFlow` → `localTaint` → variable-access (degraded). Label `E2`.

### Q3 — Guard Proof (Proof)
Prove: no effective guard, OR guard proven safe. Primary: `GuardCondition.controls()` via IRGuards. Supplementary: `Dominance.strictlyDominates()`. Diagnostic: AST sameCaseBlock via `SwitchCase.getAStmt+()` (NOT `getEnclosingStmt+`). Fallback: line-proximity (heuristic only). Label `E3`.

**E3 `method` field** (in `candidates/*.yaml`): record `IRGuards_dominance` (umbrella) or the specific technique — `IRGuards` (primary) or `Dominance` (supplementary); all three are proof-tier and accepted by the validator. Record `line_proximity` only for the heuristic fallback (caps the candidate at `static_candidate`, never proof-tier).

**Production Q3 = set-difference, not per-candidate `not exists`** (per-pair `not exists` times out at ~30min on giant DBs); decode `testIsTrue` (true = sink on safe branch, false = sink on guard's failure branch — not proven-safe). Two complementary queries: `q3-guard.ql` (UNGUARDED, `not exists effectiveGuard`) + `q3-verify-guarded.ql` (GUARDED, `exists effectiveGuard` → excluded_with_proof); both use localTaint scoping identical to Q2 so no pair is silently dropped. **stage-Q3 `result_count` = |unguarded| + |guarded| (both carry E3).** Full strategy + timing: `references/stage-contracts.md` §Q3, `references/cpp-query-playbook.md` §"Q3 guard analysis".

### Q4a — Boundary Evidence
Prove: source from attacker-controlled trust boundary. Label `E4a`.

### Q4b — Path Proof (optional)
Prove: complete source→sink path via CodeQL global flow. Label `E4b`.

### Q5 — Completeness Challenge
Prove: the current source/sink/guard model has no gaps. Adversarial check via q5a–q5e sub-queries, not a summary. For profiles with `sibling_discovery.enabled`, q5f (`patterns/<pattern>/q5f-sibling-coverage.ql`) is an INDEPENDENT name-family oracle (NOT self-proving — uses `Read%`/cache-family by name MINUS `DiscoveryScope ∩ Shape`, distinguishing `scope_miss`/`shape_miss` with a disposition + selective re-run-from-S1a feedback loop).

### A6 — Assemble
Prove: all results deduplicated, classified, with evidence_chain. Reconcile candidate count.

### V7 — Validate
Prove: `scripts/validate_hunt.py` passes.

## 4. Evidence levels and confidence

**Confidence taxonomy (CEILING — per-method cap):** the max class a method's quality permits, regardless of accumulated evidence.

| Level | Meaning | Confidence | Max classification |
|-------|---------|------------|-------------------|
| E0 | Text match (grep) | — | inventory_only |
| E1 | AST confirmed | — | exploratory |
| E2 | Local flow proven | proof (localFlow/localTaint) / bounded (variable_access) | high_confidence_static / static_candidate |
| E3 | No effective guard | proof (IRGuards/Dominance) / heuristic (line_proximity) | high_confidence_static / static_candidate |
| E4a | Untrusted boundary confirmed | — | (adds to E2+E3) |
| E4b | CodeQL path proven | proof | path_confirmed |
| E5 | Runtime PoC | confirmed | confirmed |

**Classification mapping (FLOOR — per-evidence minimum):** minimum accumulated evidence required to BE each class.

| Classification | Minimum evidence |
|---------------|-----------------|
| inventory_only | E0 |
| exploratory | E1 |
| static_candidate | E2 |
| supported_static | E2 + E3 |
| high_confidence_static | E2 + E3 + E4a |
| path_confirmed | E4b |
| confirmed | E5 |

`supported_static` = E2(proof) + E3(proof) with NO E4a — the class between `static_candidate` and `high_confidence_static`: a fully-proven flow + guard candidate whose trust boundary is not yet confirmed. The realized class is the highest where BOTH the evidence floor AND every-method confidence ceiling hold.

**Classification rule:** E3 via line-proximity → max `static_candidate` (NOT `high_confidence_static`).

Details: `references/evidence-levels.md`.

## 5. Query budget

1. `codeql query compile --check-only` FIRST. API errors must not reach DB execution.
2. Data-flow queries: pass on test DB before real DB.
3. On real DB: scope to files/functions first, then enable flow.
4. Same query timed out → do NOT retry unchanged. Change scope or method.
5. Degraded stages: record `fallback_reason` and `limitations` in stage YAML.
6. Before Q2, run relation-scale profiling (`scripts/profile_relation_scale.py`) and use the P0 capability matrix to select flow/guard methods.
7. **S1a/S1b are AST-level** (shape + classifier queries; NO `DataFlow`/`localTaint`) — they complete in ~2min on a 110M-LoC build DB (the DataFlow dead zone does NOT apply to AST queries). Before S1a, the P0 spec/API smoke (`scripts/run_spec_api_smoke.py`) + the `scope_path_format_probe.ql` MUST pass (they catch unverified APIs / `getRelativePath()` format issues that would otherwise surface only at S1a with a wasted run). S1b-materialize's compile-check is the guard against generated-model syntax errors.

**Source-node semantics (pick per-pattern FIRST, before localFlow-vs-localTaint):** reference-output API (`ReadUint64(uint64_t& out)`) → `n.asDefiningArgument()`; return-value API → `asExpr()` / `DataFlow::exprNode(fc)`. Getting this wrong joins the wrong (stale) value even when the count looks right. Full table + rationale: `references/cpp-query-playbook.md` §"Source node selection".

**On timeout/compile-failed/error: record `result_count: unknown` (NOT 0).** A timeout means evaluation did not complete — `0` conflates "no results" with "did not finish". Use `status: timeout` + `result_count: unknown`; degraded completion is allowed with `analysis_maturity: degraded`.

Details: `references/budget-protocol.md`, `references/cpp-query-playbook.md`.

## 6. Candidate tracking and disposition

- Q1/R0 establishes the candidate set — all source-sink pairs in scope.
- Q2/Q3/Q4 only PROMOTE or DEMOTE evidence — candidates never silently disappear.
- Each candidate has a final disposition:
  - `promoted` — E2(proof) + E3(proof) + E4a all achieved
  - `supported_static` — E2(proof) + E3(proof) achieved, E4a not yet confirmed (awaiting trust-boundary evidence)
  - `unresolved` — partial evidence, needs runtime validation
  - `excluded_with_proof` — guard proven safe (E3 achieved, guard effective)
  - `unsupported_by_database` — capability unavailable

`supported_static` is both a disposition and a classification by design: the disposition marks a candidate as "in the supported_static state" and the classification is the same label. The mapping below relates each disposition to its realized classification (the FLOOR from §4 still applies):

| Disposition | Realized classification | Evidence floor |
|-------------|------------------------|----------------|
| `promoted` | `high_confidence_static` | E2(proof) + E3(proof) + E4a |
| `supported_static` | `supported_static` | E2(proof) + E3(proof), no E4a |
| `unresolved` | ≤ `static_candidate` | partial evidence |
| `excluded_with_proof` | n/a (sink guarded, excluded) | E3(proof), guard effective |
| `unsupported_by_database` | n/a (capability unavailable) | — |

CodeQL discovery alone must NOT promote to `confirmed` (needs E5 runtime PoC).

## 7. Completion

Run `scripts/validate_hunt.py <hunt_dir>` (or `run_hunt.py validate`). **Validator must pass before "iteration complete".** Degraded completion is allowed but must be labeled `analysis_maturity: degraded`; timed-out/failed stages record `result_count: unknown` (NOT 0).

## 8. Prohibitions

- Do NOT declare "iteration complete" before validator passes.
- Do NOT confuse evidence levels (grep-only ≠ flow-confirmed).
- Do NOT retry a timed-out query unchanged.
- Do NOT call a static candidate a vulnerability.
- Do NOT use line-proximity as Q3 proof (it is a heuristic only).
- Do NOT add `@kind path-problem` without importing `PathGraph`.
- Do NOT modify pattern profile semantics during a hunt — request a new profile.

### Rationalizations — excuse vs. reality

| Excuse | Reality |
|--------|---------|
| "Validator is basically passing — I'll mark complete and fix residuals after" | "Iteration complete" before `validate_hunt.py` exits 0 = false completion. Fix until it passes (§7). |
| "grep found the same source/sink as Q2 — that's flow-confirmed" | grep-only = E0, never E2. Flow proof requires `localFlow`/`localTaint`, not text co-occurrence (§4). |
| "The query just needs more time/ram — I'll retry it unchanged" | A timed-out query retried unchanged times out again (~30min each). Change scope or method FIRST (§5.4). |
| "This static candidate is clearly exploitable — call it a vulnerability" | CodeQL discovery alone must NOT promote to `confirmed` (needs E5 runtime PoC). Static candidate ≠ vulnerability (§6). |
| "Line-proximity shows the guard right before the sink — that's Q3 proof" | Line-proximity is heuristic only; max class `static_candidate`, never `high_confidence_static`. Needs IRGuards/Dominance for proof (§3 Q3). |
| "I'll tweak the profile's source/sink model to fit this hunt" | Profile semantics are frozen during a hunt. Request a new profile instead (§1). |
| "I'll just add `@kind path-problem` for the path view" | Without `import Flow::PathGraph`, no path edges are generated — the query is silently broken (§3 Q4b). |

### Red flags — STOP and re-read the matching prohibition

- About to write "iteration complete" without a green `validate_hunt.py` exit
- Tempted to retry a timed-out query with the same query/scope/ram
- About to label a grep match "flow-confirmed", or a static candidate a "vulnerability"
- About to use line-proximity as the Q3 proof step
- Considering editing `patterns/<pattern>/profile.yaml` or `profile.md` mid-hunt
- Adding `@kind path-problem` without `import Flow::PathGraph`

**Any of these means: STOP. Re-read the matching prohibition row above before proceeding.**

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
- `scripts/materialize_sibling_model.py` — (S1b) atomic sibling-model materialization (validate→generate→compile→atomic replace→manifest)
- `scripts/generate_sibling_scope.py` — generate `SiblingScope.qll` from the profile's `sibling_discovery.scope` block
- `scripts/generate_sibling_callsite_model.py` — generate the callsite-exact `SiblingModel.qll` from S1b keep rows
- `scripts/sibling_csv.py` — canonical S1a/S1b CSV reader + deterministic SHA-256 (`candidate_key`/`api_key`/`canonical_hash`)
- `scripts/run_spec_api_smoke.py` — P0 spec/API smoke gate runner
- `scripts/probe_capabilities.py` — generate the P0 capability matrix
- `scripts/profile_relation_scale.py` — relation-scale profiling before Q2
- `scripts/run_query_with_budget.py` — compile-check → run → decode → stage YAML (used by `run_hunt.py execute`)
- `scripts/generate_schemas.py` — generate JSON schemas from canonical-model
- `scripts/validate_hunt.py` — validate hunt completion (profile-aware S1a/S1b + I1/I2/I3/canary/materialized-model invariants)
- `scripts/convert_to_rawissues.py` — convert candidates to G2D-Sec RawIssue JSON
- `schemas/canonical-model.yaml` — single source of truth for all field definitions (stage enum incl. `S1a`/`S1b`; status enum incl. `query_complete`/`blocked`/`invalidated`, retains `compile_failed`)
- `references/sibling-discovery/` — L0 generic sibling-discovery library (`SiblingIdentity.qll` total helpers, `SiblingModel.qll` stub, `smoke_spec_apis.ql`, `scope_path_format_probe.ql`, README)
- `references/codeql-compat/` — smoke queries (compile-verified API reference)
- `references/capability-probes/` — probe `.ql` files run by `scripts/probe_capabilities.py` (P0 capability matrix)
- `references/stage-contracts.md` — per-stage fact, methods, artifacts, validation criteria (§3 detail)
- `references/budget-protocol.md` — query budget, degradation ladder, Q2 method selection (§5 detail)
- `references/evidence-levels.md` — E0–E5 definitions, confidence taxonomy ceiling vs. classification floor, disposition enforcement (§4 detail)
- `references/cpp-query-playbook.md` — C/C++ API cookbook: source-node selection, Q3 guard analysis, `asDefiningArgument` vs `asExpr`, `SwitchCase.getAStmt+()`
- `references/official-method.md` — distilled official variant-analysis method and case-study lessons (background; consult playbook/budget-protocol for current API facts)
- `references/query-review-checklist.md` — checklist for reviewing an existing custom QL query's claim, source/sink/guard modeling, and result contract
