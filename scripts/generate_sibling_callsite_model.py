# scripts/generate_sibling_callsite_model.py
"""L0: generate callsite-exact SiblingModel.qll from S1b keep rows."""
from __future__ import annotations
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
from sibling_csv import candidate_key

def _esc(s: str) -> str:
    return s.replace("\\", "\\\\").replace('"', '\\"')

def _clause(row: dict) -> str:
    short = candidate_key(row)[:4]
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

def generate(keep_rows: list[dict], out_path: Path) -> None:
    src = [r for r in keep_rows if r.get("candidate_role") == "source"]
    snk = [r for r in keep_rows if r.get("candidate_role") == "sink"]
    clauses = [_clause(r) for r in keep_rows]
    src_refs = "  or ".join(f"matchesCandidate_{candidate_key(r)[:4]}(fc)" for r in src) or "none()"
    snk_refs = "  or ".join(f"matchesCandidate_{candidate_key(r)[:4]}(fc)" for r in snk) or "none()"
    text = "import cpp\nimport SiblingIdentity\n\n"
    text += "\n\n".join(clauses)
    text += f'''

predicate isSiblingSourceCall(FunctionCall fc) {{
  {src_refs}
}}

predicate isSiblingSinkCall(FunctionCall fc) {{
  {snk_refs}
}}
'''
    out_path.write_text(text, encoding="utf-8")

if __name__ == "__main__":
    import csv, json
    rows = list(csv.DictReader(open(sys.argv[1])))
    keep = [r for r in rows if r.get("decision") == "keep"]
    generate(keep, Path(sys.argv[2]))
