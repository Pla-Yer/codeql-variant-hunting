"""Candidate schema — tracks evidence profile (set) + state + disposition (spec §8).

Evidence profile is a SET, not a scalar. Promotion uses "required set satisfied",
never `level >= Lx` (spec §4.3). The candidate state machine does NOT allow skipping
levels (spec §8.2).
"""
from __future__ import annotations

from enum import Enum

from pydantic import BaseModel, ConfigDict, Field

from forge.schemas.evidence import EvidenceClass


class CandidateState(str, Enum):
    """Spec §8.2 — candidate state machine. No level-skipping."""

    EXPLORATORY = "exploratory"
    STATIC_CANDIDATE = "static_candidate"
    SECURITY_RELEVANT = "security_relevant"
    CONFIRMED = "confirmed"


class Disposition(str, Enum):
    """Spec §8.3 — final dispositions."""

    PROMOTED = "promoted"
    SUPPORTED_STATIC = "supported_static"
    UNRESOLVED = "unresolved"
    EXCLUDED_WITH_PROOF = "excluded_with_proof"
    UNSUPPORTED_BY_DATABASE = "unsupported_by_database"
    REJECTED = "rejected"
    BLOCKED = "blocked"
    DEGRADED = "degraded"


class Candidate(BaseModel):
    """A variant candidate with accumulated evidence profile (spec §8.2)."""

    model_config = ConfigDict(extra="forbid")

    candidate_id: str = Field(description="Stable candidate ID, e.g. 'C-001'")
    hypothesis_ref: str = Field(description="Hypothesis this candidate belongs to")
    location: str = Field(description="Code location")
    evidence_profile: list[EvidenceClass] = Field(
        description="SET of evidence classes — never highest_level (spec §4.3)"
    )
    state: CandidateState = Field(default=CandidateState.EXPLORATORY)
    disposition: Disposition = Field(default=Disposition.UNRESOLVED)
    evidence_refs: list[str] = Field(default_factory=list, description="EvidenceRecord IDs backing this candidate")
    fallback_reason: str | None = Field(default=None, description="Spec §8.3 — if degraded, why")
    limitations: str | None = Field(default=None, description="Spec §8.3 — coverage boundaries")
