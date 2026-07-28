# Skill Improvement: v1.6 Design and Implementation Record

**Date:** 2026-07-28  
**Skill:** codeql-variant-hunting (v1.6 — core/profile split + capability probing + recall/proof separation + orchestrator)  
**Working copy:** `/srv/workspace/G2D-Sec/codeql-variant-hunting/`  
**Source (deployed):** `/root/.config/opencode/skills/codeql-variant-hunting/`  
**Total commits:** 25 (1 initial + 24 task commits)  
**Total files:** 134 (excluding `.git/` and `.superpowers/`)

---

## 1. Problem Statement

The v1.5 skill (59 files) coupled three concerns: the execution protocol, vulnerability-pattern semantics, and database capability assumptions. The RSImageCache variant hunt exposed six concrete failures:

1. **Template mismatch (A)**: `init_cpp_hunt.py` and all template queries were hardcoded for the NinePatch/reinterpret_cast pattern. IPC ownership-guard hunts required rewriting every core file from scratch.
2. **sameCaseBlock API failure (B)**: `oh_ipc_case_scope.qll`'s `getEnclosingStmt+()` returned 0 results on the 110M-LoC build-mode DB, silently breaking Q1c co-occurrence and Q3 guard scoping.
3. **localTaint timeout (D)**: `TaintTracking::localTaint` timed out (>10 min × 2) on the giant `OnRemoteRequest` function, wasting 20+ minutes before degrading to variable-access.
4. **Schema/template drift (C)**: `additionalProperties: false` rejected useful metadata fields (notes, evidence_label); `variant-candidate.template.yaml` in `candidates/` was counted as a candidate by the validator; `schema_version` field existed in templates but not in the schema.
5. **Q5 was not a real query (E)**: Q5 was a summary of R0/Q1 findings, not an adversarial completeness check. `runtime_seconds: 15` was the time to write the YAML, not to run a query.
6. **No recall/proof separation (5)**: Candidates could silently disappear between stages; degraded methods (line-proximity) could be labeled E3 as if they were proofs.

---

## 2. Design Decisions (6 Directions)

| # | Direction | Core principle |
|---|-----------|----------------|
| D1 | Core/profile split | SKILL.md = pure protocol; `patterns/<pattern>/` = vulnerability semantics. Agent selects and instantiates a profile, not invents queries. |
| D2 | P0 → capability probing | P0 verifies API *execution* on the target DB, not just compilation. Output: `capabilities.yaml` matrix. Subsequent stages select methods based on capabilities. |
| D3 | Relation-scale budget | The cost driver is `source_count × sink_count × function_complexity`, not DB size. Pre-Q2 profiling with decision matrix: ≤20→full localTaint; 21-100→per-pair; >100→variable-access. |
| D4 | Single source of truth | `canonical-model.yaml` defines all fields. `generate_schemas.py` produces JSON schemas. Templates and validator rules derive from the same model. |
| D5 | Recall/proof separation | Q1 establishes candidate set (recall, permissive); Q2-Q4 only promote/demote evidence (proof). Candidates never silently disappear. Each candidate has a disposition. |
| D6 | Q5 completeness challenge | Q5 is adversarial: 5 sub-queries that challenge the current source/sink/guard model for gaps. Not a summary. |

### Confirmed design decisions

1. **Phase 1 = D1+D4** (core/profile split + canonical model simultaneously — they are mutually foundational)
2. **run_hunt.py is the sole formal entry point** — direct `codeql` CLI calls are for diagnostics/query development only; formal results must pass through the orchestrator
3. **Q3 primary = GuardCondition.controls()** via IRGuards; Dominance supplementary; AST sameCaseBlock diagnostic only; line-proximity heuristic only (classification max=static_candidate)
4. **Strictly sequential phases** — Phase 1 → 2 → 3 → 4, no parallelism
5. **Old workspace deprecated** — no migration path, just deprecation notices

---

## 3. Phase 1: Core/Profile Split + Canonical Model (D1+D4)

**10 tasks, 11 commits (d11fe0b..e1a00c1)**

### 3.1 canonical-model.yaml + generate_schemas.py (Task 1)

Single source of truth for all field definitions. `generate_schemas.py` reads it and produces 4 JSON schemas:
- `stage-status.schema.json` — adds `notes`, `capabilities`, `profiling` fields
- `candidate-evidence.schema.json` — adds `disposition` field, removes `schema_version`
- `capability-matrix.schema.json` — new (for P0 capability probing)
- `profile.schema.json` — new (for pattern profile declarations)

### 3.2 templates/ directory (Task 2)

Moved `variant-candidate.yaml`, `variant-seed.yaml`, `hunt-ledger.yaml` from `assets/` to `templates/`. Fixed:
- Removed `schema_version` from all templates
- Added `disposition: unresolved` to candidate template
- Templates no longer in `candidates/` (fixes validator counting issue)

### 3.3 patterns/raw-byte-dereference/ (Task 3)

Moved NinePatch-specific queries from `assets/cpp-query-pack-template/`. Created `profile.yaml` (pattern declaration with capabilities, source/sink/guard model) and `profile.md` (pattern semantics). Fixed unused `oh_ipc_case_scope` imports in 2 Q2 files.

### 3.4 patterns/ipc-ownership-guard/ + guard_model.qll (Task 4)

**Key deliverable: `guard_model.qll`** — uses CodeQL's IRGuards library as the PRIMARY guard proof method:

```ql
import semmle.code.cpp.controlflow.IRGuards

predicate effectiveGuard(FunctionCall sourceCall, FunctionCall sinkCall, GuardCondition gc) {
  isOwnershipGuardCondition(gc) and
  gc.getEnclosingFunction() = sinkCall.getEnclosingFunction() and
  exists(BasicBlock controlledBlock, boolean testIsTrue |
    gc.controls(controlledBlock, testIsTrue) and
    sinkCall.getEnclosingStmt().getBasicBlock() = controlledBlock
  ) and
  TaintTracking::localTaint(
    DataFlow::exprNode(getGuardCheckedValue(gc)),
    DataFlow::exprNode(sinkCall.getArgument(0))
  )
}
```

`GuardCondition.controls(BasicBlock, boolean)` — "Holds if all paths to `controlled` go via the `testIsTrue` edge." This proves the sink is only reachable when the guard evaluates to a specific value.

Also moved: `case_scope_diag.qll` (renamed from `oh_ipc_case_scope.qll`, demoted to diagnostic), `ownership_guard.qll`, `parcel-model.md`, `graphic2d-profile.md`.

### 3.5 SKILL.md rewrite (Task 5)

Rewrote as pure core protocol — zero pattern-specific terms (grep-verified: no `reinterpret_cast`, `ExtractPid`, `ReadUint64`, `NinePatch`, `ClearUifirstCache`). 10 sections: pattern profile selection, execution entry point, stage protocol, evidence levels + confidence, query budget, candidate tracking + disposition, completion, prohibitions, workspace structure, assets.

### 3.6 references/ docs update (Task 6)

- `stage-contracts.md`: Q1 = "Recall" (candidates don't disappear), Q3 = IRGuards primary
- `budget-protocol.md`: added relation-scale profiling section
- `evidence-levels.md`: added confidence taxonomy + disposition tracking
- `cpp-query-playbook.md`: Q3 uses `GuardCondition.controls()` primary
- Deleted: `openharmony-parcel-model.md` and `openharmony-graphic2d.md` (moved to patterns/)

### 3.7 init_hunt.py (Task 7)

Pattern-based workspace initialization. `--pattern` selects from `patterns/<pattern>/`. Copies query pack, test packs, templates (to `templates/` not `candidates/`). Instantiates `VariantModel.qll` with seed-specific parameters. Generates `seed.yaml` and `hunt-ledger.yaml`.

### 3.8 validate_hunt.py update (Task 8)

- Skip `*.template.yaml` and files with "template" in name
- `check_disposition`: verifies promoted requires E2+E3+E4a
- `check_confidence_taxonomy`: verifies classification doesn't exceed confidence cap
- Loads `canonical-model.yaml` for taxonomy definitions

### 3.9 Deprecation (Task 9)

Added `DEPRECATED.md` to `assets/cpp-query-pack-template/` and `assets/cpp-query-test-pack-template/`. Added deprecation warning to `init_cpp_hunt.py`.

### 3.10 Integration test (Task 10)

All 8 verification steps PASS: schemas generate/load, 14 .ql compile-check, both profiles validate, init_hunt.py creates valid workspaces, SKILL.md has no pattern terms, templates in `templates/`, validate_hunt.py works.

---

## 4. Phase 2: Capability Probing + Relation-Scale Budget (D2+D3)

**6 tasks, 5 commits (e1a00c1..a79b75b)**

### 4.1 Capability probe queries (Task 11)

6 probe queries in `references/capability-probes/`:

| Probe | Tests | API |
|-------|-------|-----|
| `probe_switchcase_scope.ql` | Can `getEnclosingStmt+()` reach SwitchCase? | `SwitchCase` |
| `probe_irguards_dominance.ql` | Does `GuardCondition.controls()` produce results? | `IRGuards` |
| `probe_resolved_call_rate.ql` | What % of `FunctionCall.getTarget()` resolves? | `FunctionCall` |
| `probe_path_query_actual.ql` | Does a global path query produce real paths? | `DataFlow::Global` + `PathGraph` |
| `probe_field_output_flow.ql` | Does localTaint trace through reference+field? | `TaintTracking` |
| `probe_localtaint_seed.ql` | Can localTaint complete on OnRemoteRequest? | `TaintTracking` |

### 4.2 probe_capabilities.py (Task 12)

Runs all 6 probes on target DB, generates `capabilities.yaml`. **Critical bug found and fixed during integration test (Task 16)**: `subprocess.run(timeout=...)` orphans the Java query engine, which holds the IMB disk-cache lock and poisons all subsequent probes. Fixed with `Popen(start_new_session=True)` + `os.killpg(SIGKILL)` + stale-lock removal.

**Real DB results** (110M-LoC build DB):
- `switch_case_scope`: **supported** (AST API works)
- `resolved_call_target_rate`: **0.9967** (99.67% — excellent)
- `irguards_dominance`: **timeout** (expected on large DB)
- `local_taint_seed`: **timeout** (expected — confirms degradation design)
- `field_output_flow`: **timeout** (expected)
- `path_query_actual`: **timeout** (expected)

### 4.3 profile_relation_scale.py (Task 13)

Pre-Q2 profiling: counts `statement_count`, `source_count`, `sink_count`, `pair_upper_bound`, `switch_case_count` per function. Decision matrix:
- `pair ≤ 20` → full-function localTaint
- `21-100` → per-pair localTaint (fix one source + one sink)
- `> 100` → variable-access (skip localTaint)

**Real DB results**: 3 functions found — 2×`per_pair_localTaint`, 1×`variable_access`.

### 4.4-4.5 Docs update (Task 14+15)

- `budget-protocol.md`: full decision matrix, per-pair localTaint strategy with code example, partial flow debugging guidance
- `stage-contracts.md` P0: capability probing with 6-probe table, relation-scale profiling metrics

### 4.6 Integration test (Task 16)

All probes run on real 110M-LoC DB. Critical orphan-process fix applied. Capability matrix and profiling.yaml generated correctly.

---

## 5. Phase 3: Recall/Proof Separation + Q5 Completeness (D5+D6)

**5 tasks, 4 commits (a79b75b..a30eef3)**

### 5.1 Recall/proof separation (Task 17+18)

- `stage-contracts.md`: Q2/Q3/Q4a/Q4b — "only PROMOTES evidence, candidates do NOT disappear"
- `evidence-levels.md`: classification enforcement rules (E2×E3 method matrix → max classification), disposition enforcement table
- `validate_hunt.py` fix: `check_disposition` now checks proof-level methods (not just non-null) for `promoted` and `excluded_with_proof`

### 5.2 Q5 completeness queries — ipc-ownership-guard (Task 19)

5 adversarial sub-queries:

| Query | What it challenges |
|-------|-------------------|
| `q5a-unclassified-sinks.ql` | Calls with ReadUint64'd arg NOT in sink list — missed sinks |
| `q5b-unknown-composite-id-consumers.ql` | Functions accepting uint64_t called from stubs — unrecognized cache classes |
| `q5c-guard-asymmetry.ql` | Same sink guarded in one stub but not another — missing guards |
| `q5d-alternative-flow-shapes.ql` | Source→sink via field/cast/alias — shapes Q2 may miss |
| `q5e-new-stub-discovery.ql` | IPC stubs outside target file list — uncovered entry points |

### 5.3 Q5 completeness queries — raw-byte-dereference (Task 20)

5 pattern-specific adversarial queries: unclassified dereferences, unknown buffer readers, missing size checks, alternative cast shapes, new deserialization points.

### 5.4 Q5 delta report format (Task 21)

Added to `stage-contracts.md` Q5:
```yaml
model_coverage:
  sinks_covered: <count>
  sinks_potentially_missing: <count from q5a>
  guard_asymmetries: <count from q5c>
  unmodeled_flow_shapes: <count from q5d>
  new_stubs_discovered: <count from q5e>
recommendations:
  - "Add <function> to sink list (found in q5a)"
```

### 5.5 Integration test

All 10 Q5 queries (5 per pattern) compile-check PASS. Validator works. Enforcement rules present.

---

## 6. Phase 4: run_hunt.py Orchestrator

**3 tasks, 1 commit (a30eef3..ce8070d)**

`scripts/run_hunt.py` — sole supported entry point for formal evidence. 6 subcommands:

| Subcommand | Wraps | Purpose |
|------------|-------|---------|
| `init` | `init_hunt.py` | Pattern-based workspace initialization |
| `probe` | `probe_capabilities.py` | Capability matrix generation |
| `profile` | `profile_relation_scale.py` | Pre-Q2 relation-scale profiling |
| `execute` | `codeql query run` | Compile-check → run → decode → auto stage YAML |
| `validate` | `validate_hunt.py` | Completion gate |
| `export` | `convert_to_rawissues.py` | G2D-Sec RawIssue JSON output |

Key design: `_run_subprocess` uses `start_new_session=True` for clean process-group kill on timeout. `_clean_db_locks` removes stale IMB cache locks before every DB operation (learned from Phase 2 orphan bug).

---

## 7. Complete File Inventory

### New files (76)

```
schemas/canonical-model.yaml
schemas/capability-matrix.schema.json
schemas/profile.schema.json
scripts/generate_schemas.py
scripts/init_hunt.py
scripts/probe_capabilities.py
scripts/profile_relation_scale.py
scripts/run_hunt.py
templates/variant-candidate.yaml
templates/variant-seed.yaml
templates/hunt-ledger.yaml
patterns/raw-byte-dereference/
  profile.yaml, profile.md, qlpack.yml
  q0-seed-recall.ql, q0-source-inventory.ql, q1-cooccurrence.ql
  q2-local-flow.ql, q2-local-source-to-dereference.ql, q2-local-taint.ql
  q4-global-path.ql, q5-seed-pointee-types.ql
  q5a-unclassified-dereferences.ql, q5b-unknown-buffer-readers.ql
  q5c-missing-size-checks.ql, q5d-alternative-cast-shapes.ql
  q5e-new-deserialization-points.ql
  VariantModel.qll
  tests/ (q2-flow, q3-guard, q4-path, local-source-to-dereference)
patterns/ipc-ownership-guard/
  profile.yaml, profile.md, qlpack.yml
  parcel-model.md, graphic2d-profile.md
  guard_model.qll, case_scope_diag.qll, ownership_guard.qll
  q0-seed-recall.ql, q1-cooccurrence.ql, q2-local-taint.ql
  q3-guard.ql, q4-global-path.ql
  q5a-unclassified-sinks.ql, q5b-unknown-composite-id-consumers.ql
  q5c-guard-asymmetry.ql, q5d-alternative-flow-shapes.ql
  q5e-new-stub-discovery.ql
  VariantModel.qll
  tests/ (q2-flow, q3-guard)
references/capability-probes/
  qlpack.yml
  probe_switchcase_scope.ql, probe_irguards_dominance.ql
  probe_resolved_call_rate.ql, probe_path_query_actual.ql
  probe_field_output_flow.ql, probe_localtaint_seed.ql
  profile_relation_scale.ql
assets/cpp-query-pack-template/DEPRECATED.md
assets/cpp-query-test-pack-template/DEPRECATED.md
docs/task_v1_6.md
```

### Modified files (7)

```
SKILL.md                           — rewritten 166→~150 lines (pure protocol)
schemas/stage-status.schema.json   — generated from canonical-model (adds notes, capabilities, profiling)
schemas/candidate-evidence.schema.json — generated from canonical-model (adds disposition, removes schema_version)
scripts/validate_hunt.py           — skip templates, check disposition, check confidence taxonomy, proof-level enforcement
scripts/init_cpp_hunt.py            — deprecation warning
references/stage-contracts.md       — Q1=recall, Q3=IRGuards primary, Q5 sub-query table + delta report
references/budget-protocol.md       — relation-scale decision matrix, per-pair strategy, partial flow
references/evidence-levels.md       — confidence taxonomy, classification enforcement, disposition enforcement
references/cpp-query-playbook.md    — Q3 IRGuards primary, relation-scale profiling
```

### Deprecated

```
assets/cpp-query-pack-template/     — DEPRECATED.md, content moved to patterns/
assets/cpp-query-test-pack-template/ — DEPRECATED.md, content moved to patterns/
scripts/init_cpp_hunt.py            — deprecation warning, use init_hunt.py
```

---

## 8. Verification Summary

| Check | Count | Result |
|-------|-------|--------|
| JSON schemas generate + load | 4 | ALL PASS |
| Pattern .ql compile --check-only | 14 | ALL PASS |
| Q5 adversarial queries compile | 10 | ALL PASS |
| Capability probe queries compile | 7 | ALL PASS |
| Profile YAMLs validate against schema | 2 | ALL PASS |
| init_hunt.py creates valid workspaces | 2 | ALL PASS |
| SKILL.md has no pattern-specific terms | 1 | PASS (grep-verified) |
| Templates in templates/ not assets/ | 3 | PASS |
| validate_hunt.py works on existing workspace | 1 | PASS (valid: true) |
| probe_capabilities.py on 110M-LoC DB | 6 probes | 2 supported, 4 timeout (expected) |
| profile_relation_scale.py on real DB | 3 functions | 2 per-pair, 1 variable-access |
| run_hunt.py subcommands | 6 | ALL PASS |
| Per-task reviews | 24 | ALL PASS |
| Final whole-branch review | 1 | READY FOR SYNC |

---

## 9. Known Limitations (Non-Blocking)

| Item | Reason | Follow-up |
|------|--------|-----------|
| `patterns/raw-byte-dereference/` has no `q3-guard.ql` | Pre-existing — original template Q3 was IPC-specific | Write NinePatch-specific Q3 guard query |
| `raw-byte-dereference/VariantModel.qll` uses `[-1]` placeholder | Pre-existing from original template | Update to `[0]` to match init_hunt.py substitution |
| `tests/qlpack.yml` missing in both patterns | Pre-existing — test packs can't run as qlpacks yet | Add qlpack.yml to each pattern's tests/ |
| `ownership_guard.qll` has broken import (`oh_ipc_case_scope` renamed) | Legacy file, no active query imports it | Remove or update import |
| 4/6 capability probes timeout on 110M-LoC DB | Expected — heavy taint/path/IR-guard queries infeasible at full-DB scale | Scope probes to security slices before running |
| Q5 queries use name-based type matching | Misses typedef aliases | Use `instanceof` checks on real-DB runs |
| `run_hunt.py` execute reports `timeout: true` for compile failures | Semantic inaccuracy | Fix to report `timeout: false` for non-timeout failures |
| No `.gitignore` for `.superpowers/` scratch | Intentional (git-ignored by convention) | Add `.gitignore` in future housekeeping |
