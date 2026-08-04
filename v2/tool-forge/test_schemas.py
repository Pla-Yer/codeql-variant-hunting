"""Tests for schemas.py — verify the four structural checkpoints.

Each checkpoint prevents a specific agent misbehavior:
1. falsified_if rejects placeholders (can't fake falsifiability)
2. evidence_refs not evidence_profile (can't hand-write [L5])
3. Candidate state + semantic_bridge structure
4. safe_contrasts discriminated union (can't skip with empty array)
"""
import pytest
from pydantic import ValidationError

from schemas import (
    ArtifactRef,
    Candidate,
    CandidateState,
    CaseContract,
    EvidenceClass,
    EvidenceRecord,
    Hypothesis,
    HypothesisState,
    RelationToSeed,
    RuntimeProvenance,
    SafeContrastItem,
    SafeContrastProvided,
    SafeContrastUnavailable,
    SemanticBridgeStatus,
    SeedRef,
)


# ─── Checkpoint 1: falsified_if rejects placeholders ──────────────────────────

class TestFalsifiedIf:
    def test_valid_falsified_if(self):
        h = Hypothesis(
            id="H1", claim="test", shared_invariant="inv",
            minimum_evidence=[EvidenceClass.L0],
            falsified_if=["all entry points have valid PID binding"],
        )
        assert len(h.falsified_if) == 1

    @pytest.mark.parametrize("placeholder", ["TBD", "N/A", "TODO", "unknown", "none", "null", "", "待定", "无", "占位"])
    def test_rejects_placeholders(self, placeholder):
        with pytest.raises(ValidationError, match="placeholder"):
            Hypothesis(
                id="H1", claim="test", shared_invariant="inv",
                minimum_evidence=[EvidenceClass.L0],
                falsified_if=[placeholder],
            )

    def test_rejects_empty_list(self):
        with pytest.raises(ValidationError):
            Hypothesis(
                id="H1", claim="test", shared_invariant="inv",
                minimum_evidence=[EvidenceClass.L0],
                falsified_if=[],
            )

    def test_rejects_mixed_placeholder_and_real(self):
        """Even one placeholder among real conditions should fail."""
        with pytest.raises(ValidationError, match="placeholder"):
            Hypothesis(
                id="H1", claim="test", shared_invariant="inv",
                minimum_evidence=[EvidenceClass.L0],
                falsified_if=["real condition", "TBD"],
            )


# ─── Checkpoint 2: evidence_refs not evidence_profile ──────────────────────────

class TestEvidenceReferences:
    def test_candidate_has_evidence_refs_not_profile(self):
        """Candidate must have evidence_refs, NOT evidence_profile."""
        c = Candidate(
            candidate_id="C-001", hypothesis_ref="H1", location="x.c:1",
            evidence_refs=["EV-H1-001", "EV-H1-002"],
        )
        assert c.evidence_refs == ["EV-H1-001", "EV-H1-002"]
        # evidence_profile must not be a settable field
        with pytest.raises(ValidationError, match="extra"):
            Candidate(
                candidate_id="C-002", hypothesis_ref="H1", location="x.c:1",
                evidence_refs=["EV-H1-001"],
                evidence_profile=[EvidenceClass.L5],  # type: ignore — must be rejected
            )

    def test_candidate_rejects_highest_level(self):
        with pytest.raises(ValidationError, match="extra"):
            Candidate(
                candidate_id="C-003", hypothesis_ref="H1", location="x.c:1",
                evidence_refs=["EV-H1-001"],
                highest_level="L5",  # type: ignore
            )

    def test_evidence_record_has_supports(self):
        ev = EvidenceRecord(
            record_id="EV-001", evidence_class=EvidenceClass.L0, tool="rg",
            claim_ref="H1", fact_kind="text_match", location="x.c:1",
            supports=["missing_enforcement"],
        )
        assert "missing_enforcement" in ev.supports

    def test_evidence_record_rejects_invalid_supports(self):
        with pytest.raises(ValidationError, match="unsupported"):
            EvidenceRecord(
                record_id="EV-002", evidence_class=EvidenceClass.L0, tool="rg",
                claim_ref="H1", fact_kind="text_match", location="x.c:1",
                supports=["bogus_claim"],
            )

    def test_runtime_effect_requires_l5(self):
        """Checkpoint 2 extension: runtime_effect in supports → evidence_class must be L5."""
        with pytest.raises(ValidationError, match="runtime_effect"):
            EvidenceRecord(
                record_id="EV-003", evidence_class=EvidenceClass.L3, tool="codeql",
                claim_ref="H1", fact_kind="call_chain", location="x.c:1",
                supports=["runtime_effect"],
            )

    def test_runtime_effect_ok_with_l5(self):
        ev = EvidenceRecord(
            record_id="EV-004", evidence_class=EvidenceClass.L5, tool="ipc_harness",
            claim_ref="H1", fact_kind="privilege_escalation", location="runtime",
            supports=["runtime_effect"],
        )
        assert ev.evidence_class == EvidenceClass.L5

    def test_evidence_record_has_artifact(self):
        ev = EvidenceRecord(
            record_id="EV-005", evidence_class=EvidenceClass.L5, tool="fuzz",
            claim_ref="H1", fact_kind="crash", location="runtime",
            supports=["runtime_effect"],
            artifact=ArtifactRef(path="runs/crash.log", sha256="abc123"),
        )
        assert ev.artifact.path == "runs/crash.log"

    def test_evidence_record_extra_forbid(self):
        with pytest.raises(ValidationError, match="extra"):
            EvidenceRecord(
                record_id="EV-006", evidence_class=EvidenceClass.L0, tool="rg",
                claim_ref="H1", fact_kind="text_match", location="x.c:1",
                confidence_score=0.95,  # type: ignore — must be rejected
            )


# ─── Checkpoint 3: candidate state + semantic_bridge ──────────────────────────

class TestCandidateState:
    def test_default_state_exploratory(self):
        c = Candidate(
            candidate_id="C-001", hypothesis_ref="H1", location="x.c:1",
            evidence_refs=["EV-001"],
        )
        assert c.state == CandidateState.EXPLORATORY
        assert c.semantic_bridge == SemanticBridgeStatus.ABSENT

    def test_semantic_bridge_not_required(self):
        c = Candidate(
            candidate_id="C-002", hypothesis_ref="H1", location="x.c:1",
            evidence_refs=["EV-001"],
            semantic_bridge=SemanticBridgeStatus.NOT_REQUIRED,
        )
        # Schema allows not_required; validate.py checks relation_to_seed==direct
        assert c.semantic_bridge == SemanticBridgeStatus.NOT_REQUIRED

    def test_runtime_provenance_on_confirmed(self):
        c = Candidate(
            candidate_id="C-003", hypothesis_ref="H1", location="x.c:1",
            evidence_refs=["EV-001"],
            state=CandidateState.CONFIRMED,
            runtime_provenance=RuntimeProvenance(
                source_revision="abc123",
                environment="Linux 5.10",
                replay_artifact_ref="EV-RUNTIME-001",
            ),
        )
        assert c.runtime_provenance.source_revision == "abc123"

    def test_candidate_extra_forbid(self):
        with pytest.raises(ValidationError, match="extra"):
            Candidate(
                candidate_id="C-004", hypothesis_ref="H1", location="x.c:1",
                evidence_refs=["EV-001"],
                evidence_profile=[EvidenceClass.L5],  # type: ignore
            )


# ─── Checkpoint 4: safe_contrasts discriminated union ─────────────────────────

class TestSafeContrasts:
    def _make_case(self, safe_contrasts):
        return CaseContract(
            case_id="test", seed=SeedRef(
                location="x.c", function="f", line_from_db=1,
                root_safety_semantic="test",
            ),
            shared_invariant="inv",
            safe_contrasts=safe_contrasts,
        )

    def test_provided_with_items(self):
        case = self._make_case(SafeContrastProvided(
            status="provided",
            items=[SafeContrastItem(
                id="SAFE-01", function="SafeHandler",
                why_safe="has IsValidCallingPid guard",
                evidence_refs=["EV-SAFE-01"],
            )],
        ))
        assert case.safe_contrasts.status == "provided"
        assert len(case.safe_contrasts.items) == 1

    def test_unavailable_with_reason(self):
        case = self._make_case(SafeContrastUnavailable(
            status="unavailable",
            reason="no fix version found in this branch",
            search_evidence_refs=["EV-SEARCH-01"],
        ))
        assert case.safe_contrasts.status == "unavailable"
        assert "no fix version" in case.safe_contrasts.reason

    def test_provided_requires_min_one_item(self):
        with pytest.raises(ValidationError):
            SafeContrastProvided(status="provided", items=[])

    def test_unavailable_requires_search_evidence(self):
        with pytest.raises(ValidationError):
            SafeContrastUnavailable(
                status="unavailable", reason="none found",
                search_evidence_refs=[],
            )

    def test_rejects_bare_list(self):
        """Can't pass a plain empty list — must use discriminated union."""
        with pytest.raises(ValidationError):
            self._make_case([])  # type: ignore

    def test_case_contract_extra_forbid(self):
        with pytest.raises(ValidationError, match="extra"):
            CaseContract(
                case_id="test", seed=SeedRef(
                    location="x.c", function="f", line_from_db=1,
                    root_safety_semantic="test",
                ),
                shared_invariant="inv",
                safe_contrasts=SafeContrastProvided(
                    status="provided",
                    items=[SafeContrastItem(id="S", function="f", why_safe="x")],
                ),
                bridge_required=True,  # type: ignore — removed, must be rejected
            )


# ─── Minimum evidence set semantics ──────────────────────────────────────────

class TestMinimumEvidenceSet:
    def test_set_semantics_reversed_order(self):
        h = Hypothesis(
            id="H1", claim="test", shared_invariant="inv",
            minimum_evidence=[EvidenceClass.L3, EvidenceClass.L1],  # reversed
            falsified_if=["condition"],
        )
        assert EvidenceClass.L1 in h.minimum_evidence
        assert EvidenceClass.L3 in h.minimum_evidence

    def test_extra_forbid_on_hypothesis(self):
        with pytest.raises(ValidationError, match="extra"):
            Hypothesis(
                id="H1", claim="test", shared_invariant="inv",
                minimum_evidence=[EvidenceClass.L0],
                falsified_if=["condition"],
                bridge_required=True,  # type: ignore — removed, must be rejected
            )
