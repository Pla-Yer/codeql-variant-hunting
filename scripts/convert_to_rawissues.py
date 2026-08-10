#!/usr/bin/env python3
"""Convert candidate YAMLs to G2D-Sec RawIssue JSON format.

Reads candidates/*.yaml from a hunt workspace and outputs a JSON array
of RawIssue objects suitable for G2D-Sec intake→triage→challenge pipeline.

Usage:
  convert_to_rawissues.py <hunt_dir> [--output rawissues.json]

Each candidate becomes a RawIssue with:
  - raw_issue_id: candidate_id
  - location: file:line
  - hypothesized_source: the IPC Parcel read (from evidence_chain E0/E1)
  - hypothesized_sink: the cache/resource operation (from location.function)
  - hypothesized_guard: "missing" (if E3 not achieved) or "present" (if E3 achieved)
  - rule_family: "cwe-639-ownership-bypass"
  - evidence_level: highest achieved E-level
  - seed_id: for deduplication
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

try:
    import yaml
except ImportError:
    print("ERROR: PyYAML not installed. Run: pip install pyyaml", file=sys.stderr)
    sys.exit(2)

EVIDENCE_ORDER = ["E0", "E1", "E2", "E3", "E4a", "E4b", "E5"]


def load_yaml(path: Path) -> dict:
    with open(path) as f:
        return yaml.safe_load(f) or {}


def get_highest_evidence(evidence_chain: dict) -> str | None:
    """Return the highest evidence level achieved, or None."""
    for level in reversed(EVIDENCE_ORDER):
        entry = evidence_chain.get(level)
        if entry is not None:
            return level
    return None


def candidate_to_rawissue(candidate: dict) -> dict:
    """Convert a candidate YAML dict to a RawIssue dict."""
    cid = candidate.get("candidate_id", "unknown")
    location = candidate.get("location", {})
    file_path = location.get("file", "unknown")
    line = location.get("line", 0)
    func = location.get("function", "unknown")
    seed_id = candidate.get("seed_id", "unknown")
    missing_invariant = candidate.get("missing_invariant", "")
    chain = candidate.get("evidence_chain", {})
    highest = get_highest_evidence(chain)
    limitations = candidate.get("evidence_limitations", [])

    # Extract source/sink info from evidence chain
    source_info = chain.get("E0") or chain.get("E1") or {}
    sink_info = chain.get("E4a") or {}

    return {
        "raw_issue_id": cid,
        "seed_id": seed_id,
        "location": {
            "file": file_path,
            "line": line,
            "function": func,
        },
        "hypothesized_source": {
            "type": "ipc-parcel-read",
            "method": source_info.get("method", "unknown") if source_info else "unknown",
        },
        "hypothesized_sink": {
            "type": "cache-resource-operation",
            "function": func,
        },
        "hypothesized_guard": "missing" if chain.get("E3") is None else "present",
        "missing_invariant": missing_invariant,
        "rule_family": "cwe-639-ownership-bypass",
        "evidence_level": highest or "E0",
        "evidence_chain": {
            level: (entry if entry is not None else None)
            for level, entry in chain.items()
        },
        "evidence_limitations": limitations,
        "classification": candidate.get("classification", "inventory_only"),
    }


def main():
    parser = argparse.ArgumentParser(description="Convert candidates to RawIssue JSON")
    parser.add_argument("hunt_dir", help="Hunt workspace directory")
    parser.add_argument("--output", default=None, help="Output JSON file (default: stdout)")
    args = parser.parse_args()

    hunt_dir = Path(args.hunt_dir)
    cand_dir = hunt_dir / "candidates"

    if not cand_dir.exists():
        print(f"ERROR: candidates/ directory not found in {hunt_dir}", file=sys.stderr)
        sys.exit(1)

    rawissues = []
    for p in sorted(cand_dir.glob("*.yaml")):
        candidate = load_yaml(p)
        if not candidate.get("candidate_id"):
            continue
        rawissues.append(candidate_to_rawissue(candidate))

    output = json.dumps(rawissues, indent=2, ensure_ascii=False)

    if args.output:
        Path(args.output).write_text(output)
        print(f"Written {len(rawissues)} RawIssues to {args.output}")
    else:
        print(output)


if __name__ == "__main__":
    main()
