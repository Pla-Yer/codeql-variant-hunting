# tests/test_validate_s1.py
"""Task 16: validator S1 invariants.

Covers profile-aware REQUIRED_STAGES (S1a/S1b required IFF
sibling_discovery.enabled), candidate-set equality (I1), candidate-key
uniqueness (I2), S1b decision functional, materialized-model hash match, and
S1 canaries (non-fixture canary selectors must hit the S1a/S1b CSVs with the
expected decision/reason_code).

check_q1_sibling_subset_s1b_keep (I3) is owned by Task 23 — it requires
q1-sibling.csv emitted by Q1 integration (Task 17), not yet built.

Backward-compat guard: a profile WITHOUT sibling_discovery must validate
unchanged without S1a/S1b (test_profile_without_sibling_discovery_passes_without_s1).
"""
import csv
import hashlib
import json
import shutil
import subprocess
import sys
from pathlib import Path

import yaml

REPO = Path(__file__).resolve().parent.parent
VALIDATOR = REPO / "scripts" / "validate_hunt.py"
PROFILE_SRC = REPO / "patterns" / "ipc-ownership-guard" / "profile.yaml"
sys.path.insert(0, str(REPO / "scripts"))

BASE_STAGES = ["P0", "R0", "Q0", "Q1", "Q2", "Q3", "Q4a", "Q5", "A6"]

COMMON = [
    "relative_file", "start_line", "start_column", "end_line", "end_column",
    "candidate_role", "shape_id", "declaration_kind", "qualified_name",
    "namespace_qualified_name", "declaring_type_qualified_name", "base_name",
    "return_type", "ordered_parameter_types", "parameter_count",
    "member_this_type", "ref_qualifier", "declaration_relative_file",
    "declaration_start_line", "declaration_start_column",
]
S1B_FIELDS = COMMON + ["decision", "reason_code", "reason_detail",
                       "receiver_class", "receiver_reason"]


def _row(qualified_name="OHOS::MessageParcel::ReadUint64", role="source",
         shape_id="reference_parameter_write", start_line=10, **overrides):
    r = {
        "relative_file": "a.cpp", "start_line": str(start_line),
        "start_column": "3", "end_line": str(start_line), "end_column": "20",
        "candidate_role": role, "shape_id": shape_id, "declaration_kind": "member",
        "qualified_name": qualified_name, "namespace_qualified_name": "OHOS",
        "declaring_type_qualified_name": "OHOS::MessageParcel", "base_name": "ReadUint64",
        "return_type": "void", "ordered_parameter_types": "int32_t &",
        "parameter_count": "1", "member_this_type": "OHOS::MessageParcel*",
        "ref_qualifier": "none", "declaration_relative_file": "a.cpp",
        "declaration_start_line": "5", "declaration_start_column": "1",
    }
    r.update(overrides)
    return r


def _write_csv(path, fields, rows):
    with path.open("w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=fields, extrasaction="ignore")
        w.writeheader()
        w.writerows(rows)


def _write_stage(h, stage, status="complete", method="m", artifacts=None, **extra):
    d = {"stage": stage, "status": status, "method": method,
         "artifacts": artifacts or []}
    d.update(extra)
    (h / f"stage-{stage}.yaml").write_text(yaml.dump(d, sort_keys=False))


def _make_valid_baseline(h):
    """A hunt that passes the base validator (no sibling discovery)."""
    for s in BASE_STAGES:
        _write_stage(h, s)
    (h / "candidates").mkdir()
    (h / "queries" / "exploratory").mkdir(parents=True)
    (h / "queries" / "high-confidence").mkdir(parents=True)
    (h / "queries" / "exploratory" / "probe.ql").write_text("import cpp\nselect 1\n")
    (h / "queries" / "high-confidence" / "probe.ql").write_text("import cpp\nselect 1\n")


def _write_profile(h, enabled=True, canaries=None):
    (h / "profile.yaml").write_text(yaml.dump({
        "name": "test", "language": "cpp",
        "sibling_discovery": {"enabled": enabled, "known_canaries": canaries or []},
    }, sort_keys=False))


def _write_manifest(h, model_bytes, keep_count):
    man = {
        "schema_version": 1,
        "s1a_csv_canonical_hash": "stub",
        "s1b_csv_canonical_hash": "stub",
        "model_hash": hashlib.sha256(model_bytes).hexdigest(),
        "keep_candidate_count": keep_count,
    }
    (h / "results" / "sibling-model-manifest.json").write_text(json.dumps(man, indent=2))


# Rows matching the three enforced (non-fixture) canaries in the real profile.
CANARY_ROWS = [
    _row(qualified_name="OHOS::MessageParcel::ReadUint64", role="source",
         shape_id="reference_parameter_write", start_line=10,
         decision="keep", reason_code="SOURCE_KEEP"),
    _row(qualified_name="OHOS::Rosen::ClearUifirstCache", role="sink",
         shape_id="sink_callsite", start_line=20,
         decision="keep", reason_code="SINK_COOCCURRENCE_CANDIDATE"),
    _row(qualified_name="OHOS::MessageParcel::ReadInt32", role="source",
         shape_id="reference_parameter_write", start_line=30,
         decision="keep", reason_code="SOURCE_KEEP"),
]

_MODEL = b"import cpp\npredicate isSiblingSourceCall(FunctionCall fc) { none() }\n"


def _make_valid_s1(h, rows=None):
    """Add a complete, internally-consistent S1a/S1b layer to a baseline hunt."""
    rows = rows if rows is not None else CANARY_ROWS
    _write_stage(h, "S1a", method="s1a-inventory")
    _write_stage(h, "S1b", method="s1b-classify")
    (h / "results").mkdir(parents=True)
    _write_csv(h / "results" / "s1a.csv", COMMON, rows)
    _write_csv(h / "results" / "s1b.csv", S1B_FIELDS, [dict(r) for r in rows])
    (h / "queries").mkdir(parents=True, exist_ok=True)
    (h / "queries" / "SiblingModel.qll").write_bytes(_MODEL)
    keep = sum(1 for r in rows if r.get("decision") == "keep")
    _write_manifest(h, _MODEL, keep)


def _run(h):
    return subprocess.run([sys.executable, str(VALIDATOR), str(h)],
                          capture_output=True, text=True)


# ===== backward-compat guards (must pass unchanged) =====

def test_profile_without_sibling_discovery_passes_without_s1(tmp_path):
    """No profile.yaml -> S1a/S1b not required; base hunt is valid."""
    h = tmp_path / "hunt"; h.mkdir()
    _make_valid_baseline(h)
    r = _run(h)
    assert r.returncode == 0, f"stdout:\n{r.stdout}\nstderr:\n{r.stderr}"


def test_profile_with_sibling_disabled_passes_without_s1(tmp_path):
    """sibling_discovery.enabled=false -> S1a/S1b not required."""
    h = tmp_path / "hunt"; h.mkdir()
    _make_valid_baseline(h)
    _write_profile(h, enabled=False)
    r = _run(h)
    assert r.returncode == 0, r.stdout


# ===== profile-aware REQUIRED_STAGES =====

def test_profile_with_sibling_enabled_requires_s1a_s1b(tmp_path):
    """sibling_discovery.enabled=true but no S1a/S1b stage files -> error."""
    h = tmp_path / "hunt"; h.mkdir()
    _make_valid_baseline(h)
    _write_profile(h, enabled=True)
    r = _run(h)
    assert r.returncode == 1
    assert "stage-S1a.yaml" in r.stdout
    assert "stage-S1b.yaml" in r.stdout


def test_s1_skipped_when_s1b_blocked(tmp_path):
    """S1a degraded + S1b blocked -> S1 invariants skipped (CSVs may be absent),
    base hunt still valid."""
    h = tmp_path / "hunt"; h.mkdir()
    _make_valid_baseline(h)
    _write_profile(h, enabled=True)
    _write_stage(h, "S1a", status="degraded", method="s1a-inventory",
                 fallback_reason="timeout", limitations=["db too large"])
    # blocked_by recorded in schema-valid `notes` (the field is not in
    # stage-status.schema.json, so it cannot live as a top-level key now that
    # S1b is schema-validated like every other stage).
    _write_stage(h, "S1b", status="blocked", method="s1b-classify",
                 notes=["blocked_by: S1a"])
    r = _run(h)
    assert r.returncode == 0, r.stdout


# ===== S1 invariants (positive) =====

def test_s1_invariants_pass_when_complete(tmp_path):
    """S1a/S1b complete + matching CSVs + valid manifest -> valid."""
    h = tmp_path / "hunt"; h.mkdir()
    _make_valid_baseline(h)
    _write_profile(h, enabled=True)
    _make_valid_s1(h)
    r = _run(h)
    assert r.returncode == 0, r.stdout


# ===== S1 invariants (negative — these are the TDD red->green tests) =====

def test_s1_candidate_set_mismatch_fails(tmp_path):
    """S1a != S1b candidate sets -> check_s1_candidate_sets_equal error (I1)."""
    h = tmp_path / "hunt"; h.mkdir()
    _make_valid_baseline(h)
    _write_profile(h, enabled=True)
    _make_valid_s1(h)
    extra = _row(qualified_name="OHOS::X::Extra", role="sink", start_line=99,
                 decision="drop", reason_code="EXTRA")
    _write_csv(h / "results" / "s1b.csv", S1B_FIELDS, CANARY_ROWS + [extra])
    r = _run(h)
    assert r.returncode == 1
    assert "check_s1_candidate_sets_equal" in r.stdout


def test_s1_candidate_key_collision_fails(tmp_path):
    """Duplicate candidate keys in s1b -> check_s1_candidate_keys_unique error (I2).

    s1a and s1b both contain the same duplicated row so candidate-set equality
    holds (sorted key lists are equal); the collision is isolated to I2."""
    h = tmp_path / "hunt"; h.mkdir()
    _make_valid_baseline(h)
    _write_profile(h, enabled=True)
    dup = [CANARY_ROWS[0], dict(CANARY_ROWS[0])]
    _make_valid_s1(h, rows=dup)
    r = _run(h)
    assert r.returncode == 1
    assert "check_s1_candidate_keys_unique" in r.stdout


def test_s1b_decision_invalid_fails(tmp_path):
    """S1b row with empty decision / missing reason_code -> decision_functional error."""
    h = tmp_path / "hunt"; h.mkdir()
    _make_valid_baseline(h)
    _write_profile(h, enabled=True)
    rows = [dict(r) for r in CANARY_ROWS]
    rows[0]["decision"] = ""
    rows[0].pop("reason_code", None)
    _make_valid_s1(h, rows=rows)
    r = _run(h)
    assert r.returncode == 1
    assert "check_s1b_decision_functional" in r.stdout


def test_materialized_model_hash_mismatch_fails(tmp_path):
    """Active SiblingModel.qll hash != manifest model_hash -> error."""
    h = tmp_path / "hunt"; h.mkdir()
    _make_valid_baseline(h)
    _write_profile(h, enabled=True)
    _make_valid_s1(h)
    (h / "queries" / "SiblingModel.qll").write_bytes(b"// tampered\n")
    r = _run(h)
    assert r.returncode == 1
    assert "check_materialized_model" in r.stdout


def test_materialized_model_missing_manifest_fails(tmp_path):
    """S1b complete but manifest absent -> error."""
    h = tmp_path / "hunt"; h.mkdir()
    _make_valid_baseline(h)
    _write_profile(h, enabled=True)
    _make_valid_s1(h)
    (h / "results" / "sibling-model-manifest.json").unlink()
    r = _run(h)
    assert r.returncode == 1
    assert "check_materialized_model" in r.stdout


# ===== S1 canaries (real profile) =====

def test_s1_canaries_pass_with_real_profile(tmp_path):
    """All three enforced canaries hit with expected decision/reason_code."""
    h = tmp_path / "hunt"; h.mkdir()
    _make_valid_baseline(h)
    shutil.copy2(PROFILE_SRC, h / "profile.yaml")
    _make_valid_s1(h)
    r = _run(h)
    assert r.returncode == 0, r.stdout


def test_s1_canaries_missing_seed_source_fails(tmp_path):
    """seed-source canary (ReadUint64) expects s1a=hit; omit its row -> error."""
    h = tmp_path / "hunt"; h.mkdir()
    _make_valid_baseline(h)
    shutil.copy2(PROFILE_SRC, h / "profile.yaml")
    _make_valid_s1(h, rows=CANARY_ROWS[1:])  # drop ReadUint64
    r = _run(h)
    assert r.returncode == 1
    assert "check_s1_canaries" in r.stdout
    assert "seed-source" in r.stdout


def test_s1_canaries_wrong_decision_fails(tmp_path):
    """known-source-sibling canary expects s1b_decision=keep; flip to drop -> error."""
    h = tmp_path / "hunt"; h.mkdir()
    _make_valid_baseline(h)
    shutil.copy2(PROFILE_SRC, h / "profile.yaml")
    rows = [dict(r) for r in CANARY_ROWS]
    rows[2]["decision"] = "drop"
    rows[2]["reason_code"] = "SOURCE_RECEIVER_KNOWN_NON_INPUT"
    _make_valid_s1(h, rows=rows)
    r = _run(h)
    assert r.returncode == 1
    assert "check_s1_canaries" in r.stdout


def test_s1_canaries_fixture_only_skipped(tmp_path):
    """fixture_only canaries (reply-negative) are NOT enforced on real runs.

    The reply-negative canary selects ReadInt32 source and expects decision=drop,
    but our known-source-sibling row (ReadInt32, decision=keep) matches its
    selector. If fixture_only weren't skipped, this would error. Assert exit 0."""
    h = tmp_path / "hunt"; h.mkdir()
    _make_valid_baseline(h)
    shutil.copy2(PROFILE_SRC, h / "profile.yaml")
    _make_valid_s1(h)  # all three enforced canaries pass; reply-negative skipped
    r = _run(h)
    assert r.returncode == 0, r.stdout


# ===== I-2: S1 stages are schema-validated like every other stage =====

def test_s1b_invalid_status_now_schema_validated(tmp_path):
    """I-2: removing the S1-stage schema-skip means an S1b stage carrying an
    invalid status is now caught by schema validation (S1a/S1b are in the
    stage enum; status enum has query_complete/blocked/invalidated). Before
    the fix the skip hid this; now S1 stages validate like every other stage."""
    h = tmp_path / "hunt"; h.mkdir()
    _make_valid_baseline(h)
    _write_profile(h, enabled=True)
    _write_stage(h, "S1a", method="s1a-inventory")  # status=complete (valid)
    _write_stage(h, "S1b", status="totally_bogus", method="s1b-classify")  # invalid
    r = _run(h)
    assert r.returncode == 1
    assert "schema violation" in r.stdout
    assert "S1b" in r.stdout


# ===== Concern #2: a REAL materialized stage-S1b.yaml must pass full validation =====
#
# The I-2 fix un-skipped S1-stage schema validation. That exposed a latent
# producer/schema mismatch: materialize_sibling_model._finalize overwrites
# stage-S1b.yaml with a shape that omits the schema-REQUIRED method/artifacts and
# adds materialization_status/reason_code/reason_detail/manifest/blocked_by
# (forbidden under additionalProperties:false). No test ran the FULL validator
# on a materialized S1b, so the suite was green but `run_hunt validate` after
# S1b materialization would fail. These tests close that gap: they drive the
# REAL materializer to produce a stage-S1b.yaml, then run the FULL validator
# (schema check + S1 invariants) on it and assert no schema-violation error.

def _make_materializable_hunt(h, rows=None):
    """Baseline hunt + real profile + S1a(complete)/S1b(query_complete) +
    matching CSVs, ready for materialize_sibling_model.materialize() to consume
    and produce a REAL materialized stage-S1b.yaml (overwriting query_complete)."""
    rows = rows if rows is not None else CANARY_ROWS
    _make_valid_baseline(h)
    shutil.copy2(PROFILE_SRC, h / "profile.yaml")
    _write_stage(h, "S1a", status="complete", method="s1a-inventory")
    _write_stage(h, "S1b", status="query_complete", method="s1b-classify")
    (h / "results").mkdir(parents=True, exist_ok=True)
    _write_csv(h / "results" / "s1a.csv", COMMON, rows)
    _write_csv(h / "results" / "s1b.csv", S1B_FIELDS, [dict(r) for r in rows])


def test_materialized_s1b_complete_passes_full_validation(tmp_path, monkeypatch):
    """Concern #2 (primary): a REAL materialized stage-S1b.yaml (status=complete,
    with manifest + model, written by _finalize) must pass the FULL validator
    (schema check + S1 invariants). Before the fix _finalize omitted
    method/artifacts and added materialization_status/reason_code/reason_detail/
    manifest — all rejected by additionalProperties:false."""
    h = tmp_path / "hunt"; h.mkdir()
    _make_materializable_hunt(h)
    import materialize_sibling_model as m
    monkeypatch.setattr(m, "_compile_check", lambda model: 0)
    monkeypatch.setattr(m, "_semantic_probe", lambda hunt, keep: (0, keep))
    rc = m.materialize(h)
    assert rc == 0, f"materialize failed rc={rc}"
    s = yaml.safe_load((h / "stage-S1b.yaml").read_text())
    assert s["status"] == "complete"
    # producer fix: the materialized S1b carries method + artifacts
    assert s.get("method") == "materialize_sibling_model"
    assert isinstance(s.get("artifacts"), list) and s["artifacts"]
    assert (h / "results" / "sibling-model-manifest.json").exists()
    # FULL validator (schema check + S1 invariants) on the materialized hunt
    r = _run(h)
    assert r.returncode == 0, f"validator failed:\n{r.stdout}\nstderr:\n{r.stderr}"
    assert "schema violation" not in r.stdout


def test_materialized_s1b_compile_failed_passes_schema_validation(tmp_path, monkeypatch):
    """Concern #2: a materialized stage-S1b.yaml with status=compile_failed must
    pass schema validation (S1 invariants skip when S1b is not complete)."""
    h = tmp_path / "hunt"; h.mkdir()
    _make_materializable_hunt(h)
    import materialize_sibling_model as m
    monkeypatch.setattr(m, "_compile_check", lambda model: 1)  # compile fail
    monkeypatch.setattr(m, "_semantic_probe", lambda hunt, keep: (0, keep))
    rc = m.materialize(h)
    assert rc != 0
    s = yaml.safe_load((h / "stage-S1b.yaml").read_text())
    assert s["status"] == "compile_failed"
    assert s.get("method") == "materialize_sibling_model"
    r = _run(h)
    assert r.returncode == 0, f"validator failed:\n{r.stdout}"
    assert "schema violation" not in r.stdout


def test_materialized_s1b_error_passes_schema_validation(tmp_path, monkeypatch):
    """Concern #2: a materialized stage-S1b.yaml with status=error (candidate
    set mismatch path) must pass schema validation."""
    h = tmp_path / "hunt"; h.mkdir()
    _make_materializable_hunt(h)
    extra = _row(qualified_name="OHOS::X::Extra", role="sink", start_line=99,
                 decision="drop", reason_code="EXTRA")
    _write_csv(h / "results" / "s1b.csv", S1B_FIELDS, CANARY_ROWS + [extra])
    import materialize_sibling_model as m
    monkeypatch.setattr(m, "_compile_check", lambda model: 0)
    monkeypatch.setattr(m, "_semantic_probe", lambda hunt, keep: (0, keep))
    rc = m.materialize(h)
    assert rc != 0
    s = yaml.safe_load((h / "stage-S1b.yaml").read_text())
    assert s["status"] == "error"
    assert s.get("method") == "materialize_sibling_model"
    r = _run(h)
    assert r.returncode == 0, f"validator failed:\n{r.stdout}"
    assert "schema violation" not in r.stdout


def test_materialized_s1b_blocked_passes_schema_validation(tmp_path, monkeypatch):
    """Concern #2: a materialized stage-S1b.yaml with status=blocked (S1a not
    complete) must pass schema validation, including the blocked_by field."""
    h = tmp_path / "hunt"; h.mkdir()
    _make_materializable_hunt(h)
    _write_stage(h, "S1a", status="pending", method="s1a-inventory")
    import materialize_sibling_model as m
    rc = m.materialize(h)
    assert rc != 0
    s = yaml.safe_load((h / "stage-S1b.yaml").read_text())
    assert s["status"] == "blocked"
    assert s.get("blocked_by") == "S1a"
    assert s.get("method") == "materialize_sibling_model"
    r = _run(h)
    assert r.returncode == 0, f"validator failed:\n{r.stdout}"
    assert "schema violation" not in r.stdout


# ===== I3: q1-sibling.csv keep set == s1b keep set (Task 23) =====
#
# The Q1 test query joins its sibling callsites with siblingDiscoveryRecord
# (one disjunct per S1b keep row) and emits results/q1-sibling.csv. The I3
# invariant asserts {(candidate_key, role) in q1-sibling.csv} == {(candidate_key,
# role) in s1b.csv where decision=keep}. A generated model that omits a kept
# callsite OR matches an unkept one is caught here. The role is part of the key
# because a candidate could be classified as both source and sink.

def _write_q1_sibling_csv(h, rows):
    """Write results/q1-sibling.csv in the schema emitted by the Q1 query's
    SELECT (candidate_key, candidate_role, shape_id, classifier_reason_code,
    relative_file, start_line, start_column, q1_candidate_id). The validator
    reads columns 0 (candidate_key) and 1 (candidate_role) by position, so the
    header names are not load-bearing — the real codeql decoder emits camelCase
    bound-variable names; the test fixture mirrors the column ORDER."""
    from sibling_csv import candidate_key
    (h / "results").mkdir(parents=True, exist_ok=True)
    p = h / "results" / "q1-sibling.csv"
    fields = ["candidate_key", "candidate_role", "shape_id", "reason_code",
              "relative_file", "start_line", "start_column", "q1_candidate_id"]
    with p.open("w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=fields, extrasaction="ignore")
        w.writeheader()
        for r in rows:
            row = dict(r)
            row["candidate_key"] = r.get("candidate_key") or candidate_key(r)
            row["candidate_role"] = r.get("candidate_role", "")
            row["q1_candidate_id"] = "q1:" + str(r.get("start_line", ""))
            w.writerow(row)


def test_check_q1_sibling_subset_s1b_keep_pass(tmp_path):
    """I3: q1-sibling.csv {(candidate_key, role)} == s1b keep set -> valid."""
    h = tmp_path / "hunt"; h.mkdir()
    _make_valid_baseline(h)
    _write_profile(h, enabled=True)
    _make_valid_s1(h)
    keep = [r for r in CANARY_ROWS if r.get("decision") == "keep"]
    _write_q1_sibling_csv(h, keep)
    r = _run(h)
    assert r.returncode == 0, f"expected valid but:\n{r.stdout}\n{r.stderr}"


def test_check_q1_sibling_subset_s1b_keep_mismatch_fails(tmp_path):
    """I3: q1-sibling.csv has a (candidate_key, role) pair not in s1b keep set
    (a generated model that matches an unkept callsite) -> error, not warning."""
    h = tmp_path / "hunt"; h.mkdir()
    _make_valid_baseline(h)
    _write_profile(h, enabled=True)
    _make_valid_s1(h)
    keep = [dict(r) for r in CANARY_ROWS if r.get("decision") == "keep"]
    extra = dict(keep[0])
    extra["candidate_key"] = "deadbeef" * 16  # 96-hex-char, not in s1b keep set
    extra["start_line"] = "999"
    _write_q1_sibling_csv(h, keep + [extra])
    r = _run(h)
    assert r.returncode == 1, f"expected I3 error but got valid:\n{r.stdout}"
    assert "check_q1_sibling_subset_s1b_keep" in r.stdout


def test_check_q1_sibling_subset_s1b_keep_missing_callsite_fails(tmp_path):
    """I3: a kept s1b callsite absent from q1-sibling.csv (a generated model
    that omits a kept callsite) -> error."""
    h = tmp_path / "hunt"; h.mkdir()
    _make_valid_baseline(h)
    _write_profile(h, enabled=True)
    _make_valid_s1(h)
    keep = [r for r in CANARY_ROWS if r.get("decision") == "keep"]
    # Drop one keep row from q1-sibling.csv -> s1b keep set has a pair q1 lacks.
    _write_q1_sibling_csv(h, keep[:-1])
    r = _run(h)
    assert r.returncode == 1, f"expected I3 error but got valid:\n{r.stdout}"
    assert "check_q1_sibling_subset_s1b_keep" in r.stdout
