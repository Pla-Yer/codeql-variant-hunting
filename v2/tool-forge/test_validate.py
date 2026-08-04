"""Tests for validate.py — verify all five mechanical checks.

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
    ev_dir = hunt / "raw-evidence"
    ev_dir.mkdir(parents=True, exist_ok=True)
    with open(ev_dir / "H1.jsonl", "w") as f:
        for rec in records:
            f.write(json.dumps(rec) + "\n")


def _write_case(hunt: Path, safe_contrasts: dict | None = None) -> None:
    """Write a minimal case.yaml."""
    hunt.mkdir(parents=True, exist_ok=True)
    if safe_contrasts is None:
        safe_contrasts = {
            "status": "provided",
            "items": [{"id": "SAFE-01", "function": "SafeHandler", "why_safe": "guard", "evidence_refs": []}],
        }
    case = {
        "case_id": "test",
        "seed": {"location": "x.c", "function": "f", "line_from_db": 1, "root_safety_semantic": "test"},
        "relation_to_seed": "direct",
        "shared_invariant": "inv",
        "positive_anchors": [],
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
            artifact: dict | None = None) -> dict:
    return {
        "record_id": record_id,
        "evidence_class": ev_class,
        "tool": "rg",
        "claim_ref": "H1",
        "fact_kind": "text_match",
        "location": "x.c:1",
        "supports": supports or [],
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
        _write_evidence(hunt, [_make_ev("EV-001", artifact={"path": "missing.log", "sha256": "abc"})])
        _write_candidate(hunt, _make_candidate(evidence_refs=["EV-001"]))

        result = validate_hunt(hunt)
        assert not result.passed
        assert any("does not exist" in i.message for i in result.errors)

    def test_hash_mismatch_fails(self, tmp_path):
        artifact_path = tmp_path / "crash.log"
        artifact_path.write_text("crash data")
        real_hash = hashlib.sha256(b"crash data").hexdigest()

        hunt = tmp_path / "hunt"
        _write_case(hunt)
        _write_hypothesis(hunt)
        _write_evidence(hunt, [_make_ev("EV-001", artifact={"path": str(artifact_path), "sha256": "wronghash"})])
        _write_candidate(hunt, _make_candidate(evidence_refs=["EV-001"]))

        result = validate_hunt(hunt)
        assert not result.passed
        assert any("hash mismatch" in i.message for i in result.errors)

    def test_correct_hash_passes(self, tmp_path):
        artifact_path = tmp_path / "crash.log"
        artifact_path.write_text("crash data")
        real_hash = hashlib.sha256(b"crash data").hexdigest()

        hunt = tmp_path / "hunt"
        _write_case(hunt)
        _write_hypothesis(hunt)
        _write_evidence(hunt, [_make_ev("EV-001", artifact={"path": str(artifact_path), "sha256": real_hash})])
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
