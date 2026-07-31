# tests/test_run_hunt_ram.py
"""TDD for `execute --ram` forwarding to `codeql query run` (Defect C).

All cases mock `_run_subprocess` so the real `codeql` binary is never invoked.
"""
import sys; sys.path.insert(0, "scripts")
import run_hunt


def _capture_query_run_cmd(tmp_path, monkeypatch, extra_argv):
    """Run `run_hunt.py execute ...` with `_run_subprocess` stubbed; return the
    `codeql query run` command list that was issued."""
    (tmp_path / "results").mkdir()
    (tmp_path / "queries").mkdir()
    q = tmp_path / "queries" / "q.ql"
    q.write_text("import cpp\nselect 1\n")

    captured = []

    def fake_run(cmd, timeout=None):
        captured.append(list(cmd))
        return (0, "", "")

    monkeypatch.setattr(run_hunt, "_run_subprocess", fake_run)
    argv = [
        "run_hunt.py", "execute",
        "--db", "/db",
        "--query", str(q),
        "--stage", "Q2",
        "--hunt-dir", str(tmp_path),
    ] + extra_argv
    monkeypatch.setattr(sys, "argv", argv)
    run_hunt.main()

    run_cmds = [c for c in captured if c[:3] == ["codeql", "query", "run"]]
    assert len(run_cmds) == 1, f"expected exactly one `query run`, got {run_cmds}"
    return run_cmds[0]


def test_execute_default_ram_forwards_32768(tmp_path, monkeypatch):
    cmd = _capture_query_run_cmd(tmp_path, monkeypatch, [])
    assert "--ram=32768" in cmd
    assert "--" in cmd
    assert cmd.index("--ram=32768") < cmd.index("--")


def test_execute_explicit_ram_32768(tmp_path, monkeypatch):
    cmd = _capture_query_run_cmd(tmp_path, monkeypatch, ["--ram", "32768"])
    assert "--ram=32768" in cmd
    assert "--" in cmd
    assert cmd.index("--ram=32768") < cmd.index("--")


def test_execute_explicit_ram_16384(tmp_path, monkeypatch):
    cmd = _capture_query_run_cmd(tmp_path, monkeypatch, ["--ram", "16384"])
    assert "--ram=16384" in cmd
    assert "--ram=32768" not in cmd
    assert "--" in cmd
    assert cmd.index("--ram=16384") < cmd.index("--")
