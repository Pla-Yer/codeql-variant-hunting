"""Tests for forge.schemas.evidence — EvidenceRecord and EvidenceClass."""
import pytest
from pydantic import ValidationError

from forge.schemas.evidence import EvidenceClass, EvidenceRecord


class TestEvidenceClass:
    def test_six_levels_exist(self):
        assert EvidenceClass.L0.value == "L0"
        assert EvidenceClass.L1.value == "L1"
        assert EvidenceClass.L2.value == "L2"
        assert EvidenceClass.L3.value == "L3"
        assert EvidenceClass.L4.value == "L4"
        assert EvidenceClass.L5.value == "L5"


class TestEvidenceRecord:
    def test_minimal_record(self):
        rec = EvidenceRecord(
            record_id="EV-001",
            evidence_class=EvidenceClass.L0,
            tool="rg",
            claim_ref="H1",
            fact_kind="text_match",
            location="src/seed.c:42",
            raw={"pattern": "ClearUifirstCache", "matched_text": "ClearUifirstCache(id)"},
        )
        assert rec.record_id == "EV-001"
        assert rec.evidence_class == EvidenceClass.L0

    def test_profile_is_list_not_scalar(self):
        """Spec §4.3: evidence_profile is a SET, not highest_level."""
        rec = EvidenceRecord(
            record_id="EV-002",
            evidence_class=EvidenceClass.L1,
            tool="codeql",
            claim_ref="H1",
            fact_kind="ast_identity",
            location="src/seed.c:42",
            raw={},
        )
        assert isinstance(rec.evidence_class, EvidenceClass)
        # EvidenceRecord stores a single class; the PROFILE (set) lives on Candidate
        # — but the record itself must never accept a "highest_level" field
        with pytest.raises(ValidationError):
            EvidenceRecord(
                record_id="EV-003",
                evidence_class=EvidenceClass.L1,
                tool="codeql",
                claim_ref="H1",
                fact_kind="ast_identity",
                location="src/seed.c:42",
                raw={},
                highest_level="L1",  # type: ignore  — must be rejected
            )

    def test_missing_required_field_fails(self):
        with pytest.raises(ValidationError):
            EvidenceRecord(
                record_id="EV-004",
                # missing evidence_class, tool, claim_ref, fact_kind, location
                raw={},
            )


from forge.schemas.tool_card import ToolCard, ProbeResult


class TestToolCard:
    def test_minimal_card(self):
        card = ToolCard(
            tool="rg",
            version_source="live",
            evidence_classes=[EvidenceClass.L0],
            preconditions=["rg_on_path"],
            known_gaps=["cannot_prove_data_flow"],
            fallbacks=["manual_source_bridge"],
        )
        assert card.tool == "rg"
        assert EvidenceClass.L0 in card.evidence_classes

    def test_probe_result(self):
        probe = ProbeResult(
            capability="ast_identity",
            status="pass",
        )
        assert probe.status == "pass"

    def test_extra_fields_rejected(self):
        with pytest.raises(ValidationError):
            ToolCard(
                tool="rg",
                version_source="live",
                evidence_classes=[EvidenceClass.L0],
                preconditions=[],
                known_gaps=[],
                fallbacks=[],
                bogus_field=True,  # type: ignore
            )


from forge.schemas.case import (
    CaseContract,
    PositiveAnchor,
    RelationToSeed,
    SafeContrast,
    SeedRef,
)


class TestCaseContract:
    def test_minimal_case(self):
        case = CaseContract(
            case_id="rsimagecache-pid-binding-2026",
            seed=SeedRef(
                location="src/seed.c",
                function="OnRemoteRequest",
                line_from_db=42,
                root_safety_semantic="IPC caller's uniqueId embeds PID; resource effect not bound to real caller.",
            ),
            relation_to_seed=RelationToSeed.DIRECT,
            shared_invariant="Cross-process identity driven resource effects must verify PID == caller.",
            positive_anchors=[
                PositiveAnchor(function="OnRemoteRequest", line_from_db=42, why_anchor="seed itself"),
            ],
            safe_contrasts=[
                SafeContrast(function="SafeHandler", why_safe="has IsValidCallingPid guard", evidence_anchor="EV-101"),
            ],
            bridge_required=True,
        )
        assert case.case_id == "rsimagecache-pid-binding-2026"
        assert case.relation_to_seed == RelationToSeed.DIRECT
        assert len(case.safe_contrasts) == 1

    def test_empty_safe_contrasts_allowed_but_flagged(self):
        """Spec §3.2 rule 2: empty safe_contrasts means hypothesis stays exploratory.
        The schema allows it; the validator (Task 11) enforces the constraint."""
        case = CaseContract(
            case_id="exploratory-only",
            seed=SeedRef(
                location="x.c", function="f", line_from_db=1,
                root_safety_semantic="exploratory",
            ),
            relation_to_seed=RelationToSeed.EXPLORATORY,
            shared_invariant="unknown",
            positive_anchors=[],
            safe_contrasts=[],
            bridge_required=True,
        )
        assert case.safe_contrasts == []


from forge.schemas.hypothesis import (
    Hypothesis,
    HypothesisState,
    ToolEscalationStep,
)


class TestHypothesis:
    def test_minimal_hypothesis(self):
        h = Hypothesis(
            id="H1",
            claim="PID-embedded ID not bound to caller before resource effect.",
            relation_to_seed=RelationToSeed.DIRECT,
            shared_invariant="Cross-process identity driven resource effects must verify PID == caller.",
            positive_anchors=["seed"],
            safe_contrasts=["SafeHandler"],
            minimum_evidence=[EvidenceClass.L1, EvidenceClass.L3],
            falsified_if=["all entry points have valid binding"],
            bridge_required=True,
            tool_escalation=[
                ToolEscalationStep(stage="recall", tools=["rg"]),
                ToolEscalationStep(stage="structure", tools=["codeql.ast"]),
            ],
        )
        assert h.id == "H1"
        assert h.state == HypothesisState.FORMING
        assert set(h.minimum_evidence) == {EvidenceClass.L1, EvidenceClass.L3}

    def test_minimum_evidence_is_set_semantics(self):
        """Spec §4.3 — minimum_evidence is a SET, order-independent."""
        h = Hypothesis(
            id="H2",
            claim="upstream authorized",
            relation_to_seed=RelationToSeed.DERIVED,
            shared_invariant="same",
            positive_anchors=[],
            safe_contrasts=[],
            minimum_evidence=[EvidenceClass.L3, EvidenceClass.L1],  # reversed order
            falsified_if=["no auth anywhere"],
            bridge_required=True,
            tool_escalation=[],
        )
        assert EvidenceClass.L1 in h.minimum_evidence
        assert EvidenceClass.L3 in h.minimum_evidence

    def test_no_falsified_if_rejected(self):
        """Spec §3.2 rule 1: every hypothesis needs ≥1 falsified_if condition."""
        with pytest.raises(ValidationError):
            Hypothesis(
                id="H3",
                claim="unfalsifiable",
                relation_to_seed=RelationToSeed.EXPLORATORY,
                shared_invariant="unknown",
                positive_anchors=[],
                safe_contrasts=[],
                minimum_evidence=[EvidenceClass.L1],
                falsified_if=[],  # empty — must be rejected
                bridge_required=True,
                tool_escalation=[],
            )


from forge.schemas.candidate import (
    Candidate,
    CandidateState,
    Disposition,
)


class TestCandidate:
    def test_minimal_candidate(self):
        c = Candidate(
            candidate_id="C-001",
            hypothesis_ref="H1",
            location="src/variant.c:77",
            evidence_profile=[EvidenceClass.L0, EvidenceClass.L1],
            state=CandidateState.EXPLORATORY,
            disposition=Disposition.UNRESOLVED,
        )
        assert c.state == CandidateState.EXPLORATORY
        assert EvidenceClass.L0 in c.evidence_profile

    def test_profile_is_list_not_scalar(self):
        """Spec §4.3 — evidence_profile is a SET, never highest_level."""
        with pytest.raises(ValidationError):
            Candidate(
                candidate_id="C-002",
                hypothesis_ref="H1",
                location="x.c:1",
                evidence_profile=[EvidenceClass.L0],
                state=CandidateState.EXPLORATORY,
                disposition=Disposition.UNRESOLVED,
                highest_level="L0",  # type: ignore — must be rejected
            )

    def test_has_required_evidence_set(self):
        """Spec §4.3 — promotion uses 'required set satisfied', not level >= Lx."""
        c = Candidate(
            candidate_id="C-003",
            hypothesis_ref="H1",
            location="x.c:1",
            evidence_profile=[EvidenceClass.L1, EvidenceClass.L3],
            state=CandidateState.STATIC_CANDIDATE,
            disposition=Disposition.SUPPORTED_STATIC,
        )
        required = {EvidenceClass.L1, EvidenceClass.L3}
        assert required.issubset(set(c.evidence_profile))
