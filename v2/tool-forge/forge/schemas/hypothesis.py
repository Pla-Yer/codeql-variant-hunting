"""Hypothesis schema — a falsifiable claim with minimum evidence set (spec §3.2).

The most important new layer: without it, FORGE regresses to seed→tool→query.
Each hypothesis declares what evidence it needs (a SET, not a threshold) and
how it can be falsified. Hypotheses can fail — unlike v1's forward-only stages.
"""
from __future__ import annotations

from enum import Enum
from typing import Any

from pydantic import BaseModel, ConfigDict, Field, field_validator

from forge.schemas.case import RelationToSeed
from forge.schemas.evidence import EvidenceClass


class HypothesisState(str, Enum):
    """Spec §8.1 — hypothesis state machine (can FAIL, unlike v1)."""

    FORMING = "forming"
    SUPPORTED = "supported"
    FALSIFIED = "falsified"
    BLOCKED = "blocked"


class ToolEscalationStep(BaseModel):
    """One step in the tool_escalation ladder (spec §3.2)."""

    model_config = ConfigDict(extra="forbid")

    stage: str = Field(description="e.g. 'recall', 'structure', 'relation', 'runtime'")
    tools: list[str] = Field(description="Tool names for this stage")
    only_if: str | None = Field(default=None, description="Gate condition, e.g. 'probe.resolved_call_rate != none'")


class Hypothesis(BaseModel):
    """Spec §3.2 — hypothesis-*.yaml. Untrusted agent claim with falsification contract."""

    model_config = ConfigDict(extra="forbid")

    id: str = Field(description="Hypothesis ID, e.g. 'H1'")
    claim: str = Field(description="The falsifiable claim")
    relation_to_seed: RelationToSeed = Field(default=RelationToSeed.DIRECT)
    shared_invariant: str = Field(description="Must match case.yaml's shared_invariant")
    positive_anchors: list[str] = Field(default_factory=list, description="Anchor refs the hypothesis must hit")
    safe_contrasts: list[str] = Field(default_factory=list, description="Contrast refs the hypothesis must NOT hit")
    minimum_evidence: list[EvidenceClass] = Field(
        description="Required evidence SET (not threshold) — spec §4.3"
    )
    falsified_if: list[str] = Field(description="Conditions under which the hypothesis is false")
    bridge_required: bool = Field(default=True)
    tool_escalation: list[ToolEscalationStep] = Field(default_factory=list)
    state: HypothesisState = Field(default=HypothesisState.FORMING, description="Current hypothesis state")

    @field_validator("falsified_if")
    @classmethod
    def _require_falsification(cls, v: list[str]) -> list[str]:
        """Spec §3.2 rule 1: no falsified_if = not a hypothesis."""
        if not v:
            raise ValueError("every hypothesis needs ≥1 falsified_if condition (spec §3.2 rule 1)")
        return v
