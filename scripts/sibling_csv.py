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

# Positional column schemas for the codeql-decoded S1a/S1b CSVs.
# `codeql bqrs decode --format csv` names a select column after its bound
# variable when the column IS a bare variable (candidateRole, shapeId,
# decision, reasonCode, ...) and otherwise emits a generic `colN` header
# whose N equals the 0-based select position. The downstream materializer
# and validator index rows by CANONICAL snake_case names, so a CSV fresh
# from the decoder must be normalized to canonical names by position.
# These two lists are the SELECT orders of s1a-sibling-shape-inventory.ql
# and s1b-sibling-classify.ql respectively; changing either query's column
# order requires updating the matching list here.
_S1A_COLS = [
    "relative_file", "start_line", "start_column", "end_line", "end_column",
    "candidate_role", "shape_id", "declaration_kind", "qualified_name",
    "namespace_qualified_name", "declaring_type_qualified_name", "base_name",
    "return_type", "ordered_parameter_types", "parameter_count",
    "member_this_type", "ref_qualifier", "declaration_relative_file",
    "declaration_start_line", "declaration_start_column", "type_match_reason",
]
_S1B_COLS = [
    "relative_file", "start_line", "start_column", "end_line", "end_column",
    "candidate_role", "shape_id", "decision", "reason_code", "reason_detail",
    "receiver_class", "receiver_reason", "declaration_kind", "qualified_name",
    "namespace_qualified_name", "declaring_type_qualified_name", "base_name",
    "return_type", "ordered_parameter_types", "parameter_count",
    "member_this_type", "ref_qualifier", "declaration_relative_file",
    "declaration_start_line", "declaration_start_column",
]
_SCHEMA_BY_NCOLS = {len(_S1A_COLS): _S1A_COLS, len(_S1B_COLS): _S1B_COLS}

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
        fieldnames = reader.fieldnames or []
        rows = list(reader)
    # Already-canonical CSVs (the unit-test fixtures and any CSV authored
    # with canonical headers) are returned as-is. The real codeql decoder
    # emits `colN`/camelCase headers and lacks `relative_file`, so we
    # remap columns to canonical names by position below.
    if "relative_file" not in fieldnames:
        schema = _SCHEMA_BY_NCOLS.get(len(fieldnames))
        if schema is None:
            raise ValueError(
                f"read_canonical: {len(fieldnames)}-column CSV has no "
                f"canonical header and no positional schema; header={fieldnames}"
            )
        rows = [
            {schema[i]: v for i, v in enumerate(row.values())}
            for row in rows
        ]
    rows.sort(key=lambda r: candidate_key(r))
    return rows

def canonical_hash(rows: list[dict]) -> str:
    payload = "\n".join(sorted(candidate_key(r) for r in rows))
    return hashlib.sha256(payload.encode("utf-8")).hexdigest()
