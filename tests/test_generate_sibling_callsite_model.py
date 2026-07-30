# tests/test_generate_sibling_callsite_model.py
import sys; sys.path.insert(0, "scripts")
from generate_sibling_callsite_model import generate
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
