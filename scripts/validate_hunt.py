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

import hashlib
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

# Base required stages. S1a/S1b are conditionally required (only when the
# hunt's profile.yaml has sibling_discovery.enabled=true) — see
# _profile_sibling_enabled + the S1a/S1b check in main().
REQUIRED_STAGES = ["P0", "R0", "Q0", "Q1", "Q2", "Q3", "Q4a", "Q5", "A6"]
OPTIONAL_STAGES = ["Q4b", "V7"]

# Sibling-discovery stages. stage-status.schema.json now lists S1a/S1b in the
# stage enum and query_complete/blocked/invalidated in the status enum, so
# they are schema-validated like every other stage. check_s1_invariants
# below adds the profile-aware CSV/manifest/canary layer on top.
S1_STAGES = ["S1a", "S1b"]
S1_VALID_DECISIONS = {"keep", "drop", "unknown"}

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


# ========== S1 sibling-discovery invariants (profile-aware) ==========

def _profile_sibling_enabled(hunt_dir: Path) -> bool:
    """Read profile.yaml from the hunt dir; return sibling_discovery.enabled.

    Returns False if profile.yaml is absent (conservative: a hunt that does not
    use sibling discovery must not be failed for missing S1a/S1b). init_hunt.py
    copies patterns/<pattern>/profile.yaml into the workspace at init time, so
    this fires on real init'd hunts whose profile has sibling_discovery.enabled.
    """
    p = hunt_dir / "profile.yaml"
    if not p.exists():
        return False
    try:
        d = yaml.safe_load(p.read_text()) or {}
    except Exception:
        return False
    return bool((d.get("sibling_discovery") or {}).get("enabled"))


def _load_canaries(hunt_dir: Path) -> list[dict]:
    """Return sibling_discovery.known_canaries from the hunt's profile.yaml."""
    p = hunt_dir / "profile.yaml"
    if not p.exists():
        return []
    try:
        d = yaml.safe_load(p.read_text()) or {}
    except Exception:
        return []
    sd = d.get("sibling_discovery") or {}
    return list(sd.get("known_canaries") or [])


def _codeql_matches(pattern: str, value: str) -> bool:
    """codeql_matches wildcard match: '%' matches any (possibly empty) sequence."""
    import re
    regex = "^" + ".*".join(re.escape(part) for part in pattern.split("%")) + "$"
    return re.match(regex, value) is not None


def _canary_match(selector: dict, row: dict) -> bool:
    """True if a CSV row satisfies a canary selector (emitted-artifact columns)."""
    if selector.get("role") and row.get("candidate_role") != selector["role"]:
        return False
    if selector.get("api_qualified_name") and row.get("qualified_name") != selector["api_qualified_name"]:
        return False
    if selector.get("shape_id") and row.get("shape_id") != selector["shape_id"]:
        return False
    if "start_line" in selector:
        try:
            if int(row.get("start_line", 0)) != int(selector["start_line"]):
                return False
        except (ValueError, TypeError):
            return False
    if "relative_file_pattern" in selector:
        if not _codeql_matches(selector["relative_file_pattern"], row.get("relative_file", "")):
            return False
    return True


def check_s1_candidate_sets_equal(s1a_rows: list, s1b_rows: list,
                                  errors: list, warnings: list) -> None:
    """I1: the S1a and S1b candidate sets must be identical (by candidate_key)."""
    ak = sorted(_candidate_key(r) for r in s1a_rows)
    bk = sorted(_candidate_key(r) for r in s1b_rows)
    if ak != bk:
        errors.append("check_s1_candidate_sets_equal: S1a != S1b candidate sets (I1)")


def check_s1_candidate_keys_unique(rows: list, errors: list, warnings: list) -> None:
    """I2: candidate keys within S1b must be unique (no callsite-identity collision)."""
    keys = [_candidate_key(r) for r in rows]
    if len(keys) != len(set(keys)):
        errors.append(
            "check_s1_candidate_keys_unique: CALLSITE_IDENTITY_COLLISION_UNSUPPORTED (I2)"
        )


def check_s1b_decision_functional(rows: list, errors: list, warnings: list) -> None:
    """Every S1b row must carry a valid decision and a non-empty reason_code."""
    for r in rows:
        if (r.get("decision") not in S1_VALID_DECISIONS
                or not r.get("reason_code")):
            errors.append(
                f"check_s1b_decision_functional: invalid row "
                f"relative_file={r.get('relative_file', '?')} "
                f"start_line={r.get('start_line', '?')} "
                f"decision={r.get('decision', '?')!r}"
            )


def check_materialized_model(hunt_dir: Path, errors: list, warnings: list) -> None:
    """Active SiblingModel.qll sha256 must equal the manifest's model_hash.

    Only enforced when S1b is complete (the manifest is written by the S1b
    materializer on success)."""
    man = hunt_dir / "results" / "sibling-model-manifest.json"
    if not man.exists():
        errors.append("check_materialized_model: results/sibling-model-manifest.json missing")
        return
    try:
        m = json.loads(man.read_text())
    except Exception as e:
        errors.append(f"check_materialized_model: manifest unreadable: {e}")
        return
    model_qll = hunt_dir / "queries" / "SiblingModel.qll"
    if not model_qll.exists():
        errors.append("check_materialized_model: active queries/SiblingModel.qll missing")
        return
    actual = hashlib.sha256(model_qll.read_bytes()).hexdigest()
    if actual != m.get("model_hash"):
        errors.append("check_materialized_model: active model hash != manifest model_hash")


def check_s1_canaries(canaries: list, s1a_rows: list, s1b_rows: list,
                      errors: list, warnings: list) -> None:
    """Non-fixture canaries must hit the S1a/S1b CSVs with the expected outcome.

    fixture_only canaries are validated against test fixtures, not the real DB
    run, so they are skipped here."""
    for c in canaries:
        if c.get("fixture_only"):
            continue
        sel = c.get("selector") or {}
        exp = c.get("expected") or {}
        cid = c.get("id", "?")
        if exp.get("s1a") == "hit":
            if not any(_canary_match(sel, r) for r in s1a_rows):
                errors.append(
                    f"check_s1_canaries: {cid} expected s1a=hit but no matching S1a row"
                )
        s1b_decision = exp.get("s1b_decision")
        if s1b_decision:
            matches = [r for r in s1b_rows if _canary_match(sel, r)]
            if not matches:
                errors.append(
                    f"check_s1_canaries: {cid} expected s1b_decision={s1b_decision} "
                    "but no matching S1b row"
                )
                continue
            for r in matches:
                if r.get("decision") != s1b_decision:
                    errors.append(
                        f"check_s1_canaries: {cid} expected s1b_decision={s1b_decision} "
                        f"but got {r.get('decision', '?')!r}"
                    )
                if exp.get("reason_code") and r.get("reason_code") != exp["reason_code"]:
                    errors.append(
                        f"check_s1_canaries: {cid} expected reason_code={exp['reason_code']} "
                        f"but got {r.get('reason_code', '?')!r}"
                    )


def check_q1_sibling_subset_s1b_keep(hunt_dir: Path, s1b_rows: list,
                                     errors: list, warnings: list) -> None:
    """I3 (load-bearing): the Q1 sibling provenance set must equal the S1b keep set.

    Q1 joins its sibling callsites with `siblingDiscoveryRecord` (one disjunct
    per S1b keep row, materialized by generate_sibling_callsite_model.py) and
    emits results/q1-sibling.csv. This check asserts:

        {(candidate_key, role) in results/q1-sibling.csv}
            == {(candidate_key, role) in s1b.csv where decision=keep}

    The role is part of the key because a callsite could be classified as both
    source and sink (two keep rows, two candidate_keys). Mismatch catches a
    generated model that OMITS a kept callsite (Q1 set is missing a pair) OR
    MATCHES an unkept one (Q1 set has an extra pair). The materializer's
    `_semantic_probe` is defense-in-depth; THIS is the load-bearing I3 check.

    Only enforced when S1b status=complete (the q1-sibling.csv is emitted by Q1
    joining the materialized siblingDiscoveryRecord, which only exists after S1b
    completes). When S1b is complete but q1-sibling.csv is absent (Q1 has not
    run), the invariant cannot be checked — warn, do not error, so a
    post-materialize/pre-Q1 validate does not false-positive.
    """
    import csv as _csv
    q1_csv = hunt_dir / "results" / "q1-sibling.csv"
    if not q1_csv.exists():
        warnings.append(
            "check_q1_sibling_subset_s1b_keep: results/q1-sibling.csv missing "
            "(I3 unchecked — Q1 has not emitted provenance yet)"
        )
        return
    q1_pairs: set[tuple[str, str]] = set()
    with q1_csv.open() as f:
        reader = _csv.reader(f)
        next(reader, None)  # skip header (codeql decoder emits a header row)
        for row in reader:
            if len(row) < 2:
                continue
            # Column 0 = candidate_key, column 1 = candidate_role (by SELECT
            # position; header names from the codeql decoder are not load-bearing).
            q1_pairs.add((row[0], row[1]))
    keep_pairs = {
        (_candidate_key(r), r.get("candidate_role", ""))
        for r in s1b_rows if r.get("decision") == "keep"
    }
    if q1_pairs != keep_pairs:
        missing = keep_pairs - q1_pairs
        extra = q1_pairs - keep_pairs
        parts = []
        if missing:
            parts.append(f"missing_from_q1={sorted(missing)}")
        if extra:
            parts.append(f"extra_in_q1={sorted(extra)}")
        errors.append(
            "check_q1_sibling_subset_s1b_keep: q1-sibling.csv "
            "{(candidate_key, role)} != s1b keep set (I3) — " + ", ".join(parts)
        )


def check_s1_invariants(stages: dict, hunt_dir: Path, candidates: list,
                        sd_enabled: bool, errors: list, warnings: list) -> None:
    """Dispatch the S1 invariants. Only enforced when sibling_discovery is
    enabled AND both S1a and S1b are complete. Degraded/blocked S1 stages
    skip the CSV/manifest/canary checks (the CSVs may be absent)."""
    if not sd_enabled:
        return
    s1a = stages.get("S1a")
    s1b = stages.get("S1b")
    both_complete = (s1a and s1b
                     and s1a.get("status") == "complete"
                     and s1b.get("status") == "complete")
    if not both_complete:
        warnings.append(
            "S1 invariants: skipped (S1a/S1b not both complete — CSVs may be absent)"
        )
        return
    sys.path.insert(0, str(Path(__file__).resolve().parent))
    try:
        from sibling_csv import read_canonical  # noqa: F401 (used via _candidate_key)
    except Exception as e:
        errors.append(f"S1 invariants: cannot import sibling_csv: {e}")
        return
    try:
        a = read_canonical(hunt_dir / "results" / "s1a.csv")
        b = read_canonical(hunt_dir / "results" / "s1b.csv")
    except Exception as e:
        errors.append(f"S1 invariants: cannot read S1 CSVs: {e}")
        return
    check_s1_candidate_sets_equal(a, b, errors, warnings)
    check_s1_candidate_keys_unique(b, errors, warnings)
    check_s1b_decision_functional(b, errors, warnings)
    check_materialized_model(hunt_dir, errors, warnings)
    check_s1_canaries(_load_canaries(hunt_dir), a, b, errors, warnings)
    # I3 (load-bearing): q1-sibling.csv keep set == s1b keep set. Catches a
    # generated SiblingModel that omits a kept callsite OR matches an unkept
    # one. The materializer's _semantic_probe is defense-in-depth; THIS is the
    # real enforcer. Requires results/q1-sibling.csv emitted by Q1 joining the
    # materialized siblingDiscoveryRecord (Task 17 + Task 13 generator).
    check_q1_sibling_subset_s1b_keep(hunt_dir, b, errors, warnings)


def _candidate_key(row: dict) -> str:
    """Thin wrapper so the S1 checks above don't reach into sibling_csv internals
    at module load time (keeps the import local to check_s1_invariants)."""
    from sibling_csv import candidate_key
    return candidate_key(row)


# ========== main ==========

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

    # Validate stages (S1a/S1b are in the schema enum and validated like
    # every other stage; check_s1_invariants adds the CSV/manifest/canary layer).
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

    # Profile-aware S1a/S1b requirement + S1 invariants.
    sd_enabled = _profile_sibling_enabled(hunt_dir)
    if sd_enabled:
        for s in S1_STAGES:
            if s not in stages:
                # S1b may legitimately be status=blocked when S1a degraded; a
                # blocked S1b still has a stage file, so 'not in stages' means
                # truly missing.
                errors.append(f"Missing stage file: stage-{s}.yaml")
    check_s1_invariants(stages, hunt_dir, candidates, sd_enabled, errors, warnings)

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
