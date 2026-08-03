"""Tests for the adapter protocol and rg adapter."""
from pathlib import Path

import pytest

from forge.adapters.base import AdapterProtocol, Budget, ExperimentResult
from forge.adapters.rg.adapter import RgAdapter
from forge.schemas.case import RelationToSeed
from forge.schemas.evidence import EvidenceClass
from forge.schemas.hypothesis import Hypothesis, ToolEscalationStep


FIXTURES = Path(__file__).parent / "fixtures" / "sample-code"


class TestBudget:
    def test_defaults(self):
        b = Budget()
        assert b.timeout_sec == 300
        assert b.max_ram_mb is None

    def test_custom(self):
        b = Budget(timeout_sec=60, max_ram_mb=4096)
        assert b.timeout_sec == 60


class TestExperimentResult:
    def test_timeout_records_unknown(self):
        """Spec §6.5 — timeout → result_count='unknown', NOT 0."""
        r = ExperimentResult(
            exit_code=124,
            stdout="",
            stderr="timed out",
            result_count="unknown",
            timed_out=True,
        )
        assert r.result_count == "unknown"
        assert r.timed_out is True

    def test_zero_results_is_explicit(self):
        r = ExperimentResult(
            exit_code=0,
            stdout="",
            stderr="",
            result_count=0,
            timed_out=False,
        )
        assert r.result_count == 0


class TestRgAdapter:
    def test_discover(self):
        adapter = RgAdapter()
        card = adapter.discover()
        assert card.tool == "rg"
        assert EvidenceClass.L0 in card.evidence_classes

    def test_probe(self):
        adapter = RgAdapter()
        card = adapter.probe(FIXTURES)
        assert card.tool == "rg"

    def test_execute_finds_seed_pattern(self):
        adapter = RgAdapter()
        h = Hypothesis(
            id="H1",
            claim="ClearUifirstCache called without PID binding",
            relation_to_seed=RelationToSeed.DIRECT,
            shared_invariant="test",
            positive_anchors=["seed"],
            safe_contrasts=["SafeHandler"],
            minimum_evidence=[EvidenceClass.L0],
            falsified_if=["no ClearUifirstCache calls"],
            bridge_required=True,
            tool_escalation=[ToolEscalationStep(stage="recall", tools=["rg"])],
        )
        result = adapter.execute(h, FIXTURES, Budget(timeout_sec=30))
        assert result.exit_code == 0
        assert result.result_count != "unknown"

    def test_normalize_produces_evidence_records(self):
        adapter = RgAdapter()
        h = Hypothesis(
            id="H1",
            claim="ClearUifirstCache called without PID binding",
            relation_to_seed=RelationToSeed.DIRECT,
            shared_invariant="test",
            positive_anchors=["seed"],
            safe_contrasts=["SafeHandler"],
            minimum_evidence=[EvidenceClass.L0],
            falsified_if=["no ClearUifirstCache calls"],
            bridge_required=True,
            tool_escalation=[ToolEscalationStep(stage="recall", tools=["rg"])],
        )
        result = adapter.execute(h, FIXTURES, Budget(timeout_sec=30))
        records = adapter.normalize("H1", result)
        assert len(records) > 0
        assert all(r.evidence_class == EvidenceClass.L0 for r in records)
        assert all(r.tool == "rg" for r in records)
        assert all(r.claim_ref == "H1" for r in records)

    def test_verify_returns_true_when_records_exist(self):
        """Spec §7.1 Key A — verify() returns True when records are non-empty.

        Note: this does NOT verify positive anchors are actually hit — verify()
        currently returns True for any non-empty record set. Real anchor
        verification is deferred to Key B (semantic) in Plan 3.
        """
        adapter = RgAdapter()
        h = Hypothesis(
            id="H1",
            claim="ClearUifirstCache called without PID binding",
            relation_to_seed=RelationToSeed.DIRECT,
            shared_invariant="test",
            positive_anchors=["seed"],
            safe_contrasts=["SafeHandler"],
            minimum_evidence=[EvidenceClass.L0],
            falsified_if=["no ClearUifirstCache calls"],
            bridge_required=True,
            tool_escalation=[ToolEscalationStep(stage="recall", tools=["rg"])],
        )
        result = adapter.execute(h, FIXTURES, Budget(timeout_sec=30))
        records = adapter.normalize("H1", result)
        # seed.c has ClearUifirstCache — positive anchor "seed" is hit
        passed = adapter.verify(records, positive_anchors=["seed"], safe_contrasts=[])
        assert passed is True

    def test_fallback(self):
        adapter = RgAdapter()
        fb = adapter.fallback(
            hypothesis=Hypothesis(
                id="H1", claim="x", relation_to_seed=RelationToSeed.DIRECT,
                shared_invariant="x", positive_anchors=[], safe_contrasts=[],
                minimum_evidence=[EvidenceClass.L0], falsified_if=["x"],
                bridge_required=True, tool_escalation=[],
            ),
            failure="rg_not_found",
        )
        assert "manual_source_bridge" in fb
