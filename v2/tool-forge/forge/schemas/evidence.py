"""Evidence schema — the atom of the evidence plane (spec §4, §9.1).

L0–L5 are evidence CLASSES (nature of evidence), not a confidence ladder.
A candidate's evidence_profile is a SET of classes, never highest_level.
"""
from __future__ import annotations

from enum import Enum
from typing import Any

from pydantic import BaseModel, ConfigDict, Field


class EvidenceClass(str, Enum):
    """Spec §4.1 — six evidence classes. NOT a confidence score."""

    L0 = "L0"  # text: names, locations, vocabulary, recall
    L1 = "L1"  # structural: AST type, field identity, parse target
    L2 = "L2"  # local relation: intra-function control, local value flow
    L3 = "L3"  # cross-function model: call chain, global flow, reachability
    L4 = "L4"  # semantic bridge: same invariant, trust boundary, real effect
    L5 = "L5"  # runtime proof: reachable, privilege escalation, state change, crash


class EvidenceRecord(BaseModel):
    """A single piece of evidence produced by a tool adapter's normalize() step.

    Spec §9.1: produced by adapter (trusted machine observation), consumed by
    candidate assembly. Source text is evidence; agent interpretation is a claim.
    """

    model_config = ConfigDict(extra="forbid")

    record_id: str = Field(description="Stable ID, e.g. 'EV-001'")
    evidence_class: EvidenceClass = Field(description="Which L-class this evidence belongs to")
    tool: str = Field(description="Tool that produced this, e.g. 'rg', 'codeql'")
    claim_ref: str = Field(description="Hypothesis ID this evidence supports, e.g. 'H1'")
    fact_kind: str = Field(description="Nature of the fact, e.g. 'text_match', 'ast_identity'")
    location: str = Field(description="Code location, e.g. 'src/seed.c:42'")
    raw: dict[str, Any] = Field(default_factory=dict, description="Raw tool output for reproducibility")
    tool_version: str | None = Field(default=None, description="Tool version for reproducibility")
    command: str | None = Field(default=None, description="Exact command for replay")
    coverage_bounded: bool = Field(default=False, description="Spec §6.2/§8.4 — is this a bounded negative?")
