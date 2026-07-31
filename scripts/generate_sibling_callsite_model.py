# scripts/generate_sibling_callsite_model.py
"""L0: generate callsite-exact SiblingModel.qll from S1b keep rows."""
from __future__ import annotations
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
from sibling_csv import candidate_key

def _esc(s: str) -> str:
    return s.replace("\\", "\\\\").replace('"', '\\"')

def _short(row: dict) -> str:
    # 12 hex chars (16^12 ~ 2.8e14 space) -- collision-free for realistic keep
    # set sizes; the prior 4-char suffix collided at ~608 keeps (birthday bound
    # 608^2/2^17 ~ 2.8 expected collisions), which only surfaced once the
    # Defect-A fix (OHOS::Parcel read-family) produced a non-empty keep set.
    return candidate_key(row)[:12]

def _clause(row: dict) -> str:
    short = _short(row)
    rf = _esc(row.get("relative_file", ""))
    qn = _esc(row.get("qualified_name", ""))
    pt = _esc(row.get("ordered_parameter_types", ""))
    return f'''predicate matchesCandidate_{short}(FunctionCall fc) {{
  fc.getLocation().getFile().getRelativePath() = "{rf}" and
  fc.getLocation().getStartLine() = {int(row.get("start_line", 0))} and
  fc.getLocation().getStartColumn() = {int(row.get("start_column", 0))} and
  fc.getLocation().getEndLine() = {int(row.get("end_line", 0))} and
  fc.getLocation().getEndColumn() = {int(row.get("end_column", 0))} and
  fc.getTarget().getQualifiedName() = "{qn}" and
  orderedParameterTypes(fc.getTarget()) = "{pt}"
}}'''

def _disjunct(row: dict) -> str:
    """One siblingDiscoveryRecord disjunct per keep row (spec §12.2).

    Joins the row's matchesCandidate_<short> predicate (callsite-exact match)
    to the row's S1b provenance — candidate_key / role / shape_id / reason_code
    — so the Q1 query can select a callsite's provenance by joining with
    siblingDiscoveryRecord(fc, ck, role, shape, reason)."""
    short = _short(row)
    ck = _esc(candidate_key(row))
    role = _esc(row.get("candidate_role", ""))
    shape = _esc(row.get("shape_id", ""))
    reason = _esc(row.get("reason_code", ""))
    return (f"  matchesCandidate_{short}(fc) and "
            f'candidateKey = "{ck}" and '
            f'candidateRole = "{role}" and '
            f'shapeId = "{shape}" and '
            f'reasonCode = "{reason}"')

def generate(keep_rows: list[dict], out_path: Path) -> None:
    src = [r for r in keep_rows if r.get("candidate_role") == "source"]
    snk = [r for r in keep_rows if r.get("candidate_role") == "sink"]
    clauses = [_clause(r) for r in keep_rows]
    disjuncts = [_disjunct(r) for r in keep_rows]
    src_refs = "  or ".join(f"matchesCandidate_{_short(r)}(fc)" for r in src) or "none()"
    snk_refs = "  or ".join(f"matchesCandidate_{_short(r)}(fc)" for r in snk) or "none()"
    disj_body = " or\n".join(disjuncts) if disjuncts else "none()"
    text = "import cpp\nimport SiblingIdentity\n\n"
    text += "\n\n".join(clauses)
    text += f'''

predicate isSiblingSourceCall(FunctionCall fc) {{
  {src_refs}
}}

predicate isSiblingSinkCall(FunctionCall fc) {{
  {snk_refs}
}}

predicate siblingDiscoveryRecord(FunctionCall fc, string candidateKey, string candidateRole, string shapeId, string reasonCode) {{
{disj_body}
}}
'''
    out_path.write_text(text, encoding="utf-8")

if __name__ == "__main__":
    import csv, json
    rows = list(csv.DictReader(open(sys.argv[1])))
    keep = [r for r in rows if r.get("decision") == "keep"]
    generate(keep, Path(sys.argv[2]))
