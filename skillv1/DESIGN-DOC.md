# Skill Improvement: P0+P1+P2 Design and Implementation Record

**Date:** 2026-07-27  
**Skill:** codeql-variant-hunting (v1.5 protocol upgrade)  
**Deployed to:** `/srv/workspace/G2D-Sec/codeql-variant-hunting/`  
**Source:** `/root/.config/opencode/skills/codeql-variant-hunting/`  
**Total files:** 59

---

## 1. Problem Statement

The original skill (v1.4.1, 225 lines) was a method description, not an executable protocol. The RSImageCache variant hunt revealed:

1. **Execution control failure**: 5 API compile errors reached DB execution; 2× 15-minute localTaint timeouts; Q2 only covered 6/16 candidates; Q3 used line-proximity heuristic; Q4 path query had structural warning.
2. **Missing deliverables**: 11/16 candidate records missing; high-confidence track empty; test pack empty; Q2/Q4 skipped.
3. **Premature completion**: Agent declared "done" without validator; stage-level status couldn't express per-candidate evidence gaps.

---

## 2. P0 Design: Execution Control

### 2.1 Core Principle

> Skill instructions are validated through actual running, not memory.  
> Stage execution status and per-candidate evidence are modeled separately.

### 2.2 Dual-Track Data Model

**Stage YAML** (`stage-*.yaml`) — records WHAT a stage EXECUTED:

```yaml
stage: Q2
status: degraded          # complete | degraded | blocked | not_applicable
method: localTaint        # primary method used
scope: file-level          # evaluation scope
runtime_seconds: 128
result_count: 6
timeout: false
artifacts: [queries/exploratory/q2.ql, results/q2.csv]
fallback_reason: "localTaint timed out; fell back to variable-access"
limitations: ["misses field access", "misses cast wrapping"]
```

**Candidate YAML** (`candidates/*.yaml`) — records WHAT EVIDENCE each candidate OBTAINED:

```yaml
candidate_id: variant-001
evidence_chain:
  E0: {stage: R0, method: grep}
  E1: {stage: Q1, method: AST-name-match}
  E2: {stage: Q2, method: localTaint}
  E3: null                   # not achieved
  E4a: {stage: Q4a, method: IPC-stub-AST}
  E4b: null
  E5: null
evidence_limitations:
  - level: E3
    reason: "IRGuards not attempted; line-proximity used as hint only"
```

**Validator** cross-checks consistency between stage and candidate data (12 checks + 1 path query check = 13 total).

### 2.3 Smoke Query Pack

**Directory:** `references/codeql-compat/2.26.1-cpp-all-12.0.0/`

9 compile-verified `.ql` files replacing text API cheat sheets:

| File | API Verified | Compile |
|------|-------------|---------|
| smoke_ast_call.ql | `FunctionCall.getTarget().getName()` | PASS |
| smoke_local_flow.ql | `DataFlow::localFlow(Node, Node)` | PASS |
| smoke_local_expr_flow.ql | `DataFlow::localExprFlow(Expr, Expr)` | PASS |
| smoke_local_taint.ql | `TaintTracking::localTaint(Node, Node)` | PASS |
| smoke_node_asExpr.ql | `DataFlow::Node.asExpr()` | PASS |
| smoke_irguards.ql | `semmle.code.cpp.controlflow.IRGuards` + `GuardCondition` | PASS |
| smoke_path_query.ql | `ConfigSig` + `Global<Config>` + `PathGraph` + `flowPath` + `@kind path-problem` | PASS |
| smoke_typedef_diag.ql | `getUnderlyingType().getName()` returns canonical type, not typedef | PASS |
| smoke_compile_check.ql | Minimal `codeql query compile --check-only` workflow | PASS |

### 2.4 Schemas and Validator

| File | Validates |
|------|-----------|
| `schemas/stage-status.schema.json` | Stage YAML: stage, status, method, scope, runtime, result_count, timeout, artifacts, fallback_reason, limitations |
| `schemas/candidate-evidence.schema.json` | Candidate YAML: candidate_id, seed_id, location, missing_invariant, evidence_chain (E0-E5), evidence_limitations, classification, deduplication |

**Validator:** `scripts/validate_hunt.py` — 13 cross-checks:

1. Required stages (P0, R0, Q0-Q5, A6) have stage-*.yaml
2. Stage YAMLs validate against schema
3. Candidate YAMLs validate against schema
4. Candidate count = A6 result_count (inventory reconciliation)
5. Candidate IDs unique
6. All artifact paths exist
7. Exploratory track artifact exists
8. High-confidence track artifact exists
9. Degraded stages have fallback_reason + limitations
10. No candidate skips evidence levels (E4b requires E2+E3)
11. Missing evidence levels have limitations
12. Cross-count: candidates-with-E2 ≤ Q2 result_count
13. Path-problem queries import PathGraph (no warning)

**Test result:** Run against the RSImageCache hunt workspace. Correctly detected 14 old-format candidates, 2 new-format passing, exit code 1 preventing premature completion.

### 2.5 SKILL.md Protocol

**Before:** 225 lines, method description style, no preflight, no budget, no validator.

**After:** ~165 lines, 11-section protocol:

```
1. Startup rules (P0 preflight + R0 text recall + reference reading)
2. Stage protocol (P0→R0→Q0→Q1→Q2→Q3→Q4a→Q4b→Q5→A6→V7)
3. Evidence levels (E0-E5 summary)
4. Query budget (compile-check→testDB→scoped→timeout→fallback)
5. Two tracks (exploratory + high-confidence)
6. Test pack (per-stage split)
7. Candidate records and triage
8. Completion (validator mandatory)
9. Prohibitions
10. Workspace structure
11. Assets and scripts
```

Three reference documents carry detail: `stage-contracts.md`, `budget-protocol.md`, `evidence-levels.md`.

---

## 3. P1 Design: Precision Fixes

### 3.1 OH IPC Switch-Case Guard Templates

**Problem:** `OnRemoteRequest` is a single giant function. Function-level guard exclusion too broad. Line-proximity is a hint, not a proof.

**Solution:** Two `.qll` files:

#### `oh_ipc_case_scope.qll` — AST-based case-block scope

```ql
SwitchCase getEnclosingCase(Stmt s) {
  result.(SwitchCase) = s.getEnclosingStmt+()
}
predicate sameCaseBlock(FunctionCall a, FunctionCall b) {
  getEnclosingCase(a.getEnclosingStmt()) = getEnclosingCase(b.getEnclosingStmt())
}
```

#### `ownership_guard.qll` — ownership guard + semantic value binding

```ql
predicate isOwnershipGuard(FunctionCall fc) {
  fc.getTarget().getName() = "ExtractPid" or
  fc.getTarget().getName() = "IsValidCallingPid"
}

predicate sameSemanticValue(Expr a, Expr b) {
  TaintTracking::localTaint(DataFlow::exprNode(a), DataFlow::exprNode(b))
  or TaintTracking::localTaint(DataFlow::exprNode(b), DataFlow::exprNode(a))
}

predicate effectiveGuard(FunctionCall sourceCall, FunctionCall sinkCall, FunctionCall guardCall) {
  isOwnershipGuard(guardCall) and
  guardInSameCase(sourceCall, guardCall) and
  sameSemanticValue(getGuardedValue(guardCall), sinkCall.getArgument(0))
}
```

**Key:** `sameSemanticValue` uses `localTaint` (not `localFlow`) because localFlow doesn't handle reference-parameter writes (see Section 3.4).

### 3.2 Template Queries (5 total)

| File | Method | Compile |
|------|--------|---------|
| `q2-local-value-flow.ql` | `DataFlow::localFlow` (assignments only; CAUTION: not for reference params) | PASS |
| `q2-local-taint.ql` | `TaintTracking::localTaint` (for IPC Parcel reads) | PASS |
| `q3-ownership-guard.ql` | case-scope + ownership-guard + `not effectiveGuard` | PASS |
| `q4-global-path.ql` | `ConfigSig` + `Global` + `import PathGraph` + `flowPath` + `@kind path-problem` | PASS |
| `q5-semantic-siblings.ql` | Enumerate Cache/Manager/Map classes with uint64_t methods | PASS |

### 3.3 Test Packs (Split by Stage)

| Pack | Test Cases | Match | No-Match | Status |
|------|-----------|------|----------|--------|
| q2-flow | direct, field, cast, multi-hop, unrelated | 3 (direct, cast, multi-hop) | 2 (field=FALSE NEG, unrelated) | PASS |
| q3-guard | blocking, wrong-variable, soft-flag, cross-case | 3 (wrong-var, soft-flag, cross-case) | 1 (blocking=correctly excluded) | PASS |
| q4-path | valid path query with PathGraph | path found | — | PASS |

### 3.4 Key Finding: localFlow vs localTaint for Reference Parameters

**Discovered during P1 testing:**

`DataFlow::localFlow` does NOT trace flow through reference parameters written by a function call. `ReadUint64(uint64_t& v)` writes to `v` via reference, but `localFlow` models the "in" value, not the post-call "out" value.

`TaintTracking::localTaint` DOES trace this pattern. Test results: 3/4 matches (direct, cast, multi-hop). 1 known false negative (field access through `target.id`).

**Budget protocol updated:** value-preserving assignments → localFlow; reference-parameter writes → localTaint.

---

## 4. P2 Design: Scale

### 4.1 run_query_with_budget.py

Auto-execution wrapper: compile-check → run on DB → decode CSV → auto-generate stage YAML.

```bash
python3 run_query_with_budget.py --db <db> --query <query.ql> --stage Q2 \
  --method localTaint --scope file-level --output results/q2.bqrs \
  --timeout 600 --additional-packs <pack> --hunt-dir .
```

Auto-fills: method, scope, runtime_seconds, timeout, result_count, artifacts. Agent fills: status, fallback_reason, limitations.

### 4.2 Q5 Sibling Enumeration Template

`q5-semantic-siblings.ql` — finds classes named `*Cache*`/`*Manager*`/`*Map*` with uint64_t-parameter methods that call `find`/`erase`/`at`/`emplace`.

### 4.3 OH Parcel/Source Model

`references/openharmony-parcel-model.md` — documents:
- Parcel read API table (ReadUint64, ReadInt32, etc.)
- PID-embedded composite key types (NodeId, FrameRateLinkerId vs ScreenId)
- IPC stub dispatch pattern with case-block structure
- Ownership guard model (ExtractPid, IsValidCallingPid)
- Source/sink families with risk classification

### 4.4 RawIssue Converter

`scripts/convert_to_rawissues.py` — converts candidate YAMLs to G2D-Sec RawIssue JSON:

```bash
python3 convert_to_rawissues.py <hunt_dir> --output rawissues.json
```

Each candidate becomes a RawIssue with: raw_issue_id, location, hypothesized_source/sink/guard, missing_invariant, rule_family (cwe-639), evidence_level, evidence_chain, evidence_limitations, classification.

**Tested:** 16 candidates from RSImageCache hunt → 16 RawIssues, correct evidence levels (E4a for new-format, E0 for old-format).

---

## 5. Bug Fixes Found During Review

After P0+P1+P2 initial completion, 8 issues were found and fixed:

| # | Problem | Severity | Fix |
|---|---------|----------|-----|
| 1 | `ownership_guard.qll` used `localFlow` in `sameSemanticValue` — won't work for reference params, Q3 would misreport all candidates as "no guard" | **HIGH** | Changed to `TaintTracking::localTaint` |
| 2 | `q2-local-value-flow.ql` used `localFlow` — returns 0 for IPC Parcel pattern | **HIGH** | Added CAUTION comment pointing to `q2-local-taint.ql` |
| 3 | `init_cpp_hunt.py` placeholder replacement produced double-quoted strings `""path""` | **HIGH** | Added quoted placeholder replacement rules |
| 4 | Q3 test pack used simplified AST matching, not IRGuards | **MEDIUM** | Added NOTE documenting limitation |
| 5 | `validate_hunt.py` didn't check path query PathGraph warning | **MEDIUM** | Added `check_path_queries()` function |
| 6 | `run_query_with_budget.py` untested on real DB | **LOW** | Documented as follow-up |
| 7 | `budget-protocol.md` had localFlow/localTaint contradiction | **MEDIUM** | Unified to method-selection-by-bug-pattern |
| 8 | `openharmony-parcel-model.md` not linked from SKILL.md startup rules | **LOW** | Added to section 1 |

---

## 6. Final Verification

| Check | Count | Result |
|-------|-------|--------|
| Smoke queries `compile --check-only` | 9 | ALL PASS |
| Template queries `compile --check-only` | 5 | ALL PASS |
| Test packs `codeql test run` | 3 | ALL PASS |
| Python scripts syntax | 4 | ALL OK |
| JSON schemas | 2 | ALL OK |
| Total files | 59 | — |

---

## 7. Complete File Inventory

### New Files (52)

```
P0P1-DESIGN-DOC.md
references/
  budget-protocol.md
  evidence-levels.md
  stage-contracts.md
  openharmony-parcel-model.md
  codeql-compat/2.26.1-cpp-all-12.0.0/
    qlpack.yml + 9 smoke .ql files
schemas/
  stage-status.schema.json
  candidate-evidence.schema.json
scripts/
  validate_hunt.py
  run_query_with_budget.py
  convert_to_rawissues.py
assets/cpp-query-pack-template/
  oh_ipc_case_scope.qll
  ownership_guard.qll
  q2-local-value-flow.ql
  q2-local-taint.ql
  q3-ownership-guard.ql
  q4-global-path.ql
  q5-semantic-siblings.ql
assets/cpp-query-test-pack-template/
  q2-flow/ (test.cpp, q2-flow-test.ql, .expected, README.md)
  q3-guard/ (test.cpp, q3-guard-test.ql, .expected)
  q4-path/ (test.cpp, q4-path-test.ql, .expected)
```

### Modified Files (7)

```
SKILL.md                           — rewritten 225→~165 lines (protocol)
references/cpp-query-playbook.md   — Q2 decision tree, API conventions, anti-patterns
assets/variant-candidate.yaml      — v2 schema with evidence_chain
assets/variant-seed.yaml           — added fixed_oracle.verified
assets/hunt-ledger.yaml            — v2 schema with stage refs + tracks
assets/cpp-query-pack-template/VariantModel.qll — isReadUint64Call/isCacheOperationCall
assets/cpp-query-pack-template/q2-local-source-to-dereference.ql — localFlow decision tree comments
```

---

## 8. Known Limitations (Not Blocking)

| Item | Reason | Follow-up |
|------|--------|------------|
| `run_query_with_budget.py` untested on real 110M-LoC DB | Needs end-to-end test | Next round re-test |
| Q3 test pack uses simplified AST, not IRGuards dominance | IRGuards needs larger test fixtures | Add IRGuards test in future |
| Q2 field-access false negative (test2) | CodeQL fieldFlowBranchLimit | Document; consider additional flow step |
| Q5 `isUint64KeyedMap` unused warning | Cosmetic | Remove or annotate |
| `init_cpp_hunt.py` only handles the IPC-specific seed pattern | General init for arbitrary seeds needs separate script | Future enhancement |

---

## 9. Next-Round Re-test Acceptance Criteria

Using the same RSImageCache seed and graphic2d DB:

| Metric | Target |
|--------|--------|
| API compile errors reaching DB | 0 |
| Repeated timeouts (same query unchanged) | 0 |
| Candidate count reconciliation | 16/16 or explained |
| Missing stage status | 0 |
| Undocumented degraded stages | 0 |
| Q2 fixture: field, cast, multi-hop | All pass |
| Q3 fixture: wrong-variable, soft-flag | All pass |
| Path query PathGraph warning | 0 |
| Missing artifacts | 0 |
| Premature completion without validator | 0 |

**Goal:** Not guarantee every CodeQL analysis completes within budget, but guarantee the agent always outputs complete, graded, auditable, count-consistent, non-overclaimed variant candidate results.
