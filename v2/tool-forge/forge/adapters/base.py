"""Adapter protocol — the unified sword-hilt interface (spec §5.2).

Every tool adapter implements these methods. No tool needs a vulnerability-algorithm
suite — it just needs to produce/normalize/verify evidence within a budget.
"""
from __future__ import annotations

from abc import ABC, abstractmethod
from pathlib import Path
from typing import Any, Union

from pydantic import BaseModel, ConfigDict, Field

from forge.schemas.evidence import EvidenceClass, EvidenceRecord
from forge.schemas.hypothesis import Hypothesis
from forge.schemas.tool_card import ToolCard


class Budget(BaseModel):
    """Resource budget for a single experiment (spec §5, §9)."""

    model_config = ConfigDict(extra="forbid")

    timeout_sec: int = Field(default=300)
    max_ram_mb: int | None = Field(default=None)
    max_threads: int | None = Field(default=None)


class ExperimentResult(BaseModel):
    """Raw output of a single adapter execute() call (spec §5.2).

    result_count is int | 'unknown' — NEVER 0 on timeout (spec §6.5).
    """

    model_config = ConfigDict(extra="forbid")

    exit_code: int
    stdout: str = ""
    stderr: str = ""
    result_count: Union[int, str] = Field(description="int count, or 'unknown' on timeout/failure")
    timed_out: bool = False
    command: str = Field(default="", description="Exact command for replay (Key A)")
    tool_version: str = ""
    elapsed_sec: float = 0.0


class AdapterProtocol(ABC):
    """Spec §5.2 — discover/probe/plan/execute/normalize/verify/fallback."""

    @abstractmethod
    def discover(self) -> ToolCard:
        """Return current version, help, resources, available features."""

    @abstractmethod
    def probe(self, codebase: Path) -> ToolCard:
        """Test capabilities on the actual codebase/DB. Updates the tool-card."""

    @abstractmethod
    def plan(self, hypothesis: Hypothesis, tool_card: ToolCard) -> bool:
        """Can this tool satisfy the hypothesis's minimum_evidence?"""

    @abstractmethod
    def execute(self, hypothesis: Hypothesis, codebase: Path, budget: Budget) -> ExperimentResult:
        """Run a single experiment within budget. Returns raw result."""

    @abstractmethod
    def normalize(self, hypothesis_id: str, result: ExperimentResult) -> list[EvidenceRecord]:
        """Convert raw result into unified EvidenceRecords."""

    @abstractmethod
    def verify(
        self,
        records: list[EvidenceRecord],
        positive_anchors: list[str],
        safe_contrasts: list[str],
    ) -> bool:
        """Key A: check positive anchors hit, safe contrasts not hit, completeness."""

    @abstractmethod
    def fallback(self, hypothesis: Hypothesis, failure: str) -> list[str]:
        """Return alternative tool names for the failed experiment."""
