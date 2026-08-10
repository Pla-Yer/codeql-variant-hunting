"""Tests for validate.py's cross-artifact mechanical checks.

Each test creates a hunt directory with case.yaml, hypothesis, candidate,
and evidence JSONL, then runs validate_hunt() and checks the result.
"""
import hashlib
import json
from pathlib import Path

import pytest
import yaml

from schemas import (
    ArtifactRef,
    CandidateState,
    EvidenceClass,
    RelationToSeed,
    SemanticBridgeStatus,
)
from validate import validate_hunt, ValidationResult


# ─── Helpers ──────────────────────────────────────────────────────────────────

def _write_evidence(hunt: Path, records: list[dict]) -> None:
    """Write evidence records to raw-evidence/H1.jsonl."""
    registry_info = _write_registry(hunt)
    defaults = [
        {
            "record_id": "EV-CAP-001",
            "evidence_class": "L0",
            "tool": "review-ledger",
            "claim_ref": "H1",
            "fact_kind": "search_review_completion",
            "location": "scope:test",
            "supports": [],
            "raw": {
                "search_id": "S1",
                "enumerated_count": 1,
                "reviewed_count": 1,
                "dispositions": {"not_applicable": 1},
                "pending_count": 0,
                "fixed_point": True,
            },
            "artifact": registry_info["review_ledger"],
        },
        _make_ev("EV-SAFE-001"),
    ]
    merged = {record["record_id"]: record for record in defaults}
    merged.update({record["record_id"]: record for record in records})
    ev_dir = hunt / "raw-evidence"
    ev_dir.mkdir(parents=True, exist_ok=True)
    with open(ev_dir / "H1.jsonl", "w") as f:
        for rec in merged.values():
            f.write(json.dumps(rec) + "\n")


def _artifact_ref(path: Path, hunt: Path) -> dict:
    return {
        "path": path.relative_to(hunt).as_posix(),
        "sha256": hashlib.sha256(path.read_bytes()).hexdigest(),
    }


def _write_registry(hunt: Path, *, reviewed_count: int = 1) -> dict:
    """Write the minimal mechanically complete search registry and artifacts."""
    run_dir = hunt / "runs" / "S1"
    run_dir.mkdir(parents=True, exist_ok=True)
    raw_path = run_dir / "raw.txt"
    raw_path.write_text("one normalized result\n")
    ledger_path = run_dir / "review-ledger.jsonl"
    ledger_path.write_text(json.dumps({
        "item_id": "ITEM-1",
        "disposition": "not_applicable",
        "reason": "test fixture",
    }) + "\n")
    raw_ref = _artifact_ref(raw_path, hunt)
    ledger_ref = _artifact_ref(ledger_path, hunt)
    probe_dir = hunt / "runs" / "preflight"
    probe_dir.mkdir(parents=True, exist_ok=True)
    probe_refs: dict[str, dict] = {}
    for tool in ("rg", "source-review", "codeql", "codebadger", "runtime"):
        probe_path = probe_dir / f"{tool}.txt"
        probe_path.write_text(f"{tool} probe completed\n")
        probe_refs[tool] = _artifact_ref(probe_path, hunt)

    tool_dispositions = [{
        "tool": "rg",
        "availability": "available",
        "probe_summary": "rg located the resolved seed in the declared root",
        "probe_artifact": probe_refs["rg"],
        "observed_capabilities": ["bounded text recall"],
        "limitations": [],
        "decision": "use",
        "activation_triggers": ["baseline_recall"],
        "capability_refs": ["CAP-1"],
        "search_refs": ["S1"],
    }]
    for tool in ("source-review", "codeql", "codebadger", "runtime"):
        tool_dispositions.append({
            "tool": tool,
            "availability": "available",
            "probe_summary": f"{tool} interface probe completed",
            "probe_artifact": probe_refs[tool],
            "observed_capabilities": ["fixture capability"],
            "limitations": [],
            "decision": "not_applicable",
            "activation_triggers": [],
            "capability_refs": [],
            "search_refs": [],
            "reason": "not required by this validator fixture",
        })
    registry = {
        "scope": {
            "authorized_roots": ["repo"],
            "in_scope_modules": ["module"],
            "exclusions": [],
            "delivery_scope": ["module"],
        },
        "tool_dispositions": tool_dispositions,
        "structural_coverage": [{
            "module": "module",
            "targets": ["module/seed.cpp"],
            "codeql_status": "covered",
            "codeql_probe_artifact": probe_refs["codeql"],
            "codeql_limitations": [],
            "codebadger_status": "not_applicable",
            "codebadger_probe_artifact": probe_refs["codebadger"],
            "codebadger_limitations": ["not required by this fixture"],
        }],
        "capabilities": [{
            "capability_id": "CAP-1",
            "question": "enumerate the test scope",
            "relation_scope": "local",
            "primary_tool": "rg",
            "supporting_tools": [],
            "required_mechanisms": ["text_recall"],
            "mechanism_bindings": {"text_recall": "rg"},
            "mechanism_evidence": {"text_recall": ["EV-CAP-001"]},
            "handoff_artifacts": [raw_ref["path"]],
            "independent_check": "fixture source review",
            "status": "answered",
            "completion_evidence": ["EV-CAP-001"],
        }],
        "searches": [{
            "search_id": "S1",
            "capability_ref": "CAP-1",
            "tool": "rg",
            "scope": "repo/module",
            "raw_artifact": raw_ref,
            "review_ledger": ledger_ref,
            "enumerated_count": reviewed_count,
            "reviewed_count": reviewed_count,
            "dispositions": {"not_applicable": reviewed_count},
            "pending_count": 0,
            "fixed_point": True,
        }],
    }
    registry_path = hunt / "runs" / "search-registry.yaml"
    registry_path.write_text(yaml.dump(registry, allow_unicode=True))
    return {
        "raw_artifact": raw_ref,
        "review_ledger": ledger_ref,
        "probe_artifacts": probe_refs,
    }


def _write_case(hunt: Path, safe_contrasts: dict | None = None) -> None:
    """Write a minimal case.yaml."""
    hunt.mkdir(parents=True, exist_ok=True)
    _write_registry(hunt)
    if safe_contrasts is None:
        safe_contrasts = {
            "status": "provided",
            "items": [{
                "id": "SAFE-01", "function": "SafeHandler", "why_safe": "guard",
                "evidence_refs": ["EV-SAFE-001"],
            }],
        }
    case = {
        "case_id": "test",
        "seed": {"location": "x.c", "function": "f", "line_from_db": 1, "root_safety_semantic": "test"},
        "relation_to_seed": "direct",
        "shared_invariant": "inv",
        "positive_anchors": [{
            "function": "f", "line_from_db": 1, "why_anchor": "confirmed seed",
        }],
        "safe_contrasts": safe_contrasts,
    }
    (hunt / "case.yaml").write_text(yaml.dump(case, allow_unicode=True))


def _write_hypothesis(hunt: Path, relation: str = "direct") -> None:
    """Write a minimal hypothesis-H1.yaml."""
    hyp = {
        "id": "H1",
        "claim": "PID not bound to caller before resource effect",
        "relation_to_seed": relation,
        "shared_invariant": "inv",
        "minimum_evidence": ["L0"],
        "falsified_if": ["all entry points have valid PID binding"],
        "tool_escalation": [{"stage": "recall", "tools": ["rg"]}],
        "state": "supported",
    }
    hyp_dir = hunt / "hypotheses"
    hyp_dir.mkdir(exist_ok=True)
    (hyp_dir / "hypothesis-H1.yaml").write_text(yaml.dump(hyp, allow_unicode=True))


def _make_candidate(
    cand_id: str = "C-001",
    evidence_refs: list[str] | None = None,
    state: str = "exploratory",
    semantic_bridge: str = "absent",
    runtime_provenance: dict | None = None,
) -> dict:
    return {
        "candidate_id": cand_id,
        "hypothesis_ref": "H1",
        "location": "x.c:1",
        "evidence_refs": evidence_refs or [],
        "state": state,
        "semantic_bridge": semantic_bridge,
        **({"runtime_provenance": runtime_provenance} if runtime_provenance else {}),
    }


def _write_candidate(hunt: Path, cand: dict) -> None:
    cand_dir = hunt / "candidates"
    cand_dir.mkdir(exist_ok=True)
    cid = cand["candidate_id"]
    (cand_dir / f"candidate-{cid}.yaml").write_text(yaml.dump(cand, allow_unicode=True))


def _make_ev(record_id: str, ev_class: str = "L0", supports: list[str] | None = None,
            artifact: dict | None = None, claim_ref: str = "H1",
            coverage_bounded: bool = False) -> dict:
    return {
        "record_id": record_id,
        "evidence_class": ev_class,
        "tool": "rg",
        "claim_ref": claim_ref,
        "fact_kind": "text_match",
        "location": "x.c:1",
        "supports": supports or [],
        "coverage_bounded": coverage_bounded,
        **({"artifact": artifact} if artifact else {}),
    }


# ─── Check 1: reference integrity ─────────────────────────────────────────────

class TestReferenceIntegrity:
    def test_missing_evidence_ref_fails(self, tmp_path):
        hunt = tmp_path / "hunt"
        _write_case(hunt)
        _write_hypothesis(hunt)
        _write_evidence(hunt, [_make_ev("EV-001")])
        _write_candidate(hunt, _make_candidate(evidence_refs=["EV-001", "EV-MISSING"]))

        result = validate_hunt(hunt)
        assert not result.passed
        assert any("EV-MISSING" in i.message for i in result.errors)

    def test_valid_refs_pass(self, tmp_path):
        hunt = tmp_path / "hunt"
        _write_case(hunt)
        _write_hypothesis(hunt)
        _write_evidence(hunt, [_make_ev("EV-001"), _make_ev("EV-002")])
        _write_candidate(hunt, _make_candidate(evidence_refs=["EV-001", "EV-002"]))

        result = validate_hunt(hunt)
        assert result.passed


# ─── Check 2: artifact integrity ──────────────────────────────────────────────

class TestArtifactIntegrity:
    def test_missing_artifact_file_fails(self, tmp_path):
        hunt = tmp_path / "hunt"
        _write_case(hunt)
        _write_hypothesis(hunt)
        _write_evidence(hunt, [_make_ev(
            "EV-001", artifact={"path": "runs/missing.log", "sha256": "a" * 64},
        )])
        _write_candidate(hunt, _make_candidate(evidence_refs=["EV-001"]))

        result = validate_hunt(hunt)
        assert not result.passed
        assert any("does not exist" in i.message for i in result.errors)

    def test_hash_mismatch_fails(self, tmp_path):
        hunt = tmp_path / "hunt"
        _write_case(hunt)
        artifact_path = hunt / "runs" / "crash.log"
        artifact_path.write_text("crash data")
        _write_hypothesis(hunt)
        _write_evidence(hunt, [_make_ev(
            "EV-001", artifact={"path": "runs/crash.log", "sha256": "0" * 64},
        )])
        _write_candidate(hunt, _make_candidate(evidence_refs=["EV-001"]))

        result = validate_hunt(hunt)
        assert not result.passed
        assert any("hash mismatch" in i.message for i in result.errors)

    def test_correct_hash_passes(self, tmp_path):
        hunt = tmp_path / "hunt"
        _write_case(hunt)
        artifact_path = hunt / "runs" / "crash.log"
        artifact_path.write_text("crash data")
        real_hash = hashlib.sha256(b"crash data").hexdigest()

        _write_hypothesis(hunt)
        _write_evidence(hunt, [_make_ev(
            "EV-001", artifact={"path": "runs/crash.log", "sha256": real_hash},
        )])
        _write_candidate(hunt, _make_candidate(evidence_refs=["EV-001"]))

        result = validate_hunt(hunt)
        assert result.passed


# ─── Check 3: semantic bridge ─────────────────────────────────────────────────

class TestSemanticBridge:
    def test_not_required_with_direct_passes(self, tmp_path):
        hunt = tmp_path / "hunt"
        _write_case(hunt)
        _write_hypothesis(hunt, relation="direct")
        _write_evidence(hunt, [_make_ev("EV-001", supports=["missing_enforcement"])])
        _write_candidate(hunt, _make_candidate(
            evidence_refs=["EV-001"],
            state="static_candidate",
            semantic_bridge="not_required",
        ))

        result = validate_hunt(hunt)
        assert result.passed

    def test_not_required_with_derived_fails(self, tmp_path):
        hunt = tmp_path / "hunt"
        _write_case(hunt)
        _write_hypothesis(hunt, relation="derived")
        _write_evidence(hunt, [_make_ev("EV-001", supports=["missing_enforcement"])])
        _write_candidate(hunt, _make_candidate(
            evidence_refs=["EV-001"],
            state="static_candidate",
            semantic_bridge="not_required",
        ))

        result = validate_hunt(hunt)
        assert not result.passed
        assert any("not_required" in i.message and "direct" in i.message for i in result.errors)


# ─── Check 4: safe contrasts disposal ─────────────────────────────────────────

class TestSafeContrastsDisposal:
    def test_provided_with_valid_ref_passes(self, tmp_path):
        hunt = tmp_path / "hunt"
        _write_evidence(hunt, [_make_ev("EV-SAFE-01")])
        _write_case(hunt, safe_contrasts={
            "status": "provided",
            "items": [{"id": "SAFE-01", "function": "SafeHandler", "why_safe": "guard", "evidence_refs": ["EV-SAFE-01"]}],
        })
        _write_hypothesis(hunt)
        _write_candidate(hunt, _make_candidate(evidence_refs=["EV-SAFE-01"]))

        result = validate_hunt(hunt)
        assert result.passed

    def test_provided_with_missing_ref_fails(self, tmp_path):
        hunt = tmp_path / "hunt"
        _write_evidence(hunt, [])
        _write_case(hunt, safe_contrasts={
            "status": "provided",
            "items": [{"id": "SAFE-01", "function": "SafeHandler", "why_safe": "guard", "evidence_refs": ["EV-MISSING"]}],
        })
        _write_hypothesis(hunt)
        _write_candidate(hunt, _make_candidate(evidence_refs=[]))

        result = validate_hunt(hunt)
        assert not result.passed
        assert any("EV-MISSING" in i.message for i in result.errors)

    def test_unavailable_with_valid_search_evidence_passes(self, tmp_path):
        hunt = tmp_path / "hunt"
        _write_evidence(hunt, [_make_ev("EV-SEARCH-01")])
        _write_case(hunt, safe_contrasts={
            "status": "unavailable",
            "reason": "no fix version found",
            "search_evidence_refs": ["EV-SEARCH-01"],
        })
        _write_hypothesis(hunt)
        _write_candidate(hunt, _make_candidate(evidence_refs=["EV-SEARCH-01"]))

        result = validate_hunt(hunt)
        assert result.passed

    def test_unavailable_with_missing_search_ref_fails(self, tmp_path):
        hunt = tmp_path / "hunt"
        _write_evidence(hunt, [])
        _write_case(hunt, safe_contrasts={
            "status": "unavailable",
            "reason": "no fix version found",
            "search_evidence_refs": ["EV-MISSING"],
        })
        _write_hypothesis(hunt)
        _write_candidate(hunt, _make_candidate(evidence_refs=[]))

        result = validate_hunt(hunt)
        assert not result.passed
        assert any("EV-MISSING" in i.message for i in result.errors)


# ─── Check 5: state ceiling ───────────────────────────────────────────────────

class TestStateCeiling:
    def _setup(self, tmp_path, evidence_records, candidate_dict, relation="direct"):
        hunt = tmp_path / "hunt"
        _write_case(hunt)
        _write_hypothesis(hunt, relation=relation)
        if candidate_dict.get("semantic_bridge") == "proven":
            if not any(record.get("evidence_class") == "L4" for record in evidence_records):
                evidence_records = [*evidence_records, _make_ev("EV-BRIDGE", ev_class="L4")]
                candidate_dict = {
                    **candidate_dict,
                    "evidence_refs": [*candidate_dict.get("evidence_refs", []), "EV-BRIDGE"],
                }
        runtime = candidate_dict.get("runtime_provenance")
        if runtime:
            replay_ref = runtime["replay_artifact_ref"]
            replay = next(
                (record for record in evidence_records if record["record_id"] == replay_ref),
                None,
            )
            if replay is not None and "artifact" not in replay:
                replay_path = hunt / "runs" / f"{replay_ref}.log"
                replay_path.write_text("runtime replay")
                replay["artifact"] = _artifact_ref(replay_path, hunt)
        _write_evidence(hunt, evidence_records)
        _write_candidate(hunt, candidate_dict)
        return validate_hunt(hunt)

    def test_exploratory_with_no_refs_fails(self, tmp_path):
        result = self._setup(tmp_path, [_make_ev("EV-001")], _make_candidate(evidence_refs=[]))
        assert not result.passed
        assert any("≥1 evidence_ref" in i.message for i in result.errors)

    def test_exploratory_with_refs_passes(self, tmp_path):
        result = self._setup(tmp_path, [_make_ev("EV-001")], _make_candidate(evidence_refs=["EV-001"]))
        assert result.passed

    def test_static_candidate_without_missing_enforcement_fails(self, tmp_path):
        result = self._setup(tmp_path,
            [_make_ev("EV-001", supports=["attacker_influence"])],
            _make_candidate(evidence_refs=["EV-001"], state="static_candidate", semantic_bridge="proven"))
        assert not result.passed
        assert any("missing_enforcement" in i.message for i in result.errors)

    def test_static_candidate_without_proven_bridge_fails(self, tmp_path):
        result = self._setup(tmp_path,
            [_make_ev("EV-001", supports=["missing_enforcement"])],
            _make_candidate(evidence_refs=["EV-001"], state="static_candidate", semantic_bridge="absent"))
        assert not result.passed
        assert any("semantic_bridge" in i.message for i in result.errors)

    def test_static_candidate_valid_passes(self, tmp_path):
        result = self._setup(tmp_path,
            [_make_ev("EV-001", supports=["missing_enforcement"])],
            _make_candidate(evidence_refs=["EV-001"], state="static_candidate", semantic_bridge="proven"))
        assert result.passed

    def test_security_relevant_without_attacker_influence_fails(self, tmp_path):
        result = self._setup(tmp_path,
            [_make_ev("EV-001", supports=["missing_enforcement", "security_consequence"])],
            _make_candidate(evidence_refs=["EV-001"], state="security_relevant", semantic_bridge="proven"))
        assert not result.passed
        assert any("attacker_influence" in i.message for i in result.errors)

    def test_security_relevant_without_security_consequence_fails(self, tmp_path):
        result = self._setup(tmp_path,
            [_make_ev("EV-001", supports=["missing_enforcement", "attacker_influence"])],
            _make_candidate(evidence_refs=["EV-001"], state="security_relevant", semantic_bridge="proven"))
        assert not result.passed
        assert any("security_consequence" in i.message for i in result.errors)

    def test_security_relevant_valid_passes(self, tmp_path):
        result = self._setup(tmp_path,
            [_make_ev("EV-001", supports=["missing_enforcement", "attacker_influence", "security_consequence"])],
            _make_candidate(evidence_refs=["EV-001"], state="security_relevant", semantic_bridge="proven"))
        assert result.passed

    def test_confirmed_without_l5_fails(self, tmp_path):
        result = self._setup(tmp_path,
            [_make_ev("EV-001", ev_class="L3", supports=["missing_enforcement", "attacker_influence", "security_consequence"])],
            _make_candidate(
                evidence_refs=["EV-001"], state="confirmed", semantic_bridge="proven",
                runtime_provenance={"source_revision": "abc", "environment": "Linux", "replay_artifact_ref": "EV-001"}))
        assert not result.passed
        assert any("L5" in i.message for i in result.errors)

    def test_confirmed_without_runtime_effect_fails(self, tmp_path):
        result = self._setup(tmp_path,
            [_make_ev("EV-001", ev_class="L5", supports=["missing_enforcement", "attacker_influence", "security_consequence"])],
            _make_candidate(
                evidence_refs=["EV-001"], state="confirmed", semantic_bridge="proven",
                runtime_provenance={"source_revision": "abc", "environment": "Linux", "replay_artifact_ref": "EV-001"}))
        assert not result.passed
        assert any("runtime_effect" in i.message for i in result.errors)

    def test_confirmed_without_runtime_provenance_fails(self, tmp_path):
        result = self._setup(tmp_path,
            [_make_ev("EV-001", ev_class="L5", supports=["missing_enforcement", "attacker_influence", "security_consequence", "runtime_effect"])],
            _make_candidate(evidence_refs=["EV-001"], state="confirmed", semantic_bridge="proven"))
        assert not result.passed
        assert any("runtime_provenance" in i.message for i in result.errors)

    def test_confirmed_valid_passes(self, tmp_path):
        result = self._setup(tmp_path,
            [_make_ev("EV-001", ev_class="L5", supports=["missing_enforcement", "attacker_influence", "security_consequence", "runtime_effect"])],
            _make_candidate(
                evidence_refs=["EV-001"], state="confirmed", semantic_bridge="proven",
                runtime_provenance={"source_revision": "abc123", "environment": "Linux 5.10", "replay_artifact_ref": "EV-001"}))
        assert result.passed


class TestRequiredAndUniqueArtifacts:
    def test_empty_hunt_fails(self, tmp_path):
        result = validate_hunt(tmp_path / "empty")
        assert not result.passed
        assert any("case.yaml" in issue.source for issue in result.errors)
        assert any("hypotheses" in issue.source for issue in result.errors)
        assert any("search-registry" in issue.source for issue in result.errors)

    def test_duplicate_evidence_id_fails(self, tmp_path):
        hunt = tmp_path / "hunt"
        _write_case(hunt)
        _write_hypothesis(hunt)
        _write_evidence(hunt, [_make_ev("EV-001")])
        with open(hunt / "raw-evidence" / "H1.jsonl", "a") as stream:
            stream.write(json.dumps(_make_ev("EV-001")) + "\n")
        _write_candidate(hunt, _make_candidate(evidence_refs=["EV-001"]))

        result = validate_hunt(hunt)
        assert not result.passed
        assert any("duplicate EvidenceRecord" in issue.message for issue in result.errors)

    def test_non_object_evidence_line_is_reported_not_raised(self, tmp_path):
        hunt = tmp_path / "hunt"
        _write_case(hunt)
        _write_hypothesis(hunt)
        _write_evidence(hunt, [_make_ev("EV-001")])
        with (hunt / "raw-evidence" / "H1.jsonl").open("a", encoding="utf-8") as stream:
            stream.write("[]\n")
        _write_candidate(hunt, _make_candidate(evidence_refs=["EV-001"]))

        result = validate_hunt(hunt)
        assert not result.passed
        assert any("invalid EvidenceRecord" in issue.message for issue in result.errors)

    def test_duplicate_candidate_id_fails(self, tmp_path):
        hunt = tmp_path / "hunt"
        _write_case(hunt)
        _write_hypothesis(hunt)
        _write_evidence(hunt, [_make_ev("EV-001")])
        candidate = _make_candidate(evidence_refs=["EV-001"])
        _write_candidate(hunt, candidate)
        (hunt / "candidates" / "candidate-copy.yaml").write_text(
            yaml.dump(candidate, allow_unicode=True)
        )

        result = validate_hunt(hunt)
        assert not result.passed
        assert any("duplicate Candidate" in issue.message for issue in result.errors)


class TestReferenceOwnershipAndCoverage:
    def test_candidate_evidence_must_belong_to_hypothesis(self, tmp_path):
        hunt = tmp_path / "hunt"
        _write_case(hunt)
        _write_hypothesis(hunt)
        _write_evidence(hunt, [_make_ev("EV-OTHER", claim_ref="H2")])
        _write_candidate(hunt, _make_candidate(evidence_refs=["EV-OTHER"]))

        result = validate_hunt(hunt)
        assert not result.passed
        assert any("claim_ref 'H2'" in issue.message for issue in result.errors)
        assert any("not hypothesis_ref=H1" in issue.message for issue in result.errors)

    def test_unreferenced_evidence_artifact_is_still_checked(self, tmp_path):
        hunt = tmp_path / "hunt"
        _write_case(hunt)
        _write_hypothesis(hunt)
        _write_evidence(hunt, [
            _make_ev("EV-001"),
            _make_ev("EV-UNUSED", artifact={
                "path": "runs/missing-unused.log", "sha256": "a" * 64,
            }),
        ])
        _write_candidate(hunt, _make_candidate(evidence_refs=["EV-001"]))

        result = validate_hunt(hunt)
        assert not result.passed
        assert any(issue.source == "EV-UNUSED" for issue in result.errors)

    def test_coverage_bounded_evidence_requires_limitations(self, tmp_path):
        hunt = tmp_path / "hunt"
        _write_case(hunt)
        _write_hypothesis(hunt)
        _write_evidence(hunt, [_make_ev("EV-001", coverage_bounded=True)])
        _write_candidate(hunt, _make_candidate(evidence_refs=["EV-001"]))

        result = validate_hunt(hunt)
        assert not result.passed
        assert any("requires candidate limitations" in issue.message for issue in result.errors)

    def test_proven_bridge_requires_l4_reference(self, tmp_path):
        hunt = tmp_path / "hunt"
        _write_case(hunt)
        _write_hypothesis(hunt)
        _write_evidence(hunt, [_make_ev("EV-001", supports=["missing_enforcement"])])
        _write_candidate(hunt, _make_candidate(
            evidence_refs=["EV-001"], state="static_candidate", semantic_bridge="proven",
        ))

        result = validate_hunt(hunt)
        assert not result.passed
        assert any("requires at least one referenced L4" in issue.message for issue in result.errors)


class TestRegistryAndRuntimeClosure:
    def test_selected_tool_requires_completed_search(self, tmp_path):
        hunt = tmp_path / "hunt"
        _write_case(hunt)
        _write_hypothesis(hunt)
        _write_evidence(hunt, [_make_ev("EV-001")])
        _write_candidate(hunt, _make_candidate(evidence_refs=["EV-001"]))
        registry_path = hunt / "runs" / "search-registry.yaml"
        registry = yaml.safe_load(registry_path.read_text())
        capability = registry["capabilities"][0]
        capability["supporting_tools"] = ["source-review"]
        capability["required_mechanisms"].append("semantic_review")
        capability["mechanism_bindings"]["semantic_review"] = "source-review"
        capability["mechanism_evidence"]["semantic_review"] = ["EV-SAFE-001"]
        capability["completion_evidence"].append("EV-SAFE-001")
        disposition = next(
            item for item in registry["tool_dispositions"]
            if item["tool"] == "source-review"
        )
        disposition.update({
            "decision": "use",
            "activation_triggers": ["seed_semantic_review"],
            "capability_refs": ["CAP-1"],
            "search_refs": [],
        })
        disposition.pop("reason", None)
        registry_path.write_text(yaml.dump(registry, allow_unicode=True))

        result = validate_hunt(hunt)
        assert not result.passed
        assert any(
            issue.source == "tool:source-review"
            and "completed search_ref" in issue.message
            for issue in result.errors
        )

    def test_tool_probe_artifact_is_checked(self, tmp_path):
        hunt = tmp_path / "hunt"
        _write_case(hunt)
        _write_hypothesis(hunt)
        _write_evidence(hunt, [_make_ev("EV-001")])
        _write_candidate(hunt, _make_candidate(evidence_refs=["EV-001"]))
        registry_path = hunt / "runs" / "search-registry.yaml"
        registry = yaml.safe_load(registry_path.read_text())
        registry["tool_dispositions"][0]["probe_artifact"] = {
            "path": "runs/preflight/missing-rg.txt",
            "sha256": "a" * 64,
        }
        registry_path.write_text(yaml.dump(registry, allow_unicode=True))

        result = validate_hunt(hunt)
        assert not result.passed
        assert any(
            issue.source == "tool:rg:probe"
            for issue in result.errors
        )

    def test_planned_structural_coverage_is_not_final(self, tmp_path):
        hunt = tmp_path / "hunt"
        _write_case(hunt)
        _write_hypothesis(hunt)
        _write_evidence(hunt, [_make_ev("EV-001")])
        _write_candidate(hunt, _make_candidate(evidence_refs=["EV-001"]))
        registry_path = hunt / "runs" / "search-registry.yaml"
        registry = yaml.safe_load(registry_path.read_text())
        registry["structural_coverage"][0]["codebadger_status"] = "planned"
        registry["structural_coverage"][0]["codebadger_limitations"] = []
        registry_path.write_text(yaml.dump(registry, allow_unicode=True))

        result = validate_hunt(hunt)
        assert not result.passed
        assert any(
            issue.source == "coverage:module:codebadger"
            and "status=planned" in issue.message
            for issue in result.errors
        )

    def test_zero_dispositions_may_be_explicit_or_omitted(self, tmp_path):
        hunt = tmp_path / "hunt"
        _write_case(hunt)
        _write_hypothesis(hunt)
        _write_evidence(hunt, [_make_ev("EV-001")])
        _write_candidate(hunt, _make_candidate(evidence_refs=["EV-001"]))
        registry_path = hunt / "runs" / "search-registry.yaml"
        registry = yaml.safe_load(registry_path.read_text())
        registry["searches"][0]["dispositions"]["candidate"] = 0
        registry_path.write_text(yaml.dump(registry, allow_unicode=True))

        result = validate_hunt(hunt)
        assert result.passed

    def test_search_has_exactly_one_completion_record(self, tmp_path):
        hunt = tmp_path / "hunt"
        _write_case(hunt)
        _write_hypothesis(hunt)
        _write_evidence(hunt, [_make_ev("EV-001")])
        _write_candidate(hunt, _make_candidate(evidence_refs=["EV-001"]))
        evidence_path = hunt / "raw-evidence" / "H1.jsonl"
        records = [json.loads(line) for line in evidence_path.read_text().splitlines()]
        duplicate = dict(records[0])
        duplicate["record_id"] = "EV-CAP-002"
        with evidence_path.open("a", encoding="utf-8") as stream:
            stream.write(json.dumps(duplicate) + "\n")

        result = validate_hunt(hunt)
        assert not result.passed
        assert any(
            "multiple search_review_completion" in issue.message
            for issue in result.errors
        )

    def test_registry_count_must_match_actual_ledger_lines(self, tmp_path):
        hunt = tmp_path / "hunt"
        _write_case(hunt)
        _write_hypothesis(hunt)
        _write_evidence(hunt, [_make_ev("EV-001")])
        _write_candidate(hunt, _make_candidate(evidence_refs=["EV-001"]))
        _write_registry(hunt, reviewed_count=33)

        result = validate_hunt(hunt)
        assert not result.passed
        assert any(
            "ledger has 1 valid entries but reviewed_count=33" in issue.message
            for issue in result.errors
        )

    def test_incomplete_capability_status_fails(self, tmp_path):
        hunt = tmp_path / "hunt"
        _write_case(hunt)
        _write_hypothesis(hunt)
        _write_evidence(hunt, [_make_ev("EV-001")])
        _write_candidate(hunt, _make_candidate(evidence_refs=["EV-001"]))
        registry_path = hunt / "runs" / "search-registry.yaml"
        registry = yaml.safe_load(registry_path.read_text())
        registry["capabilities"][0]["status"] = "planned"
        registry["capabilities"][0]["completion_evidence"] = []
        registry["capabilities"][0]["mechanism_evidence"] = {}
        registry_path.write_text(yaml.dump(registry, allow_unicode=True))

        result = validate_hunt(hunt)
        assert not result.passed
        assert any("status=planned" in issue.message for issue in result.errors)

    def test_runtime_replay_requires_hashed_artifact(self, tmp_path):
        hunt = tmp_path / "hunt"
        _write_case(hunt)
        _write_hypothesis(hunt)
        _write_evidence(hunt, [
            _make_ev("EV-BRIDGE", ev_class="L4"),
            _make_ev(
                "EV-RUNTIME", ev_class="L5",
                supports=[
                    "missing_enforcement", "attacker_influence",
                    "security_consequence", "runtime_effect",
                ],
            ),
        ])
        _write_candidate(hunt, _make_candidate(
            evidence_refs=["EV-BRIDGE", "EV-RUNTIME"],
            state="confirmed", semantic_bridge="proven",
            runtime_provenance={
                "source_revision": "abc", "environment": "test",
                "replay_artifact_ref": "EV-RUNTIME",
            },
        ))

        result = validate_hunt(hunt)
        assert not result.passed
        assert any("must reference a hashed artifact" in issue.message for issue in result.errors)
