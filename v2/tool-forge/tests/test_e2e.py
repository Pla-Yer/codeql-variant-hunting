"""End-to-end test: init case → run rg → validate evidence (spec §10, L0 only).

This proves the FORGE skeleton works: case contract → hypothesis → rg experiment
→ evidence records → Key A validation. L0 text evidence only; L1–L5 come in
Plan 2 (CodeQL) and Plan 3 (runtime).
"""
import json
from pathlib import Path

import yaml

from forge.cli.init_case import init_case
from forge.cli.run_experiment import run_experiment
from forge.cli.validate_evidence import validate_evidence

FIXTURES = Path(__file__).parent / "fixtures" / "sample-code"


def test_full_l0_flow(tmp_path):
    # 1. Create case.yaml
    case_yaml = tmp_path / "case.yaml"
    case_yaml.write_text(yaml.dump({
        "case_id": "e2e-pid-binding",
        "seed": {
            "location": "src/seed.c",
            "function": "OnRemoteRequest",
            "line_from_db": 4,
            "root_safety_semantic": "ClearUifirstCache called with unbound PID",
        },
        "relation_to_seed": "direct",
        "shared_invariant": "Cross-process identity must verify PID == caller.",
        "positive_anchors": [
            {"function": "OnRemoteRequest", "line_from_db": 4, "why_anchor": "seed"},
        ],
        "safe_contrasts": [],
        "bridge_required": True,
    }, allow_unicode=True))

    # 2. Init workspace
    hunt = tmp_path / "hunt"
    init_case(case_path=case_yaml, hypotheses_dir=None, output_dir=hunt)
    assert (hunt / "case.yaml").exists()

    # 3. Write hypothesis
    (hunt / "hypotheses" / "hypothesis-H1.yaml").write_text(yaml.dump({
        "id": "H1",
        "claim": "ClearUifirstCache called without PID binding",
        "relation_to_seed": "direct",
        "shared_invariant": "Cross-process identity must verify PID == caller.",
        "positive_anchors": ["seed"],
        "safe_contrasts": [],
        "minimum_evidence": ["L0"],
        "falsified_if": ["no ClearUifirstCache calls without guard"],
        "bridge_required": True,
        "tool_escalation": [{"stage": "recall", "tools": ["rg"]}],
    }, allow_unicode=True))

    # 4. Run rg experiment
    run_experiment(hunt, "H1", "rg", FIXTURES, timeout_sec=30)
    evidence_file = hunt / "raw-evidence" / "H1.jsonl"
    assert evidence_file.exists()
    records = [json.loads(l) for l in evidence_file.read_text().strip().split("\n")]
    assert len(records) > 0
    assert all(r["evidence_class"] == "L0" for r in records)

    # 5. Validate (Key A)
    result = validate_evidence(hunt, "H1")
    assert result["key_a_passed"] is True
    assert result["evidence_count"] > 0

    # 6. Validation file persisted
    val_file = hunt / "validation-H1.json"
    assert val_file.exists()
    saved = json.loads(val_file.read_text())
    assert saved["key_a_passed"] is True
