"""FORGE BQRS normalizer — official CLI → normative EvidenceRecord JSONL.

This script does NOT:
- Parse BQRS binary itself (that's codeql bqrs decode's job)
- Guess controller/sink/guard from column names
- Auto-assign L1/L2/L3 (evidence_class comes from the run contract)
- Auto-promote candidates
- Discard the original BQRS

It DOES:
- Call `codeql bqrs info` to list result sets
- Call `codeql bqrs decode` to get JSON rows
- Fail on multiple result sets without explicit selection
- Attach stable provenance to each row
- Output normative EvidenceRecord JSONL

Usage:
    python normalize_bqrs.py \\
        --bqrs runs/H1-R3/results.bqrs \\
        --contract runs/H1-R3-contract.yaml \\
        --output raw-evidence/H1-R3.jsonl
"""
from __future__ import annotations

import argparse
import hashlib
import json
import shutil
import subprocess
import sys
from pathlib import Path

import yaml

from schemas import EvidenceClass, EvidenceRecord


def _sha256(path: Path) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(8192), b""):
            h.update(chunk)
    return h.hexdigest()


def _codeql_version(codeql_path: str) -> str:
    try:
        proc = subprocess.run(
            [codeql_path, "--version"], capture_output=True, text=True, timeout=10
        )
        return proc.stdout.strip().splitlines()[0] if proc.stdout else ""
    except Exception:
        return ""


def _bqrs_info(codeql_path: str, bqrs: Path) -> dict:
    """Run `codeql bqrs info --format=json` to get result set names and metadata."""
    proc = subprocess.run(
        [codeql_path, "bqrs", "info", "--format=json", str(bqrs)],
        capture_output=True, text=True, timeout=30,
    )
    if proc.returncode != 0:
        raise RuntimeError(f"codeql bqrs info failed (exit {proc.returncode}): {proc.stderr}")
    return json.loads(proc.stdout)


def _bqrs_decode(codeql_path: str, bqrs: Path, result_set: str | None) -> list[dict]:
    """Run `codeql bqrs decode --format=json` for the specified result set.

    If result_set is None and there's only one, use it.
    If multiple and none specified, raise.
    """
    cmd = [codeql_path, "bqrs", "decode", "--format=json", "--entities=all"]
    if result_set:
        cmd.append(f"--result-set={result_set}")
    cmd.append(str(bqrs))
    proc = subprocess.run(cmd, capture_output=True, text=True, timeout=120)
    if proc.returncode != 0:
        raise RuntimeError(f"codeql bqrs decode failed (exit {proc.returncode}): {proc.stderr}")
    data = json.loads(proc.stdout)
    # decode output shape: {"#select": {"columns": [...], "tuples": [...]}}
    # or for named result sets: {"result-set-name": {...}}
    if isinstance(data, dict) and "tuples" in data:
        return data["tuples"]
    if isinstance(data, dict) and "rows" in data:
        return data["rows"]
    # Some versions wrap in a top-level key
    for _key, val in data.items():
        if isinstance(val, dict) and ("tuples" in val or "rows" in val):
            return val.get("tuples", val.get("rows", []))
    return []


def _select_result_set(info: dict, requested: str | None) -> str:
    """Determine which result set to decode. Fail on ambiguity."""
    # bqrs info output shape varies by version; try common keys
    result_sets: list[str] = []
    if "result-sets" in info:
        for rs in info["result-sets"]:
            name = rs.get("name") if isinstance(rs, dict) else str(rs)
            if name:
                result_sets.append(name)
    elif "resultSets" in info:
        for rs in info["resultSets"]:
            name = rs.get("name") if isinstance(rs, dict) else str(rs)
            if name:
                result_sets.append(name)

    if not result_sets:
        # Single result set or unknown format — let decode figure it out
        return requested or ""

    if requested:
        if requested not in result_sets:
            raise ValueError(
                f"requested result set '{requested}' not found; available: {result_sets}"
            )
        return requested

    if len(result_sets) == 1:
        return result_sets[0]

    raise ValueError(
        f"BQRS has {len(result_sets)} result sets ({result_sets}); "
        f"must specify --result-set explicitly"
    )


def normalize_bqrs(
    bqrs_path: Path,
    contract_path: Path,
    output_path: Path,
    codeql_path: str | None = None,
    result_set: str | None = None,
) -> int:
    """Normalize BQRS to EvidenceRecord JSONL. Returns number of records written.

    Args:
        bqrs_path: Path to the .bqrs file.
        contract_path: Path to the run contract YAML (declares evidence_class, supports).
        output_path: Where to write the JSONL.
        codeql_path: Path to codeql CLI (default: search PATH).
        result_set: Explicit result set name (required if BQRS has multiple).
    """
    codeql = codeql_path or shutil.which("codeql") or "codeql"

    # Load run contract — evidence_class and supports come from here, NOT from guessing
    contract = yaml.safe_load(contract_path.read_text())
    ev_class = EvidenceClass(contract["evidence_class"])
    supports = contract.get("supports", [])
    hypothesis_id = contract["hypothesis_id"]
    run_id = contract["run_id"]

    # Hash the BQRS for integrity
    bqrs_hash = _sha256(bqrs_path)

    # Get CLI version
    cli_version = _codeql_version(codeql)

    # Get result set info
    info = _bqrs_info(codeql, bqrs_path)
    selected_rs = _select_result_set(info, result_set)

    # Decode
    rows = _bqrs_decode(codeql, bqrs_path, selected_rs or None)

    # Build evidence records
    records: list[EvidenceRecord] = []
    for i, row in enumerate(rows):
        # row is a list of column values; we don't interpret them
        record = EvidenceRecord(
            record_id=f"EV-{run_id}-{i:03d}",
            evidence_class=ev_class,
            tool="codeql",
            claim_ref=hypothesis_id,
            fact_kind="codeql_query_result",
            location=contract.get("query_file", "unknown"),
            supports=list(supports),
            raw={
                "result_set": selected_rs or "#select",
                "row_index": i,
                "columns": row,
            },
            tool_version=cli_version,
            command=f"codeql bqrs decode --format=json {bqrs_path}",
            artifact=None,  # BQRS itself is the artifact, referenced via raw
        )
        # Attach BQRS as artifact with hash
        from schemas import ArtifactRef
        record = record.model_copy(update={
            "artifact": ArtifactRef(path=str(bqrs_path), sha256=bqrs_hash)
        })
        records.append(record)

    # Write JSONL
    output_path.parent.mkdir(parents=True, exist_ok=True)
    with open(output_path, "w") as f:
        for rec in records:
            f.write(json.dumps(rec.model_dump(mode="json"), ensure_ascii=False) + "\n")

    return len(records)


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Normalize CodeQL BQRS to FORGE EvidenceRecord JSONL"
    )
    parser.add_argument("--bqrs", required=True, type=Path, help="Path to .bqrs file")
    parser.add_argument("--contract", required=True, type=Path, help="Run contract YAML")
    parser.add_argument("--output", required=True, type=Path, help="Output JSONL path")
    parser.add_argument("--codeql", default=None, help="Path to codeql CLI")
    parser.add_argument("--result-set", default=None, help="Explicit result set name")
    args = parser.parse_args()

    try:
        count = normalize_bqrs(
            args.bqrs, args.contract, args.output, args.codeql, args.result_set
        )
        print(f"Wrote {count} evidence records to {args.output}")
    except (RuntimeError, ValueError) as e:
        print(f"Error: {e}", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
