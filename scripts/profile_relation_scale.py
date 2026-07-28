#!/usr/bin/env python3
"""Profile relation scale of target functions before Q2.

Runs the profile_relation_scale.ql query on the target DB, parses the
results, and outputs a profiling.yaml with per-function metrics and
a recommended Q2 method based on the decision matrix.

Decision matrix:
- pair_upper_bound ≤ 20 → full-function localTaint
- 20 < pair ≤ 100 → per-pair localTaint
- pair > 100 → variable-access (skip localTaint)

Usage:
    profile_relation_scale.py --db <codeql-db> [--output profiling.yaml] [--timeout 120]
"""
from __future__ import annotations

import argparse
import subprocess
import sys
import time
from pathlib import Path

import yaml


def run_cmd(cmd: list[str], timeout: int | None = None) -> tuple[int, str, str]:
    try:
        result = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)
        return result.returncode, result.stdout, result.stderr
    except subprocess.TimeoutExpired:
        return -1, "", f"TIMEOUT after {timeout}s"


def determine_method(pair_upper: int) -> str:
    """Determine the recommended Q2 method based on pair upper bound."""
    if pair_upper <= 20:
        return "full_localTaint"
    elif pair_upper <= 100:
        return "per_pair_localTaint"
    else:
        return "variable_access"


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Profile relation scale of target functions before Q2."
    )
    parser.add_argument("--db", required=True, help="CodeQL database path")
    parser.add_argument("--output", default="profiling.yaml",
                        help="Output YAML file path")
    parser.add_argument("--timeout", type=int, default=120,
                        help="Query timeout in seconds")
    parser.add_argument("--hunt-dir", default=".",
                        help="Hunt workspace directory")
    args = parser.parse_args()

    skill_dir = Path(__file__).resolve().parent.parent
    query_path = skill_dir / "references" / "capability-probes" / "profile_relation_scale.ql"

    if not query_path.exists():
        print(f"ERROR: profiling query not found: {query_path}", file=sys.stderr)
        return 1

    # Compile check
    print("Compile-checking profiling query...")
    code, _, stderr = run_cmd(
        ["codeql", "query", "compile", "--check-only", str(query_path)],
        timeout=120,
    )
    if code != 0:
        print(f"  FAIL: {stderr}", file=sys.stderr)
        return 1
    print("  PASS")

    # Run on DB
    print(f"Running profiling query on {args.db} (timeout={args.timeout}s)...")
    output_bqrs = "/tmp/profile_relation_scale.bqrs"
    start = time.time()
    code, _, stderr = run_cmd(
        ["codeql", "query", "run", "--database", args.db,
         "--output", output_bqrs, "--threads", "0", str(query_path)],
        timeout=args.timeout,
    )
    elapsed = int(time.time() - start)

    if code == -1:
        print(f"  TIMEOUT after {elapsed}s")
        return 1
    if code != 0:
        print(f"  ERROR: {stderr}", file=sys.stderr)
        return 1
    print(f"  Done in {elapsed}s")

    # Decode results
    output_csv = output_bqrs.replace(".bqrs", ".csv")
    run_cmd(
        ["codeql", "bqrs", "decode", output_bqrs,
         "--format", "csv", "--output", output_csv],
        timeout=60,
    )

    # Parse CSV
    functions = []
    try:
        with open(output_csv) as f:
            lines = f.readlines()
        for line in lines[1:]:  # skip header
            parts = line.strip().split(",")
            if len(parts) >= 8:
                # Remove quotes from CSV values
                file_name = parts[0].strip('"')
                func_name = parts[1].strip('"')
                start_line = int(parts[2])
                stmt_count = int(parts[3])
                src_count = int(parts[4])
                sink_count = int(parts[5])
                pair_upper = int(parts[6])
                case_count = int(parts[7])
                method = determine_method(pair_upper)
                functions.append({
                    "file": file_name,
                    "function": func_name,
                    "start_line": start_line,
                    "statement_count": stmt_count,
                    "source_count": src_count,
                    "sink_count": sink_count,
                    "pair_upper_bound": pair_upper,
                    "switch_case_count": case_count,
                    "recommended_q2_method": method,
                })
    except Exception as e:
        print(f"ERROR parsing CSV: {e}", file=sys.stderr)
        return 1

    # Clean up
    try:
        Path(output_bqrs).unlink(missing_ok=True)
        Path(output_csv).unlink(missing_ok=True)
    except Exception:
        pass

    # Write profiling.yaml
    output_path = Path(args.hunt_dir) / args.output
    output_path.parent.mkdir(parents=True, exist_ok=True)
    with open(output_path, "w") as f:
        yaml.dump({"functions": functions, "query_elapsed_seconds": elapsed},
                  f, default_flow_style=False, sort_keys=False)
    print(f"\nProfiling written to {output_path}")
    print(f"  {len(functions)} functions profiled")
    print(f"\n=== Relation Scale Summary ===")
    for fn in functions:
        print(f"  {fn['function']} ({fn['file']}): "
              f"src={fn['source_count']} sink={fn['sink_count']} "
              f"pair_upper={fn['pair_upper_bound']} → {fn['recommended_q2_method']}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
