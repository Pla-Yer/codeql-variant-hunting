"""Tests for forge.cli.init_case — hunt workspace creation."""
import yaml
from pathlib import Path

from forge.cli.init_case import init_case


def test_init_creates_workspace(tmp_path):
    case_yaml = tmp_path / "case.yaml"
    case_yaml.write_text("""
case_id: test-case
seed:
  location: src/seed.c
  function: OnRemoteRequest
  line_from_db: 42
  root_safety_semantic: test invariant
relation_to_seed: direct
shared_invariant: cross-process PID must be verified
positive_anchors:
  - {function: OnRemoteRequest, line_from_db: 42, why_anchor: seed}
safe_contrasts:
  - {function: SafeHandler, why_safe: has guard, evidence_anchor: EV-101}
bridge_required: true
""")
    out = tmp_path / "hunt"

    init_case(case_path=case_yaml, hypotheses_dir=None, output_dir=out)

    assert (out / "case.yaml").exists()
    assert (out / "hypotheses").is_dir()
    assert (out / "queries").is_dir()
    assert (out / "runs").is_dir()
    assert (out / "raw-evidence").is_dir()
    assert (out / "candidates").is_dir()

    loaded = yaml.safe_load((out / "case.yaml").read_text())
    assert loaded["case_id"] == "test-case"
