"""FORGE validator — proves the agent hasn't submitted a structurally impossible state.

Checks (all declarative, on the OUTPUT, not the process):
1. Reference integrity — every evidence_ref resolves to an existing EvidenceRecord
2. Artifact integrity — artifact files exist and SHA-256 matches
3. Semantic bridge — not_required requires relation_to_seed=direct
4. Safe contrast disposal — provided items have evidence_refs; unavailable has search evidence
5. State ceiling — declared state does not exceed mechanical evidence ceiling

What validate.py does NOT check (left to Key B / markdown guidance):
- Whether the hypothesis is truly falsifiable
- Whether the EvidenceRecord is correctly classified
- Whether the query implements the literal claim
- Whether the guard is truly effective
- Whether runtime phenomenon constitutes a security consequence
"""
from __future__ import annotations

import hashlib
import json
import sys
from dataclasses import dataclass, field
from pathlib import Path

import yaml
from pydantic import ValidationError

from schemas import (
    Candidate,
    CandidateState,
    CaseContract,
    EvidenceClass,
    EvidenceRecord,
    Hypothesis,
    RelationToSeed,
    SafeContrastProvided,
    SafeContrastUnavailable,
    SemanticBridgeStatus,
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
    return yaml.safe_load(path.read_text())


def load_evidence(hunt_dir: Path) -> dict[str, EvidenceRecord]:
    """Load all EvidenceRecords from raw-evidence/*.jsonl → {record_id: EvidenceRecord}."""
    evidence: dict[str, EvidenceRecord] = {}
    evidence_dir = hunt_dir / "raw-evidence"
    if not evidence_dir.is_dir():
        return evidence
    for jsonl in sorted(evidence_dir.glob("*.jsonl")):
        for line in jsonl.read_text().strip().split("\n"):
            if not line.strip():
                continue
            data = json.loads(line)
            rec = EvidenceRecord(**data)
            evidence[rec.record_id] = rec
    return evidence


def load_case(hunt_dir: Path) -> CaseContract | None:
    path = hunt_dir / "case.yaml"
    if not path.exists():
        return None
    return CaseContract(**_load_yaml(path))


def load_hypotheses(hunt_dir: Path) -> dict[str, Hypothesis]:
    hyps: dict[str, Hypothesis] = {}
    hyp_dir = hunt_dir / "hypotheses"
    if not hyp_dir.is_dir():
        return hyps
    for f in sorted(hyp_dir.glob("hypothesis-*.yaml")):
        h = Hypothesis(**_load_yaml(f))
        hyps[h.id] = h
    return hyps


def load_candidates(hunt_dir: Path) -> list[Candidate]:
    candidates: list[Candidate] = []
    cand_dir = hunt_dir / "candidates"
    if not cand_dir.is_dir():
        return candidates
    for f in sorted(cand_dir.glob("candidate-*.yaml")):
        c = Candidate(**_load_yaml(f))
        candidates.append(c)
    return candidates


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
    """Checkpoint 2: every evidence_ref must resolve to an existing EvidenceRecord."""
    for ref in candidate.evidence_refs:
        if ref not in evidence:
            result.add("error", candidate.candidate_id,
                       f"evidence_ref '{ref}' not found in raw-evidence/*.jsonl")


def check_artifact_integrity(
    candidate: Candidate,
    evidence: dict[str, EvidenceRecord],
    hunt_dir: Path,
    result: ValidationResult,
) -> None:
    """Checkpoint 2 extension: artifact files must exist and hash must match."""
    for ref in candidate.evidence_refs:
        ev = evidence.get(ref)
        if ev is None or ev.artifact is None:
            continue
        artifact_path = hunt_dir / ev.artifact.path
        if not artifact_path.exists():
            result.add("error", candidate.candidate_id,
                       f"artifact '{ev.artifact.path}' (evidence {ref}) does not exist")
            continue
        actual_hash = _sha256(artifact_path)
        if actual_hash != ev.artifact.sha256:
            result.add("error", candidate.candidate_id,
                       f"artifact '{ev.artifact.path}' hash mismatch: expected {ev.artifact.sha256[:12]}..., got {actual_hash[:12]}...")


def check_semantic_bridge(
    candidate: Candidate,
    hypothesis: Hypothesis | None,
    result: ValidationResult,
) -> None:
    """Checkpoint 3: semantic_bridge=not_required requires relation_to_seed=direct."""
    if candidate.semantic_bridge == SemanticBridgeStatus.NOT_REQUIRED:
        if hypothesis is None:
            result.add("error", candidate.candidate_id,
                       "semantic_bridge=not_required but hypothesis not found")
        elif hypothesis.relation_to_seed != RelationToSeed.DIRECT:
            result.add("error", candidate.candidate_id,
                       f"semantic_bridge=not_required requires relation_to_seed=direct, "
                       f"but hypothesis has {hypothesis.relation_to_seed.value}")


def check_safe_contrasts(
    case: CaseContract | None,
    evidence: dict[str, EvidenceRecord],
    result: ValidationResult,
) -> None:
    """Checkpoint 4: safe_contrasts must be explicitly disposed with valid evidence refs."""
    if case is None:
        result.add("warning", "case.yaml", "case.yaml not found — safe_contrasts check skipped")
        return

    sc = case.safe_contrasts
    if isinstance(sc, SafeContrastProvided):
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


# ─── Main entry point ─────────────────────────────────────────────────────────

def validate_hunt(hunt_dir: Path) -> ValidationResult:
    """Run all checks on a hunt directory. Returns ValidationResult with all issues."""
    result = ValidationResult()

    # Load all artifacts
    evidence = load_evidence(hunt_dir)
    case = load_case(hunt_dir)
    hypotheses = load_hypotheses(hunt_dir)
    candidates = load_candidates(hunt_dir)

    # Check safe_contrasts (case-level)
    check_safe_contrasts(case, evidence, result)

    # Check each candidate
    for candidate in candidates:
        hypothesis = hypotheses.get(candidate.hypothesis_ref)

        if hypothesis is None:
            result.add("error", candidate.candidate_id,
                       f"hypothesis '{candidate.hypothesis_ref}' not found in hypotheses/")

        check_reference_integrity(candidate, evidence, result)
        check_artifact_integrity(candidate, evidence, hunt_dir, result)
        check_semantic_bridge(candidate, hypothesis, result)
        check_state_ceiling(candidate, evidence, hypothesis, result)

    return result


def main() -> None:
    import argparse
    parser = argparse.ArgumentParser(description="Validate a FORGE hunt directory")
    parser.add_argument("hunt_dir", type=Path, help="Hunt workspace directory")
    args = parser.parse_args()

    result = validate_hunt(args.hunt_dir)

    if result.passed:
        print(f"✅ All checks passed ({len(result.issues)} warnings)")
        for issue in result.issues:
            print(f"  ⚠️  {issue.source}: {issue.message}")
        sys.exit(0)
    else:
        print(f"❌ {len(result.errors)} error(s), {len(result.issues) - len(result.errors)} warning(s):")
        for issue in result.issues:
            prefix = "❌" if issue.severity == "error" else "⚠️"
            print(f"  {prefix} {issue.source}: {issue.message}")
        sys.exit(1)


if __name__ == "__main__":
    main()
