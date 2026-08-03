"""Tests for forge.cli.run_experiment — execute adapter + write evidence."""
import json
from pathlib import Path

import yaml

from forge.cli.init_case import init_case
from forge.cli.run_experiment import run_experiment


def _make_workspace(tmp_path: Path) -> Path:
    case_yaml = tmp_path / "case.yaml"
    case_yaml.write_text("""
case_id: test-case
seed:
  location: src/seed.c
  function: OnRemoteRequest
  line_from_db: 42
  root_safety_semantic: test
relation_to_seed: direct
shared_invariant: test
positive_anchors:
  - {function: OnRemoteRequest, line_from_db: 42, why_anchor: seed}
safe_contrasts: []
bridge_required: true
""")
    hunt = tmp_path / "hunt"
    init_case(case_path=case_yaml, hypotheses_dir=None, output_dir=hunt)

    # Write a hypothesis
    h_yaml = hunt / "hypotheses" / "hypothesis-H1.yaml"
    h_yaml.write_text("""
id: H1
claim: ClearUifirstCache called without PID binding
relation_to_seed: direct
shared_invariant: test
positive_anchors: [seed]
safe_contrasts: []
minimum_evidence: [L0]
falsified_if: [no ClearUifirstCache calls]
bridge_required: true
tool_escalation:
  - {stage: recall, tools: [rg]}
""")
    return hunt


def test_run_experiment_writes_evidence(tmp_path):
    fixtures = Path(__file__).parent / "fixtures" / "sample-code"
    # Copy fixtures into the workspace so rg searches them
    hunt = _make_workspace(tmp_path)

    run_experiment(
        hunt_dir=hunt,
        hypothesis_id="H1",
        tool_name="rg",
        codebase=fixtures,
        timeout_sec=30,
    )

    evidence_file = hunt / "raw-evidence" / "H1.jsonl"
    assert evidence_file.exists()
    lines = evidence_file.read_text().strip().split("\n")
    assert len(lines) > 0
    rec = json.loads(lines[0])
    assert rec["evidence_class"] == "L0"
    assert rec["tool"] == "rg"
    assert rec["claim_ref"] == "H1"

    # run-*.yaml should also exist
    run_files = list((hunt / "runs").glob("run-*.yaml"))
    assert len(run_files) == 1
    run_data = yaml.safe_load(run_files[0].read_text())
    assert run_data["hypothesis_id"] == "H1"
    assert run_data["tool"] == "rg"
    assert run_data["result_count"] != "unknown"
