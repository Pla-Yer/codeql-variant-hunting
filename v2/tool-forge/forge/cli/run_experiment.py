"""run_experiment — execute an adapter for a hypothesis (spec §5.2, §9.1).

Loads the hypothesis, routes to the named tool, executes within budget,
normalizes results to EvidenceRecords, and writes:
  - raw-evidence/<hyp-id>.jsonl  (one EvidenceRecord per line)
  - runs/run-<timestamp>.yaml   (ExperimentResult for Key A replay)
"""
from __future__ import annotations

import argparse
import datetime
import json
import sys
from pathlib import Path

import yaml
from pydantic import ValidationError

from forge.adapters.base import Budget
from forge.adapters.rg.adapter import RgAdapter
from forge.schemas.hypothesis import Hypothesis

_ADAPTERS = {"rg": RgAdapter}


def run_experiment(
    hunt_dir: Path,
    hypothesis_id: str,
    tool_name: str,
    codebase: Path,
    timeout_sec: int = 300,
) -> None:
    """Run a single experiment and persist evidence + run record."""
    # Load hypothesis
    h_path = hunt_dir / "hypotheses" / f"hypothesis-{hypothesis_id}.yaml"
    if not h_path.exists():
        print(f"Hypothesis file not found: {h_path}", file=sys.stderr)
        sys.exit(1)
    h_data = yaml.safe_load(h_path.read_text())
    try:
        hypothesis = Hypothesis(**h_data)
    except ValidationError as e:
        print(f"Hypothesis validation failed:\n{e}", file=sys.stderr)
        sys.exit(1)

    # Route to adapter
    adapter_cls = _ADAPTERS.get(tool_name)
    if adapter_cls is None:
        print(f"Unknown tool: {tool_name}. Available: {list(_ADAPTERS)}", file=sys.stderr)
        sys.exit(1)
    adapter = adapter_cls()

    # Execute
    budget = Budget(timeout_sec=timeout_sec)
    result = adapter.execute(hypothesis, codebase, budget)

    # Normalize
    records = adapter.normalize(hypothesis_id, result)

    # Write evidence
    evidence_dir = hunt_dir / "raw-evidence"
    evidence_dir.mkdir(exist_ok=True)
    evidence_file = evidence_dir / f"{hypothesis_id}.jsonl"
    with open(evidence_file, "w") as f:
        for rec in records:
            f.write(json.dumps(rec.model_dump(mode="json"), ensure_ascii=False) + "\n")

    # Write run record (Key A replay)
    runs_dir = hunt_dir / "runs"
    runs_dir.mkdir(exist_ok=True)
    timestamp = datetime.datetime.now().strftime("%Y%m%d-%H%M%S")
    run_file = runs_dir / f"run-{timestamp}.yaml"
    run_data = {
        "hypothesis_id": hypothesis_id,
        "tool": tool_name,
        "tool_version": result.tool_version,
        "command": result.command,
        "exit_code": result.exit_code,
        "result_count": result.result_count,
        "timed_out": result.timed_out,
        "elapsed_sec": result.elapsed_sec,
        "evidence_count": len(records),
        "budget": {"timeout_sec": timeout_sec},
    }
    run_file.write_text(yaml.dump(run_data, allow_unicode=True, sort_keys=False))

    print(f"Wrote {len(records)} evidence records to {evidence_file}")
    print(f"Run record: {run_file}")


def main() -> None:
    parser = argparse.ArgumentParser(description="Run a FORGE experiment")
    parser.add_argument("--hunt", required=True, type=Path, help="Hunt workspace dir")
    parser.add_argument("--hypothesis", required=True, help="Hypothesis ID, e.g. H1")
    parser.add_argument("--tool", required=True, help="Tool name, e.g. rg")
    parser.add_argument("--codebase", required=True, type=Path, help="Codebase to search")
    parser.add_argument("--timeout", type=int, default=300, help="Timeout in seconds")
    args = parser.parse_args()
    run_experiment(args.hunt, args.hypothesis, args.tool, args.codebase, args.timeout)


if __name__ == "__main__":
    main()
