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
