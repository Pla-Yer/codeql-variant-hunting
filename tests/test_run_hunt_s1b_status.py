# tests/test_run_hunt_s1b_status.py
import sys; sys.path.insert(0, "scripts")
import yaml
import run_hunt


def test_s1b_execute_writes_query_complete(tmp_path, monkeypatch):
    # Stub codeql to success; assert stage-S1b.yaml has query_complete + pending.
    def fake_run(cmd, timeout=None):
        return (0, "", "")
    monkeypatch.setattr(run_hunt, "_run_subprocess", fake_run)
    (tmp_path / "results").mkdir()
    (tmp_path / "queries").mkdir()
    (tmp_path / "queries" / "q.ql").write_text("import cpp\nselect 1\n")
    args = type("A", (), {"db": "/db", "query": "q.ql", "stage": "S1b", "method": "m",
                          "scope": "s", "hunt_dir": str(tmp_path), "timeout": 10,
                          "additional_packs": None})()
    run_hunt.cmd_execute(args)
    s = yaml.safe_load((tmp_path / "stage-S1b.yaml").read_text())
    assert s["status"] == "query_complete"
    assert s["materialization_status"] == "pending"


def test_other_stage_still_writes_complete(tmp_path, monkeypatch):
    def fake_run(cmd, timeout=None):
        return (0, "", "")
    monkeypatch.setattr(run_hunt, "_run_subprocess", fake_run)
    (tmp_path / "results").mkdir()
    (tmp_path / "queries").mkdir()
    (tmp_path / "queries" / "q.ql").write_text("import cpp\nselect 1\n")
    args = type("A", (), {"db": "/db", "query": "q.ql", "stage": "Q2", "method": "m",
                          "scope": "s", "hunt_dir": str(tmp_path), "timeout": 10,
                          "additional_packs": None})()
    run_hunt.cmd_execute(args)
    s = yaml.safe_load((tmp_path / "stage-Q2.yaml").read_text())
    assert s["status"] == "complete"
    assert "materialization_status" not in s
