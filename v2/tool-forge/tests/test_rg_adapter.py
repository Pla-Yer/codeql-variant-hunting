"""Tests for the adapter protocol and rg adapter."""
import pytest

from forge.adapters.base import AdapterProtocol, Budget, ExperimentResult
from forge.schemas.evidence import EvidenceClass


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
