"""Tests for forge.cli.validate_evidence — Key A acceptance gate."""
import json
from pathlib import Path

from forge.cli.init_case import init_case
from forge.cli.run_experiment import run_experiment
from forge.cli.validate_evidence import validate_evidence


def _setup_hunt(tmp_path: Path) -> Path:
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


def test_validate_passes_when_evidence_exists(tmp_path):
    fixtures = Path(__file__).parent / "fixtures" / "sample-code"
    hunt = _setup_hunt(tmp_path)
    run_experiment(hunt, "H1", "rg", fixtures, timeout_sec=30)

    result = validate_evidence(hunt, "H1")

    assert result["key_a_passed"] is True
    assert result["evidence_count"] > 0
    assert result["result_count"] != "unknown"

    val_file = hunt / "validation-H1.json"
    assert val_file.exists()
    saved = json.loads(val_file.read_text())
    assert saved["key_a_passed"] is True


def test_validate_fails_when_no_evidence(tmp_path):
    hunt = _setup_hunt(tmp_path)
    # Don't run any experiment — no evidence file

    result = validate_evidence(hunt, "H1")

    assert result["key_a_passed"] is False
    assert "no evidence file" in result.get("reason", "").lower()


def test_validate_fails_when_result_unknown(tmp_path):
    """Spec §6.5 — result_count='unknown' means experiment didn't complete."""
    hunt = _setup_hunt(tmp_path)
    # Write a valid evidence file so validation reaches the result_count check
    # (otherwise it returns early with "no evidence file" and never exercises
    # the result_count guard — a false-positive test).
    evidence_dir = hunt / "raw-evidence"
    evidence_dir.mkdir(exist_ok=True)
    record = {
        "record_id": "EV-H1-000",
        "evidence_class": "L0",
        "tool": "rg",
        "claim_ref": "H1",
        "fact_kind": "text_match",
        "location": "src/seed.c:4",
        "raw": {},
    }
    (evidence_dir / "H1.jsonl").write_text(json.dumps(record) + "\n")
    # Write a run record with result_count=unknown
    runs_dir = hunt / "runs"
    runs_dir.mkdir(exist_ok=True)
    import yaml
    (runs_dir / "run-fake.yaml").write_text(yaml.dump({
        "hypothesis_id": "H1", "tool": "rg", "result_count": "unknown",
        "timed_out": True, "exit_code": 124,
    }))

    result = validate_evidence(hunt, "H1")
    assert result["key_a_passed"] is False
    reason = result.get("reason", "").lower()
    assert "result_count" in reason or "unknown" in reason, (
        f"reason should mention result_count/unknown, got: {result.get('reason')!r}"
    )
