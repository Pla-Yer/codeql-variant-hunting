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
