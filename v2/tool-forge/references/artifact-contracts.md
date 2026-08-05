# Formal Hunt Artifact Contracts

Use these as shape examples only. Replace every example value with observed facts; do not leave placeholder evidence or locations. `schemas.py` is normative.

## `case.yaml`

```yaml
case_id: ipc-owner-binding-2026
seed:
  location: src/ipc/stub.cpp
  function: HandleRelease
  line_from_db: 120
  root_safety_semantic: Cross-process resource IDs must be bound to the authenticated caller before release.
relation_to_seed: direct
shared_invariant: A caller may affect only resources owned by its authenticated identity.
positive_anchors:
  - function: HandleRelease
    line_from_db: 120
    why_anchor: Confirmed vulnerable seed from the fix commit.
safe_contrasts:
  status: provided
  items:
    - id: SAFE-01
      function: HandleSafeRelease
      why_safe: Compares the ID owner with authenticated caller identity and returns on mismatch.
      evidence_refs: [EV-H1-SAFE-001]
```

If no peer-safe case exists, dispose it explicitly:

```yaml
safe_contrasts:
  status: unavailable
  reason: No peer operation or fixed revision was present in the authorized source scope.
  search_evidence_refs: [EV-H1-SAFE-SEARCH-001]
```

## `hypotheses/hypothesis-H1.yaml`

```yaml
id: H1
claim: A boundary-controlled resource ID reaches a release operation without effective caller-ownership enforcement.
relation_to_seed: direct
shared_invariant: A caller may affect only resources owned by its authenticated identity.
positive_anchors: [seed]
minimum_evidence: [L0, L1]
falsified_if:
  - Every enumerated boundary-to-release path enforces authenticated caller ownership on the same ID before the effect.
tool_escalation:
  - stage: recall
    tools: [rg]
  - stage: structure
    tools: [codeql-ast, source-review]
state: forming
```

`minimum_evidence` is set semantics. `[L0, L3]` requires both L0 and L3; L3 does not subsume L0.

## `raw-evidence/H1.jsonl`

Each line is a complete JSON object:

```json
{"record_id":"EV-H1-001","evidence_class":"L0","tool":"rg","claim_ref":"H1","fact_kind":"boundary_read","location":"src/ipc/peer_stub.cpp:88","supports":[],"raw":{"match":"ReadUint64(resourceId)"},"coverage_bounded":false}
{"record_id":"EV-H1-002","evidence_class":"L1","tool":"codeql","claim_ref":"H1","fact_kind":"ast_identity","location":"src/ipc/peer_stub.cpp:88","supports":["missing_enforcement"],"raw":{"query":"H1SinkInventory.ql","row":3},"coverage_bounded":false}
{"record_id":"EV-H1-SAFE-001","evidence_class":"L0","tool":"source-review","claim_ref":"H1","fact_kind":"safe_contrast","location":"src/ipc/safe_stub.cpp:52","supports":[],"raw":{"observation":"caller-owner mismatch returns before release"},"coverage_bounded":false}
```

Allowed `supports` values are:

- `missing_enforcement`
- `attacker_influence`
- `security_consequence`
- `runtime_effect` (L5 only)

For an artifact-backed record, use a path relative to the hunt root and a full SHA-256:

```json
{"artifact":{"path":"runs/H1-R1/results.bqrs","sha256":"0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"}}
```

The snippet above shows only the `artifact` field; add it to a complete EvidenceRecord.

## `candidates/candidate-C-001.yaml`

```yaml
candidate_id: C-001
hypothesis_ref: H1
location: src/ipc/peer_stub.cpp:88
evidence_refs: [EV-H1-001, EV-H1-002]
state: static_candidate
semantic_bridge: not_required
limitations: Static path only; runtime reachability has not been demonstrated.
```

Use `semantic_bridge: not_required` only for a direct relation. A derived candidate with `semantic_bridge: proven` must reference an L4 EvidenceRecord.

For `confirmed`, add `runtime_provenance` and include its replay record in `evidence_refs`:

```yaml
runtime_provenance:
  source_revision: 0123456789abcdef
  environment: Linux x86_64 test image with sanitizer build
  replay_artifact_ref: EV-H1-RUNTIME-001
```

The replay EvidenceRecord must be L5, support `runtime_effect`, and reference a hashed artifact inside the hunt directory.
