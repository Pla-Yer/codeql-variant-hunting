# scripts/sibling_csv.py
"""L0: canonical S1a/S1b CSV reader + SHA-256 hashes (deterministic across row order)."""
from __future__ import annotations
import csv, hashlib, json
from pathlib import Path

SCHEMA_VERSION = "identity_schema_version=1"

API_FIELDS = [
    "declaration_kind","qualified_name","namespace_qualified_name",
    "declaring_type_qualified_name","base_name","return_type",
    "ordered_parameter_types","parameter_count","member_this_type",
    "ref_qualifier","declaration_relative_file","declaration_start_line",
    "declaration_start_column",
]

def _canon_json(d: dict) -> str:
    return json.dumps(d, sort_keys=True, ensure_ascii=False, separators=(",", ":"))

def api_key(row: dict) -> str:
    d = {k: row.get(k, "") for k in API_FIELDS}
    d["identity_schema_version"] = 1
    return hashlib.sha256(_canon_json(d).encode("utf-8")).hexdigest()

def candidate_key(row: dict) -> str:
    d = {
        "relative_file": row.get("relative_file", ""),
        "start_line": int(row.get("start_line", 0)),
        "start_column": int(row.get("start_column", 0)),
        "end_line": int(row.get("end_line", 0)),
        "end_column": int(row.get("end_column", 0)),
        "role": row.get("candidate_role", ""),
        "shape_id": row.get("shape_id", ""),
        "api_key": api_key(row),
        "identity_schema_version": 1,
    }
    return hashlib.sha256(_canon_json(d).encode("utf-8")).hexdigest()

def read_canonical(csv_path: Path) -> list[dict]:
    with csv_path.open() as f:
        reader = csv.DictReader(f)
        rows = list(reader)
    rows.sort(key=lambda r: candidate_key(r))
    return rows

def canonical_hash(rows: list[dict]) -> str:
    payload = "\n".join(sorted(candidate_key(r) for r in rows))
    return hashlib.sha256(payload.encode("utf-8")).hexdigest()
