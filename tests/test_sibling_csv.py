# tests/test_sibling_csv.py
import sys; sys.path.insert(0, "scripts")
from sibling_csv import read_canonical, api_key, candidate_key, canonical_hash

ROW = {
  "relative_file": "a.cpp", "start_line": "10", "start_column": "3",
  "end_line": "10", "end_column": "20", "candidate_role": "source",
  "shape_id": "writable_first_lvalue_ref", "declaration_kind": "member",
  "qualified_name": "OHOS::MessageParcel::ReadInt32",
  "namespace_qualified_name": "OHOS", "declaring_type_qualified_name": "OHOS::MessageParcel",
  "base_name": "ReadInt32", "return_type": "void",
  "ordered_parameter_types": "int32_t &", "parameter_count": "1",
  "member_this_type": "OHOS::MessageParcel*", "ref_qualifier": "none",
  "declaration_relative_file": "a.cpp", "declaration_start_line": "5",
  "declaration_start_column": "1",
}

def test_api_key_stable_across_field_order():
    r1 = dict(ROW); r2 = dict(reversed(list(ROW.items())))
    assert api_key(r1) == api_key(r2)

def test_candidate_key_includes_location():
    k = candidate_key(ROW)
    assert k and k != api_key(ROW)  # candidate_key includes callsite

def test_canonical_hash_stable_across_row_order(tmp_path):
    p = tmp_path / "x.csv"
    p.write_text("h\n")  # placeholder; use read_canonical on real rows
    rows = [ROW, dict(ROW, start_line="11")]
    h1 = canonical_hash(sorted(rows, key=lambda r: candidate_key(r)))
    h2 = canonical_hash(sorted(rows, key=lambda r: candidate_key(r), reverse=True))
    assert h1 == h2
