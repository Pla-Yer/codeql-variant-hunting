#!/usr/bin/env python3
"""Validate a CodeQL variant hunt workspace.

Checks:
  1. Required stages (P0, R0, Q0-Q5, A6) have stage-*.yaml files.
  2. Each stage YAML validates against stage-status schema.
  3. Each candidate YAML validates against candidate-evidence schema.
  4. Candidate count == A6 result_count (inventory reconciliation).
  5. Candidate IDs are unique.
  6. All artifact paths in stage YAMLs exist.
  7. Exploratory and high-confidence track artifacts exist.
  8. status=degraded stages have fallback_reason and limitations.
  9. No candidate skips evidence levels (E4b requires E2+E3).
 10. Missing evidence levels have corresponding limitations.
 11. Cross-check: candidates-with-E2 <= Q2 result_count.

Output: validation-report.yaml with {valid, errors, warnings}.
Exit code: 0 if valid, 1 if not.
"""

from __future__ import annotations

import json
import os
import sys
from pathlib import Path

try:
    import yaml
except ImportError:
    print("ERROR: PyYAML not installed. Run: pip install pyyaml", file=sys.stderr)
    sys.exit(2)

try:
    import jsonschema
except ImportError:
    print("ERROR: jsonschema not installed. Run: pip install jsonschema", file=sys.stderr)
    sys.exit(2)


SKILL_DIR = Path(__file__).resolve().parent.parent
SCHEMA_DIR = SKILL_DIR / "schemas"

REQUIRED_STAGES = ["P0", "R0", "Q0", "Q1", "Q2", "Q3", "Q4a", "Q5", "A6"]
OPTIONAL_STAGES = ["Q4b", "V7"]

EVIDENCE_ORDER = ["E0", "E1", "E2", "E3", "E4a", "E4b", "E5"]
# E4b requires E2 and E3; E5 requires E4b
DEPENDENCY_MAP = {"E4b": ["E2", "E3"], "E5": ["E4b"]}


def load_schema(name: str) -> dict:
    path = SCHEMA_DIR / name
    with open(path) as f:
        return json.load(f)


def load_yaml(path: Path) -> dict:
    with open(path) as f:
        return yaml.safe_load(f)


def find_stage_files(hunt_dir: Path) -> dict[str, dict]:
    """Load all stage-*.yaml files, keyed by stage name."""
    stages = {}
    for p in sorted(hunt_dir.glob("stage-*.yaml")):
        data = load_yaml(p)
        if data and "stage" in data:
            stages[data["stage"]] = data
    return stages


def find_candidate_files(hunt_dir: Path) -> list[dict]:
    """Load all candidate YAML files from candidates/ directory."""
    candidates = []
    cand_dir = hunt_dir / "candidates"
    if not cand_dir.exists():
        return candidates
    for p in sorted(cand_dir.glob("*.yaml")):
        # Skip template files
        if "template" in p.stem.lower() or p.name.endswith(".template.yaml"):
            continue
        data = load_yaml(p)
        if data:
            data["_file"] = str(p)
            candidates.append(data)
    return candidates


def validate_schema(data: dict, schema: dict, label: str, errors: list, warnings: list):
    try:
        jsonschema.validate(data, schema)
    except jsonschema.ValidationError as e:
        errors.append(f"{label}: schema violation — {e.message}")
    except jsonschema.SchemaError as e:
        errors.append(f"{label}: schema error — {e.message}")


def check_stage_completeness(stages: dict, errors: list, warnings: list):
    for stage in REQUIRED_STAGES:
        if stage not in stages:
            errors.append(f"Missing stage file: stage-{stage}.yaml")
    for stage in OPTIONAL_STAGES:
        if stage not in stages:
            warnings.append(f"Optional stage {stage} not present")


def check_degraded_stages(stages: dict, errors: list, warnings: list):
    for stage_name, stage_data in stages.items():
        status = stage_data.get("status")
        if status == "degraded":
            if not stage_data.get("fallback_reason"):
                errors.append(
                    f"stage-{stage_name}.yaml: status=degraded but fallback_reason is missing/empty"
                )
            if not stage_data.get("limitations"):
                errors.append(
                    f"stage-{stage_name}.yaml: status=degraded but limitations is empty"
                )


def check_artifacts_exist(stages: dict, hunt_dir: Path, errors: list, warnings: list):
    for stage_name, stage_data in stages.items():
        for artifact in stage_data.get("artifacts", []):
            artifact_path = hunt_dir / artifact
            if not artifact_path.exists():
                errors.append(
                    f"stage-{stage_name}.yaml: artifact not found: {artifact}"
                )


def check_tracks(stages: dict, hunt_dir: Path, errors: list, warnings: list):
    # Exploratory track: should have at least one query in queries/exploratory/
    expl_dir = hunt_dir / "queries" / "exploratory"
    if not expl_dir.exists() or not list(expl_dir.glob("*.ql")):
        errors.append("Exploratory track: no .ql files in queries/exploratory/")
    else:
        warnings.append(f"Exploratory track: {len(list(expl_dir.glob('*.ql')))} query file(s)")

    # High-confidence track: should have at least one query in queries/high-confidence/
    hc_dir = hunt_dir / "queries" / "high-confidence"
    if not hc_dir.exists() or not list(hc_dir.glob("*.ql")):
        errors.append("High-confidence track: no .ql files in queries/high-confidence/")
    else:
        warnings.append(f"High-confidence track: {len(list(hc_dir.glob('*.ql')))} query file(s)")


def check_candidate_uniqueness(candidates: list, errors: list, warnings: list):
    ids = [c.get("candidate_id", "?") for c in candidates]
    seen = set()
    for cid in ids:
        if cid in seen:
            errors.append(f"Duplicate candidate ID: {cid}")
        seen.add(cid)


def check_candidate_count(candidates: list, stages: dict, errors: list, warnings: list):
    a6 = stages.get("A6")
    if a6 and "result_count" in a6:
        expected = a6["result_count"]
        if not isinstance(expected, int):
            warnings.append(
                f"stage A6 result_count={expected} (timed out) — count reconciliation skipped"
            )
            return
        actual = len(candidates)
        if expected != actual:
            errors.append(
                f"Candidate count mismatch: A6 result_count={expected}, actual YAML files={actual}"
            )


def check_evidence_chain(candidates: list, errors: list, warnings: list):
    for c in candidates:
        cid = c.get("candidate_id", "?")
        chain = c.get("evidence_chain")

        # If evidence_chain is entirely absent, report one concise error
        if chain is None:
            errors.append(
                f"{cid}: missing evidence_chain (candidate uses old format; add evidence_chain with E0-E5 levels)"
            )
            continue

        limitations = {l["level"]: l["reason"] for l in c.get("evidence_limitations", [])}

        # Check dependency: E4b requires E2+E3; E5 requires E4b
        for level, deps in DEPENDENCY_MAP.items():
            if chain.get(level) is not None:
                for dep in deps:
                    if chain.get(dep) is None:
                        errors.append(
                            f"{cid}: has {level} but missing dependency {dep}"
                        )

        # Check that missing levels have limitations (except E5 and E4b which are optional)
        for level in EVIDENCE_ORDER:
            if chain.get(level) is None and level not in limitations:
                if level not in ("E5", "E4b"):
                    errors.append(
                        f"{cid}: evidence level {level} not achieved but no limitation reason recorded"
                    )


# Proof-level methods (from canonical-model.yaml confidence_taxonomy).
# IRGuards_dominance is the umbrella label; IRGuards (primary) and Dominance
# (supplementary) are accepted as the specific technique an agent may record.
PROOF_METHODS = {
    "localFlow",
    "localTaint",
    "IRGuards_dominance",
    "IRGuards",
    "Dominance",
    "path_query_actual",
}


def _is_proof_method(evidence_entry: dict | None) -> bool:
    """Check if an evidence chain entry uses a proof-level method."""
    if evidence_entry is None or not isinstance(evidence_entry, dict):
        return False
    method = evidence_entry.get("method", "")
    return method in PROOF_METHODS


def check_disposition(candidates: list, errors: list, warnings: list):
    """Check disposition consistency with evidence chain."""
    for c in candidates:
        cid = c.get("candidate_id", "?")
        disposition = c.get("disposition")
        chain = c.get("evidence_chain", {})

        if disposition is None:
            warnings.append(f"{cid}: no disposition field (recommended)")
            continue

        if disposition == "promoted":
            for level in ["E2", "E3", "E4a"]:
                if chain.get(level) is None:
                    errors.append(
                        f"{cid}: disposition=promoted but {level} not achieved"
                    )
            # E2 and E3 must be proof-level
            if not _is_proof_method(chain.get("E2")):
                errors.append(
                    f"{cid}: disposition=promoted but E2 method is not proof-level "
                    f"(got: {chain.get('E2', {}).get('method', 'none') if isinstance(chain.get('E2'), dict) else 'none'})"
                )
            if not _is_proof_method(chain.get("E3")):
                errors.append(
                    f"{cid}: disposition=promoted but E3 method is not proof-level "
                    f"(got: {chain.get('E3', {}).get('method', 'none') if isinstance(chain.get('E3'), dict) else 'none'})"
                )

        elif disposition == "supported_static":
            # E2(proof) + E3(proof) achieved, E4a not yet confirmed.
            for level in ["E2", "E3"]:
                if chain.get(level) is None:
                    errors.append(
                        f"{cid}: disposition=supported_static but {level} not achieved"
                    )
            if not _is_proof_method(chain.get("E2")):
                errors.append(
                    f"{cid}: disposition=supported_static but E2 method is not proof-level "
                    f"(got: {chain.get('E2', {}).get('method', 'none') if isinstance(chain.get('E2'), dict) else 'none'})"
                )
            if not _is_proof_method(chain.get("E3")):
                errors.append(
                    f"{cid}: disposition=supported_static but E3 method is not proof-level "
                    f"(got: {chain.get('E3', {}).get('method', 'none') if isinstance(chain.get('E3'), dict) else 'none'})"
                )
            # If E4a is also achieved, the candidate should be promoted instead.
            if chain.get("E4a") is not None:
                warnings.append(
                    f"{cid}: disposition=supported_static but E4a is achieved — "
                    "consider disposition=promoted"
                )

        elif disposition == "excluded_with_proof":
            if chain.get("E3") is None:
                errors.append(
                    f"{cid}: disposition=excluded_with_proof but E3 not achieved"
                )
            elif not _is_proof_method(chain.get("E3")):
                errors.append(
                    f"{cid}: disposition=excluded_with_proof but E3 method is not proof-level "
                    f"(got: {chain.get('E3', {}).get('method', 'none') if isinstance(chain.get('E3'), dict) else 'none'})"
                )

        elif disposition == "unsupported_by_database":
            limitations = {l["level"]: l["reason"]
                           for l in c.get("evidence_limitations", [])}
            has_capability_issue = any(
                "capability" in reason.lower() or "unsupported" in reason.lower()
                for reason in limitations.values()
            )
            if not has_capability_issue:
                warnings.append(
                    f"{cid}: disposition=unsupported_by_database but no "
                    "capability-related limitation recorded"
                )


def check_confidence_taxonomy(candidates: list, model: dict, errors: list, warnings: list):
    """Check that classification doesn't exceed confidence level cap."""
    ct = model.get("confidence_taxonomy", {})
    method_caps: dict[str, str] = {}
    for level_name, level_def in ct.items():
        max_cls = level_def.get("max_classification", "confirmed")
        for method in level_def.get("methods", []):
            method_caps[method] = max_cls

    cls_order = ["inventory_only", "exploratory", "static_candidate",
                 "supported_static", "high_confidence_static",
                 "path_confirmed", "confirmed"]
    cls_rank = {c: i for i, c in enumerate(cls_order)}

    for c in candidates:
        cid = c.get("candidate_id", "?")
        classification = c.get("classification")
        chain = c.get("evidence_chain", {})

        if classification is None:
            continue

        e3 = chain.get("E3")
        if e3 and isinstance(e3, dict):
            method = e3.get("method", "")
            cap = method_caps.get(method)
            if cap and cls_rank.get(classification, 0) > cls_rank.get(cap, 0):
                errors.append(
                    f"{cid}: classification={classification} but E3 method={method} "
                    f"caps at {cap}"
                )

        e2 = chain.get("E2")
        if e2 and isinstance(e2, dict):
            method = e2.get("method", "")
            cap = method_caps.get(method)
            if cap and cls_rank.get(classification, 0) > cls_rank.get(cap, 0):
                errors.append(
                    f"{cid}: classification={classification} but E2 method={method} "
                    f"caps at {cap}"
                )


def check_cross_counts(candidates: list, stages: dict, errors: list, warnings: list):
    """Cross-check: candidates with E2 should be <= Q2 result_count.

    E3 is special-cased to a WARNING (not error): Q3's result_count may record
    only the UNGUARDED candidates (from a `not exists effectiveGuard` query),
    while GUARDED candidates (proven safe via a separate effectiveGuard query)
    also carry E3 evidence. So candidates-with-E3 can legitimately exceed the
    single-query Q3 result_count. Reconcile via stage-Q3 notes instead."""
    for level, stage_name in [("E1", "Q1"), ("E2", "Q2"), ("E3", "Q3")]:
        stage = stages.get(stage_name)
        if not stage or "result_count" not in stage:
            continue
        expected_max = stage["result_count"]
        if not isinstance(expected_max, int):
            warnings.append(
                f"stage {stage_name} result_count={expected_max} (timed out) — count reconciliation skipped"
            )
            continue
        actual = sum(1 for c in candidates if c.get("evidence_chain", {}).get(level) is not None)
        if actual > expected_max:
            if level == "E3":
                # E3 result_count may cover only unguarded OR only guarded;
                # both classes carry E3. Warn rather than hard-fail.
                warnings.append(
                    f"Candidates with E3={actual} exceeds Q3 result_count={expected_max} — "
                    "if Q3 result_count records only unguarded (or only guarded), ensure "
                    "stage-Q3 notes document the source of the other E3 class"
                )
            else:
                errors.append(
                    f"Candidates with {level}={actual} exceeds {stage_name} result_count={expected_max}"
                )
        if stage_name == "Q2" and expected_max > 0:
            warnings.append(
                f"Q2 flow coverage: {actual}/{len(candidates)} candidates have E2 evidence"
            )


def check_path_queries(stages: dict, hunt_dir: Path, errors: list, warnings: list):
    """Check that path-problem queries import PathGraph (no warning)."""
    import subprocess
    for stage_name, stage_data in stages.items():
        for artifact in stage_data.get("artifacts", []):
            artifact_path = hunt_dir / artifact
            if not artifact_path.exists() or artifact_path.suffix != ".ql":
                continue
            try:
                content = artifact_path.read_text(encoding="utf-8")
            except Exception:
                continue
            if "@kind path-problem" not in content:
                continue
            # Path-problem query found — check for PathGraph import
            if "PathGraph" not in content:
                errors.append(
                    f"stage-{stage_name}: {artifact} is @kind path-problem but does not import PathGraph — "
                    "no path edges will be generated"
                )
            else:
                warnings.append(f"stage-{stage_name}: path-problem query {artifact} imports PathGraph (OK)")


def main():
    if len(sys.argv) < 2:
        print("Usage: validate_hunt.py <hunt_dir> [--schema-dir <dir>]", file=sys.stderr)
        sys.exit(2)

    hunt_dir = Path(sys.argv[1]).resolve()
    if not hunt_dir.exists():
        print(f"ERROR: hunt directory not found: {hunt_dir}", file=sys.stderr)
        sys.exit(2)

    errors = []
    warnings = []

    stage_schema = load_schema("stage-status.schema.json")
    candidate_schema = load_schema("candidate-evidence.schema.json")

    # Load canonical model for confidence taxonomy definitions
    model_path = SCHEMA_DIR / "canonical-model.yaml"
    model = load_yaml(model_path) if model_path.exists() else {}

    # Load stages
    stages = find_stage_files(hunt_dir)
    if not stages:
        errors.append("No stage-*.yaml files found in hunt directory")

    # Validate stages
    for stage_name, stage_data in stages.items():
        validate_schema(stage_data, stage_schema, f"stage-{stage_name}", errors, warnings)

    # Load candidates
    candidates = find_candidate_files(hunt_dir)

    # Validate candidates
    for c in candidates:
        cid = c.get("candidate_id", c.get("_file", "?"))
        # Strip internal fields before validation
        c_copy = {k: v for k, v in c.items() if not k.startswith("_")}
        validate_schema(c_copy, candidate_schema, f"candidate {cid}", errors, warnings)

    # Checks
    check_stage_completeness(stages, errors, warnings)
    check_degraded_stages(stages, errors, warnings)
    check_artifacts_exist(stages, hunt_dir, errors, warnings)
    check_tracks(stages, hunt_dir, errors, warnings)
    check_candidate_uniqueness(candidates, errors, warnings)
    check_candidate_count(candidates, stages, errors, warnings)
    check_evidence_chain(candidates, errors, warnings)
    check_cross_counts(candidates, stages, errors, warnings)
    check_path_queries(stages, hunt_dir, errors, warnings)
    check_disposition(candidates, errors, warnings)
    check_confidence_taxonomy(candidates, model, errors, warnings)

    # Output report
    report = {
        "valid": len(errors) == 0,
        "errors": errors,
        "warnings": warnings,
        "summary": {
            "stages_found": sorted(stages.keys()),
            "candidates_count": len(candidates),
            "error_count": len(errors),
            "warning_count": len(warnings),
        },
    }

    report_path = hunt_dir / "validation-report.yaml"
    with open(report_path, "w") as f:
        yaml.dump(report, f, default_flow_style=False, sort_keys=False)

    print(yaml.dump(report, default_flow_style=False, sort_keys=False))

    sys.exit(0 if report["valid"] else 1)


if __name__ == "__main__":
    main()
