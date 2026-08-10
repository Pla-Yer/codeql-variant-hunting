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


# --- CodeQL compile gate ---
# `codeql query compile --check-only` must accept the generated SiblingScope.qll
# when imported by a query. An empty exclude list must NOT produce a dangling
# `and` clause (the original bug: un-compilable QL, compile exit 2).

_IMPORT_QUERY = """import cpp
import SiblingScope
from FunctionCall fc
where isSiblingDiscoveryScope(fc)
select fc.getLocation().getFile().getRelativePath()
"""

_QLPACK_YML = """name: g2d-sec/sibling-discovery-identity
version: 0.1.0
extractor: cpp
dependencies:
  codeql/cpp-all: "*"
"""


def _compile_sibling_scope(tmp_path, profile):
    import subprocess, shutil
    qlpack_dir = tmp_path / "qlpack"
    qlpack_dir.mkdir()
    (qlpack_dir / "qlpack.yml").write_text(_QLPACK_YML)
    generate_sibling_scope(profile, qlpack_dir / "SiblingScope.qll")
    probe = qlpack_dir / "ImportProbe.ql"
    probe.write_text(_IMPORT_QUERY)
    codeql = shutil.which("codeql")
    assert codeql is not None, "codeql CLI not found on PATH"
    return subprocess.run(
        [codeql, "query", "compile", "--check-only", str(probe),
         f"--search-path={qlpack_dir}"],
        capture_output=True, text=True,
    )


def test_empty_exclude_generates_compilable_ql(tmp_path):
    profile = {
        "scope": {"include": ["foundation/graphic/graphic_2d/%.cpp"], "exclude": []},
        "challenge_scope": {"include": ["foundation/graphic/graphic_2d/%.cpp"], "exclude": []},
    }
    res = _compile_sibling_scope(tmp_path, profile)
    assert res.returncode == 0, f"compile failed (exit {res.returncode}):\n{res.stdout}\n{res.stderr}"


def test_nonempty_exclude_compiles(tmp_path):
    profile = {
        "scope": {"include": ["foundation/graphic/graphic_2d/%.cpp"], "exclude": ["%/test/%"]},
        "challenge_scope": {"include": ["foundation/graphic/graphic_2d/%.cpp"], "exclude": ["%/test/%"]},
    }
    res = _compile_sibling_scope(tmp_path, profile)
    assert res.returncode == 0, f"compile failed (exit {res.returncode}):\n{res.stdout}\n{res.stderr}"
