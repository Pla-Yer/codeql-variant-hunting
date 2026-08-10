# tests/test_init_sibling_stubs.py
import subprocess, sys, yaml, tempfile, shutil
from pathlib import Path

SKILL = Path(".").resolve()

def _init(tmp_path, pattern="ipc-ownership-guard"):
    out = tmp_path / "hunt"
    cmd = [sys.executable, "scripts/init_hunt.py",
           "--pattern", pattern, "--output", str(out),
           "--seed-id", "t", "--seed-file", "x.cpp", "--seed-line", "1",
           "--source-function", "ReadUint64",
           "--database", "/tmp/nonexistent", "--database-mode", "none"]
    subprocess.run(cmd, cwd=SKILL, capture_output=True, text=True)
    return out

def test_workspace_has_sibling_model_stub(tmp_path):
    out = _init(tmp_path)
    stub = out / "queries" / "SiblingModel.qll"
    assert stub.exists()
    t = stub.read_text()
    assert "isSiblingSourceCall" in t and "none()" in t

def test_workspace_has_sibling_identity(tmp_path):
    out = _init(tmp_path)
    assert (out / "queries" / "SiblingIdentity.qll").exists()

def test_profile_without_sibling_discovery_gets_stub(tmp_path):
    # raw-byte-dereference has no sibling_discovery -> still gets none() stub
    out = _init(tmp_path, pattern="raw-byte-dereference")
    stub = out / "queries" / "SiblingModel.qll"
    assert stub.exists() and "none()" in stub.read_text()

def test_init_generates_sibling_scope_for_ipc_profile(tmp_path):
    # ipc-ownership-guard profile ships sibling_discovery.enabled -> init must
    # activate Task 6's dormant SiblingScope-generation path and emit the .qll.
    out = _init(tmp_path)
    scope = out / "queries" / "SiblingScope.qll"
    assert scope.exists(), "SiblingScope.qll not generated — dormant path not activated"
    text = scope.read_text()
    assert "isSiblingDiscoveryScope" in text
    assert "isSiblingDiscoveryChallengeScope" in text

def test_init_does_not_generate_sibling_scope_without_block(tmp_path):
    # raw-byte-dereference has no sibling_discovery -> no SiblingScope.qll
    out = _init(tmp_path, pattern="raw-byte-dereference")
    assert not (out / "queries" / "SiblingScope.qll").exists()


def test_init_copies_profile_yaml_and_validator_detects_sibling_enabled(tmp_path):
    """I-1: init must copy patterns/<pattern>/profile.yaml into the hunt
    workspace so validate_hunt._profile_sibling_enabled fires on real hunts
    (Task 16 left S1 invariants dormant because profile.yaml was absent)."""
    out = _init(tmp_path)  # ipc-ownership-guard
    profile = out / "profile.yaml"
    assert profile.exists(), "profile.yaml not copied into hunt workspace by init"
    sys.path.insert(0, str(SKILL / "scripts"))
    try:
        from validate_hunt import _profile_sibling_enabled
        assert _profile_sibling_enabled(out) is True, (
            "validator did not detect sibling_discovery.enabled=true on init'd hunt"
        )
    finally:
        sys.path.pop(0)
