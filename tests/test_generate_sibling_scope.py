# tests/test_generate_sibling_scope.py
import textwrap, yaml
from pathlib import Path
import sys
sys.path.insert(0, "scripts")
from generate_sibling_scope import generate_sibling_scope

def test_generates_include_and_exclude_and_rejects_leading_slash(tmp_path):
    profile = {
        "scope": {"include": ["foundation/graphic/graphic_2d/%_stub.cpp"],
                  "exclude": ["%/test/%"]},
        "challenge_scope": {"include": ["foundation/graphic/graphic_2d/%.cpp"],
                            "exclude": ["%/test/%"]}
    }
    out = tmp_path / "SiblingScope.qll"
    generate_sibling_scope(profile, out)
    text = out.read_text()
    assert "isSiblingDiscoveryScope" in text
    assert "foundation/graphic/graphic_2d/%_stub.cpp" in text
    assert 'not' in text and '%/test/%' in text
    assert "isSiblingDiscoveryChallengeScope" in text

def test_rejects_leading_slash(tmp_path):
    profile = {"scope": {"include": ["/leading/slash.cpp"], "exclude": []},
               "challenge_scope": {"include": ["x.cpp"], "exclude": []}}
    import pytest
    with pytest.raises(ValueError, match="leading slash"):
        generate_sibling_scope(profile, tmp_path / "out.qll")

def test_rejects_empty_include(tmp_path):
    profile = {"scope": {"include": [], "exclude": []},
               "challenge_scope": {"include": ["x.cpp"], "exclude": []}}
    import pytest
    with pytest.raises(ValueError, match="empty include"):
        generate_sibling_scope(profile, tmp_path / "out.qll")
