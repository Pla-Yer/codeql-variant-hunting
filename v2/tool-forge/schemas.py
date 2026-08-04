"""FORGE schemas — the only code that enforces structural invariants.

Four checkpoints, each preventing a specific agent misbehavior:
1. Hypothesis must have falsifiable conditions (rejects placeholders)
2. Evidence is referenced, not declared (evidence_refs, not evidence_profile)
3. Candidate state must not exceed mechanical evidence ceiling
4. Safe contrasts must be explicitly disposed (discriminated union)

Everything else is markdown guidance in SKILL.md + references/.
"""
from __future__ import annotations

import re
from enum import Enum
from typing import Annotated, Literal, Union

from pydantic import BaseModel, ConfigDict, Field, field_validator, model_validator

# ─── Enums ───────────────────────────────────────────────────────────────────

class EvidenceClass(str, Enum):
    L0 = "L0"  # text: names, locations, vocabulary, recall
    L1 = "L1"  # structural: AST type, field identity, parse target
    L2 = "L2"  # local relation: intra-function control, local value flow
    L3 = "L3"  # cross-function: call chain, global flow, reachability
    L4 = "L4"  # semantic bridge: same invariant, trust boundary, real effect
    L5 = "L5"  # runtime: reachable, privilege escalation, state change, crash


class RelationToSeed(str, Enum):
    DIRECT = "direct"
    DERIVED = "derived"
    EXPLORATORY = "exploratory"


class HypothesisState(str, Enum):
    FORMING = "forming"
    SUPPORTED = "supported"
    FALSIFIED = "falsified"
    BLOCKED = "blocked"


class CandidateState(str, Enum):
    EXPLORATORY = "exploratory"
    STATIC_CANDIDATE = "static_candidate"
    SECURITY_RELEVANT = "security_relevant"
    CONFIRMED = "confirmed"


class SemanticBridgeStatus(str, Enum):
    PROVEN = "proven"
    PARTIAL = "partial"
    ABSENT = "absent"
    NOT_REQUIRED = "not_required"


# ─── Shared sub-models ───────────────────────────────────────────────────────

class ArtifactRef(BaseModel):
    """Reference to a file artifact with integrity hash."""

    model_config = ConfigDict(extra="forbid")

    path: str = Field(description="Relative path to the artifact file")
    sha256: str = Field(description="SHA-256 hash of the file for integrity")


class ToolEscalationStep(BaseModel):
    """One step in the tool_escalation ladder."""

    model_config = ConfigDict(extra="forbid")

    stage: str = Field(description="e.g. 'recall', 'structure', 'relation', 'runtime'")
    tools: list[str] = Field(description="Tool names for this stage")
    only_if: str | None = Field(default=None, description="Gate condition")


# ─── Evidence ────────────────────────────────────────────────────────────────

SUPPORTS_VALUES = frozenset({
    "missing_enforcement",
    "attacker_influence",
    "security_consequence",
    "runtime_effect",
})

_PLACEHOLDERS = frozenset({
    "tbd", "n/a", "todo", "unknown", "none", "null", "", "待定", "无", "占位",
})


class EvidenceRecord(BaseModel):
    """A single piece of evidence — the atom of the evidence plane.

    Produced by tool adapters or normalize_bqrs.py. Agent cannot set
    evidence_profile on Candidate — it is derived from evidence_refs by
    validate.py. extra="forbid" rejects highest_level, confidence_score, etc.
    """

    model_config = ConfigDict(extra="forbid")

    record_id: str = Field(description="Stable ID, e.g. 'EV-H1-R3-001'")
    evidence_class: EvidenceClass = Field(description="How this evidence was produced (L0–L5)")
    tool: str = Field(description="Tool that produced this, e.g. 'rg', 'codeql'")
    claim_ref: str = Field(description="Hypothesis ID this evidence supports")
    fact_kind: str = Field(description="Nature of the fact, e.g. 'text_match', 'ast_identity'")
    location: str = Field(description="Code location, e.g. 'src/seed.c:42'")
    supports: list[str] = Field(
        default_factory=list,
        description="What this evidence claims to prove — from SUPPORTS_VALUES",
    )
    raw: dict = Field(default_factory=dict, description="Raw tool output for reproducibility")
    tool_version: str | None = Field(default=None, description="Tool version for replay")
    command: str | None = Field(default=None, description="Exact command for replay")
    coverage_bounded: bool = Field(
        default=False, description="Is this a bounded negative? (spec §6.2/§8.4)"
    )
    artifact: ArtifactRef | None = Field(
        default=None, description="File artifact with hash for integrity check"
    )

    @field_validator("supports")
    @classmethod
    def _validate_supports_values(cls, v: list[str]) -> list[str]:
        for s in v:
            if s not in SUPPORTS_VALUES:
                raise ValueError(
                    f"unsupported 'supports' value '{s}'; must be one of {sorted(SUPPORTS_VALUES)}"
                )
        return v

    @model_validator(mode="after")
    def _check_class_supports_consistency(self) -> "EvidenceRecord":
        """Checkpoint 2 extension: runtime_effect requires L5.

        The only mechanical class→supports check. Everything else (can L0
        really support missing_enforcement?) is Key B semantic review.
        """
        if "runtime_effect" in self.supports:
            if self.evidence_class != EvidenceClass.L5:
                raise ValueError(
                    f"runtime_effect in supports requires evidence_class=L5, got {self.evidence_class}"
                )
        return self


# ─── Hypothesis ──────────────────────────────────────────────────────────────

class Hypothesis(BaseModel):
    """A falsifiable claim with minimum evidence set (spec §3.2).

    The most important checkpoint: without falsified_if, FORGE regresses to
    seed→tool→query. Hypotheses can FAIL (unlike v1's forward-only stages).
    """

    model_config = ConfigDict(extra="forbid")

    id: str = Field(description="Hypothesis ID, e.g. 'H1'")
    claim: str = Field(description="The falsifiable claim")
    relation_to_seed: RelationToSeed = Field(
        default=RelationToSeed.DIRECT,
        description="direct=seed itself; derived=shared invariant diff function; exploratory=structurally similar only",
    )
    shared_invariant: str = Field(description="Cross-case safety invariant")
    positive_anchors: list[str] = Field(
        default_factory=list, description="Anchor refs the hypothesis must hit"
    )
    minimum_evidence: list[EvidenceClass] = Field(
        description="Required evidence SET (not threshold) — spec §4.3"
    )
    falsified_if: list[str] = Field(
        min_length=1,
        description="Conditions under which the hypothesis is false — must be non-empty",
    )
    tool_escalation: list[ToolEscalationStep] = Field(default_factory=list)
    state: HypothesisState = Field(default=HypothesisState.FORMING)

    @field_validator("falsified_if")
    @classmethod
    def _reject_placeholders(cls, v: list[str]) -> list[str]:
        """Checkpoint 1: reject TBD/N/A/TODO/unknown etc. — agent can't fake falsifiability."""
        for item in v:
            stripped = item.strip().lower()
            if stripped in _PLACEHOLDERS:
                raise ValueError(
                    f"falsified_if contains placeholder '{item}'; "
                    f"use a real observable condition"
                )
        return v


# ─── Case Contract ───────────────────────────────────────────────────────────

class SeedRef(BaseModel):
    """Reference to the known vulnerability seed."""

    model_config = ConfigDict(extra="forbid")

    location: str = Field(description="DB-relative source path")
    function: str = Field(description="Function containing the seed")
    line_from_db: int = Field(description="Line number from the DB (not build tree)")
    root_safety_semantic: str = Field(description="Human-readable root safety semantics")


class PositiveAnchor(BaseModel):
    """A known-positive location the hypothesis must hit (spec §3.1)."""

    model_config = ConfigDict(extra="forbid")

    function: str
    line_from_db: int
    why_anchor: str


class SafeContrastItem(BaseModel):
    """A peer-safe case with evidence backing."""

    model_config = ConfigDict(extra="forbid")

    id: str = Field(description="Stable ID, e.g. 'SAFE-01'")
    function: str = Field(description="Function containing the safe contrast")
    why_safe: str = Field(description="Why this case is safe")
    evidence_refs: list[str] = Field(
        default_factory=list, description="EvidenceRecord IDs proving safety"
    )


class SafeContrastProvided(BaseModel):
    """Safe contrasts are provided — must have ≥1 item with evidence."""

    model_config = ConfigDict(extra="forbid")

    status: Literal["provided"]
    items: list[SafeContrastItem] = Field(min_length=1)


class SafeContrastUnavailable(BaseModel):
    """Safe contrasts are unavailable — must explain why and show search evidence."""

    model_config = ConfigDict(extra="forbid")

    status: Literal["unavailable"]
    reason: str = Field(description="Why no safe contrast exists (e.g. 'no fix version found')")
    search_evidence_refs: list[str] = Field(
        min_length=1,
        description="EvidenceRecord IDs showing the search was performed",
    )


SafeContrasts = Annotated[
    Union[SafeContrastProvided, SafeContrastUnavailable],
    Field(discriminator="status"),
]


class CaseContract(BaseModel):
    """Spec §3.1 — case.yaml. Untrusted agent claim; consumed by validate.py."""

    model_config = ConfigDict(extra="forbid")

    case_id: str = Field(description="Unique case identifier")
    seed: SeedRef
    relation_to_seed: RelationToSeed = Field(default=RelationToSeed.DIRECT)
    shared_invariant: str = Field(description="The cross-case safety invariant")
    positive_anchors: list[PositiveAnchor] = Field(default_factory=list)
    safe_contrasts: SafeContrasts = Field(
        description="Must be explicitly disposed: 'provided' with items, or 'unavailable' with reason + search evidence"
    )


# ─── Candidate ────────────────────────────────────────────────────────────────

class RuntimeProvenance(BaseModel):
    """Runtime proof provenance for confirmed candidates (spec §10.4).

    Lives on the Candidate, not on individual EvidenceRecords — it's a
    case-level property: source revision + environment + replay artifact.
    """

    model_config = ConfigDict(extra="forbid")

    source_revision: str = Field(description="Git commit hash of the analyzed code")
    environment: str = Field(description="Runtime environment description")
    replay_artifact_ref: str = Field(description="EvidenceRecord ID of the replay artifact")


class Candidate(BaseModel):
    """A variant candidate with evidence references (spec §8.2).

    evidence_profile is NOT a field — it is derived from evidence_refs by
    validate.py. Agent writes evidence_refs (references to real EvidenceRecords),
    not evidence_profile (which could be faked as [L5]).
    extra="forbid" rejects evidence_profile, highest_level, confidence_score.
    """

    model_config = ConfigDict(extra="forbid")

    candidate_id: str = Field(description="Stable candidate ID, e.g. 'C-001'")
    hypothesis_ref: str = Field(description="Hypothesis ID this candidate belongs to")
    location: str = Field(description="Code location")
    evidence_refs: list[str] = Field(
        description="EvidenceRecord IDs backing this candidate — profile is DERIVED from these"
    )
    state: CandidateState = Field(default=CandidateState.EXPLORATORY)
    semantic_bridge: SemanticBridgeStatus = Field(
        default=SemanticBridgeStatus.ABSENT,
        description="proven/partial/absent/not_required; not_required requires relation_to_seed=direct",
    )
    runtime_provenance: RuntimeProvenance | None = Field(
        default=None,
        description="Required for state=confirmed (source revision + environment + replay artifact)",
    )
    fallback_reason: str | None = Field(default=None, description="If degraded, why")
    limitations: str | None = Field(default=None, description="Coverage boundaries")
