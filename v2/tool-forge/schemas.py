"""FORGE schemas — the only code that enforces structural invariants.

Schemas constrain artifact shape, tool-probe/disposition coverage, mechanism bindings,
identifiers, references, paths, state declarations, and review-ledger arithmetic. They
never decide whether a probe, query, path, guard, access boundary, severity, AMP proof,
or closure claim is semantically correct; those remain Key B responsibilities in
SKILL.md and references/.
"""
from __future__ import annotations

from enum import Enum
from pathlib import PurePosixPath, PureWindowsPath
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


class CapabilityStatus(str, Enum):
    PLANNED = "planned"
    RUNNING = "running"
    ANSWERED = "answered"
    FALLBACK_ANSWERED = "fallback_answered"
    NOT_APPLICABLE = "not_applicable"
    BLOCKED = "blocked"


class ToolName(str, Enum):
    RG = "rg"
    SOURCE_REVIEW = "source-review"
    CODEQL = "codeql"
    CODEBADGER = "codebadger"
    RUNTIME = "runtime"


class ToolAvailability(str, Enum):
    AVAILABLE = "available"
    LIMITED = "limited"
    UNAVAILABLE = "unavailable"


class ToolDecision(str, Enum):
    USE = "use"
    NOT_APPLICABLE = "not_applicable"
    UNAVAILABLE = "unavailable"


class CoverageStatus(str, Enum):
    PLANNED = "planned"
    COVERED = "covered"
    PARTIAL = "partial"
    ABSENT = "absent"
    UNAVAILABLE = "unavailable"
    NOT_APPLICABLE = "not_applicable"


class ToolTrigger(str, Enum):
    BASELINE_RECALL = "baseline_recall"
    SEED_SEMANTIC_REVIEW = "seed_semantic_review"
    REPRODUCIBLE_STRUCTURE = "reproducible_structure"
    CODEQL_COVERAGE_GAP = "codeql_coverage_gap"
    CROSS_MODULE_PATH = "cross_module_path"
    CROSS_REPOSITORY_PATH = "cross_repository_path"
    UNRESOLVED_CALLS = "unresolved_calls"
    REVERSE_CALLER_LOOKUP = "reverse_caller_lookup"
    NEGATIVE_CALL_SIGNAL = "negative_call_signal"
    UNKNOWN_FAMILY_EXPLORATION = "unknown_family_exploration"
    RUNTIME_CONFIRMATION = "runtime_confirmation"


class CapabilityMechanism(str, Enum):
    TEXT_RECALL = "text_recall"
    SEMANTIC_REVIEW = "semantic_review"
    STRUCTURAL_INVENTORY = "structural_inventory"
    STRUCTURAL_RELATION = "structural_relation"
    RUNTIME_EFFECT = "runtime_effect"


class CapabilityScope(str, Enum):
    LOCAL = "local"
    CROSS_FUNCTION = "cross_function"
    CROSS_MODULE = "cross_module"
    CROSS_REPOSITORY = "cross_repository"


class ReviewDisposition(str, Enum):
    CANDIDATE = "candidate"
    SAFE = "safe"
    NOT_APPLICABLE = "not_applicable"
    DUPLICATE = "duplicate"
    OUT_OF_SCOPE = "out_of_scope"
    BLOCKED = "blocked"


# ─── Shared sub-models ───────────────────────────────────────────────────────

class ArtifactRef(BaseModel):
    """Reference to a file artifact with integrity hash."""

    model_config = ConfigDict(extra="forbid")

    path: str = Field(min_length=1, description="Hunt-root-relative artifact path")
    sha256: str = Field(
        pattern=r"^[0-9a-fA-F]{64}$",
        description="Full 64-hex SHA-256 hash of the file",
    )

    @field_validator("path")
    @classmethod
    def _require_safe_relative_path(cls, v: str) -> str:
        normalized = v.replace("\\", "/")
        posix = PurePosixPath(normalized)
        windows = PureWindowsPath(v)
        if posix.is_absolute() or windows.is_absolute() or ".." in posix.parts:
            raise ValueError("artifact path must be relative to the hunt root and may not contain '..'")
        return normalized


class ToolEscalationStep(BaseModel):
    """One step in the tool_escalation ladder."""

    model_config = ConfigDict(extra="forbid")

    stage: str = Field(description="e.g. 'recall', 'structure', 'relation', 'runtime'")
    tools: list[str] = Field(description="Tool names for this stage")
    only_if: str | None = Field(default=None, description="Gate condition")


class ToolDisposition(BaseModel):
    """Observed tool state plus the explicit routing decision made from it."""

    model_config = ConfigDict(extra="forbid")

    tool: ToolName
    availability: ToolAvailability
    probe_summary: str = Field(min_length=1)
    probe_artifact: ArtifactRef
    observed_capabilities: list[str] = Field(default_factory=list)
    limitations: list[str] = Field(default_factory=list)
    decision: ToolDecision
    activation_triggers: list[ToolTrigger] = Field(default_factory=list)
    capability_refs: list[str] = Field(default_factory=list)
    search_refs: list[str] = Field(default_factory=list)
    reason: str | None = None
    fallback: str | None = None

    @model_validator(mode="after")
    def _check_probe_and_decision(self) -> "ToolDisposition":
        if self.availability in (ToolAvailability.AVAILABLE, ToolAvailability.LIMITED):
            if not self.observed_capabilities:
                raise ValueError(
                    f"availability={self.availability.value} requires observed_capabilities"
                )
        if self.availability in (ToolAvailability.LIMITED, ToolAvailability.UNAVAILABLE):
            if not self.limitations:
                raise ValueError(
                    f"availability={self.availability.value} requires limitations"
                )
        if self.availability == ToolAvailability.UNAVAILABLE:
            if self.decision != ToolDecision.UNAVAILABLE:
                raise ValueError("availability=unavailable requires decision=unavailable")

        if self.decision == ToolDecision.USE:
            if self.availability == ToolAvailability.UNAVAILABLE:
                raise ValueError("decision=use requires an available or limited tool")
            if not self.activation_triggers:
                raise ValueError("decision=use requires activation_triggers")
            if not self.capability_refs:
                raise ValueError("decision=use requires capability_refs")
        elif self.decision == ToolDecision.NOT_APPLICABLE:
            if not self.reason:
                raise ValueError("decision=not_applicable requires reason")
            if self.capability_refs or self.search_refs:
                raise ValueError(
                    "decision=not_applicable may not declare capability_refs or search_refs"
                )
            if self.activation_triggers:
                raise ValueError(
                    "decision=not_applicable may not declare activation_triggers"
                )
        elif self.decision == ToolDecision.UNAVAILABLE:
            if self.availability != ToolAvailability.UNAVAILABLE:
                raise ValueError("decision=unavailable requires availability=unavailable")
            if not self.reason or not self.fallback:
                raise ValueError("decision=unavailable requires reason and fallback")
            if self.search_refs:
                raise ValueError("decision=unavailable may not declare search_refs")
        return self


class ScopeContract(BaseModel):
    """Declared hunt/delivery scope; content truth remains a Key B question."""

    model_config = ConfigDict(extra="forbid")

    authorized_roots: list[str] = Field(min_length=1)
    in_scope_modules: list[str] = Field(min_length=1)
    exclusions: list[str] = Field(default_factory=list)
    delivery_scope: list[str] = Field(min_length=1)


class StructuralCoverageRecord(BaseModel):
    """Declared per-module structural coverage backed by actual probe artifacts."""

    model_config = ConfigDict(extra="forbid")

    module: str = Field(min_length=1)
    targets: list[str] = Field(min_length=1)
    codeql_status: CoverageStatus
    codeql_probe_artifact: ArtifactRef
    codeql_limitations: list[str] = Field(default_factory=list)
    codebadger_status: CoverageStatus
    codebadger_probe_artifact: ArtifactRef
    codebadger_limitations: list[str] = Field(default_factory=list)

    @model_validator(mode="after")
    def _require_bounded_status_details(self) -> "StructuralCoverageRecord":
        bounded = {
            CoverageStatus.PARTIAL,
            CoverageStatus.ABSENT,
            CoverageStatus.UNAVAILABLE,
            CoverageStatus.NOT_APPLICABLE,
        }
        if self.codeql_status in bounded and not self.codeql_limitations:
            raise ValueError(
                f"codeql_status={self.codeql_status.value} requires codeql_limitations"
            )
        if self.codebadger_status in bounded and not self.codebadger_limitations:
            raise ValueError(
                f"codebadger_status={self.codebadger_status.value} "
                "requires codebadger_limitations"
            )
        return self


class CapabilityRecord(BaseModel):
    """One registered security question and its declared completion state."""

    model_config = ConfigDict(extra="forbid")

    capability_id: str = Field(min_length=1)
    question: str = Field(min_length=1)
    relation_scope: CapabilityScope
    primary_tool: ToolName
    supporting_tools: list[ToolName] = Field(default_factory=list)
    required_mechanisms: list[CapabilityMechanism] = Field(min_length=1)
    mechanism_bindings: dict[CapabilityMechanism, ToolName]
    mechanism_evidence: dict[CapabilityMechanism, list[str]] = Field(default_factory=dict)
    handoff_artifacts: list[str] = Field(default_factory=list)
    independent_check: str = Field(min_length=1)
    status: CapabilityStatus = Field(default=CapabilityStatus.PLANNED)
    completion_evidence: list[str] = Field(default_factory=list)
    reason: str | None = None
    limitation: str | None = None

    @model_validator(mode="after")
    def _check_completion_declaration(self) -> "CapabilityRecord":
        if len(self.supporting_tools) != len(set(self.supporting_tools)):
            raise ValueError("supporting_tools must be unique")
        if self.primary_tool in self.supporting_tools:
            raise ValueError("primary_tool may not be repeated in supporting_tools")
        if len(self.required_mechanisms) != len(set(self.required_mechanisms)):
            raise ValueError("required_mechanisms must be unique")
        required = set(self.required_mechanisms)
        bound = set(self.mechanism_bindings)
        if required != bound:
            raise ValueError(
                "mechanism_bindings keys must exactly match required_mechanisms"
            )
        unexpected_evidence = set(self.mechanism_evidence) - required
        if unexpected_evidence:
            raise ValueError(
                "mechanism_evidence contains undeclared mechanisms: "
                f"{sorted(item.value for item in unexpected_evidence)}"
            )
        if any(not refs for refs in self.mechanism_evidence.values()):
            raise ValueError("mechanism_evidence entries may not be empty")
        assigned_tools = {self.primary_tool, *self.supporting_tools}
        unassigned = sorted({tool.value for tool in self.mechanism_bindings.values()} - {
            tool.value for tool in assigned_tools
        })
        if unassigned:
            raise ValueError(
                f"mechanism_bindings use tools not assigned to the capability: {unassigned}"
            )
        if self.status in (CapabilityStatus.ANSWERED, CapabilityStatus.FALLBACK_ANSWERED):
            if not self.completion_evidence:
                raise ValueError(f"status={self.status.value} requires completion_evidence")
        mechanism_refs = {
            ref for refs in self.mechanism_evidence.values() for ref in refs
        }
        if not mechanism_refs.issubset(set(self.completion_evidence)):
            raise ValueError(
                "mechanism_evidence refs must be included in completion_evidence"
            )
        if self.status == CapabilityStatus.ANSWERED:
            if set(self.mechanism_evidence) != required:
                raise ValueError(
                    "status=answered requires evidence for every required mechanism"
                )
        if self.status == CapabilityStatus.FALLBACK_ANSWERED and not self.limitation:
            raise ValueError("status=fallback_answered requires limitation")
        if self.status in (CapabilityStatus.NOT_APPLICABLE, CapabilityStatus.BLOCKED):
            if not self.reason:
                raise ValueError(f"status={self.status.value} requires reason")
        return self


class ReviewLedgerEntry(BaseModel):
    """One normalized search result or closure-introduced audit unit."""

    model_config = ConfigDict(extra="allow")

    item_id: str = Field(min_length=1)
    disposition: ReviewDisposition
    reason: str = Field(min_length=1)


class SearchRecord(BaseModel):
    """Mechanical completion facts for one result set and its closure ledger."""

    model_config = ConfigDict(extra="forbid")

    search_id: str = Field(min_length=1)
    capability_ref: str = Field(min_length=1)
    tool: ToolName
    scope: str = Field(min_length=1)
    raw_artifact: ArtifactRef
    review_ledger: ArtifactRef
    enumerated_count: int = Field(ge=0)
    reviewed_count: int = Field(ge=0)
    dispositions: dict[ReviewDisposition, int] = Field(default_factory=dict)
    pending_count: int = Field(ge=0)
    fixed_point: bool = False

    @field_validator("dispositions")
    @classmethod
    def _reject_negative_dispositions(
        cls, v: dict[ReviewDisposition, int]
    ) -> dict[ReviewDisposition, int]:
        if any(count < 0 for count in v.values()):
            raise ValueError("disposition counts must be non-negative")
        return v

    @model_validator(mode="after")
    def _check_count_arithmetic(self) -> "SearchRecord":
        if self.reviewed_count + self.pending_count != self.enumerated_count:
            raise ValueError("reviewed_count + pending_count must equal enumerated_count")
        if sum(self.dispositions.values()) != self.reviewed_count:
            raise ValueError("disposition counts must sum to reviewed_count")
        blocked = self.dispositions.get(ReviewDisposition.BLOCKED, 0)
        if self.fixed_point and (
            self.pending_count != 0
            or self.reviewed_count != self.enumerated_count
            or blocked != 0
        ):
            raise ValueError(
                "fixed_point=true requires full review, pending_count=0, and blocked=0"
            )
        return self


class SearchRegistry(BaseModel):
    """runs/search-registry.yaml; shape and arithmetic only, not semantic coverage."""

    model_config = ConfigDict(extra="forbid")

    scope: ScopeContract
    tool_dispositions: list[ToolDisposition] = Field(min_length=1)
    structural_coverage: list[StructuralCoverageRecord] = Field(min_length=1)
    capabilities: list[CapabilityRecord] = Field(min_length=1)
    searches: list[SearchRecord] = Field(min_length=1)

    @model_validator(mode="after")
    def _check_unique_ids_and_refs(self) -> "SearchRegistry":
        disposition_tools = [item.tool for item in self.tool_dispositions]
        if len(disposition_tools) != len(set(disposition_tools)):
            raise ValueError("duplicate tool in tool_dispositions")
        expected_tools = set(ToolName)
        present_tools = set(disposition_tools)
        if present_tools != expected_tools:
            missing = sorted(item.value for item in expected_tools - present_tools)
            raise ValueError(f"tool_dispositions must cover every FORGE tool; missing={missing}")

        coverage_modules = [item.module for item in self.structural_coverage]
        if len(coverage_modules) != len(set(coverage_modules)):
            raise ValueError("duplicate module in structural_coverage")
        expected_modules = set(self.scope.in_scope_modules)
        present_modules = set(coverage_modules)
        if present_modules != expected_modules:
            missing = sorted(expected_modules - present_modules)
            extra = sorted(present_modules - expected_modules)
            raise ValueError(
                "structural_coverage modules must exactly match in_scope_modules; "
                f"missing={missing}, extra={extra}"
            )

        capability_ids = [item.capability_id for item in self.capabilities]
        if len(capability_ids) != len(set(capability_ids)):
            raise ValueError("duplicate capability_id in search registry")
        search_ids = [item.search_id for item in self.searches]
        if len(search_ids) != len(set(search_ids)):
            raise ValueError("duplicate search_id in search registry")
        known = set(capability_ids)
        missing = sorted({item.capability_ref for item in self.searches} - known)
        if missing:
            raise ValueError(f"search capability_ref not found: {missing}")

        known_searches = {item.search_id for item in self.searches}
        dispositions_by_tool = {item.tool: item for item in self.tool_dispositions}

        codebadger = dispositions_by_tool[ToolName.CODEBADGER]
        codeql_gap_statuses = {
            CoverageStatus.PARTIAL,
            CoverageStatus.ABSENT,
            CoverageStatus.UNAVAILABLE,
        }
        if any(
            item.codeql_status in codeql_gap_statuses
            for item in self.structural_coverage
        ):
            if codebadger.decision == ToolDecision.NOT_APPLICABLE:
                raise ValueError(
                    "CodeQL coverage gap requires codebadger decision=use or unavailable"
                )
            if ToolTrigger.CODEQL_COVERAGE_GAP not in codebadger.activation_triggers:
                raise ValueError(
                    "CodeQL coverage gap requires codebadger activation trigger "
                    "codeql_coverage_gap"
                )

        cross_relation_capabilities = {
            capability.capability_id
            for capability in self.capabilities
            if CapabilityMechanism.STRUCTURAL_RELATION
            in capability.required_mechanisms
            and capability.relation_scope
            in (CapabilityScope.CROSS_MODULE, CapabilityScope.CROSS_REPOSITORY)
        }
        if cross_relation_capabilities:
            if codebadger.decision == ToolDecision.NOT_APPLICABLE:
                raise ValueError(
                    "cross-module/repository structural relation requires "
                    "codebadger decision=use or unavailable"
                )
            required_trigger = (
                ToolTrigger.CROSS_REPOSITORY_PATH
                if any(
                    capability.capability_id in cross_relation_capabilities
                    and capability.relation_scope == CapabilityScope.CROSS_REPOSITORY
                    for capability in self.capabilities
                )
                else ToolTrigger.CROSS_MODULE_PATH
            )
            if required_trigger not in codebadger.activation_triggers:
                raise ValueError(
                    "cross-module/repository structural relation requires codebadger "
                    f"activation trigger {required_trigger.value}"
                )
            if not cross_relation_capabilities.issubset(
                set(codebadger.capability_refs)
            ):
                raise ValueError(
                    "codebadger capability_refs must include every cross-module/"
                    "repository structural-relation capability"
                )

        for disposition in self.tool_dispositions:
            missing_capabilities = sorted(set(disposition.capability_refs) - known)
            if missing_capabilities:
                raise ValueError(
                    f"tool {disposition.tool.value} capability_refs not found: "
                    f"{missing_capabilities}"
                )
            missing_searches = sorted(set(disposition.search_refs) - known_searches)
            if missing_searches:
                raise ValueError(
                    f"tool {disposition.tool.value} search_refs not found: {missing_searches}"
                )

            if disposition.decision == ToolDecision.USE:
                assigned_capabilities = {
                    capability.capability_id
                    for capability in self.capabilities
                    if disposition.tool
                    in {capability.primary_tool, *capability.supporting_tools}
                }
                if set(disposition.capability_refs) != assigned_capabilities:
                    raise ValueError(
                        f"tool {disposition.tool.value} capability_refs must exactly match "
                        "capabilities assigning that tool"
                    )
                assigned_searches = {
                    search.search_id
                    for search in self.searches
                    if search.tool == disposition.tool
                }
                if set(disposition.search_refs) != assigned_searches:
                    raise ValueError(
                        f"tool {disposition.tool.value} search_refs must exactly match "
                        "searches executed by that tool"
                    )

        for capability in self.capabilities:
            for tool in {capability.primary_tool, *capability.supporting_tools}:
                if dispositions_by_tool[tool].decision != ToolDecision.USE:
                    raise ValueError(
                        f"capability {capability.capability_id} assigns tool {tool.value} "
                        "without decision=use"
                    )
        for search in self.searches:
            if dispositions_by_tool[search.tool].decision != ToolDecision.USE:
                raise ValueError(
                    f"search {search.search_id} uses tool {search.tool.value} "
                    "without decision=use"
                )
        return self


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

    record_id: str = Field(min_length=1, description="Stable ID, e.g. 'EV-H1-R3-001'")
    evidence_class: EvidenceClass = Field(description="How this evidence was produced (L0–L5)")
    tool: str = Field(min_length=1, description="Tool that produced this, e.g. 'rg', 'codeql'")
    claim_ref: str = Field(min_length=1, description="Hypothesis ID this evidence supports")
    fact_kind: str = Field(min_length=1, description="Nature of the fact, e.g. 'text_match', 'ast_identity'")
    location: str = Field(min_length=1, description="Code location, e.g. 'src/seed.c:42'")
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

    id: str = Field(min_length=1, description="Hypothesis ID, e.g. 'H1'")
    claim: str = Field(min_length=1, description="The falsifiable claim")
    relation_to_seed: RelationToSeed = Field(
        default=RelationToSeed.DIRECT,
        description="direct=seed itself; derived=shared invariant diff function; exploratory=structurally similar only",
    )
    shared_invariant: str = Field(min_length=1, description="Cross-case safety invariant")
    positive_anchors: list[str] = Field(
        default_factory=list, description="Anchor refs the hypothesis must hit"
    )
    minimum_evidence: list[EvidenceClass] = Field(
        min_length=1,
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

    location: str = Field(min_length=1, description="DB-relative source path")
    function: str = Field(min_length=1, description="Function containing the seed")
    line_from_db: int = Field(ge=1, description="Line number from the DB (not build tree)")
    root_safety_semantic: str = Field(min_length=1, description="Human-readable root safety semantics")


class PositiveAnchor(BaseModel):
    """A known-positive location the hypothesis must hit (spec §3.1)."""

    model_config = ConfigDict(extra="forbid")

    function: str = Field(min_length=1)
    line_from_db: int = Field(ge=1)
    why_anchor: str = Field(min_length=1)


class SafeContrastItem(BaseModel):
    """A peer-safe case with evidence backing."""

    model_config = ConfigDict(extra="forbid")

    id: str = Field(min_length=1, description="Stable ID, e.g. 'SAFE-01'")
    function: str = Field(min_length=1, description="Function containing the safe contrast")
    why_safe: str = Field(min_length=1, description="Why this case is safe")
    evidence_refs: list[str] = Field(
        min_length=1, description="EvidenceRecord IDs proving safety"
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
    reason: str = Field(min_length=1, description="Why no safe contrast exists (e.g. 'no fix version found')")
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

    case_id: str = Field(min_length=1, description="Unique case identifier")
    seed: SeedRef
    relation_to_seed: RelationToSeed = Field(default=RelationToSeed.DIRECT)
    shared_invariant: str = Field(min_length=1, description="The cross-case safety invariant")
    positive_anchors: list[PositiveAnchor] = Field(min_length=1)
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

    source_revision: str = Field(min_length=1, description="Git commit hash of the analyzed code")
    environment: str = Field(min_length=1, description="Runtime environment description")
    replay_artifact_ref: str = Field(min_length=1, description="EvidenceRecord ID of the replay artifact")


class Candidate(BaseModel):
    """A variant candidate with evidence references (spec §8.2).

    evidence_profile is NOT a field — it is derived from evidence_refs by
    validate.py. Agent writes evidence_refs (references to real EvidenceRecords),
    not evidence_profile (which could be faked as [L5]).
    extra="forbid" rejects evidence_profile, highest_level, confidence_score.
    """

    model_config = ConfigDict(extra="forbid")

    candidate_id: str = Field(min_length=1, description="Stable candidate ID, e.g. 'C-001'")
    hypothesis_ref: str = Field(min_length=1, description="Hypothesis ID this candidate belongs to")
    location: str = Field(min_length=1, description="Code location")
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
