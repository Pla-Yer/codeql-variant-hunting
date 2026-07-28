# codeql-variant-hunting Skill v1.6 Improvement Plan

> **STATUS: ALL PHASES COMPLETE — READY FOR SYNC (2026-07-28)**
>
> - Phase 1 (D1+D4): 10 tasks, 11 commits — core/profile split + canonical model ✅
> - Phase 2 (D2+D3): 6 tasks, 5 commits — capability probing + relation-scale budget ✅
> - Phase 3 (D5+D6): 5 tasks, 4 commits — recall/proof separation + Q5 completeness ✅
> - Phase 4 (orchestrator): 3 tasks, 1 commit — run_hunt.py sole entry point ✅
> - Total: 24 tasks, 25 commits, 134 files, final review READY FOR SYNC
> - Design record: `DESIGN-DOC.md`

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Restructure the codeql-variant-hunting skill from a monolith where protocol, vulnerability semantics, and database capability assumptions are coupled, into a layered architecture: core protocol + pattern profiles + capability probing, so that variant hunts are reproducible across agents and databases.

**Architecture:** Four-phase strictly-sequential refactor. Phase 1 splits the skill into a pattern-agnostic core SKILL.md plus self-contained `patterns/<pattern>/` directories, with a `canonical-model.yaml` as the single source of truth for all schema/template/validator definitions. Phase 2 adds database capability probing and relation-scale budget modeling. Phase 3 separates recall (Q1) from proof (Q2-Q4) and adds adversarial Q5 completeness checks. Phase 4 wraps everything in a `run_hunt.py` orchestrator that is the sole supported entry point for formal evidence.

**Tech Stack:** Python 3.10+ (PyYAML, jsonschema), CodeQL CLI 2.26.1 (cpp-all 12.0.0), CodeQL QL language for data-flow and guard queries.

## Global Constraints

- **Working directory:** `/srv/workspace/G2D-Sec/codeql-variant-hunting/` (a copy of the deployed skill; all changes made here, synced to `/root/.config/opencode/skills/codeql-variant-hunting/` only after all phases pass)
- **CodeQL CLI:** 2.26.1 at `/opt/codeql/2.26.1/codeql/codeql`
- **CodeQL DB (test):** `/srv/workspace/openharmony_master_default_20260714175922_huawei_308e1c0d6/codeql/graphic2d-cpp-build-db` (build mode, 110M LoC)
- **CodeQL cpp-all:** 12.0.0
- **Python:** 3.10+, requires `pyyaml`, `jsonschema` 4.26+
- **No `schema_version` field** in any candidate YAML — removed from templates and schema
- **Template files live in `templates/`**, never in `candidates/` — validator must skip them
- **SKILL.md must not contain pattern-specific terms** (reinterpret_cast, ExtractPid, ReadUint64, etc.) after Phase 1
- **Phase ordering:** Phase 1 → Phase 2 → Phase 3 → Phase 4 (strictly sequential, no parallelism)
- **Phase 1 scope:** `init_hunt.py` (initialization only); full `run_hunt.py` orchestrator is Phase 4
- **run_hunt.py is the sole supported entry point** for formal hunt results; direct `codeql` CLI calls are for diagnostics/query development only (Phase 4+)
- **Old hunt workspace** (`/srv/workspace/G2D-Sec/hunts/rs-image-cache-ownership/`): deprecated, no migration path
- **Commit after each task** in the working directory

---

## File Structure

### New directories

```
patterns/
  raw-byte-dereference/
    profile.yaml          # Pattern declaration (capabilities, source/sink/guard model)
    profile.md            # Pattern semantics documentation
    VariantModel.qll      # Pattern-specific model (moved from assets/)
    qlpack.yml
    q0-seed-recall.ql     # (moved from assets/)
    q1-cooccurrence.ql    # (moved from assets/)
    q2-local-taint.ql     # (moved from assets/)
    q3-guard.ql            # (moved from assets/)
    q4-global-path.ql     # (moved from assets/)
    q5-completeness.ql   # (Phase 3 — placeholder in Phase 1)
    tests/                 # (moved from assets/cpp-query-test-pack-template/)
      q2-flow/
      q3-guard/
      q4-path/
  ipc-ownership-guard/
    profile.yaml
    profile.md
    parcel-model.md       # (moved from references/openharmony-parcel-model.md)
    graphic2d-profile.md  # (moved from references/openharmony-graphic2d.md)
    VariantModel.qll
    guard_model.qll       # NEW: IRGuards + Dominance primary guard proof
    case_scope_diag.qll   # (moved from oh_ipc_case_scope.qll, demoted to diagnostic)
    ownership_guard.qll   # (moved from assets/, updated to import guard_model)
    qlpack.yml
    q0-seed-recall.ql
    q1-cooccurrence.ql
    q2-local-taint.ql
    q3-guard.ql            # Updated: uses guard_model.qll (IRGuards primary)
    q4-global-path.ql
    q5-completeness.ql   # (Phase 3 — placeholder in Phase 1)
    tests/
      q2-flow/
      q3-guard/
templates/                 # Template files (NOT in candidates/)
  variant-candidate.yaml  # (moved from assets/, fixed: no schema_version)
  variant-seed.yaml        # (moved from assets/)
  hunt-ledger.yaml         # (moved from assets/)
references/
  capability-probes/      # (Phase 2)
```

### New files (Phase 1)

| File | Responsibility |
|------|---------------|
| `schemas/canonical-model.yaml` | Single source of truth: all field definitions for stage, candidate, capability, profile |
| `scripts/generate_schemas.py` | Reads canonical-model.yaml, generates 4 JSON schemas |
| `patterns/raw-byte-dereference/profile.yaml` | NinePatch pattern declaration |
| `patterns/raw-byte-dereference/profile.md` | NinePatch pattern semantics |
| `patterns/ipc-ownership-guard/profile.yaml` | IPC ownership-guard pattern declaration |
| `patterns/ipc-ownership-guard/profile.md` | IPC ownership-guard pattern semantics |
| `patterns/ipc-ownership-guard/guard_model.qll` | IRGuards + Dominance guard proof model |
| `patterns/ipc-ownership-guard/case_scope_diag.qll` | AST case-block scope (diagnostic only, demoted from oh_ipc_case_scope.qll) |
| `scripts/init_hunt.py` | Initialize hunt workspace with a pattern profile |
| `assets/cpp-query-pack-template/DEPRECATED.md` | Deprecation notice |
| `assets/cpp-query-test-pack-template/DEPRECATED.md` | Deprecation notice |

### Modified files (Phase 1)

| File | Changes |
|------|---------|
| `schemas/stage-status.schema.json` | Add `notes`, `capabilities`, `profiling` fields; keep `additionalProperties: false` |
| `schemas/candidate-evidence.schema.json` | Add `disposition` field; remove `schema_version` allowance |
| `SKILL.md` | Full rewrite: pure protocol, no pattern semantics |
| `references/stage-contracts.md` | Update Q1 (recall) and Q3 (IRGuards primary) |
| `references/budget-protocol.md` | Add relation-scale guidance, partial flow |
| `references/evidence-levels.md` | Add confidence taxonomy, classification rules |
| `references/cpp-query-playbook.md` | Q3 uses IRGuards/Dominance primary; relation-scale profiling |
| `scripts/validate_hunt.py` | Skip `templates/`; check `disposition`; check confidence taxonomy |
| `scripts/init_cpp_hunt.py` | Add deprecation warning |

### Moved files (Phase 1)

| From | To |
|------|------|
| `assets/variant-candidate.yaml` | `templates/variant-candidate.yaml` |
| `assets/variant-seed.yaml` | `templates/variant-seed.yaml` |
| `assets/hunt-ledger.yaml` | `templates/hunt-ledger.yaml` |
| `references/openharmony-parcel-model.md` | `patterns/ipc-ownership-guard/parcel-model.md` |
| `references/openharmony-graphic2d.md` | `patterns/ipc-ownership-guard/graphic2d-profile.md` |
| `assets/cpp-query-pack-template/oh_ipc_case_scope.qll` | `patterns/ipc-ownership-guard/case_scope_diag.qll` |
| `assets/cpp-query-pack-template/ownership_guard.qll` | `patterns/ipc-ownership-guard/ownership_guard.qll` |
| NinePatch-specific `.ql`/`.qll` from `assets/cpp-query-pack-template/` | `patterns/raw-byte-dereference/` |
| IPC-specific `.ql`/`.qll` from `assets/cpp-query-pack-template/` | `patterns/ipc-ownership-guard/` |
| Test packs from `assets/cpp-query-test-pack-template/` | `patterns/<pattern>/tests/` |

---

## Phase 1: Core/Profile Split + Canonical Model (D1+D4)

### Task 1: canonical-model.yaml + generate_schemas.py

**Files:**
- Create: `schemas/canonical-model.yaml`
- Create: `scripts/generate_schemas.py`
- Generate: `schemas/stage-status.schema.json` (overwrite)
- Generate: `schemas/candidate-evidence.schema.json` (overwrite)
- Generate: `schemas/capability-matrix.schema.json` (new)
- Generate: `schemas/profile.schema.json` (new)

**Interfaces:**
- Produces: `canonical-model.yaml` (consumed by `generate_schemas.py` and `validate_hunt.py`)
- Produces: 4 JSON schemas (consumed by `validate_hunt.py`, `init_hunt.py`)

- [ ] **Step 1: Write canonical-model.yaml**

```yaml
# canonical-model.yaml — Single source of truth for all field definitions.
# generate_schemas.py reads this to produce JSON schemas.
# validate_hunt.py reads this to know field rules.
# Templates must match this model.

version: 1

stage:
  required: [stage, status, method, artifacts]
  additionalProperties: false
  fields:
    stage:
      type: string
      enum: [P0, R0, Q0, Q1, Q2, Q3, Q4a, Q4b, Q5, A6, V7]
    status:
      type: string
      enum: [complete, degraded, blocked, not_applicable]
    method:
      type: string
    artifacts:
      type: array
      items: {type: string}
    scope:
      type: string
    runtime_seconds:
      type: number
    result_count:
      type: integer
    timeout:
      type: boolean
    fallback_reason:
      type: [string, "null"]
    limitations:
      type: array
      items: {type: string}
    notes:
      type: array
      items: {type: string}
    capabilities:
      type: [object, "null"]
    profiling:
      type: [object, "null"]

candidate:
  required: [candidate_id, seed_id, location, missing_invariant, evidence_chain]
  additionalProperties: false
  fields:
    candidate_id:
      type: string
    seed_id:
      type: string
    location:
      type: object
      required: [file, line]
      additionalProperties: false
      fields:
        file: {type: string}
        line: {type: integer}
        function: {type: string}
    missing_invariant:
      type: string
    evidence_chain:
      type: object
      fields:
        E0: {type: [object, "null"]}
        E1: {type: [object, "null"]}
        E2: {type: [object, "null"]}
        E3: {type: [object, "null"]}
        E4a: {type: [object, "null"]}
        E4b: {type: [object, "null"]}
        E5: {type: [object, "null"]}
    evidence_limitations:
      type: array
      items:
        type: object
        required: [level, reason]
        additionalProperties: false
        fields:
          level: {type: string}
          reason: {type: string}
    classification:
      type: string
      enum: [inventory_only, exploratory, static_candidate, supported_static,
             high_confidence_static, path_confirmed, confirmed]
    deduplication:
      type: object
      additionalProperties: false
      fields:
        original_seed: {type: boolean}
        known_advisory_or_fix: {type: string}
        prior_candidate: {type: string}
    disposition:
      type: string
      enum: [promoted, unresolved, excluded_with_proof, unsupported_by_database]

confidence_taxonomy:
  heuristic:
    methods: [line_proximity]
    max_classification: static_candidate
  bounded:
    methods: [variable_access]
    max_classification: static_candidate
  proof:
    methods: [localFlow, localTaint, IRGuards_dominance, path_query_actual]
    max_classification: high_confidence_static
  confirmed:
    methods: [runtime_PoC]
    max_classification: confirmed

disposition_rules:
  promoted:
    requires_evidence: [E2, E3, E4a]
    requires_confidence: proof
  unresolved:
    requires_evidence: []
    requires_confidence: any
  excluded_with_proof:
    requires_evidence: [E3]
    requires_confidence: proof
  unsupported_by_database:
    requires_evidence: []
    requires_confidence: any

capability_matrix:
  capabilities:
    switch_case_scope:
      type: string
      enum: [supported, unsupported, timeout]
    local_taint_seed:
      type: string
      enum: [ok, timeout]
    resolved_call_target_rate:
      type: number
    irguards_dominance:
      type: string
      enum: [supported, unsupported]
    field_output_flow:
      type: string
      enum: [supported, unsupported]
    path_query_actual:
      type: string
      enum: [supported, unsupported]

profile:
  required: [name, description, language, required_capabilities, source_model, sink_model, guard_model]
  additionalProperties: false
  fields:
    name: {type: string}
    description: {type: string}
    language:
      type: string
      enum: [cpp]
    required_capabilities:
      type: array
      items: {type: string}
    fallback_capabilities:
      type: object
    source_model:
      type: object
    sink_model:
      type: object
    guard_model:
      type: object
    variant_dimensions:
      type: array
      items: {type: string}
```

- [ ] **Step 2: Write generate_schemas.py**

```python
#!/usr/bin/env python3
"""Generate JSON schemas from canonical-model.yaml.

Reads schemas/canonical-model.yaml and generates:
- schemas/stage-status.schema.json
- schemas/candidate-evidence.schema.json
- schemas/capability-matrix.schema.json
- schemas/profile.schema.json

Usage:
    python3 scripts/generate_schemas.py
"""
from __future__ import annotations

import json
from pathlib import Path

import yaml

SCHEMA_BASE = "https://opencode.ai/skills/codeql-variant-hunting"


def _field_to_schema(field_def: dict | str) -> dict:
    """Convert a canonical-model field definition to JSON Schema fragment."""
    if isinstance(field_def, str):
        return {"type": field_def}
    result: dict = {}
    raw_type = field_def.get("type")
    if isinstance(raw_type, list):
        result["type"] = [t if t != "null" else "null" for t in raw_type]
    elif raw_type:
        result["type"] = raw_type
    if "enum" in field_def:
        result["enum"] = field_def["enum"]
    if "items" in field_def:
        result["items"] = _field_to_schema(field_def["items"])
    if "fields" in field_def:
        result["type"] = "object"
        result["properties"] = {
            k: _field_to_schema(v) for k, v in field_def["fields"].items()
        }
        if "required" in field_def:
            result["required"] = field_def["required"]
        result["additionalProperties"] = field_def.get("additionalProperties", False)
    return result


def _generate_object_schema(definition: dict, title: str) -> dict:
    """Generate a top-level JSON Schema object from a canonical-model section."""
    properties = {
        fname: _field_to_schema(fdef)
        for fname, fdef in definition.get("fields", {}).items()
    }
    return {
        "$schema": "https://json-schema.org/draft/2020-12/schema",
        "$id": f"{SCHEMA_BASE}/{title}.schema.json",
        "title": title,
        "description": definition.get("description", ""),
        "type": "object",
        "required": definition.get("required", []),
        "properties": properties,
        "additionalProperties": definition.get("additionalProperties", False),
    }


def main() -> int:
    skill_dir = Path(__file__).resolve().parent.parent
    model_path = skill_dir / "schemas" / "canonical-model.yaml"
    with open(model_path) as f:
        model = yaml.safe_load(f)

    schemas_dir = skill_dir / "schemas"

    # Stage status
    stage_schema = _generate_object_schema(model["stage"], "stage-status")
    (schemas_dir / "stage-status.schema.json").write_text(
        json.dumps(stage_schema, indent=2) + "\n", encoding="utf-8"
    )

    # Candidate evidence
    cand_schema = _generate_object_schema(model["candidate"], "candidate-evidence")
    (schemas_dir / "candidate-evidence.schema.json").write_text(
        json.dumps(cand_schema, indent=2) + "\n", encoding="utf-8"
    )

    # Capability matrix
    cap_model = model.get("capability_matrix", {})
    cap_properties = {
        name: _field_to_schema(fdef)
        for name, fdef in cap_model.get("capabilities", {}).items()
    }
    cap_schema = {
        "$schema": "https://json-schema.org/draft/2020-12/schema",
        "$id": f"{SCHEMA_BASE}/capability-matrix.schema.json",
        "title": "capability-matrix",
        "type": "object",
        "properties": cap_properties,
    }
    (schemas_dir / "capability-matrix.schema.json").write_text(
        json.dumps(cap_schema, indent=2) + "\n", encoding="utf-8"
    )

    # Profile
    profile_schema = _generate_object_schema(model["profile"], "profile")
    (schemas_dir / "profile.schema.json").write_text(
        json.dumps(profile_schema, indent=2) + "\n", encoding="utf-8"
    )

    print("Generated 4 schemas from canonical-model.yaml")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
```

- [ ] **Step 3: Run generate_schemas.py and verify output**

Run: `cd /srv/workspace/G2D-Sec/codeql-variant-hunting && python3 scripts/generate_schemas.py`
Expected output: `Generated 4 schemas from canonical-model.yaml`

- [ ] **Step 4: Verify schemas load with jsonschema**

Run:
```bash
cd /srv/workspace/G2D-Sec/codeql-variant-hunting && python3 -c "
import json, jsonschema
for name in ['stage-status', 'candidate-evidence', 'capability-matrix', 'profile']:
    with open(f'schemas/{name}.schema.json') as f:
        schema = json.load(f)
    jsonschema.Draft4Validator.check_schema(schema)
    print(f'{name}: OK ({len(schema.get(\"properties\", {}))} properties)')
"
```
Expected: 4 lines, each `OK (N properties)`

- [ ] **Step 5: Verify canonical-model has no contradictions**

Run:
```bash
cd /srv/workspace/G2D-Sec/codeql-variant-hunting && python3 -c "
import yaml
with open('schemas/canonical-model.yaml') as f:
    m = yaml.safe_load(f)
# Check stage has notes, capabilities, profiling
stage_fields = m['stage']['fields']
assert 'notes' in stage_fields, 'missing notes'
assert 'capabilities' in stage_fields, 'missing capabilities'
assert 'profiling' in stage_fields, 'missing profiling'
# Check candidate has disposition, no schema_version
cand_fields = m['candidate']['fields']
assert 'disposition' in cand_fields, 'missing disposition'
assert 'schema_version' not in cand_fields, 'schema_version must not exist'
# Check location has only file/line/function
loc_fields = cand_fields['location']['fields']
assert set(loc_fields.keys()) == {'file', 'line', 'function'}, f'unexpected location fields: {loc_fields}'
# Check confidence taxonomy
ct = m['confidence_taxonomy']
assert ct['heuristic']['max_classification'] == 'static_candidate'
assert ct['proof']['max_classification'] == 'high_confidence_static'
print('canonical-model: all checks passed')
"
```
Expected: `canonical-model: all checks passed`

- [ ] **Step 6: Commit**

```bash
cd /srv/workspace/G2D-Sec/codeql-variant-hunting
git add schemas/canonical-model.yaml scripts/generate_schemas.py schemas/stage-status.schema.json schemas/candidate-evidence.schema.json schemas/capability-matrix.schema.json schemas/profile.schema.json
git commit -m "feat: add canonical-model.yaml as single source of truth + generate_schemas.py

- canonical-model.yaml defines all stage, candidate, capability, profile fields
- generate_schemas.py reads canonical-model and produces 4 JSON schemas
- stage-status: adds notes, capabilities, profiling fields
- candidate-evidence: adds disposition field, removes schema_version
- capability-matrix: new schema for P0 capability probing (Phase 2)
- profile: new schema for pattern profile declarations"
```

---

### Task 2: templates/ directory — move and fix template files

**Files:**
- Create: `templates/variant-candidate.yaml` (moved from `assets/`, fixed)
- Create: `templates/variant-seed.yaml` (moved from `assets/`, fixed)
- Create: `templates/hunt-ledger.yaml` (moved from `assets/`, fixed)
- Delete: `assets/variant-candidate.yaml`, `assets/variant-seed.yaml`, `assets/hunt-ledger.yaml`

**Interfaces:**
- Consumes: canonical-model.yaml field definitions (from Task 1)
- Produces: `templates/` directory with schema-compliant template files (consumed by `init_hunt.py` in Task 8)

- [ ] **Step 1: Create templates/ directory and write fixed variant-candidate.yaml**

```bash
mkdir -p /srv/workspace/G2D-Sec/codeql-variant-hunting/templates
```

Write `templates/variant-candidate.yaml`:
```yaml
candidate_id: CANDIDATE-ID
seed_id: SEED-ID
location:
  file: path/to/file.cpp
  line: 0
  function: qualified-function-name
missing_invariant: description
evidence_chain:
  E0: {stage: R0, method: grep}
  E1: {stage: Q1, method: AST-name-match}
  E2: null
  E3: null
  E4a: null
  E4b: null
  E5: null
evidence_limitations:
  - level: E2
    reason: "Not yet attempted"
  - level: E3
    reason: "Not yet attempted"
  - level: E4a
    reason: "Not yet attempted"
  - level: E4b
    reason: "Global flow not attempted"
  - level: E5
    reason: "No runtime reproduction"
classification: inventory_only
deduplication:
  original_seed: false
  known_advisory_or_fix: unresolved
  prior_candidate: unresolved
disposition: unresolved
```

Key changes from old `assets/variant-candidate.yaml`:
- Removed `schema_version: 2` (not in schema)
- Added `disposition: unresolved` field (new in canonical-model)
- All evidence levels default to `null` (cleaner template)

- [ ] **Step 2: Write fixed variant-seed.yaml**

Write `templates/variant-seed.yaml`:
```yaml
id: SEED-ID
title: Short vulnerability title
repository: owner/repository
revision_bad: commit-or-tag
revision_fixed: null
seed_status: confirmed
database:
  path: /path/to/codeql-db
  language: cpp
  mode: none-or-build
  codeql_cli_version: unknown
  query_pack_versions: {}
  coverage:
    seed_file_extracted: unknown
    seed_function_extracted: unknown
    source_set_nonempty: unknown
    sink_set_nonempty: unknown
    gaps: []
locations:
  - path: path/to/file.cpp
    line: 0
mechanism:
  source_or_controller: description
  transformations:
    - description
  sink: description
required_invariants:
  - invariant
missing_or_ineffective_guards:
  - guard description
consequence:
  - out-of-bounds-read
security_context:
  trust_boundary: description
  attacker_control: proven-or-plausible-or-unresolved
  impact: description
variant_dimensions:
  - renamed fields and helpers
  - local-variable propagation
  - sibling APIs with equivalent semantics
fixed_oracle:
  available: false
  revision: null
  expected_query_result: must-not-match
  verified: false
```

Key change: removed `schema_version: 1`.

- [ ] **Step 3: Write fixed hunt-ledger.yaml**

Write `templates/hunt-ledger.yaml`:
```yaml
hunt_id: HUNT-ID
seed_id: SEED-ID
repository: owner/repository
source_revision: commit-or-tag
database:
  path: /path/to/codeql-db
  language: cpp
  extraction_mode: none-or-build
  scope_notes: []
toolchain:
  codeql_cli_version: unknown
  query_pack_versions: {}
stages:
  - stage-P0.yaml
  - stage-R0.yaml
  - stage-Q0.yaml
  - stage-Q1.yaml
  - stage-Q2.yaml
  - stage-Q3.yaml
  - stage-Q4a.yaml
  - stage-Q4b.yaml
  - stage-Q5.yaml
  - stage-A6.yaml
tracks:
  exploratory:
    artifact: queries/exploratory/
    result_count: 0
  high_confidence:
    artifact: queries/high-confidence/
    result_count: 0
candidates: []
completion:
  validator_passed: false
  analysis_maturity: not-started
  iteration_complete: false
```

Key change: removed `schema_version: 2`.

- [ ] **Step 4: Delete old template files from assets/**

```bash
rm /srv/workspace/G2D-Sec/codeql-variant-hunting/assets/variant-candidate.yaml
rm /srv/workspace/G2D-Sec/codeql-variant-hunting/assets/variant-seed.yaml
rm /srv/workspace/G2D-Sec/codeql-variant-hunting/assets/hunt-ledger.yaml
```

- [ ] **Step 5: Verify templates validate against schemas**

Run:
```bash
cd /srv/workspace/G2D-Sec/codeql-variant-hunting && python3 -c "
import yaml, json, jsonschema
with open('schemas/candidate-evidence.schema.json') as f:
    schema = json.load(f)
with open('templates/variant-candidate.yaml') as f:
    cand = yaml.safe_load(f)
jsonschema.validate(cand, schema)
print('variant-candidate.yaml: validates against candidate-evidence.schema.json')
"
```
Expected: `variant-candidate.yaml: validates against candidate-evidence.schema.json`

- [ ] **Step 6: Commit**

```bash
cd /srv/workspace/G2D-Sec/codeql-variant-hunting
git add templates/ && git rm assets/variant-candidate.yaml assets/variant-seed.yaml assets/hunt-ledger.yaml
git commit -m "feat: move templates to templates/ directory, fix schema violations

- Move variant-candidate.yaml, variant-seed.yaml, hunt-ledger.yaml to templates/
- Remove schema_version from all templates (not in schema)
- Add disposition field to variant-candidate.yaml
- Templates no longer in candidates/ (fixes validator counting issue)"
```

---

### Task 3: patterns/raw-byte-dereference/ — move NinePatch pattern

**Files:**
- Create: `patterns/raw-byte-dereference/` directory tree
- Move: NinePatch-specific `.ql`/`.qll` files from `assets/cpp-query-pack-template/`
- Move: test packs from `assets/cpp-query-test-pack-template/`
- Create: `patterns/raw-byte-dereference/profile.yaml`
- Create: `patterns/raw-byte-dereference/profile.md`
- Create: `patterns/raw-byte-dereference/qlpack.yml`

**Interfaces:**
- Consumes: `schemas/profile.schema.json` (from Task 1)
- Produces: `patterns/raw-byte-dereference/` directory (consumed by `init_hunt.py` in Task 8)

- [ ] **Step 1: Create directory structure and move files**

```bash
cd /srv/workspace/G2D-Sec/codeql-variant-hunting
mkdir -p patterns/raw-byte-dereference/tests

# Move NinePatch-specific query files (NOT the IPC-specific ones)
# The following are NinePatch-pattern-specific:
# - q0-seed-recall.ql (uses isSeedCast, isDereferencedReinterpretCast)
# - q0-source-inventory.ql (uses isRawReadFunction)
# - q1-source-and-sink-cooccurrence.ql (uses isDereferencedReinterpretCast)
# - q2-local-source-to-dereference.ql (uses isDereferencedReinterpretCast)
# - q2-local-value-flow.ql (uses isRawReadFunction)
# - q2-local-taint.ql (uses isRawReadFunction)
# - q4-global-path.ql (generic, shared)
# - q5-seed-pointee-types.ql (generic, shared)
# - q5-semantic-siblings.ql (generic, shared)
# - VariantModel.qll (has isSeedCast, isDereferencedReinterpretCast, isRawReadFunction)

# IPC-specific files go to patterns/ipc-ownership-guard/ in Task 4
# - oh_ipc_case_scope.qll → patterns/ipc-ownership-guard/case_scope_diag.qll
# - ownership_guard.qll → patterns/ipc-ownership-guard/ownership_guard.qll
# - q3-ownership-guard.ql → patterns/ipc-ownership-guard/q3-guard.ql

cp assets/cpp-query-pack-template/VariantModel.qll patterns/raw-byte-dereference/
cp assets/cpp-query-pack-template/q0-seed-recall.ql patterns/raw-byte-dereference/
cp assets/cpp-query-pack-template/q0-source-inventory.ql patterns/raw-byte-dereference/
cp assets/cpp-query-pack-template/q1-source-and-sink-cooccurrence.ql patterns/raw-byte-dereference/q1-cooccurrence.ql
cp assets/cpp-query-pack-template/q2-local-source-to-dereference.ql patterns/raw-byte-dereference/
cp assets/cpp-query-pack-template/q2-local-value-flow.ql patterns/raw-byte-dereference/q2-local-flow.ql
cp assets/cpp-query-pack-template/q2-local-taint.ql patterns/raw-byte-dereference/
cp assets/cpp-query-pack-template/q4-global-path.ql patterns/raw-byte-dereference/
cp assets/cpp-query-pack-template/q5-seed-pointee-types.ql patterns/raw-byte-dereference/
cp assets/cpp-query-pack-template/q5-semantic-siblings.ql patterns/raw-byte-dereference/q5-completeness.ql

# Move test packs
cp -r assets/cpp-query-test-pack-template/q2-flow patterns/raw-byte-dereference/tests/
cp -r assets/cpp-query-test-pack-template/q3-guard patterns/raw-byte-dereference/tests/
cp -r assets/cpp-query-test-pack-template/q4-path patterns/raw-byte-dereference/tests/
cp -r assets/cpp-query-test-pack-template/local-source-to-dereference patterns/raw-byte-dereference/tests/
```

- [ ] **Step 2: Write qlpack.yml**

Write `patterns/raw-byte-dereference/qlpack.yml`:
```yaml
name: g2d-sec/raw-byte-dereference-variants
version: 0.1.0
dependencies:
  codeql/cpp-all: "*"
```

- [ ] **Step 3: Write profile.yaml**

Write `patterns/raw-byte-dereference/profile.yaml`:
```yaml
name: raw-byte-dereference
description: >-
  Raw-byte read from IPC Parcel or buffer flows to a dereferenced
  reinterpret_cast, where the destination type and buffer representation
  may be incompatible. Seed pattern: NinePatch rect-types deserialization.
language: cpp
required_capabilities:
  - local_taint
fallback_capabilities:
  local_taint: variable_access
source_model:
  family: "Parcel::ReadUnpadBuffer / MessageParcel::Read*"
  shape: "raw-byte-read-return"
  function_names: ["ReadUnpadBuffer", "ReadUint64"]
sink_model:
  family: "dereferenced reinterpret_cast"
  shape: "*reinterpret_cast<T*>(rawBytes)"
guard_model:
  family: "size / length / type validation"
  effective_when: "guard checks buffer size >= sizeof(T) before dereference"
variant_dimensions:
  - renamed read wrappers
  - declaration initializers and multi-hop local propagation
  - sibling generic deserializers and concrete type instantiations
```

- [ ] **Step 4: Write profile.md**

Write `patterns/raw-byte-dereference/profile.md`:
```markdown
# Pattern: raw-byte-dereference

## Seed abstraction

A raw-byte read (from IPC Parcel, network buffer, or file) flows to a
`*reinterpret_cast<T*>(...)` dereference where the destination type `T`
and the buffer representation may be incompatible.

## Source family

- `Parcel::ReadUnpadBuffer` — reads raw bytes into a caller-provided buffer
- `MessageParcel::ReadUint64` / `ReadUint32` — reads typed values by reference
- Any function returning a pointer to untrusted data

## Sink family

- `*reinterpret_cast<T*>(rawBytes)` — the cast IS the deref's operand
  (AST-preserving extraction) or the deref's operand is the cast's inner
  operand (real compiled builds where the cast is elided)

## Guard family

- `size() >= sizeof(T)` — buffer length check before dereference
- `availableSize >= offset + sizeof(T)` — bounds check with offset
- Type tag validation before deserialization

## Required invariants

- Destination type and buffer representation are compatible
- The read buffer covers the dereferenced object
- No integer overflow in derived size/offset calculations

## Variant dimensions

- Renamed read wrappers (project-specific buffer readers)
- Declaration initializers and multi-hop local propagation
- Sibling generic deserializers and concrete type instantiations
- Build-mode fragility: `PointerDereferenceExpr.getOperand() = cast` holds
  on build-mode=none but may fail on real compiled builds
```

- [ ] **Step 5: Verify profile.yaml validates against profile.schema.json**

Run:
```bash
cd /srv/workspace/G2D-Sec/codeql-variant-hunting && python3 -c "
import yaml, json, jsonschema
with open('schemas/profile.schema.json') as f:
    schema = json.load(f)
with open('patterns/raw-byte-dereference/profile.yaml') as f:
    profile = yaml.safe_load(f)
jsonschema.validate(profile, schema)
print('raw-byte-dereference profile.yaml: validates')
"
```
Expected: `raw-byte-dereference profile.yaml: validates`

- [ ] **Step 6: Verify .ql files compile**

Run:
```bash
cd /srv/workspace/G2D-Sec/codeql-variant-hunting/patterns/raw-byte-dereference
for f in *.ql; do
  codeql query compile --check-only "$f" 2>&1 | tail -1
done
```
Expected: `Done [1/N] <file>` for each file (all PASS)

- [ ] **Step 7: Commit**

```bash
cd /srv/workspace/G2D-Sec/codeql-variant-hunting
git add patterns/raw-byte-dereference/
git commit -m "feat: create patterns/raw-byte-dereference/ (NinePatch pattern)

- Move NinePatch-specific .ql/.qll from assets/cpp-query-pack-template/
- Add profile.yaml (pattern declaration with capabilities + source/sink/guard)
- Add profile.md (pattern semantics documentation)
- Add qlpack.yml
- Move test packs from assets/cpp-query-test-pack-template/"
```

---

### Task 4: patterns/ipc-ownership-guard/ — move IPC pattern + create guard_model.qll

**Files:**
- Create: `patterns/ipc-ownership-guard/` directory tree
- Move: IPC-specific `.qll` files from `assets/cpp-query-pack-template/`
- Move: `references/openharmony-parcel-model.md` → `patterns/ipc-ownership-guard/parcel-model.md`
- Move: `references/openharmony-graphic2d.md` → `patterns/ipc-ownership-guard/graphic2d-profile.md`
- Create: `patterns/ipc-ownership-guard/guard_model.qll` (NEW: IRGuards + Dominance)
- Create: `patterns/ipc-ownership-guard/VariantModel.qll`
- Create: `patterns/ipc-ownership-guard/profile.yaml`
- Create: `patterns/ipc-ownership-guard/profile.md`
- Create: `patterns/ipc-ownership-guard/qlpack.yml`
- Create: IPC Q0-Q5 queries (from hunt workspace + template)

**Interfaces:**
- Consumes: `schemas/profile.schema.json` (from Task 1)
- Produces: `patterns/ipc-ownership-guard/` directory (consumed by `init_hunt.py` in Task 8)
- Produces: `guard_model.qll` (consumed by `q3-guard.ql`)

- [ ] **Step 1: Create directory structure and move files**

```bash
cd /srv/workspace/G2D-Sec/codeql-variant-hunting
mkdir -p patterns/ipc-ownership-guard/tests

# Move IPC-specific .qll files (demote oh_ipc_case_scope to diagnostic)
cp assets/cpp-query-pack-template/oh_ipc_case_scope.qll patterns/ipc-ownership-guard/case_scope_diag.qll
cp assets/cpp-query-pack-template/ownership_guard.qll patterns/ipc-ownership-guard/

# Move OH-specific references into the pattern directory
cp references/openharmony-parcel-model.md patterns/ipc-ownership-guard/parcel-model.md
cp references/openharmony-graphic2d.md patterns/ipc-ownership-guard/graphic2d-profile.md

# Move the q3-ownership-guard.ql from template (will be updated in Step 4)
cp assets/cpp-query-pack-template/q3-ownership-guard.ql patterns/ipc-ownership-guard/q3-guard.ql

# Copy shared queries (q4-global-path is generic)
cp assets/cpp-query-pack-template/q4-global-path.ql patterns/ipc-ownership-guard/

# Move IPC test packs
cp -r assets/cpp-query-test-pack-template/q2-flow patterns/ipc-ownership-guard/tests/
cp -r assets/cpp-query-test-pack-template/q3-guard patterns/ipc-ownership-guard/tests/
```

- [ ] **Step 2: Write VariantModel.qll for IPC ownership-guard pattern**

Write `patterns/ipc-ownership-guard/VariantModel.qll`:
```ql
/**
 * Variant model for the IPC ownership-guard variant hunt.
 *
 * Seed: CLEAR_UIFIRST_CACHE case in rs_client_to_render_connection_stub.cpp
 *   ReadUint64(nodeId) -> ClearUifirstCache(nodeId) with no
 *   ExtractPid/IsValidCallingPid guard.
 *
 * Source family: MessageParcel::ReadUint64 (writes uint64_t by reference)
 * Sink family:   cache operations keyed by uint64_t uniqueId / NodeId
 * Guard family:  ExtractPid / IsValidCallingPid
 *
 * NOTE: This model is consumed by guard_model.qll which provides the
 * IRGuards + Dominance primary guard proof.
 */
import cpp

// ---------- Q0 seed anchor ----------

/** The seed ReadUint64 call site. Replace __SEED_FILE__ and __SEED_LINE__
 *  during hunt initialization via init_hunt.py. */
predicate isSeedReadCall(FunctionCall fc) {
  fc.getTarget().getName() = "ReadUint64" and
  fc.getEnclosingFunction().getName() = "OnRemoteRequest" and
  fc.getLocation().getFile().getBaseName() = "__SEED_FILE__" and
  fc.getLocation().getStartLine() in [__SEED_LINE__]
}

// ---------- Source family ----------

/** A Parcel/MessageParcel uint64 read — the attacker-controlled source. */
predicate isReadUint64Call(FunctionCall fc) {
  fc.getTarget().getName() = "ReadUint64"
}

// ---------- Sink family ----------

/** Cache / resource operations keyed by a pid-embedded uint64 uniqueId. */
predicate isCacheOperationCall(FunctionCall fc) {
  fc.getTarget().getName() in [
    "ReleaseDrawingImageCache", "GetDrawingImageCache",
    "ReleasePixelMapCache", "GetPixelMapCache",
    "IncreaseDrawingImageCacheRefCount", "IncreasePixelMapCacheRefCount",
    "ReleaseDrawingImageCacheByPixelMapId",
    "DecreaseRefCountAndDiscardEditablePixelMapCache",
    "DecreaseRefCountAndReleaseEditablePixelMapCache",
    "DiscardEditablePixelMapCache", "CacheDrawingImage", "CachePixelMap",
    "ClearUifirstCache",
    "ReleaseCanvasDrawingNodeSurface", "CreateCanvasDrawingNodeSurface",
    "RegisterTypeface", "UnRegisterTypeface", "HasTypeface",
    "AvcodecVideoGet", "AvcodecVideoStop"
  ]
}

// ---------- Guard family ----------

/** A call to ExtractPid — extracts pid from the high 32 bits. */
predicate isExtractPidCall(FunctionCall fc) {
  fc.getTarget().getName() = "ExtractPid"
}

/** A call to IsValidCallingPid — the canonical ownership guard. */
predicate isIsValidCallingPidCall(FunctionCall fc) {
  fc.getTarget().getName() = "IsValidCallingPid"
}

/** Any ownership guard call. */
predicate isOwnershipGuard(FunctionCall fc) {
  isExtractPidCall(fc) or isIsValidCallingPidCall(fc)
}
```

- [ ] **Step 3: Write guard_model.qll (IRGuards + Dominance primary proof)**

Write `patterns/ipc-ownership-guard/guard_model.qll`:
```ql
/**
 * Q3 Guard Model — IRGuards + Dominance primary proof.
 *
 * Proof hierarchy (cannot skip levels):
 * 1. PRIMARY:    GuardCondition.controls(sinkBlock, testIsTrue)
 *                — sink basic block only entered when guard condition holds
 * 2. SUPPLEMENT: Dominance.strictlyDominates(guardBlock, sinkBlock)
 *                — all paths to sink must go through guard
 * 3. DIAGNOSTIC: AST sameCaseBlock (case_scope_diag.qll)
 *                — diagnostic only, not a proof
 * 4. HEURISTIC:  line-proximity
 *                — low-confidence fallback only, classification ≤ static_candidate
 *
 * Key API:
 *   GuardCondition.controls(BasicBlock controlled, boolean testIsTrue)
 *     "Holds if all paths to controlled go via the testIsTrue edge"
 *   Dominance.strictlyDominates(ControlFlowNode dominator, ControlFlowNode node)
 *     "Holds if dominator is a strict dominator of node"
 *
 * NOTE: GuardCondition is an IR-level concept. The controls() predicate
 * takes an IR BasicBlock. To find the sink's IR basic block, we find the
 * IR instruction corresponding to the AST sink call and get its block.
 * If IR is not available (build-mode=none DB), fall back to AST scope.
 */
import cpp
import semmle.code.cpp.controlflow.IRGuards
import VariantModel

/** A GuardCondition whose condition involves an ownership guard call
 *  (ExtractPid or IsValidCallingPid). The GuardCondition may BE the
 *  guard call itself, or contain it as a sub-expression. */
predicate isOwnershipGuardCondition(GuardCondition gc) {
  exists(FunctionCall fc |
    isOwnershipGuard(fc) and
    fc = gc.(FunctionCall)
  )
  or
  exists(FunctionCall fc |
    isOwnershipGuard(fc) and
    fc.getEnclosingExpr+() = gc.(Expr)
  )
}

/** Gets the value checked by an ownership guard condition — the first
 *  argument to ExtractPid/IsValidCallingPid within the condition. */
Expr getGuardCheckedValue(GuardCondition gc) {
  exists(FunctionCall fc |
    isOwnershipGuard(fc) and
    (fc = gc.(FunctionCall) or fc.getEnclosingExpr+() = gc.(Expr)) and
    result = fc.getArgument(0)
  )
}

/** PRIMARY PROOF: An ownership guard condition controls the sink's
 *  basic block. This means the sink is only reachable when the guard
 *  evaluates to a specific value (true or false).
 *  Also checks that the guard examines the same semantic value
 *  that reaches the sink argument (via localTaint). */
predicate effectiveGuard(
  FunctionCall sourceCall, FunctionCall sinkCall, GuardCondition gc
) {
  isOwnershipGuardCondition(gc) and
  gc.getEnclosingFunction() = sinkCall.getEnclosingFunction() and
  // The guard controls some basic block in the same function
  exists(BasicBlock controlledBlock, boolean testIsTrue |
    gc.controls(controlledBlock, testIsTrue) and
    // The sink call is within a block controlled by this guard
    // (sink is only reached when guard evaluates to testIsTrue)
    sinkCall.getEnclosingStmt().getBasicBlock() = controlledBlock
  ) and
  // Guard checks the same semantic value that reaches the sink
  TaintTracking::localTaint(
    DataFlow::exprNode(getGuardCheckedValue(gc)),
    DataFlow::exprNode(sinkCall.getArgument(0))
  )
}
```

Note: `sinkCall.getEnclosingStmt().getBasicBlock()` may need adjustment
depending on whether `Stmt.getBasicBlock()` is available on this CodeQL
version. If it fails at compile-check, the alternative is:
```ql
exists(ControlFlowNode cn |
  cn = sinkCall.getEnclosingStmt().(ControlFlowNode) and
  cn.getBasicBlock() = controlledBlock
)
```
The exact API will be verified at Step 6 (compile-check).

- [ ] **Step 4: Write profile.yaml for IPC ownership-guard**

Write `patterns/ipc-ownership-guard/profile.yaml`:
```yaml
name: ipc-ownership-guard
description: >-
  IPC Parcel uint64 read (ReadUint64) flows to a cache/resource operation
  keyed by a pid-embedded uniqueId, with no ExtractPid/IsValidCallingPid
  ownership guard. Malicious apps can cross-process access/release other
  processes' caches.
language: cpp
required_capabilities:
  - irguards_dominance
  - local_taint
fallback_capabilities:
  irguards_dominance: line_proximity
  local_taint: variable_access
source_model:
  family: "MessageParcel::ReadUint64"
  shape: "reference_parameter_write"
  function_names: ["ReadUint64"]
  description: >-
    Reads a uint64_t by reference. The high 32 bits encode the originating
    process pid (ExtractPid(id) = id >> 32). Attacker-controlled Parcel
    can supply any uniqueId.
sink_model:
  family: "cache operations keyed by uint64_t uniqueId"
  names:
    - ReleaseDrawingImageCache
    - GetDrawingImageCache
    - ReleasePixelMapCache
    - GetPixelMapCache
    - ClearUifirstCache
    - RegisterTypeface
    - UnRegisterTypeface
    - HasTypeface
    - AvcodecVideoGet
    - AvcodecVideoStop
  description: >-
    All accept uint64_t uniqueId/NodeId as key with no callingPid parameter.
    Ownership validation is the IPC caller's responsibility.
guard_model:
  family: "ExtractPid / IsValidCallingPid"
  effective_when: >-
    GuardCondition.controls(sinkBlock, testIsTrue) AND
    guard checks same semantic value that reaches the sink
  primary_method: IRGuards
  supplementary_method: Dominance
  diagnostic_method: AST sameCaseBlock
  fallback_method: line_proximity
variant_dimensions:
  - sibling IPC stub cases in the same OnRemoteRequest switch
  - sibling cache classes with same ownership pattern
  - renamed ExtractPid wrappers or alternative pid-extraction idioms
  - guard variants (IsValidCallingPid wrapper vs inline ExtractPid == callingPid)
  - alternative flow shapes (field, cast, alias, multi-hop)
```

- [ ] **Step 5: Write profile.md for IPC ownership-guard**

Write `patterns/ipc-ownership-guard/profile.md`:
```markdown
# Pattern: ipc-ownership-guard

## Seed abstraction

OpenHarmony IPC stubs (OnRemoteRequest) read a pid-embedded uint64_t
(NodeId/uniqueId) from an attacker-controlled Parcel, then pass it
directly to a cache/resource operation (ClearUifirstCache,
ReleaseDrawingImageCache, etc.) without validating that the pid embedded
in the uniqueId matches the IPC framework's callingPid.

## Source family

`MessageParcel::ReadUint64(uint64_t& v)` — writes a uint64_t by reference.
The high 32 bits encode the originating process pid per OH convention:
`pid_t ExtractPid(uint64_t id) { return id >> 32; }`

## Sink family

Cache/resource operations keyed by uint64_t uniqueId:
- RSImageCache: GetDrawingImageCache, ReleaseDrawingImageCache, ReleasePixelMapCache, ...
- UifirstCache: ClearUifirstCache(NodeId)
- RSTypefaceCache: RegisterTypeface, UnRegisterTypeface, HasTypeface
- AvcodecCache: AvcodecVideoGet, AvcodecVideoStop

All accept uint64_t uniqueId with no callingPid parameter.

## Guard family

- `ExtractPid(uint64_t id)` — returns high 32 bits as pid_t
- `IsValidCallingPid(pid_t pid, pid_t callingPid)` — validates caller owns the PID
  (defined as `return (callingPid == getpid()) || (callingPid == pid);`)

A guard is EFFECTIVE only if:
1. GuardCondition.controls(sinkBlock, testIsTrue) — sink only reachable when guard holds (IRGuards primary)
2. strictlyDominates(guardBlock, sinkBlock) — all paths to sink go through guard (Dominance supplementary)
3. Guard checks the same semantic value that reaches the sink (localTaint binding)
4. The guard's false branch leads to break/return (sink unreachable on failure)

## Trust boundary

IPC Parcel/MessageParcel deserialization in OnRemoteRequest.
`data` parameter is attacker-controlled cross-process Parcel data.
`GetCallingPid()` at function entry confirms a calling process.

## Variant dimensions

- Sibling IPC stub cases (same OnRemoteRequest, different case blocks)
- Sibling cache classes (RSImageCache, RSTypefaceCache, UifirstCache, AvcodecCache)
- Renamed ExtractPid wrappers or inline `id >> 32` idioms
- Guard variants: IsValidCallingPid wrapper vs inline ExtractPid == callingPid
- Alternative flow shapes: field access (target.id), cast wrapping (static_cast), alias
- SharedTypeface variant: ReadUint64 → SharedTypeface deserialization → RegisterTypeface (different data-flow shape)

## Fix pattern

Add `IsValidCallingPid(ExtractPid(uniqueId), callingPid)` guard in the
unguarded case blocks, following the pattern of guarded peer cases
(CREATE_NODE, GET_BITMAP, SET_HARDWARE_ENABLED).
```

- [ ] **Step 6: Write IPC Q0-Q5 queries**

These are written from the hunt workspace queries (already tested on the real DB). Write each file:

`patterns/ipc-ownership-guard/q0-seed-recall.ql`:
```ql
/**
 * Q0 — Seed recall. Verify the seed ReadUint64 + sink are in the DB.
 * @kind table
 * @id oh/g2d/q0-seed-recall
 */
import cpp
import VariantModel

from FunctionCall readCall, FunctionCall sinkCall, Function enclosing
where
  isSeedReadCall(readCall) and
  isCacheOperationCall(sinkCall) and
  readCall.getEnclosingFunction() = enclosing and
  sinkCall.getEnclosingFunction() = enclosing
select
  enclosing.getName(),
  enclosing.getLocation().getFile().getRelativePath(),
  readCall.getLocation().getStartLine(),
  readCall.getTarget().getName(),
  sinkCall.getLocation().getStartLine(),
  sinkCall.getTarget().getName(),
  "seed-recall"
```

`patterns/ipc-ownership-guard/q1-cooccurrence.ql`:
```ql
/**
 * Q1 — Source/sink co-occurrence in the same IPC stub function.
 * CO-occurrence evidence (E1); does NOT claim flow.
 * @kind table
 * @id oh/g2d/q1-cooccurrence
 */
import cpp
import VariantModel

from FunctionCall source, FunctionCall sink, Function enclosing, File file
where
  isReadUint64Call(source) and
  isCacheOperationCall(sink) and
  source.getEnclosingFunction() = enclosing and
  sink.getEnclosingFunction() = enclosing and
  file = source.getLocation().getFile()
select
  file.getBaseName(),
  source.getLocation().getStartLine(),
  source.getArgument(0).toString(),
  sink.getLocation().getStartLine(),
  sink.getTarget().getName(),
  sink.getArgument(0).toString(),
  "cooccurrence"
```

`patterns/ipc-ownership-guard/q2-local-taint.ql`:
```ql
/**
 * Q2 — Local flow proof (variable-access fallback for large functions).
 * Uses variable-access tracing when localTaint times out on giant
 * OnRemoteRequest functions.
 * @kind table
 * @id oh/g2d/q2-local-taint
 */
import cpp
import VariantModel

from FunctionCall source, FunctionCall sink, VariableAccess srcVA,
  VariableAccess sinkVA, Variable v, Function enclosing, File file
where
  isReadUint64Call(source) and
  isCacheOperationCall(sink) and
  source.getEnclosingFunction() = enclosing and
  sink.getEnclosingFunction() = enclosing and
  file = source.getLocation().getFile() and
  source.getLocation().getStartLine() < sink.getLocation().getStartLine() and
  sink.getLocation().getStartLine() - source.getLocation().getStartLine() <= 15 and
  srcVA = source.getArgument(0).(VariableAccess) and
  sinkVA = sink.getArgument(0).(VariableAccess) and
  srcVA.getTarget() = v and
  sinkVA.getTarget() = v
select
  file.getBaseName(),
  source.getLocation().getStartLine(),
  v.getName(),
  sink.getLocation().getStartLine(),
  sink.getTarget().getName(),
  v.getName(),
  "E2-variable-access"
```

`patterns/ipc-ownership-guard/q3-guard.ql` (updated to use guard_model.qll):
```ql
/**
 * Q3 — Ownership guard proof (IRGuards primary).
 *
 * Finds ReadUint64 → cache-operation pairs with NO effective ownership
 * guard (GuardCondition that controls the sink's basic block and checks
 * the same semantic value).
 *
 * Primary: GuardCondition.controls() via guard_model.qll
 * Fallback: line-proximity + variable-access (if IRGuards unsupported)
 *
 * @name q3-ownership-guard
 * @description Unguarded ReadUint64 -> cache operation
 * @kind problem
 * @id oh/g2d/q3-ownership-guard
 * @problem.severity error
 * @tags security external/cwe/cwe-639
 */
import cpp
import VariantModel
import guard_model

from FunctionCall source, FunctionCall sink, VariableAccess srcVA,
  VariableAccess sinkVA, Variable v, Function enclosing, File file
where
  isReadUint64Call(source) and
  isCacheOperationCall(sink) and
  source.getEnclosingFunction() = enclosing and
  sink.getEnclosingFunction() = enclosing and
  file = source.getLocation().getFile() and
  source.getLocation().getStartLine() < sink.getLocation().getStartLine() and
  sink.getLocation().getStartLine() - source.getLocation().getStartLine() <= 15 and
  srcVA = source.getArgument(0).(VariableAccess) and
  sinkVA = sink.getArgument(0).(VariableAccess) and
  srcVA.getTarget() = v and
  sinkVA.getTarget() = v and
  not exists(GuardCondition gc | effectiveGuard(source, sink, gc))
select sink,
  "Q3: no effective ownership guard for " + sink.getTarget().getName() +
  " at line " + sink.getLocation().getStartLine().toString() +
  " (source ReadUint64(" + v.getName() + ") at line " +
  source.getLocation().getStartLine().toString() + " in " + file.getBaseName() + ")"
```

`patterns/ipc-ownership-guard/q5-completeness.ql` (placeholder for Phase 3):
```ql
/**
 * Q5 — Completeness challenge (placeholder, fully implemented in Phase 3).
 *
 * Phase 3 will add 5 sub-queries:
 * - q5a-unclassified-sinks: calls not in sink list
 * - q5b-unknown-composite-id-consumers: unknown uint64-accepting functions
 * - q5c-guard-asymmetry: same sink with/without guard across stubs
 * - q5d-alternative-flow-shapes: field/cast/alias flow paths
 * - q5e-new-stub-discovery: IPC stubs outside target file list
 *
 * @kind table
 * @id oh/g2d/q5-completeness
 */
import cpp
import VariantModel

from FunctionCall source, FunctionCall sink, Function enclosing
where
  isReadUint64Call(source) and
  isCacheOperationCall(sink) and
  source.getEnclosingFunction() = enclosing and
  sink.getEnclosingFunction() = enclosing and
  not exists(isCacheOperationCall(sink))
select
  "placeholder — Phase 3 will implement adversarial completeness checks"
```

- [ ] **Step 7: Write qlpack.yml**

Write `patterns/ipc-ownership-guard/qlpack.yml`:
```yaml
name: g2d-sec/ipc-ownership-guard-variants
version: 0.1.0
dependencies:
  codeql/cpp-all: "*"
```

- [ ] **Step 8: Compile-check guard_model.qll**

Run:
```bash
cd /srv/workspace/G2D-Sec/codeql-variant-hunting/patterns/ipc-ownership-guard
codeql query compile --check-only guard_model.qll 2>&1 | tail -5
```
Expected: `Done [1/1]` (PASS) — or error message about API compatibility.
If error: adjust the `getBasicBlock()` call per the note in Step 3.

- [ ] **Step 9: Compile-check all .ql and .qll files**

Run:
```bash
cd /srv/workspace/G2D-Sec/codeql-variant-hunting/patterns/ipc-ownership-guard
for f in *.ql *.qll; do
  echo "=== $f ==="
  codeql query compile --check-only "$f" 2>&1 | tail -1
done
```
Expected: `Done` for each file (all PASS). Fix any API issues before proceeding.

- [ ] **Step 10: Verify profile.yaml validates**

Run:
```bash
cd /srv/workspace/G2D-Sec/codeql-variant-hunting && python3 -c "
import yaml, json, jsonschema
with open('schemas/profile.schema.json') as f:
    schema = json.load(f)
with open('patterns/ipc-ownership-guard/profile.yaml') as f:
    profile = yaml.safe_load(f)
jsonschema.validate(profile, schema)
print('ipc-ownership-guard profile.yaml: validates')
"
```
Expected: `ipc-ownership-guard profile.yaml: validates`

- [ ] **Step 11: Commit**

```bash
cd /srv/workspace/G2D-Sec/codeql-variant-hunting
git add patterns/ipc-ownership-guard/
git commit -m "feat: create patterns/ipc-ownership-guard/ (IPC ownership pattern)

- Move IPC-specific .qll from assets/ (case_scope_diag, ownership_guard)
- Create guard_model.qll: IRGuards + Dominance primary guard proof
- Create VariantModel.qll: isReadUint64Call, isCacheOperationCall, isOwnershipGuard
- Write Q0-Q5 queries (from tested hunt workspace)
- Move parcel-model.md and graphic2d-profile.md from references/
- Add profile.yaml with required_capabilities + fallback_capabilities
- Add profile.md with pattern semantics documentation
- Add qlpack.yml"
```

---

### Task 5: SKILL.md rewrite — pure core protocol

**Files:**
- Modify: `SKILL.md` (full rewrite, 166→~150 lines)

**Interfaces:**
- Consumes: `patterns/` directory structure (from Tasks 3-4)
- Produces: `SKILL.md` (consumed by Agent at hunt start)

- [ ] **Step 1: Write the new SKILL.md**

Write `SKILL.md`:
```markdown
---
name: codeql-variant-hunt
description: Turn a confirmed vulnerability or bug into staged, tested CodeQL variant-analysis queries; review and repair custom QL; run searches; explain result deltas; triage candidates; and hand off evidence for validation. Use for CodeQL variant hunting from a known issue or patch, custom query-pack development, source-to-sink or guard modeling, C/C++ memory-safety searches, and pattern-based variant analysis.
---

# CodeQL Variant Hunt — Core Protocol

Treat the known issue as a semantic seed and regression oracle. Produce reviewable candidates, never vulnerability claims from query matches alone.

## 1. Pattern profile selection

Each hunt uses a **pattern profile** from `patterns/<pattern>/`. A profile contains the vulnerability semantics: seed schema, source/sink/guard model, Q0-Q5 queries, and test packs.

Available profiles:
- `patterns/raw-byte-dereference/` — raw-byte read → dereferenced reinterpret_cast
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

### Q1 — Source/Sink Inventory (RECALL)
Prove: all sources and sinks enumerated. Establishes the candidate set. Candidates do NOT silently disappear in later stages. Label `E1`.

### Q2 — Local Flow (PROOF)
Prove: source's value reaches the sink. Decision tree: `localFlow` → `localTaint` → variable-access (degraded). Label `E2`.

### Q3 — Guard Proof (PROOF)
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
```

- [ ] **Step 2: Verify SKILL.md has no pattern-specific terms**

Run:
```bash
cd /srv/workspace/G2D-Sec/codeql-variant-hunting && ! grep -q "reinterpret_cast\|ExtractPid\|ReadUint64\|IsValidCallingPid\|NinePatch\|ClearUifirstCache" SKILL.md && echo "PASS: no pattern-specific terms" || echo "FAIL: pattern-specific terms found"
```
Expected: `PASS: no pattern-specific terms`

- [ ] **Step 3: Commit**

```bash
cd /srv/workspace/G2D-Sec/codeql-variant-hunting
git add SKILL.md
git commit -m "feat: rewrite SKILL.md as pure core protocol (no pattern semantics)

- Remove all NinePatch/IPC-specific content
- Add pattern profile selection guidance (§1)
- Add execution entry point guidance (§2)
- Update stage protocol: Q1=recall, Q2-Q4=proof, Q5=completeness (§3)
- Add evidence confidence taxonomy (§4)
- Add candidate disposition tracking (§6)
- Add prohibition: do NOT modify pattern profile semantics during a hunt (§8)
- Update workspace structure with capabilities.yaml and templates/ (§9)"
```

---

### Task 6: references/ docs update

**Files:**
- Modify: `references/stage-contracts.md`
- Modify: `references/budget-protocol.md`
- Modify: `references/evidence-levels.md`
- Modify: `references/cpp-query-playbook.md`
- Delete: `references/openharmony-parcel-model.md` (moved to patterns/)
- Delete: `references/openharmony-graphic2d.md` (moved to patterns/)

**Interfaces:**
- Consumes: `schemas/canonical-model.yaml` (from Task 1) for field definitions
- Produces: updated reference docs (consumed by Agent during hunt)

- [ ] **Step 1: Update references/stage-contracts.md**

Key changes:
- Q1: rename to "Source/Sink Inventory (Recall)" — establish candidate set, candidates don't disappear
- Q3: primary = `GuardCondition.controls()`, supplementary = `Dominance.strictlyDominates()`, diagnostic = AST sameCaseBlock, fallback = line-proximity
- Add `disposition` field to candidate records
- Add `notes`, `capabilities`, `profiling` fields to stage YAML

Replace the Q1 and Q3 sections in `references/stage-contracts.md`:

For Q1, replace the section starting at line 36 with:
```markdown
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
```

For Q3, replace the section starting at line 61 with:
```markdown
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
```

- [ ] **Step 2: Update references/budget-protocol.md**

Add a new section after the "Large DB guidance" section:

```markdown
## Relation-scale profiling (Phase 2 — partially documented)

The true cost driver is not DB size but relation scale:

```
source_count × sink_count × function_control_flow_complexity
```

Before Q2, profile each target function:
- function_statement_count
- source_count (ReadUint64 calls)
- sink_count (cache operation calls)
- pair_upper_bound = source_count × sink_count
- switch_case_count

Decision matrix (Phase 2 fully implements):
- pair_upper_bound ≤ 20 → full-function localTaint
- 20 < pair ≤ 100 → per-pair localTaint (fix one source + one sink)
- pair > 100 → variable-access (do NOT attempt localTaint)
- any timeout → partial flow to locate propagation break, then decide

## Partial flow debugging

Use `DataFlow::PartialFlowGraph` when localTaint returns 0 or times out.
Partial flow reveals where propagation stops, without running the full query.
```

- [ ] **Step 3: Update references/evidence-levels.md**

Add confidence taxonomy section after the evidence chain format:

```markdown
## Confidence taxonomy

Evidence methods map to confidence levels that cap the classification:

| Confidence | Methods | Max classification |
|------------|---------|-------------------|
| heuristic | line_proximity | static_candidate |
| bounded | variable_access | static_candidate |
| proof | localFlow, localTaint, IRGuards_dominance, path_query_actual | high_confidence_static |
| confirmed | runtime_PoC | confirmed |

A candidate with E3 via line-proximity is at most `static_candidate`,
NOT `high_confidence_static`, regardless of E2/E4a status.

## Disposition tracking

Each candidate has a final disposition:

| Disposition | Requirement |
|-------------|-------------|
| promoted | E2(proof) + E3(proof) + E4a all achieved |
| unresolved | Partial evidence, needs runtime validation |
| excluded_with_proof | E3 achieved AND guard proven safe |
| unsupported_by_database | Capability unavailable |
```

- [ ] **Step 4: Update references/cpp-query-playbook.md**

Add IRGuards/Dominance guidance to the Q3 section:

```markdown
## Q3 guard analysis (updated: IRGuards primary)

### Primary method: GuardCondition.controls()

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

### Supplementary: Dominance

```ql
import semmle.code.cpp.controlflow.Dominance

// Prove all paths to sink go through guard
strictlyDominates(guardBlock, sinkBlock)
```

### When IRGuards is unavailable

Fall back to:
1. AST sameCaseBlock (case_scope_diag.qll) — diagnostic, not proof
2. Line-proximity — heuristic only, classification max=static_candidate
```

- [ ] **Step 5: Delete moved reference files**

```bash
rm /srv/workspace/G2D-Sec/codeql-variant-hunting/references/openharmony-parcel-model.md
rm /srv/workspace/G2D-Sec/codeql-variant-hunting/references/openharmony-graphic2d.md
```

- [ ] **Step 6: Commit**

```bash
cd /srv/workspace/G2D-Sec/codeql-variant-hunting
git add references/ && git rm references/openharmony-parcel-model.md references/openharmony-graphic2d.md
git commit -m "feat: update references for core/profile split

- stage-contracts: Q1=recall (candidates don't disappear), Q3=IRGuards primary
- budget-protocol: add relation-scale profiling guidance
- evidence-levels: add confidence taxonomy and disposition tracking
- cpp-query-playbook: Q3 uses GuardCondition.controls() primary
- Move openharmony-parcel-model.md and openharmony-graphic2d.md to patterns/"
```

---

### Task 7: init_hunt.py — pattern-based workspace initialization

**Files:**
- Create: `scripts/init_hunt.py`

**Interfaces:**
- Consumes: `patterns/<pattern>/profile.yaml` (from Tasks 3-4)
- Consumes: `templates/*.yaml` (from Task 2)
- Produces: initialized hunt workspace directory

- [ ] **Step 1: Write init_hunt.py**

Write `scripts/init_hunt.py`:
```python
#!/usr/bin/env python3
"""Initialize a CodeQL hunt workspace with a pattern profile.

Copies query pack, test pack, and templates from patterns/<pattern>/
into the output directory, instantiating seed-specific parameters.

Usage:
    init_hunt.py --pattern <pattern> --output <dir> \
        --seed-id <id> --seed-file <file> --seed-line <line> \
        --source-function <name> \
        --database <db> --database-mode <mode> [options]
"""
from __future__ import annotations

import argparse
import re
import shutil
from pathlib import Path

import yaml


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Initialize a CodeQL hunt workspace."
    )
    parser.add_argument("--pattern", required=True,
        choices=["raw-byte-dereference", "ipc-ownership-guard"])
    parser.add_argument("--output", required=True, type=Path)
    parser.add_argument("--seed-id", required=True)
    parser.add_argument("--seed-file", required=True)
    parser.add_argument("--seed-line", required=True, action="append", type=int)
    parser.add_argument("--source-function", required=True, action="append")
    parser.add_argument("--database", required=True, type=Path)
    parser.add_argument("--database-mode", required=True, choices=("none", "build"))
    parser.add_argument("--repository", default="unknown/unknown")
    parser.add_argument("--revision-bad", default="unknown")
    parser.add_argument("--codeql-version", default="unknown")
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    skill_dir = Path(__file__).resolve().parent.parent
    pattern_dir = skill_dir / "patterns" / args.pattern
    templates_dir = skill_dir / "templates"

    if not pattern_dir.exists():
        print(f"ERROR: pattern directory not found: {pattern_dir}", flush=True)
        return 1

    output = args.output.resolve()
    if output.exists():
        print(f"ERROR: refusing to overwrite existing path: {output}", flush=True)
        return 1

    # Create directory structure
    for subdir in ["queries/exploratory", "queries/high-confidence",
                   "queries/q0", "results", "candidates", "templates", "tests"]:
        (output / subdir).mkdir(parents=True, exist_ok=True)

    # Copy query files from pattern directory
    queries_dir = output / "queries"
    for ext in ["*.ql", "*.qll", "*.qll"]:
        for src in pattern_dir.glob(ext):
            shutil.copy2(src, queries_dir / src.name)
    # Also copy .qll files
    for src in pattern_dir.glob("*.qll"):
        shutil.copy2(src, queries_dir / src.name)

    # Copy qlpack.yml
    qlpack_src = pattern_dir / "qlpack.yml"
    if qlpack_src.exists():
        shutil.copy2(qlpack_src, queries_dir / "qlpack.yml")

    # Copy test packs
    tests_src = pattern_dir / "tests"
    if tests_src.exists():
        for item in tests_src.iterdir():
            if item.is_dir():
                shutil.copytree(item, output / "tests" / item.name)

    # Copy templates
    for src in templates_dir.glob("*.yaml"):
        shutil.copy2(src, output / "templates" / src.name)

    # Instantiate VariantModel.qll with seed-specific parameters
    variant_model = queries_dir / "VariantModel.qll"
    if variant_model.exists():
        text = variant_model.read_text(encoding="utf-8")
        # Replace seed file and line placeholders
        text = text.replace('"__SEED_FILE__"', f'"{args.seed_file}"')
        line_list = ", ".join(str(l) for l in sorted(set(args.seed_line)))
        text = text.replace("[__SEED_LINE__]", f"[{line_list}]")
        variant_model.write_text(text, encoding="utf-8")

    # Generate seed.yaml from template
    seed_template = templates_dir / "variant-seed.yaml"
    seed_text = seed_template.read_text(encoding="utf-8")
    seed_text = seed_text.replace("SEED-ID", args.seed_id)
    seed_text = seed_text.replace("Short vulnerability title",
        f"{args.pattern} variant hunt")
    seed_text = seed_text.replace("owner/repository", args.repository)
    seed_text = seed_text.replace("commit-or-tag", args.revision_bad)
    seed_text = seed_text.replace("/path/to/codeql-db", str(args.database))
    seed_text = seed_text.replace("none-or-build", args.database_mode)
    seed_text = seed_text.replace("unknown", args.codeql_version, 1)
    # Add location
    locations = "\n".join(
        f"  - path: {args.seed_file}\n    line: {line}"
        for line in sorted(set(args.seed_line))
    )
    seed_text = seed_text.replace(
        "  - path: path/to/file.cpp\n    line: 0", locations
    )
    (output / "seed.yaml").write_text(seed_text, encoding="utf-8")

    # Generate hunt-ledger.yaml from template
    ledger_template = templates_dir / "hunt-ledger.yaml"
    ledger_text = ledger_template.read_text(encoding="utf-8")
    ledger_text = ledger_text.replace("HUNT-ID", f"{args.seed_id}-hunt")
    ledger_text = ledger_text.replace("SEED-ID", args.seed_id)
    ledger_text = ledger_text.replace("owner/repository", args.repository)
    ledger_text = ledger_text.replace("commit-or-tag", args.revision_bad)
    ledger_text = ledger_text.replace("/path/to/codeql-db", str(args.database))
    ledger_text = ledger_text.replace("none-or-build", args.database_mode)
    (output / "hunt-ledger.yaml").write_text(ledger_text, encoding="utf-8")

    print(f"Initialized hunt workspace at {output}")
    print(f"  Pattern: {args.pattern}")
    print(f"  Seed: {args.seed_id}")
    print(f"  Database: {args.database}")
    print(f"  Queries: {len(list(queries_dir.glob('*.ql')))} .ql files")
    print(f"  Tests: {len(list((output / 'tests').iterdir()))} test directories")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
```

- [ ] **Step 2: Test init_hunt.py with ipc-ownership-guard pattern**

Run:
```bash
cd /srv/workspace/G2D-Sec/codeql-variant-hunting && python3 scripts/init_hunt.py \
  --pattern ipc-ownership-guard \
  --output /tmp/test-hunt-init \
  --seed-id TEST-001 \
  --seed-file rs_client_to_render_connection_stub.cpp \
  --seed-line 1305 \
  --source-function ReadUint64 \
  --database /srv/workspace/openharmony_master_default_20260714175922_huawei_308e1c0d6/codeql/graphic2d-cpp-build-db \
  --database-mode build \
  --repository OpenHarmony/graphic_graphic_2d \
  --revision-bad master
```
Expected: prints "Initialized hunt workspace at /tmp/test-hunt-init" with file counts.

- [ ] **Step 3: Verify workspace structure**

Run:
```bash
ls /tmp/test-hunt-init/
ls /tmp/test-hunt-init/queries/
ls /tmp/test-hunt-init/templates/
ls /tmp/test-hunt-init/tests/
```
Expected: `candidates/`, `queries/`, `results/`, `templates/`, `tests/`, `seed.yaml`, `hunt-ledger.yaml` + `.ql`/`.qll` files in queries/ + template files in templates/ + test dirs in tests/

- [ ] **Step 4: Verify VariantModel.qll was instantiated**

Run:
```bash
grep "rs_client_to_render_connection_stub.cpp" /tmp/test-hunt-init/queries/VariantModel.qll
grep "1305" /tmp/test-hunt-init/queries/VariantModel.qll
```
Expected: both grep commands find matches (seed file and line were substituted).

- [ ] **Step 5: Clean up test workspace**

```bash
rm -rf /tmp/test-hunt-init
```

- [ ] **Step 6: Commit**

```bash
cd /srv/workspace/G2D-Sec/codeql-variant-hunting
git add scripts/init_hunt.py
git commit -m "feat: create init_hunt.py for pattern-based workspace initialization

- Reads patterns/<pattern>/profile.yaml for pattern selection
- Copies query pack (.ql/.qll) from pattern directory
- Copies test packs from pattern directory
- Copies templates/ (NOT into candidates/) — fixes validator counting issue
- Instantiates VariantModel.qll with seed-specific parameters
- Generates seed.yaml and hunt-ledger.yaml from templates
- Supports --pattern raw-byte-dereference | ipc-ownership-guard"
```

---

### Task 8: validate_hunt.py update — skip templates, check disposition, check confidence

**Files:**
- Modify: `scripts/validate_hunt.py`

**Interfaces:**
- Consumes: `schemas/canonical-model.yaml` (from Task 1) for field definitions
- Consumes: `schemas/*.schema.json` (from Task 1) for schema validation
- Produces: `validation-report.yaml`

- [ ] **Step 1: Read current validate_hunt.py to identify changes needed**

The current `validate_hunt.py` (308 lines) needs these changes:
1. `find_candidate_files()`: skip `*.template.yaml` and `templates/` directory
2. Add `check_disposition()`: verify disposition consistency with evidence
3. Add `check_confidence_taxonomy()`: verify classification doesn't exceed confidence cap
4. Load `canonical-model.yaml` for field definitions (instead of hardcoding)

- [ ] **Step 2: Update find_candidate_files to skip templates**

In `scripts/validate_hunt.py`, replace the `find_candidate_files` function:

```python
def find_candidate_files(hunt_dir: Path) -> list[dict]:
    """Load all candidate YAML files from candidates/ directory.
    Skips templates/ directory and *.template.yaml files."""
    candidates = []
    cand_dir = hunt_dir / "candidates"
    if not cand_dir.exists():
        return candidates
    for p in sorted(cand_dir.glob("*.yaml")):
        # Skip template files
        if p.name.endswith(".template.yaml") or "template" in p.stem.lower():
            continue
        data = load_yaml(p)
        if data:
            data["_file"] = str(p)
            candidates.append(data)
    return candidates
```

- [ ] **Step 3: Add check_disposition function**

Add after `check_evidence_chain`:

```python
def check_disposition(candidates: list, errors: list, warnings: list):
    """Check disposition consistency with evidence chain."""
    for c in candidates:
        cid = c.get("candidate_id", "?")
        disposition = c.get("disposition")
        chain = c.get("evidence_chain", {})

        if disposition is None:
            # disposition is optional but recommended
            warnings.append(f"{cid}: no disposition field (recommended)")
            continue

        if disposition == "promoted":
            # promoted requires E2 + E3 + E4a all achieved
            for level in ["E2", "E3", "E4a"]:
                if chain.get(level) is None:
                    errors.append(
                        f"{cid}: disposition=promoted but {level} not achieved"
                    )

        elif disposition == "excluded_with_proof":
            if chain.get("E3") is None:
                errors.append(
                    f"{cid}: disposition=excluded_with_proof but E3 not achieved"
                )

        elif disposition == "unsupported_by_database":
            # Check that a limitation records the capability issue
            limitations = {l["level"]: l["reason"]
                           for l in c.get("evidence_limitations", [])}
            has_capability_issue = any(
                "capability" in reason.lower() or "unsupported" in reason.lower()
                for reason in limitations.values()
            )
            if not has_capability_issue:
                warnings.append(
                    f"{cid}: disposition=unsupported_by_database but no "
                    "capability-related limitation recorded"
                )
```

- [ ] **Step 4: Add check_confidence_taxonomy function**

Add after `check_disposition`:

```python
def check_confidence_taxonomy(candidates: list, model: dict, errors: list, warnings: list):
    """Check that classification doesn't exceed confidence level cap."""
    ct = model.get("confidence_taxonomy", {})
    # Build method→max_classification map
    method_caps: dict[str, str] = {}
    for level_name, level_def in ct.items():
        max_cls = level_def.get("max_classification", "confirmed")
        for method in level_def.get("methods", []):
            method_caps[method] = max_cls

    # Classification ordering (for comparison)
    cls_order = ["inventory_only", "exploratory", "static_candidate",
                 "supported_static", "high_confidence_static",
                 "path_confirmed", "confirmed"]
    cls_rank = {c: i for i, c in enumerate(cls_order)}

    for c in candidates:
        cid = c.get("candidate_id", "?")
        classification = c.get("classification")
        chain = c.get("evidence_chain", {})

        if classification is None:
            continue

        # Check E3 method caps classification
        e3 = chain.get("E3")
        if e3 and isinstance(e3, dict):
            method = e3.get("method", "")
            cap = method_caps.get(method)
            if cap and cls_rank.get(classification, 0) > cls_rank.get(cap, 0):
                errors.append(
                    f"{cid}: classification={classification} but E3 method={method} "
                    f"caps at {cap}"
                )

        # Check E2 method caps classification
        e2 = chain.get("E2")
        if e2 and isinstance(e2, dict):
            method = e2.get("method", "")
            cap = method_caps.get(method)
            if cap and cls_rank.get(classification, 0) > cls_rank.get(cap, 0):
                errors.append(
                    f"{cid}: classification={classification} but E2 method={method} "
                    f"caps at {cap}"
                )
```

- [ ] **Step 5: Wire new checks into main()**

In the `main()` function, after loading the model and before generating the report, add:

```python
    # Load canonical model for confidence taxonomy
    model_path = SCHEMA_DIR / "canonical-model.yaml"
    model = load_yaml(model_path) if model_path.exists() else {}

    # ... existing checks ...

    # New checks
    check_disposition(candidates, errors, warnings)
    check_confidence_taxonomy(candidates, model, errors, warnings)
```

- [ ] **Step 6: Test validator on a simple workspace**

Run:
```bash
cd /srv/workspace/G2D-Sec/codeql-variant-hunting && python3 scripts/validate_hunt.py /srv/workspace/G2D-Sec/hunts/rs-image-cache-ownership 2>&1 | head -20
```
Expected: runs without crash; correctly skips template files; reports candidates.

- [ ] **Step 7: Commit**

```bash
cd /srv/workspace/G2D-Sec/codeql-variant-hunting
git add scripts/validate_hunt.py
git commit -m "feat: update validate_hunt.py for core/profile split

- Skip *.template.yaml and templates/ files (fixes candidate count mismatch)
- Add check_disposition: verifies promoted requires E2+E3+E4a
- Add check_confidence_taxonomy: verifies classification doesn't exceed
  confidence cap (line_proximity → static_candidate max)
- Load canonical-model.yaml for confidence taxonomy definitions"
```

---

### Task 9: Deprecation notices

**Files:**
- Create: `assets/cpp-query-pack-template/DEPRECATED.md`
- Create: `assets/cpp-query-test-pack-template/DEPRECATED.md`
- Modify: `scripts/init_cpp_hunt.py` (add deprecation warning)

- [ ] **Step 1: Write DEPRECATED.md for query pack template**

Write `assets/cpp-query-pack-template/DEPRECATED.md`:
```markdown
# DEPRECATED

This directory is deprecated as of skill v1.6.

Pattern-specific query packs have moved to `patterns/<pattern>/`:
- NinePatch/raw-byte-dereference queries → `patterns/raw-byte-dereference/`
- IPC ownership-guard queries → `patterns/ipc-ownership-guard/`

Use `scripts/init_hunt.py --pattern <pattern>` to initialize a new hunt workspace.
Do not use `scripts/init_cpp_hunt.py` — it is also deprecated.
```

- [ ] **Step 2: Write DEPRECATED.md for test pack template**

Write `assets/cpp-query-test-pack-template/DEPRECATED.md`:
```markdown
# DEPRECATED

This directory is deprecated as of skill v1.6.

Pattern-specific test packs have moved to `patterns/<pattern>/tests/`:
- q2-flow, q3-guard, q4-path → `patterns/<pattern>/tests/`

Use `scripts/init_hunt.py --pattern <pattern>` which copies test packs
from the pattern directory automatically.
```

- [ ] **Step 3: Add deprecation warning to init_cpp_hunt.py**

Add at the top of `scripts/init_cpp_hunt.py`'s `main()` function:

```python
    import sys
    print("WARNING: init_cpp_hunt.py is deprecated. Use init_hunt.py instead.",
          file=sys.stderr)
    print("  Example: python3 scripts/init_hunt.py --pattern ipc-ownership-guard ...",
          file=sys.stderr)
```

- [ ] **Step 4: Commit**

```bash
cd /srv/workspace/G2D-Sec/codeql-variant-hunting
git add assets/cpp-query-pack-template/DEPRECATED.md assets/cpp-query-test-pack-template/DEPRECATED.md scripts/init_cpp_hunt.py
git commit -m "chore: deprecate old assets/ templates and init_cpp_hunt.py

- Add DEPRECATED.md to assets/cpp-query-pack-template/
- Add DEPRECATED.md to assets/cpp-query-test-pack-template/
- Add deprecation warning to init_cpp_hunt.py pointing to init_hunt.py"
```

---

### Task 10: Phase 1 integration test

**Files:**
- No new files — this task verifies the full Phase 1 output

- [ ] **Step 1: Run generate_schemas.py**

Run: `cd /srv/workspace/G2D-Sec/codeql-variant-hunting && python3 scripts/generate_schemas.py`
Expected: `Generated 4 schemas from canonical-model.yaml`

- [ ] **Step 2: Verify all schemas load**

Run:
```bash
cd /srv/workspace/G2D-Sec/codeql-variant-hunting && python3 -c "
import json, jsonschema
for name in ['stage-status', 'candidate-evidence', 'capability-matrix', 'profile']:
    with open(f'schemas/{name}.schema.json') as f:
        jsonschema.Draft4Validator.check_schema(json.load(f))
    print(f'{name}: OK')
"
```
Expected: 4 lines `OK`

- [ ] **Step 3: Verify all pattern .ql/.qll compile**

Run:
```bash
cd /srv/workspace/G2D-Sec/codeql-variant-hunting
for pattern in patterns/raw-byte-dereference patterns/ipc-ownership-guard; do
  echo "=== $pattern ==="
  for f in $pattern/*.ql $pattern/*.qll; do
    codeql query compile --check-only "$f" 2>&1 | tail -1
  done
done
```
Expected: `Done` for every file (all PASS)

- [ ] **Step 4: Verify both profiles validate**

Run:
```bash
cd /srv/workspace/G2D-Sec/codeql-variant-hunting && python3 -c "
import yaml, json, jsonschema
with open('schemas/profile.schema.json') as f:
    schema = json.load(f)
for pattern in ['raw-byte-dereference', 'ipc-ownership-guard']:
    with open(f'patterns/{pattern}/profile.yaml') as f:
        profile = yaml.safe_load(f)
    jsonschema.validate(profile, schema)
    print(f'{pattern}: profile validates')
"
```
Expected: 2 lines `profile validates`

- [ ] **Step 5: Verify init_hunt.py creates valid workspaces for both patterns**

Run:
```bash
cd /srv/workspace/G2D-Sec/codeql-variant-hunting
for pattern in raw-byte-dereference ipc-ownership-guard; do
  python3 scripts/init_hunt.py \
    --pattern $pattern \
    --output /tmp/test-$pattern \
    --seed-id TEST-$pattern \
    --seed-file test.cpp \
    --seed-line 1 \
    --source-function ReadUint64 \
    --database /tmp/test-db \
    --database-mode build && \
  echo "$pattern: init OK" && \
  ls /tmp/test-$pattern/ && \
  rm -rf /tmp/test-$pattern
done
```
Expected: both patterns print `init OK` and list workspace contents.

- [ ] **Step 6: Verify SKILL.md has no pattern-specific terms**

Run:
```bash
cd /srv/workspace/G2D-Sec/codeql-variant-hunting && ! grep -q "reinterpret_cast\|ExtractPid\|ReadUint64\|NinePatch" SKILL.md && echo "PASS" || echo "FAIL"
```
Expected: `PASS`

- [ ] **Step 7: Verify templates are not in candidates/**

Run:
```bash
ls /srv/workspace/G2D-Sec/codeql-variant-hunting/templates/ && \
! test -f /srv/workspace/G2D-Sec/codeql-variant-hunting/assets/variant-candidate.yaml && \
echo "PASS: templates in templates/, not in assets/"
```
Expected: `PASS`

- [ ] **Step 8: Final commit**

```bash
cd /srv/workspace/G2D-Sec/codeql-variant-hunting
git add -A
git commit -m "test: Phase 1 integration test passes

- All 4 schemas generate and load
- All pattern .ql/.qll compile-check PASS
- Both profiles validate against profile.schema.json
- init_hunt.py creates valid workspaces for both patterns
- SKILL.md has no pattern-specific terms
- Templates in templates/, not in assets/"
```

---

## Phase 2: Capability Probing + Relation-Scale Budget (D2+D3)

**Depends on:** Phase 1 complete.
**Goal:** P0 evolves from "API compile check" to "database capability probing"; Q2 budget model shifts from DB size to relation scale.

### Task 11: Capability probe queries

**Files:**
- Create: `references/capability-probes/probe_switchcase_scope.ql`
- Create: `references/capability-probes/probe_localtaint_seed.ql`
- Create: `references/capability-probes/probe_resolved_call_rate.ql`
- Create: `references/capability-probes/probe_irguards_dominance.ql`
- Create: `references/capability-probes/probe_field_output_flow.ql`
- Create: `references/capability-probes/probe_path_query_actual.ql`

Each probe verifies that an API not only compiles but produces expected results on the target DB.

### Task 12: probe_capabilities.py + capabilities.yaml

**Files:**
- Create: `scripts/probe_capabilities.py`

Runs all 6 probe queries on the target DB, generates `capabilities.yaml` with the capability matrix. Subsequent stages read this matrix to select implementation methods.

### Task 13: profile_relation_scale.py

**Files:**
- Create: `scripts/profile_relation_scale.py`

Pre-Q2 profiling: counts sources, sinks, pair upper bound, function statement count, switch case count. Outputs `profiling.yaml` per target function. Decision matrix selects Q2 method based on relation scale.

### Task 14: Update budget-protocol.md with relation-scale guidance

Full relation-scale decision matrix, partial flow debugging guidance, per-pair localTaint strategy.

### Task 15: Update stage-contracts.md P0 with capability matrix

P0 stage contract updated to include capability probing output (`capabilities.yaml`).

---

## Phase 3: Recall/Proof Separation + Q5 Completeness (D5+D6)

**Depends on:** Phase 2 complete.
**Goal:** Q1 establishes candidate set (recall); Q2-Q4 only promote/demote (proof); Q5 becomes adversarial completeness check.

### Task 16: Update stage-contracts.md — recall/proof separation

Q1 = recall (candidates don't disappear); Q2-Q4 = proof (promote/demote only). Each candidate gets disposition.

### Task 17: Update evidence-levels.md — confidence taxonomy enforcement

Confidence taxonomy (heuristic/bounded/proof/confirmed) enforced in validate_hunt.py. Classification rules updated: line-proximity E3 → max static_candidate.

### Task 18: Q5 completeness queries for ipc-ownership-guard

**Files:**
- Create: `patterns/ipc-ownership-guard/q5a-unclassified-sinks.ql`
- Create: `patterns/ipc-ownership-guard/q5b-unknown-composite-id-consumers.ql`
- Create: `patterns/ipc-ownership-guard/q5c-guard-asymmetry.ql`
- Create: `patterns/ipc-ownership-guard/q5d-alternative-flow-shapes.ql`
- Create: `patterns/ipc-ownership-guard/q5e-new-stub-discovery.ql`

Five adversarial sub-queries that challenge the current source/sink/guard model.

### Task 19: Q5 completeness queries for raw-byte-dereference

Pattern-specific Q5 queries for the NinePatch pattern.

### Task 20: Q5 delta report format

Define and implement the Q5 delta report: model_coverage + recommendations.

---

## Phase 4: run_hunt.py Orchestrator Integration

**Depends on:** Phase 3 complete.
**Goal:** `run_hunt.py` is the sole supported entry point for formal evidence. Wraps init → probe → execute → validate → export.

### Task 21: run_hunt.py — init + probe integration

Wrap `init_hunt.py` + `probe_capabilities.py` into a single `run_hunt.py init` command.

### Task 22: run_hunt.py — execute with budget

Wrap `codeql query run` with compile-check, timeout, auto stage YAML generation. Read `capabilities.yaml` and `profiling.yaml` to select Q2/Q3 methods automatically.

### Task 23: run_hunt.py — validate + export

Wrap `validate_hunt.py` + `convert_to_rawissues.py` into `run_hunt.py validate` and `run_hunt.py export`.

### Task 24: End-to-end test on real DB

Run a complete hunt on the graphic2d DB using `run_hunt.py` and verify all stages complete (or degrade gracefully) and the validator passes.

---

## Self-Review

### 1. Spec coverage

| User requirement | Task(s) |
|-----------------|---------|
| D1: Core/profile split | Task 1-5 (canonical-model, patterns, templates, SKILL.md) |
| D2: P0 capability probing | Task 11-12, 15 (Phase 2) |
| D3: Relation-scale budget | Task 13-14 (Phase 2) |
| D4: Single source of truth | Task 1 (canonical-model), 8 (validator), 7 (init) |
| D5: Recall/proof separation | Task 16-17 (Phase 3) |
| D6: Q5 completeness challenge | Task 18-20 (Phase 3) |
| run_hunt.py orchestrator | Task 21-24 (Phase 4) |
| Old workspace deprecated | Task 9 |

All 6 directions + orchestrator covered. ✓

### 2. Placeholder scan

- Phase 2-4 tasks are outlined but not fully bite-sized (they will be detailed when their phase starts). This is intentional — Phase 1 is the immediate execution scope.
- No "TBD" or "implement later" in Phase 1 tasks. ✓

### 3. Type consistency

- `disposition` field: defined in canonical-model.yaml (Task 1), used in templates (Task 2), checked in validate_hunt.py (Task 8). ✓
- `confidence_taxonomy`: defined in canonical-model.yaml, checked in validate_hunt.py. ✓
- `profile.yaml` fields: defined in profile.schema.json, validated in Tasks 3-4. ✓
- `guard_model.qll` API: `effectiveGuard(source, sink, gc)` — consistent between guard_model.qll definition (Task 4) and q3-guard.ql usage (Task 4). ✓
