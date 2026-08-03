"""Case contract schema — the semantic IR that starts every hunt (spec §3.1).

This is NOT a query. It declares the root safety semantics, seed, safe contrasts,
and bridge requirement. The case contract is an untrusted agent claim (spec §9.1).
"""
from __future__ import annotations

from enum import Enum
from pathlib import Path

from pydantic import BaseModel, ConfigDict, Field


class RelationToSeed(str, Enum):
    """Spec §3.1 — how a candidate relates to the seed."""

    DIRECT = "direct"          # same function, same pattern
    DERIVED = "derived"        # shared invariant, different function
    EXPLORATORY = "exploratory"  # structural/naming similarity only, invariant unproven


class SeedRef(BaseModel):
    """Reference to the known vulnerability seed."""

    model_config = ConfigDict(extra="forbid")

    location: str = Field(description="DB-relative source path")
    function: str = Field(description="Function containing the seed")
    line_from_db: int = Field(description="Line number from the DB (not build tree — spec §6.5)")
    root_safety_semantic: str = Field(description="Human-readable root safety semantics")


class PositiveAnchor(BaseModel):
    """A known-positive location the hypothesis must hit (spec §3.1)."""

    model_config = ConfigDict(extra="forbid")

    function: str
    line_from_db: int
    why_anchor: str


class SafeContrast(BaseModel):
    """A peer-safe case the hypothesis must NOT hit (spec §3.1, §7.1)."""

    model_config = ConfigDict(extra="forbid")

    function: str
    why_safe: str
    evidence_anchor: str = Field(description="Evidence ID proving safety, e.g. 'EV-101'")


class CaseContract(BaseModel):
    """Spec §3.1 — case.yaml. Untrusted agent claim; consumed by router + verifier."""

    model_config = ConfigDict(extra="forbid")

    case_id: str = Field(description="Unique case identifier")
    seed: SeedRef
    relation_to_seed: RelationToSeed = Field(default=RelationToSeed.DIRECT)
    shared_invariant: str = Field(description="The cross-case safety invariant")
    positive_anchors: list[PositiveAnchor] = Field(default_factory=list)
    safe_contrasts: list[SafeContrast] = Field(default_factory=list)
    bridge_required: bool = Field(default=True, description="Does this case need L4 semantic bridge to promote?")
