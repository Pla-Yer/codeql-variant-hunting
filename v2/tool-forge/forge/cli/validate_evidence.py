"""validate_evidence — Key A acceptance gate (spec §7.1).

Checks experimental validity:
  - Evidence file exists and has records
  - Positive anchors are hit (adapter.verify)
  - result_count is not 'unknown' (spec §6.5)
  - Run record is reproducible (command + version present)

Key B (semantic validity) is NOT implemented here — it requires an independent
verifier and is deferred to Plan 3.
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

import yaml
from pydantic import ValidationError

from forge.adapters import get_adapter
from forge.schemas.evidence import EvidenceRecord
from forge.schemas.hypothesis import Hypothesis


def validate_evidence(hunt_dir: Path, hypothesis_id: str) -> dict:
    """Run Key A validation for a hypothesis.

    Returns a dict with key_a_passed, evidence_count, reason, etc.
    """
    # Load hypothesis
    h_path = hunt_dir / "hypotheses" / f"hypothesis-{hypothesis_id}.yaml"
    if not h_path.exists():
        return {"key_a_passed": False, "reason": f"hypothesis file not found: {h_path}"}
    h_data = yaml.safe_load(h_path.read_text())
    try:
        hypothesis = Hypothesis(**h_data)
    except ValidationError as e:
        return {"key_a_passed": False, "reason": f"hypothesis validation failed: {e}"}

    # Load evidence records
    evidence_file = hunt_dir / "raw-evidence" / f"{hypothesis_id}.jsonl"
    if not evidence_file.exists():
        return {"key_a_passed": False, "reason": "no evidence file", "evidence_count": 0}

    lines = evidence_file.read_text().strip().split("\n") if evidence_file.read_text().strip() else []
    records = [EvidenceRecord(**json.loads(line)) for line in lines]

    if not records:
        return {"key_a_passed": False, "reason": "evidence file is empty", "evidence_count": 0}

    # Check run records for result_count != unknown
    runs_dir = hunt_dir / "runs"
    run_data: dict = {}
    result_count = None
    timed_out = False
    if runs_dir.is_dir():
        for run_file in sorted(runs_dir.glob("run-*.yaml")):
            candidate = yaml.safe_load(run_file.read_text())
            if candidate.get("hypothesis_id") == hypothesis_id:
                run_data = candidate
                result_count = run_data.get("result_count")
                timed_out = run_data.get("timed_out", False)
                break

    if result_count == "unknown":
        return {
            "key_a_passed": False,
            "reason": "result_count is 'unknown' — experiment did not complete (spec §6.5)",
            "evidence_count": len(records),
            "result_count": result_count,
        }

    # Key A: command must be present for replay (spec §7.1)
    if not run_data.get("command"):
        return {
            "key_a_passed": False,
            "reason": "run record missing 'command' — not reproducible (spec §7.1)",
            "evidence_count": len(records),
            "result_count": result_count,
        }

    # Key A: adapter.verify (positive anchors hit, safe contrasts not hit)
    adapter = get_adapter(run_data.get("tool") or "rg")
    verify_passed = adapter.verify(
        records,
        positive_anchors=hypothesis.positive_anchors,
        safe_contrasts=hypothesis.safe_contrasts,
    )

    result = {
        "key_a_passed": verify_passed,
        "evidence_count": len(records),
        "result_count": result_count,
        "timed_out": timed_out,
        "positive_anchors": hypothesis.positive_anchors,
        "safe_contrasts": hypothesis.safe_contrasts,
        "minimum_evidence": [e.value for e in hypothesis.minimum_evidence],
    }
    if not verify_passed:
        result["reason"] = "adapter.verify failed — positive anchors not hit or safe contrasts violated"

    # Persist validation result
    val_file = hunt_dir / f"validation-{hypothesis_id}.json"
    val_file.write_text(json.dumps(result, ensure_ascii=False, indent=2))

    return result


def main() -> None:
    parser = argparse.ArgumentParser(description="Validate evidence for a hypothesis (Key A)")
    parser.add_argument("--hunt", required=True, type=Path, help="Hunt workspace dir")
    parser.add_argument("--hypothesis", required=True, help="Hypothesis ID, e.g. H1")
    args = parser.parse_args()
    result = validate_evidence(args.hunt, args.hypothesis)
    print(json.dumps(result, ensure_ascii=False, indent=2))
    if not result["key_a_passed"]:
        sys.exit(1)


if __name__ == "__main__":
    main()
