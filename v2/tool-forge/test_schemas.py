"""Tests for schema-level artifact shape and mechanical invariants."""
import pytest
from pydantic import ValidationError

from schemas import (
    ArtifactRef,
    CapabilityMechanism,
    CapabilityRecord,
    CapabilityScope,
    CapabilityStatus,
    Candidate,
    CandidateState,
    CaseContract,
    CoverageStatus,
    EvidenceClass,
    EvidenceRecord,
    Hypothesis,
    HypothesisState,
    RelationToSeed,
    ReviewDisposition,
    RuntimeProvenance,
    SafeContrastItem,
    SafeContrastProvided,
    SafeContrastUnavailable,
    ScopeContract,
    SearchRecord,
    SearchRegistry,
    SemanticBridgeStatus,
    SeedRef,
    StructuralCoverageRecord,
    ToolAvailability,
    ToolDecision,
    ToolDisposition,
    ToolName,
    ToolTrigger,
)


def _probe_ref(tool: ToolName) -> ArtifactRef:
    return ArtifactRef(
        path=f"runs/preflight/{tool.value}.txt",
        sha256="c" * 64,
    )


def _tool_dispositions() -> list[ToolDisposition]:
    dispositions = [
        ToolDisposition(
            tool=ToolName.RG,
            availability=ToolAvailability.AVAILABLE,
            probe_summary="rg found the resolved seed",
            probe_artifact=_probe_ref(ToolName.RG),
            observed_capabilities=["bounded text recall"],
            decision=ToolDecision.USE,
            activation_triggers=[ToolTrigger.BASELINE_RECALL],
            capability_refs=["CAP-1"],
            search_refs=["S1"],
        )
    ]
    for tool in (
        ToolName.SOURCE_REVIEW,
        ToolName.CODEQL,
        ToolName.CODEBADGER,
        ToolName.RUNTIME,
    ):
        dispositions.append(ToolDisposition(
            tool=tool,
            availability=ToolAvailability.AVAILABLE,
            probe_summary=f"{tool.value} probe completed",
            probe_artifact=_probe_ref(tool),
            observed_capabilities=["probe capability"],
            decision=ToolDecision.NOT_APPLICABLE,
            reason="not required by this schema fixture",
        ))
    return dispositions


def _structural_coverage() -> list[StructuralCoverageRecord]:
    return [StructuralCoverageRecord(
        module="module",
        targets=["module/seed.cpp"],
        codeql_status=CoverageStatus.COVERED,
        codeql_probe_artifact=_probe_ref(ToolName.CODEQL),
        codebadger_status=CoverageStatus.NOT_APPLICABLE,
        codebadger_probe_artifact=_probe_ref(ToolName.CODEBADGER),
        codebadger_limitations=["not required by this fixture"],
    )]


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
            artifact=ArtifactRef(path="runs/crash.log", sha256="a" * 64),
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
            positive_anchors=[{
                "function": "f", "line_from_db": 1, "why_anchor": "confirmed seed",
            }],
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
                positive_anchors=[{
                    "function": "f", "line_from_db": 1, "why_anchor": "seed",
                }],
                shared_invariant="inv",
                safe_contrasts=SafeContrastProvided(
                    status="provided",
                    items=[SafeContrastItem(
                        id="S", function="f", why_safe="x", evidence_refs=["EV-S"],
                    )],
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

    def test_minimum_evidence_cannot_be_empty(self):
        with pytest.raises(ValidationError):
            Hypothesis(
                id="H1", claim="test", shared_invariant="inv",
                minimum_evidence=[], falsified_if=["condition"],
            )


class TestMechanicalExecutionContracts:
    def test_artifact_requires_safe_relative_path_and_full_hash(self):
        with pytest.raises(ValidationError):
            ArtifactRef(path="../outside.log", sha256="a" * 64)
        with pytest.raises(ValidationError):
            ArtifactRef(path="runs/result.log", sha256="short")

    def test_provided_safe_contrast_requires_evidence(self):
        with pytest.raises(ValidationError):
            SafeContrastItem(id="SAFE-01", function="f", why_safe="guard", evidence_refs=[])

    def test_search_arithmetic_rejects_mismatch(self):
        with pytest.raises(ValidationError, match="reviewed_count"):
            SearchRecord(
                search_id="S1", capability_ref="CAP-1", tool="rg", scope="src/",
                raw_artifact=ArtifactRef(path="runs/S1/raw.txt", sha256="a" * 64),
                review_ledger=ArtifactRef(path="runs/S1/ledger.jsonl", sha256="b" * 64),
                enumerated_count=3, reviewed_count=1,
                dispositions={ReviewDisposition.CANDIDATE: 1}, pending_count=1,
            )

    def test_fallback_capability_requires_evidence_and_limitation(self):
        with pytest.raises(ValidationError, match="completion_evidence"):
            CapabilityRecord(
                capability_id="PATH-1", question="source reaches sink",
                relation_scope=CapabilityScope.CROSS_FUNCTION,
                primary_tool="codeql", independent_check="source review",
                required_mechanisms=[CapabilityMechanism.STRUCTURAL_RELATION],
                mechanism_bindings={
                    CapabilityMechanism.STRUCTURAL_RELATION: ToolName.CODEQL,
                },
                status=CapabilityStatus.FALLBACK_ANSWERED,
            )

    def test_registry_rejects_duplicate_ids(self):
        capability = CapabilityRecord(
            capability_id="CAP-1", question="enumerate sinks", primary_tool="rg",
            relation_scope=CapabilityScope.LOCAL,
            required_mechanisms=[CapabilityMechanism.TEXT_RECALL],
            mechanism_bindings={CapabilityMechanism.TEXT_RECALL: ToolName.RG},
            mechanism_evidence={
                CapabilityMechanism.TEXT_RECALL: ["EV-CAP-1"],
            },
            independent_check="CodeQL", status=CapabilityStatus.ANSWERED,
            completion_evidence=["EV-CAP-1"],
        )
        search = SearchRecord(
            search_id="S1", capability_ref="CAP-1", tool="rg", scope="src/",
            raw_artifact=ArtifactRef(path="runs/S1/raw.txt", sha256="a" * 64),
            review_ledger=ArtifactRef(path="runs/S1/ledger.jsonl", sha256="b" * 64),
            enumerated_count=1, reviewed_count=1,
            dispositions={ReviewDisposition.SAFE: 1}, pending_count=0, fixed_point=True,
        )
        with pytest.raises(ValidationError, match="duplicate capability_id"):
            SearchRegistry(
                scope=ScopeContract(
                    authorized_roots=["repo"], in_scope_modules=["module"],
                    delivery_scope=["module"],
                ),
                tool_dispositions=_tool_dispositions(),
                structural_coverage=_structural_coverage(),
                capabilities=[capability, capability.model_copy()],
                searches=[search],
            )

    def test_mechanism_binding_requires_assigned_tool(self):
        with pytest.raises(ValidationError, match="not assigned"):
            CapabilityRecord(
                capability_id="PATH-1",
                question="source reaches sink",
                relation_scope=CapabilityScope.CROSS_MODULE,
                primary_tool=ToolName.SOURCE_REVIEW,
                required_mechanisms=[CapabilityMechanism.STRUCTURAL_RELATION],
                mechanism_bindings={
                    CapabilityMechanism.STRUCTURAL_RELATION: ToolName.CODEBADGER,
                },
                independent_check="review",
            )

    def test_tool_disposition_requires_real_probe_and_explicit_exit(self):
        with pytest.raises(ValidationError, match="observed_capabilities"):
            ToolDisposition(
                tool=ToolName.CODEBADGER,
                availability=ToolAvailability.AVAILABLE,
                probe_summary="backend reachable",
                probe_artifact=_probe_ref(ToolName.CODEBADGER),
                decision=ToolDecision.NOT_APPLICABLE,
                reason="not needed",
            )

    def test_codeql_coverage_gap_activates_codebadger(self):
        capability = CapabilityRecord(
            capability_id="CAP-1",
            question="enumerate sinks",
            relation_scope=CapabilityScope.LOCAL,
            primary_tool=ToolName.RG,
            required_mechanisms=[CapabilityMechanism.TEXT_RECALL],
            mechanism_bindings={CapabilityMechanism.TEXT_RECALL: ToolName.RG},
            mechanism_evidence={CapabilityMechanism.TEXT_RECALL: ["EV-CAP-1"]},
            independent_check="review",
            status=CapabilityStatus.ANSWERED,
            completion_evidence=["EV-CAP-1"],
        )
        search = SearchRecord(
            search_id="S1", capability_ref="CAP-1", tool=ToolName.RG,
            scope="src/",
            raw_artifact=ArtifactRef(path="runs/S1/raw.txt", sha256="a" * 64),
            review_ledger=ArtifactRef(path="runs/S1/ledger.jsonl", sha256="b" * 64),
            enumerated_count=1, reviewed_count=1,
            dispositions={ReviewDisposition.SAFE: 1}, pending_count=0,
            fixed_point=True,
        )
        coverage = StructuralCoverageRecord(
            module="module",
            targets=["module/seed.cpp"],
            codeql_status=CoverageStatus.ABSENT,
            codeql_probe_artifact=_probe_ref(ToolName.CODEQL),
            codeql_limitations=["seed sink is absent from the DB"],
            codebadger_status=CoverageStatus.NOT_APPLICABLE,
            codebadger_probe_artifact=_probe_ref(ToolName.CODEBADGER),
            codebadger_limitations=["incorrectly omitted"],
        )

        with pytest.raises(ValidationError, match="coverage gap requires codebadger"):
            SearchRegistry(
                scope=ScopeContract(
                    authorized_roots=["repo"], in_scope_modules=["module"],
                    delivery_scope=["module"],
                ),
                tool_dispositions=_tool_dispositions(),
                structural_coverage=[coverage],
                capabilities=[capability],
                searches=[search],
            )
