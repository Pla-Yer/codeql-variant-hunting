# tests/test_generate_sibling_callsite_model.py
import sys; sys.path.insert(0, "scripts")
from generate_sibling_callsite_model import generate
from sibling_csv import candidate_key
from pathlib import Path

ROWS = [
    {"relative_file":"a.cpp","start_line":"10","start_column":"3","end_line":"10","end_column":"20",
     "candidate_role":"source","shape_id":"writable_first_lvalue_ref","decision":"keep",
     "reason_code":"SOURCE_KEEP","qualified_name":"OHOS::MessageParcel::ReadInt32",
     "ordered_parameter_types":"int32_t &","declaration_kind":"member",
     "namespace_qualified_name":"OHOS","declaring_type_qualified_name":"OHOS::MessageParcel",
     "base_name":"ReadInt32","return_type":"void","parameter_count":"1",
     "member_this_type":"OHOS::MessageParcel*","ref_qualifier":"none",
     "declaration_relative_file":"a.cpp","declaration_start_line":"5","declaration_start_column":"1"},
]

def test_generates_one_clause_per_kept_source(tmp_path):
    out = tmp_path / "SiblingModel.qll"
    generate(ROWS, out)
    t = out.read_text()
    assert "import cpp" in t and "import SiblingIdentity" in t
    assert "matchesCandidate_" in t
    assert 'getQualifiedName() = "OHOS::MessageParcel::ReadInt32"' in t
    assert "isSiblingSourceCall" in t
    assert "orderedParameterTypes(fc.getTarget()) = \"int32_t &\"" in t

def test_no_profile_imports(tmp_path):
    out = tmp_path / "m.qll"
    generate(ROWS, out)
    t = out.read_text()
    assert "SiblingShapes" not in t and "VariantModel" not in t

def test_emits_sibling_discovery_record_with_keep_provenance(tmp_path):
    """C1: the generator must emit siblingDiscoveryRecord (spec §12.2) — one
    disjunct per keep row — carrying the keep row's candidate_key/role/shape_id/
    reason_code so Q1 can join callsites back to their S1b provenance."""
    out = tmp_path / "SiblingModel.qll"
    generate(ROWS, out)
    t = out.read_text()
    assert "predicate siblingDiscoveryRecord(FunctionCall fc, string candidateKey, string candidateRole, string shapeId, string reasonCode)" in t
    ck = candidate_key(ROWS[0])
    short = ck[:12]
    # one disjunct per keep row, joining the row's matchesCandidate_<short>
    assert f"matchesCandidate_{short}(fc)" in t
    # the disjunct binds the keep row's full candidate_key + role + shape + reason
    assert f'candidateKey = "{ck}"' in t
    assert 'candidateRole = "source"' in t
    assert 'shapeId = "writable_first_lvalue_ref"' in t
    assert 'reasonCode = "SOURCE_KEEP"' in t
