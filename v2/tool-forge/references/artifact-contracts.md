# Formal Hunt Artifact Contracts

Use these as shape examples only. Replace every example value with observed facts; do not leave placeholder evidence or locations. `schemas.py` is normative.

## Contents

- [`case.yaml`](#caseyaml)
- [`hypotheses/hypothesis-H1.yaml`](#hypotheseshypothesis-h1yaml)
- [`raw-evidence/H1.jsonl`](#raw-evidenceh1jsonl)
- [`runs/search-registry.yaml` and review ledger](#runssearch-registryyaml-and-review-ledger)
- [`candidates/candidate-C-001.yaml`](#candidatescandidate-c-001yaml)
- [Artifact authoring integrity](#artifact-authoring-integrity)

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
state: supported
```

`minimum_evidence` is set semantics. `[L0, L3]` requires both L0 and L3; L3 does not subsume L0. `forming` is valid while work is in progress, but final validation requires every hypothesis to be `supported` or `falsified`; `blocked` means the hunt remains incomplete.

## `raw-evidence/H1.jsonl`

Each line is a complete JSON object:

```json
{"record_id":"EV-H1-001","evidence_class":"L0","tool":"rg","claim_ref":"H1","fact_kind":"boundary_read","location":"src/ipc/peer_stub.cpp:88","supports":[],"raw":{"match":"ReadUint64(resourceId)"},"coverage_bounded":false}
{"record_id":"EV-H1-002","evidence_class":"L1","tool":"codeql","claim_ref":"H1","fact_kind":"ast_identity","location":"src/ipc/peer_stub.cpp:88","supports":["missing_enforcement"],"raw":{"query":"H1SinkInventory.ql","row":3},"coverage_bounded":false}
{"record_id":"EV-H1-SAFE-001","evidence_class":"L0","tool":"source-review","claim_ref":"H1","fact_kind":"safe_contrast","location":"src/ipc/safe_stub.cpp:52","supports":[],"raw":{"observation":"caller-owner mismatch returns before release"},"coverage_bounded":false}
```

For every result set used for discovery, coverage, or a safe/non-variant judgment, also save a hashed review ledger and a completion record:

```json
{"record_id":"EV-H1-REVIEW-001","evidence_class":"L0","tool":"review-ledger","claim_ref":"H1","fact_kind":"search_review_completion","location":"scope:src/ipc","supports":[],"raw":{"search_id":"H1-SINK-01","enumerated_count":42,"reviewed_count":42,"dispositions":{"candidate":3,"safe":7,"not_applicable":28,"duplicate":4,"out_of_scope":0,"blocked":0},"pending_count":0,"fixed_point":true},"coverage_bounded":false,"artifact":{"path":"runs/H1-SINK-01/review-ledger.jsonl","sha256":"0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"}}
```

The ledger must contain one disposition and reason for every normalized result plus every related file/audit unit introduced by closure. Counts describe the same normalized set: `reviewed_count == enumerated_count`, disposition counts sum to `enumerated_count`, `pending_count == 0`, `blocked == 0`, and `fixed_point` is true. `enumerated_count` is therefore the number of ledger entities after normalization and closure expansion, not merely the upstream query row count. Give different result sets or scopes different `search_id` values and register them in `runs/search-registry.yaml`; never combine their ledger lines under one query's count. A truncated, sampled, unknown, or partially reviewed result set cannot use `search_review_completion`. These fields make the review auditable; they do not mechanically prove that every relevant file or family was identified. Key B must compare the ledger with the raw artifact and source scope.

## `runs/search-registry.yaml` and review ledger

The registry is the routing record; its canonical fields and YAML shape are defined only in `routing-principles.md`. Before capabilities are planned, it must contain exactly one `tool_dispositions` record for each of `rg`, `source-review`, `codeql`, `codebadger`, and `runtime`. Every record binds a real probe summary to a hashed `probe_artifact`, records observed capabilities and limitations, and makes an explicit `use`, `not_applicable`, or `unavailable` decision. A `use` decision binds activation triggers and capability refs; final validation also requires its complete search refs. An unavailable tool retains the failed probe, reason, limitations, and fallback.

`structural_coverage` contains exactly one record for every `in_scope_modules` value. It lists the relevant target files, CodeQL and codebadger coverage status, hashed probe artifacts, and limitations. `planned` is an in-progress value rejected by final validation. A declared CodeQL `partial`, `absent`, or `unavailable` status mechanically requires codebadger to be `use` or `unavailable` with the `codeql_coverage_gap` trigger; Key B verifies the truth of the declared coverage.

Each capability declares `relation_scope`, `required_mechanisms`, a one-to-one `mechanism_bindings` map, and `mechanism_evidence` refs as work completes. Scope values are `local`, `cross_function`, `cross_module`, and `cross_repository`. Bind only tools assigned as its primary or supporting tools. `answered` requires non-empty evidence for every required mechanism, and every mechanism evidence ref must also appear in `completion_evidence`; `fallback_answered` may expose an unfulfilled mechanism only with its bounded limitation. Mechanism names are `text_recall`, `semantic_review`, `structural_inventory`, `structural_relation`, and `runtime_effect`; their selection meaning lives in `routing-principles.md`.

Each `review_ledger` is UTF-8 JSONL with one unique `item_id`, one disposition, and a non-empty reason per normalized result or closure-introduced audit unit:

```json
{"item_id":"src/ipc/peer_stub.cpp:HandleRelease","disposition":"candidate","reason":"Boundary-controlled ID reaches the release effect and requires candidate review."}
```

Allowed dispositions are `candidate`, `safe`, `not_applicable`, `duplicate`, `out_of_scope`, and `blocked`. `schemas.py`/`validate.py` mechanically enforce complete tool disposition coverage, probe/search/capability/mechanism references, relative paths, full hashes, count arithmetic, ledger entry count and dispositions, and the one-to-one `search_review_completion` binding. They do not decide whether a probe tested the right fact, a tool was routed correctly, a mechanism was actually satisfied, item normalization was correct, or a declared fixed point is semantically true.

Allowed `supports` values are:

- `missing_enforcement`
- `attacker_influence`
- `security_consequence`
- `runtime_effect` (L5 only)

For every evidence or registry artifact, use a path relative to the hunt root and a full SHA-256:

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

## Artifact authoring integrity

- When generating multiple YAML/JSON artifacts, serialize structured values with a YAML/JSON library when practical and parse one representative artifact before bulk generation. Parse the whole set before validation.
- Quote free-text YAML scalars that contain `:`, `#`, leading punctuation, or YAML boolean/null-like words. Do not rely on a heredoc remaining valid for arbitrary prose.
- Never use a repository-wide or hunt-wide text replacement for placeholders, IDs, or hashes. Replace a field in its intended record only.
- Compute each artifact SHA-256 from that artifact and bind it to the matching EvidenceRecord; do not reuse a review-ledger hash for SARIF/BQRS or another file.
- Compare candidate locations, symbols, field names, AMP IDs, and evidence refs with source and raw artifacts. `validate.py` detects structural mismatches, not misspelled domain names or a semantically wrong but well-formed value.
