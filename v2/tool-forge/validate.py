"""FORGE validator — proves the agent hasn't submitted a structurally impossible state.

Checks (all declarative, on the OUTPUT, not the process):
1. Required artifacts and unique IDs
2. Tool reconnaissance — all FORGE tool families have probes and explicit dispositions
3. Capability mechanisms and tool/capability/search reference closure
4. Reference ownership — evidence/hypothesis/candidate refs close correctly
5. Artifact integrity — safe relative paths, existence, and SHA-256 for every artifact
6. Search-registry and review-ledger arithmetic
7. Semantic bridge and bounded-coverage minimum structure
8. Safe contrast disposal
9. Candidate/hypothesis state ceilings and runtime replay closure

What validate.py does NOT check (left to Key B / markdown guidance):
- Whether the hypothesis is truly falsifiable
- Whether the EvidenceRecord is correctly classified
- Whether the query implements the literal claim
- Whether the guard is truly effective
- Whether the declared scope/fixed point is semantically complete
- Whether a probe tested the right capability or a tool was routed correctly
- Whether mechanism evidence truly satisfies the declared mechanism
- Whether an access boundary or AMP path proof is correct
- Whether runtime phenomenon constitutes a security consequence
"""
from __future__ import annotations

import hashlib
import json
import sys
from collections import Counter
from dataclasses import dataclass, field
from pathlib import Path

import yaml
from pydantic import ValidationError

from schemas import (
    ArtifactRef,
    Candidate,
    CandidateState,
    CapabilityStatus,
    CaseContract,
    CoverageStatus,
    EvidenceClass,
    EvidenceRecord,
    Hypothesis,
    HypothesisState,
    RelationToSeed,
    ReviewDisposition,
    ReviewLedgerEntry,
    SafeContrastProvided,
    SafeContrastUnavailable,
    SearchRecord,
    SearchRegistry,
    SemanticBridgeStatus,
    ToolDecision,
)

# ─── State ordering for cumulative ceiling ────────────────────────────────────

_STATE_ORDER = {
    CandidateState.EXPLORATORY: 0,
    CandidateState.STATIC_CANDIDATE: 1,
    CandidateState.SECURITY_RELEVANT: 2,
    CandidateState.CONFIRMED: 3,
}


@dataclass
class ValidationIssue:
    """A single validation failure — collected, not raised, so all issues are reported at once."""

    severity: str  # "error" | "warning"
    source: str  # file path or candidate ID
    message: str


@dataclass
class ValidationResult:
    issues: list[ValidationIssue] = field(default_factory=list)

    @property
    def errors(self) -> list[ValidationIssue]:
        return [i for i in self.issues if i.severity == "error"]

    @property
    def passed(self) -> bool:
        return len(self.errors) == 0

    def add(self, severity: str, source: str, message: str) -> None:
        self.issues.append(ValidationIssue(severity=severity, source=source, message=message))


# ─── Loaders ──────────────────────────────────────────────────────────────────

def _load_yaml(path: Path) -> dict:
    return yaml.safe_load(path.read_text(encoding="utf-8"))


def load_evidence(hunt_dir: Path, result: ValidationResult) -> dict[str, EvidenceRecord]:
    """Load EvidenceRecords and report malformed lines or duplicate IDs."""
    evidence: dict[str, EvidenceRecord] = {}
    evidence_dir = hunt_dir / "raw-evidence"
    if not evidence_dir.is_dir():
        return evidence
    for jsonl in sorted(evidence_dir.glob("*.jsonl")):
        try:
            evidence_lines = jsonl.read_text(encoding="utf-8").splitlines()
        except (OSError, UnicodeError) as exc:
            result.add("error", str(jsonl), f"cannot read evidence as UTF-8: {exc}")
            continue
        for line_number, line in enumerate(evidence_lines, start=1):
            if not line.strip():
                continue
            try:
                data = json.loads(line)
                rec = EvidenceRecord(**data)
            except (json.JSONDecodeError, ValidationError, TypeError) as exc:
                result.add("error", f"{jsonl}:{line_number}", f"invalid EvidenceRecord: {exc}")
                continue
            if rec.record_id in evidence:
                result.add("error", rec.record_id, "duplicate EvidenceRecord record_id")
                continue
            evidence[rec.record_id] = rec
    return evidence


def load_case(hunt_dir: Path, result: ValidationResult) -> CaseContract | None:
    path = hunt_dir / "case.yaml"
    if not path.exists():
        return None
    try:
        return CaseContract(**_load_yaml(path))
    except (OSError, yaml.YAMLError, ValidationError, TypeError) as exc:
        result.add("error", "case.yaml", f"invalid case contract: {exc}")
        return None


def load_hypotheses(hunt_dir: Path, result: ValidationResult) -> dict[str, Hypothesis]:
    hyps: dict[str, Hypothesis] = {}
    hyp_dir = hunt_dir / "hypotheses"
    if not hyp_dir.is_dir():
        return hyps
    for f in sorted(hyp_dir.glob("hypothesis-*.yaml")):
        try:
            h = Hypothesis(**_load_yaml(f))
        except (OSError, yaml.YAMLError, ValidationError, TypeError) as exc:
            result.add("error", str(f), f"invalid Hypothesis: {exc}")
            continue
        if h.id in hyps:
            result.add("error", h.id, "duplicate Hypothesis id")
            continue
        if f.name != f"hypothesis-{h.id}.yaml":
            result.add("error", h.id, f"filename must be hypothesis-{h.id}.yaml")
        hyps[h.id] = h
    return hyps


def load_candidates(hunt_dir: Path, result: ValidationResult) -> list[Candidate]:
    candidates: list[Candidate] = []
    seen: set[str] = set()
    cand_dir = hunt_dir / "candidates"
    if not cand_dir.is_dir():
        return candidates
    for f in sorted(cand_dir.glob("candidate-*.yaml")):
        try:
            c = Candidate(**_load_yaml(f))
        except (OSError, yaml.YAMLError, ValidationError, TypeError) as exc:
            result.add("error", str(f), f"invalid Candidate: {exc}")
            continue
        if c.candidate_id in seen:
            result.add("error", c.candidate_id, "duplicate Candidate candidate_id")
            continue
        seen.add(c.candidate_id)
        if f.name != f"candidate-{c.candidate_id}.yaml":
            result.add("error", c.candidate_id, f"filename must be candidate-{c.candidate_id}.yaml")
        candidates.append(c)
    return candidates


def load_search_registry(hunt_dir: Path, result: ValidationResult) -> SearchRegistry | None:
    path = hunt_dir / "runs" / "search-registry.yaml"
    if not path.exists():
        return None
    try:
        return SearchRegistry(**_load_yaml(path))
    except (OSError, yaml.YAMLError, ValidationError, TypeError) as exc:
        result.add("error", "runs/search-registry.yaml", f"invalid search registry: {exc}")
        return None


# ─── Derivation helpers ───────────────────────────────────────────────────────

def derive_profile(evidence_refs: list[str], evidence: dict[str, EvidenceRecord]) -> set[EvidenceClass]:
    """Derive evidence_profile from evidence_refs — agent cannot declare it."""
    return {evidence[eid].evidence_class for eid in evidence_refs if eid in evidence}


def get_supports(evidence_refs: list[str], evidence: dict[str, EvidenceRecord]) -> set[str]:
    """Collect all supports values from referenced evidence."""
    supports: set[str] = set()
    for eid in evidence_refs:
        if eid in evidence:
            supports.update(evidence[eid].supports)
    return supports


# ─── Checks ───────────────────────────────────────────────────────────────────

def _sha256(path: Path) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(8192), b""):
            h.update(chunk)
    return h.hexdigest()


def check_reference_integrity(
    candidate: Candidate,
    evidence: dict[str, EvidenceRecord],
    result: ValidationResult,
) -> None:
    """Every candidate evidence_ref must resolve and belong to its hypothesis."""
    for ref in candidate.evidence_refs:
        if ref not in evidence:
            result.add("error", candidate.candidate_id,
                       f"evidence_ref '{ref}' not found in raw-evidence/*.jsonl")
            continue
        if evidence[ref].claim_ref != candidate.hypothesis_ref:
            result.add(
                "error",
                candidate.candidate_id,
                f"evidence_ref '{ref}' belongs to claim_ref={evidence[ref].claim_ref}, "
                f"not hypothesis_ref={candidate.hypothesis_ref}",
            )


def _resolve_artifact_path(hunt_dir: Path, artifact: ArtifactRef) -> Path | None:
    root = hunt_dir.resolve()
    candidate = (root / artifact.path).resolve()
    try:
        candidate.relative_to(root)
    except ValueError:
        return None
    return candidate


def check_artifact_ref(
    source: str,
    artifact: ArtifactRef,
    hunt_dir: Path,
    result: ValidationResult,
) -> None:
    """Check one artifact path, existence, file type, and SHA-256."""
    artifact_path = _resolve_artifact_path(hunt_dir, artifact)
    if artifact_path is None:
        result.add("error", source, f"artifact '{artifact.path}' escapes the hunt root")
        return
    if not artifact_path.is_file():
        result.add("error", source, f"artifact '{artifact.path}' does not exist or is not a file")
        return
    actual_hash = _sha256(artifact_path)
    if actual_hash.lower() != artifact.sha256.lower():
        result.add(
            "error",
            source,
            f"artifact '{artifact.path}' hash mismatch: "
            f"expected {artifact.sha256[:12]}..., got {actual_hash[:12]}...",
        )


def check_all_artifact_integrity(
    evidence: dict[str, EvidenceRecord],
    registry: SearchRegistry | None,
    hunt_dir: Path,
    result: ValidationResult,
) -> None:
    """Validate every evidence and registry artifact, including unreferenced evidence."""
    for record_id, ev in evidence.items():
        if ev.artifact is not None:
            check_artifact_ref(record_id, ev.artifact, hunt_dir, result)
    if registry is not None:
        for disposition in registry.tool_dispositions:
            check_artifact_ref(
                f"tool:{disposition.tool.value}:probe",
                disposition.probe_artifact,
                hunt_dir,
                result,
            )
        for coverage in registry.structural_coverage:
            check_artifact_ref(
                f"coverage:{coverage.module}:codeql",
                coverage.codeql_probe_artifact,
                hunt_dir,
                result,
            )
            check_artifact_ref(
                f"coverage:{coverage.module}:codebadger",
                coverage.codebadger_probe_artifact,
                hunt_dir,
                result,
            )
        for search in registry.searches:
            check_artifact_ref(f"search:{search.search_id}:raw", search.raw_artifact, hunt_dir, result)
            check_artifact_ref(
                f"search:{search.search_id}:ledger", search.review_ledger, hunt_dir, result
            )


def check_semantic_bridge(
    candidate: Candidate,
    hypothesis: Hypothesis | None,
    evidence: dict[str, EvidenceRecord],
    result: ValidationResult,
) -> None:
    """Enforce the minimum mechanical structure for semantic bridge declarations."""
    if candidate.semantic_bridge == SemanticBridgeStatus.NOT_REQUIRED:
        if hypothesis is None:
            result.add("error", candidate.candidate_id,
                       "semantic_bridge=not_required but hypothesis not found")
        elif hypothesis.relation_to_seed != RelationToSeed.DIRECT:
            result.add("error", candidate.candidate_id,
                       f"semantic_bridge=not_required requires relation_to_seed=direct, "
                       f"but hypothesis has {hypothesis.relation_to_seed.value}")
    elif candidate.semantic_bridge == SemanticBridgeStatus.PROVEN:
        profile = derive_profile(candidate.evidence_refs, evidence)
        if EvidenceClass.L4 not in profile:
            result.add(
                "error",
                candidate.candidate_id,
                "semantic_bridge=proven requires at least one referenced L4 EvidenceRecord",
            )


def check_safe_contrasts(
    case: CaseContract | None,
    evidence: dict[str, EvidenceRecord],
    result: ValidationResult,
) -> None:
    """Checkpoint 4: safe_contrasts must be explicitly disposed with valid evidence refs."""
    if case is None:
        return

    sc = case.safe_contrasts
    if isinstance(sc, SafeContrastProvided):
        ids = [item.id for item in sc.items]
        if len(ids) != len(set(ids)):
            result.add("error", "safe_contrasts", "duplicate safe contrast id")
        for item in sc.items:
            for ref in item.evidence_refs:
                if ref not in evidence:
                    result.add("error", f"safe_contrast:{item.id}",
                               f"evidence_ref '{ref}' not found in raw-evidence")
    elif isinstance(sc, SafeContrastUnavailable):
        for ref in sc.search_evidence_refs:
            if ref not in evidence:
                result.add("error", "safe_contrasts:unavailable",
                           f"search_evidence_ref '{ref}' not found in raw-evidence")


def check_state_ceiling(
    candidate: Candidate,
    evidence: dict[str, EvidenceRecord],
    hypothesis: Hypothesis | None,
    result: ValidationResult,
) -> None:
    """Checkpoint 3: declared state must not exceed mechanical evidence ceiling.

    Declarative check on current output — does NOT verify the agent went
    through each historical state in order. Only checks self-consistency.
    """
    state_level = _STATE_ORDER[candidate.state]
    profile = derive_profile(candidate.evidence_refs, evidence)
    supports = get_supports(candidate.evidence_refs, evidence)

    bounded_refs = [
        ref for ref in candidate.evidence_refs
        if ref in evidence and evidence[ref].coverage_bounded
    ]
    if bounded_refs and not candidate.limitations:
        result.add(
            "error",
            candidate.candidate_id,
            f"coverage-bounded evidence {bounded_refs} requires candidate limitations",
        )
    if candidate.fallback_reason and not candidate.limitations:
        result.add(
            "error",
            candidate.candidate_id,
            "fallback_reason requires candidate limitations",
        )

    # Level 1: exploratory — ≥1 valid evidence ref
    if state_level >= _STATE_ORDER[CandidateState.EXPLORATORY]:
        if not candidate.evidence_refs:
            result.add("error", candidate.candidate_id,
                       f"state={candidate.state.value} requires ≥1 evidence_ref")

    # Level 2: static_candidate — missing_enforcement + semantic_bridge + safe_contrasts
    if state_level >= _STATE_ORDER[CandidateState.STATIC_CANDIDATE]:
        if "missing_enforcement" not in supports:
            result.add("error", candidate.candidate_id,
                       f"state={candidate.state.value} requires evidence supporting 'missing_enforcement'")

        if candidate.semantic_bridge not in (SemanticBridgeStatus.PROVEN, SemanticBridgeStatus.NOT_REQUIRED):
            result.add("error", candidate.candidate_id,
                       f"state={candidate.state.value} requires semantic_bridge=proven or not_required, "
                       f"got {candidate.semantic_bridge.value}")

        # not_required → relation_to_seed=direct (also checked in check_semantic_bridge,
        # but this is the state-ceiling-specific error message)
        if candidate.semantic_bridge == SemanticBridgeStatus.NOT_REQUIRED and hypothesis:
            if hypothesis.relation_to_seed != RelationToSeed.DIRECT:
                result.add("error", candidate.candidate_id,
                           f"state={candidate.state.value} with semantic_bridge=not_required "
                           f"requires relation_to_seed=direct, got {hypothesis.relation_to_seed.value}")

    # Level 3: security_relevant — attacker_influence + security_consequence
    if state_level >= _STATE_ORDER[CandidateState.SECURITY_RELEVANT]:
        if "attacker_influence" not in supports:
            result.add("error", candidate.candidate_id,
                       f"state={candidate.state.value} requires evidence supporting 'attacker_influence'")
        if "security_consequence" not in supports:
            result.add("error", candidate.candidate_id,
                       f"state={candidate.state.value} requires evidence supporting 'security_consequence'")

    # Level 4: confirmed — L5 + runtime_effect + runtime_provenance
    if state_level >= _STATE_ORDER[CandidateState.CONFIRMED]:
        if EvidenceClass.L5 not in profile:
            result.add("error", candidate.candidate_id,
                       f"state={candidate.state.value} requires L5 evidence in profile "
                       f"(derived: {sorted(c.value for c in profile)})")
        if "runtime_effect" not in supports:
            result.add("error", candidate.candidate_id,
                       f"state={candidate.state.value} requires evidence supporting 'runtime_effect'")
        if candidate.runtime_provenance is None:
            result.add("error", candidate.candidate_id,
                       f"state={candidate.state.value} requires runtime_provenance "
                       f"(source_revision + environment + replay_artifact_ref)")
        else:
            replay_ref = candidate.runtime_provenance.replay_artifact_ref
            replay = evidence.get(replay_ref)
            if replay_ref not in candidate.evidence_refs:
                result.add(
                    "error",
                    candidate.candidate_id,
                    "runtime replay_artifact_ref must be included in candidate evidence_refs",
                )
            if replay is None:
                result.add(
                    "error",
                    candidate.candidate_id,
                    f"runtime replay_artifact_ref '{replay_ref}' not found",
                )
            else:
                if replay.evidence_class != EvidenceClass.L5:
                    result.add(
                        "error",
                        candidate.candidate_id,
                        "runtime replay evidence must have evidence_class=L5",
                    )
                if "runtime_effect" not in replay.supports:
                    result.add(
                        "error",
                        candidate.candidate_id,
                        "runtime replay evidence must support runtime_effect",
                    )
                if replay.artifact is None:
                    result.add(
                        "error",
                        candidate.candidate_id,
                        "runtime replay evidence must reference a hashed artifact",
                    )


def check_required_artifacts(
    case: CaseContract | None,
    hypotheses: dict[str, Hypothesis],
    evidence: dict[str, EvidenceRecord],
    registry: SearchRegistry | None,
    result: ValidationResult,
) -> None:
    """A completed hunt cannot be structurally empty."""
    if case is None:
        result.add("error", "case.yaml", "a valid case.yaml is required")
    if not hypotheses:
        result.add("error", "hypotheses/", "at least one valid hypothesis is required")
    if not evidence:
        result.add("error", "raw-evidence/", "at least one valid EvidenceRecord is required")
    if registry is None:
        result.add("error", "runs/search-registry.yaml", "a valid search registry is required")


def check_evidence_claim_integrity(
    evidence: dict[str, EvidenceRecord],
    hypotheses: dict[str, Hypothesis],
    result: ValidationResult,
) -> None:
    for record_id, ev in evidence.items():
        if ev.claim_ref not in hypotheses:
            result.add(
                "error",
                record_id,
                f"claim_ref '{ev.claim_ref}' not found in hypotheses/",
            )


def check_hypothesis_states(
    hypotheses: dict[str, Hypothesis],
    evidence: dict[str, EvidenceRecord],
    result: ValidationResult,
) -> None:
    """Check only declared terminal state and minimum evidence-class arithmetic."""
    for hypothesis in hypotheses.values():
        if hypothesis.state == HypothesisState.FORMING:
            result.add("error", hypothesis.id, "hypothesis state=forming is not final")
        elif hypothesis.state == HypothesisState.BLOCKED:
            result.add("error", hypothesis.id, "hypothesis state=blocked means the hunt is incomplete")
        elif hypothesis.state == HypothesisState.SUPPORTED:
            available = {
                ev.evidence_class for ev in evidence.values()
                if ev.claim_ref == hypothesis.id
            }
            missing = set(hypothesis.minimum_evidence) - available
            if missing:
                result.add(
                    "error",
                    hypothesis.id,
                    "state=supported is missing minimum evidence classes: "
                    f"{sorted(item.value for item in missing)}",
                )


def _check_review_ledger(
    search: SearchRecord,
    hunt_dir: Path,
    result: ValidationResult,
) -> None:
    ledger_path = _resolve_artifact_path(hunt_dir, search.review_ledger)
    if ledger_path is None or not ledger_path.is_file():
        return  # artifact integrity reports the primary error

    entries: list[ReviewLedgerEntry] = []
    seen: set[str] = set()
    try:
        ledger_lines = ledger_path.read_text(encoding="utf-8").splitlines()
    except (OSError, UnicodeError) as exc:
        result.add(
            "error",
            f"search:{search.search_id}:ledger",
            f"cannot read review ledger as UTF-8: {exc}",
        )
        return

    for line_number, line in enumerate(ledger_lines, start=1):
        if not line.strip():
            continue
        try:
            entry = ReviewLedgerEntry(**json.loads(line))
        except (json.JSONDecodeError, ValidationError, TypeError) as exc:
            result.add(
                "error",
                f"search:{search.search_id}:ledger:{line_number}",
                f"invalid review-ledger entry: {exc}",
            )
            continue
        if entry.item_id in seen:
            result.add(
                "error",
                f"search:{search.search_id}",
                f"duplicate review-ledger item_id '{entry.item_id}'",
            )
        seen.add(entry.item_id)
        entries.append(entry)

    if len(entries) != search.reviewed_count:
        result.add(
            "error",
            f"search:{search.search_id}",
            f"ledger has {len(entries)} valid entries but reviewed_count={search.reviewed_count}",
        )

    actual = Counter(entry.disposition for entry in entries)
    expected = Counter(search.dispositions)
    for disposition in ReviewDisposition:
        if actual[disposition] != expected[disposition]:
            result.add(
                "error",
                f"search:{search.search_id}",
                f"ledger disposition {disposition.value}={actual[disposition]} "
                f"but registry declares {expected[disposition]}",
            )


def _completion_record_matches_search(
    ev: EvidenceRecord,
    search: SearchRecord,
    result: ValidationResult,
) -> None:
    raw = ev.raw
    expected = {
        "enumerated_count": search.enumerated_count,
        "reviewed_count": search.reviewed_count,
        "pending_count": search.pending_count,
        "fixed_point": search.fixed_point,
    }
    for field_name, expected_value in expected.items():
        if raw.get(field_name) != expected_value:
            result.add(
                "error",
                ev.record_id,
                f"search_review_completion {field_name} does not match registry "
                f"search_id={search.search_id}",
            )

    raw_dispositions = raw.get("dispositions")
    if not isinstance(raw_dispositions, dict):
        result.add(
            "error",
            ev.record_id,
            "search_review_completion dispositions must be an object",
        )
    else:
        allowed = {item.value for item in ReviewDisposition}
        unknown = sorted(set(raw_dispositions) - allowed)
        if unknown:
            result.add(
                "error",
                ev.record_id,
                f"search_review_completion has unknown dispositions: {unknown}",
            )
        raw_normalized = {
            item.value: raw_dispositions.get(item.value, 0)
            for item in ReviewDisposition
        }
        expected_normalized = {
            item.value: search.dispositions.get(item, 0)
            for item in ReviewDisposition
        }
        if raw_normalized != expected_normalized:
            result.add(
                "error",
                ev.record_id,
                "search_review_completion dispositions do not match registry "
                f"search_id={search.search_id}",
            )
    if ev.artifact is None:
        result.add(
            "error",
            ev.record_id,
            "search_review_completion must reference the hashed review ledger",
        )
    elif (
        ev.artifact.path != search.review_ledger.path
        or ev.artifact.sha256.lower() != search.review_ledger.sha256.lower()
    ):
        result.add(
            "error",
            ev.record_id,
            "search_review_completion artifact must equal registry review_ledger",
        )


def check_search_registry(
    registry: SearchRegistry | None,
    evidence: dict[str, EvidenceRecord],
    hunt_dir: Path,
    result: ValidationResult,
) -> None:
    if registry is None:
        return

    for disposition in registry.tool_dispositions:
        if disposition.decision == ToolDecision.USE and not disposition.search_refs:
            result.add(
                "error",
                f"tool:{disposition.tool.value}",
                "decision=use requires at least one completed search_ref",
            )

    for coverage in registry.structural_coverage:
        if coverage.codeql_status == CoverageStatus.PLANNED:
            result.add(
                "error",
                f"coverage:{coverage.module}:codeql",
                "coverage status=planned means the hunt is incomplete",
            )
        if coverage.codebadger_status == CoverageStatus.PLANNED:
            result.add(
                "error",
                f"coverage:{coverage.module}:codebadger",
                "coverage status=planned means the hunt is incomplete",
            )

    for capability in registry.capabilities:
        if capability.status in (
            CapabilityStatus.PLANNED,
            CapabilityStatus.RUNNING,
            CapabilityStatus.BLOCKED,
        ):
            result.add(
                "error",
                capability.capability_id,
                f"capability status={capability.status.value} means the hunt is incomplete",
            )
        for ref in capability.completion_evidence:
            if ref not in evidence:
                result.add(
                    "error",
                    capability.capability_id,
                    f"completion_evidence '{ref}' not found in raw-evidence",
                )

    searches_by_id = {search.search_id: search for search in registry.searches}
    completion_records: dict[str, list[EvidenceRecord]] = {
        search_id: [] for search_id in searches_by_id
    }
    for ev in evidence.values():
        if ev.fact_kind != "search_review_completion":
            continue
        search_id = ev.raw.get("search_id")
        if search_id not in searches_by_id:
            result.add(
                "error",
                ev.record_id,
                f"search_review_completion references unknown search_id '{search_id}'",
            )
            continue
        completion_records[search_id].append(ev)

    for search in registry.searches:
        if not search.fixed_point:
            result.add(
                "error",
                f"search:{search.search_id}",
                "fixed_point=false means the hunt is incomplete",
            )
        _check_review_ledger(search, hunt_dir, result)
        records = completion_records[search.search_id]
        if not records:
            result.add(
                "error",
                f"search:{search.search_id}",
                "missing search_review_completion EvidenceRecord",
            )
        elif len(records) > 1:
            result.add(
                "error",
                f"search:{search.search_id}",
                "multiple search_review_completion EvidenceRecords reference this search",
            )
        for record in records:
            _completion_record_matches_search(record, search, result)


# ─── Main entry point ─────────────────────────────────────────────────────────

def validate_hunt(hunt_dir: Path) -> ValidationResult:
    """Run all checks on a hunt directory. Returns ValidationResult with all issues."""
    result = ValidationResult()

    # Load all artifacts
    evidence = load_evidence(hunt_dir, result)
    case = load_case(hunt_dir, result)
    hypotheses = load_hypotheses(hunt_dir, result)
    candidates = load_candidates(hunt_dir, result)
    registry = load_search_registry(hunt_dir, result)

    check_required_artifacts(case, hypotheses, evidence, registry, result)
    check_evidence_claim_integrity(evidence, hypotheses, result)
    check_hypothesis_states(hypotheses, evidence, result)
    check_safe_contrasts(case, evidence, result)
    check_all_artifact_integrity(evidence, registry, hunt_dir, result)
    check_search_registry(registry, evidence, hunt_dir, result)

    # Check each candidate
    for candidate in candidates:
        hypothesis = hypotheses.get(candidate.hypothesis_ref)

        if hypothesis is None:
            result.add("error", candidate.candidate_id,
                       f"hypothesis '{candidate.hypothesis_ref}' not found in hypotheses/")

        check_reference_integrity(candidate, evidence, result)
        check_semantic_bridge(candidate, hypothesis, evidence, result)
        check_state_ceiling(candidate, evidence, hypothesis, result)

    return result


def main() -> None:
    import argparse
    parser = argparse.ArgumentParser(description="Validate a FORGE hunt directory")
    parser.add_argument("hunt_dir", type=Path, help="Hunt workspace directory")
    args = parser.parse_args()

    result = validate_hunt(args.hunt_dir)

    if result.passed:
        print(f"[OK] All checks passed ({len(result.issues)} warnings)")
        for issue in result.issues:
            print(f"  [WARNING] {issue.source}: {issue.message}")
        sys.exit(0)
    else:
        print(
            f"[FAIL] {len(result.errors)} error(s), "
            f"{len(result.issues) - len(result.errors)} warning(s):"
        )
        for issue in result.issues:
            prefix = "ERROR" if issue.severity == "error" else "WARNING"
            print(f"  {prefix} {issue.source}: {issue.message}")
        sys.exit(1)


if __name__ == "__main__":
    main()
