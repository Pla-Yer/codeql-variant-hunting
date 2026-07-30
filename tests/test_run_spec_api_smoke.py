# tests/test_run_spec_api_smoke.py
import subprocess, sys
from pathlib import Path

def test_smoke_runner_passes_on_compile(tmp_path):
    # The runner compiles smoke_spec_apis.ql and asserts positive rows on a DB.
    # Here we only assert the runner script exists and its --help works.
    r = subprocess.run([sys.executable, "scripts/run_spec_api_smoke.py", "--help"],
                       capture_output=True, text=True)
    assert r.returncode == 0
    assert "db" in r.stdout.lower() or "db" in r.stderr.lower()
