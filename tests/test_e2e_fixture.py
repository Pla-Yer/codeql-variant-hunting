# tests/test_e2e_fixture.py
"""Task 20: end-to-end S1 pipeline on a fixture CodeQL database.

Integration proof: build a tiny fixture DB from
patterns/ipc-ownership-guard/tests/s1-sibling/test.cpp, then run the full S1
sibling-discovery pipeline through the orchestrator:

    DB create -> init -> scope override -> P0 smoke -> S1a -> S1b
                -> materialize -> validate -> VERIFY baselines

and assert every stage is green with positive rows.

The final VERIFY step (Task-20 fix) re-runs `codeql test run` (NO --learn)
against the workspace mirror's generated .qll and asserts exit 0 — proving the
committed `.expected` baselines are reproducible (no silent drift). The test
queries import generated `.qll` (SiblingScope/SiblingModel/SiblingIdentity)
that init_hunt.py + materialize_sibling_model.py write into the workspace
mirror (`<hunt>/queries/`) but that are absent from the committed pattern
qlpack; the verify copies the test pack INTO the mirror qlpack so CodeQL gets
both the cpp extractor context and the .qll imports in one qlpack.

FIXTURE-SPECIFIC OVERRIDES (workspace copy only; the real profile.yaml and
production SiblingScope are untouched):
  1. SiblingScope.qll  -- the production scope is
      'foundation/graphic/graphic_2d/%_stub.cpp', which the fixture (at
      patterns/.../tests/s1-sibling/test.cpp) never matches, so S1a would
      return 0 rows. Regenerate SiblingScope.qll with include='%.cpp' (no
      excludes) so the fixture's 'test.cpp' relative path matches.
  2. known-source-sibling canary -- the non-fixture canary selects ReadInt32
      source and expects decision=keep. The fixture has TWO ReadInt32 sources
      (keep@39 in StubAlias and reply-drop@47 in StubReply) in the SAME file,
      so the bare selector over-matches. Pin it to the keep callsite via
      start_line, per the profile's documented 'start_line added per-target
      when stable' disambiguator.
  3. Baseline stages P0/R0/Q0..Q5/A6 + exploratory/high-confidence probes +
      empty candidates/ -- validate_hunt requires the full stage set; the S1
      pipeline is the real e2e, the base stages are structural stubs so the
      completion model passes. (S1a/S1b are NOT stubbed.)

The fixture .cpp is self-contained (typedef'd uint64_t/int32_t, no <cstdint>)
so both the g++ e2e DB and the EDG test-extractor DB compile it.
"""
import json
import shutil
import subprocess
import sys
from pathlib import Path

import pytest
import yaml

REPO = Path(__file__).resolve().parent.parent
CODEQL = shutil.which("codeql")
SRC = REPO / "patterns" / "ipc-ownership-guard" / "tests" / "s1-sibling" / "test.cpp"

# Fixture line constants (properties of the committed test.cpp; if the fixture
# is edited these must be re-derived via `grep -n ReadUint64/ReadInt32`).
SEED_LINE = 29          # data.ReadUint64(id)  -- Stub
KEEP_READINT32_LINE = 39  # a.ReadInt32(...)    -- StubAlias (decision=keep)

BASE_STAGES = ["P0", "R0", "Q0", "Q1", "Q2", "Q3", "Q4a", "Q5", "A6"]


def _need_tools():
    if CODEQL is None:
        return "codeql CLI not available"
    if shutil.which("g++") is None:
        return "g++ not available"
    return None


def _override_scope(hunt: Path) -> None:
    import generate_sibling_scope as g
    sd = {
        "scope": {"pattern_syntax": "codeql_matches", "include": ["%.cpp"], "exclude": []},
        "challenge_scope": {"pattern_syntax": "codeql_matches", "include": ["%.cpp"], "exclude": []},
    }
    g.generate_sibling_scope(sd, hunt / "queries" / "SiblingScope.qll")


def _override_canary(hunt: Path) -> None:
    prof = yaml.safe_load((hunt / "profile.yaml").read_text())
    for c in prof["sibling_discovery"]["known_canaries"]:
        if c.get("id") == "known-source-sibling":
            c.setdefault("selector", {})["start_line"] = KEEP_READINT32_LINE
        # seed-source selects ReadUint64; the fixture now has TWO ReadUint64
        # sources (data@29 keep + reply@drop) sharing the same api_qualified_name,
        # so the bare selector over-matches the drop row. Pin to the keep line
        # (Task-20 disambiguator pattern; production seed line differs, applied
        # to the workspace copy only).
        if c.get("id") == "seed-source":
            c.setdefault("selector", {})["start_line"] = SEED_LINE
    (hunt / "profile.yaml").write_text(yaml.dump(prof, sort_keys=False))


def _write_baseline(hunt: Path) -> None:
    for s in BASE_STAGES:
        (hunt / f"stage-{s}.yaml").write_text(yaml.dump({
            "stage": s, "status": "complete", "method": f"{s.lower()}-fixture-stub",
            "scope": "fixture-db", "runtime_seconds": 0, "result_count": 0,
            "timeout": False, "artifacts": [], "fallback_reason": None, "limitations": [],
        }, sort_keys=False))
    (hunt / "candidates").mkdir(exist_ok=True)
    for track in ("exploratory", "high-confidence"):
        d = hunt / "queries" / track
        d.mkdir(parents=True, exist_ok=True)
        (d / "probe.ql").write_text("import cpp\nselect 1\n")


def _run(cmd, **kw):
    return subprocess.run(cmd, cwd=REPO, capture_output=True, text=True, **kw)


def _build_fixture_workspace(tmp_path):
    """Run the S1 pipeline (DB create -> init -> overrides -> P0 smoke -> S1a
    -> S1b -> materialize) so the workspace mirror at <hunt>/queries/ holds
    the GENERATED .qll: SiblingScope [%.cpp fixture override], SiblingIdentity
    [L0 generic, copied by init], SiblingModel [materialized from the fixture
    keep set]. init_hunt.py also copies the test pack to <hunt>/tests/. The
    mirror qlpack (<hunt>/queries/qlpack.yml, extractor: cpp) + generated .qll
    are what the baseline VERIFY step re-runs `codeql test run` against.
    Returns (hunt, db)."""
    db = tmp_path / "db"
    # Step 1: build the fixture DB with g++ (single self-contained .cpp).
    r = _run([CODEQL, "database", "create", "--language=cpp",
              f"--source-root={SRC.parent}", "--command=g++ -c test.cpp -o /dev/null",
              "--overwrite", str(db)])
    assert r.returncode == 0, f"DB create failed:\n{r.stderr}"

    # Step 2: init the hunt workspace.
    hunt = tmp_path / "hunt"
    r = _run([sys.executable, "scripts/run_hunt.py", "init",
              "--pattern", "ipc-ownership-guard", "--output", str(hunt),
              "--seed-id", "t", "--seed-file", "test.cpp",
              "--seed-line", str(SEED_LINE),
              "--source-function", "ReadUint64",
              "--database", str(db), "--database-mode", "none"])
    assert r.returncode == 0, f"init failed:\n{r.stderr}"

    # Fixture-specific overrides (documented in the module docstring).
    sys.path.insert(0, str(REPO / "scripts"))
    _override_scope(hunt)
    _override_canary(hunt)
    _write_baseline(hunt)

    # Step 3: P0 smoke (spec-API compile + positive-row gate).
    r = _run([sys.executable, "scripts/run_spec_api_smoke.py", "--db", str(db)])
    assert r.returncode == 0, f"smoke failed:\n{r.stderr}"

    # Step 4: S1a (sibling shape inventory).
    r = _run([sys.executable, "scripts/run_hunt.py", "execute", "--db", str(db),
              "--query", "queries/s1a-sibling-shape-inventory.ql", "--stage", "S1a",
              "--hunt-dir", str(hunt), "--timeout", "180"])
    assert r.returncode == 0, f"S1a failed:\n{r.stderr}"
    s1a = yaml.safe_load((hunt / "stage-S1a.yaml").read_text())
    assert s1a["status"] == "complete" and s1a["result_count"] >= 3

    # Step 5: S1b (sibling classify).
    r = _run([sys.executable, "scripts/run_hunt.py", "execute", "--db", str(db),
              "--query", "queries/s1b-sibling-classify.ql", "--stage", "S1b",
              "--hunt-dir", str(hunt), "--timeout", "180"])
    assert r.returncode == 0, f"S1b failed:\n{r.stderr}"

    # Step 6: materialize (validate -> generate -> compile -> atomic replace).
    r = _run([sys.executable, "scripts/materialize_sibling_model.py", str(hunt)])
    assert r.returncode == 0, f"materialize failed:\n{r.stderr}"
    s1b = yaml.safe_load((hunt / "stage-S1b.yaml").read_text())
    assert s1b["status"] == "complete", f"S1b not complete: {s1b}"
    manifest = json.loads((hunt / "results" / "sibling-model-manifest.json").read_text())
    assert manifest["keep_candidate_count"] >= 1

    return hunt, db


def _verify_expected_baselines(hunt: Path) -> None:
    """Re-verify the committed `.expected` baselines via `codeql test run`
    (NO --learn) against the workspace mirror's generated .qll, and assert
    exit 0.

    The S1a/S1b/q1/q5f test queries import GENERATED .qll modules
    (SiblingScope, SiblingModel, SiblingIdentity) that init_hunt.py +
    materialize_sibling_model.py write into the workspace mirror
    (<hunt>/queries/) but that are absent from the committed pattern qlpack,
    so a plain `codeql test run patterns/.../tests/s1-sibling/` cannot resolve
    the imports (and is "not in a QL pack" for extractor detection). To
    re-verify, the test pack is copied INTO the mirror qlpack at
    <hunt>/queries/tests/s1-sibling/ (giving CodeQL both the cpp extractor
    context and the .qll imports in one qlpack), then `codeql test run`
    (no --learn) is run; exit 0 proves the learned .expected match the actual
    output of the generated .qll — i.e. the baselines are reproducible.

    Drift-sensitivity is real: corrupting a .expected in the copied pack
    flips this same command to FAILED(RESULT) (verified during development).
    If this assertion fails, the baselines have drifted — a real finding, not
    a flaky test.
    """
    mirror = hunt / "queries"
    tp_dest = mirror / "tests" / "s1-sibling"
    tp_dest.parent.mkdir(parents=True, exist_ok=True)
    if tp_dest.exists():
        shutil.rmtree(tp_dest)
    shutil.copytree(hunt / "tests" / "s1-sibling", tp_dest)
    r = subprocess.run([CODEQL, "test", "run", str(tp_dest)],
                       capture_output=True, text=True, cwd=str(mirror))
    assert r.returncode == 0, (
        "codeql test run (verify, no --learn) FAILED — baselines drifted "
        "against the generated .qll:\n" + r.stdout + "\n" + r.stderr)


def _run_q1_emit_q1_sibling_csv(hunt: Path, db: Path) -> None:
    """Run the Q1 test query against the mirror qlpack and decode to
    results/q1-sibling.csv (the I3 provenance artifact).

    The Q1 query imports GENERATED .qll (SiblingModel with
    siblingDiscoveryRecord) that lives in <hunt>/queries/ but the query sits in
    <hunt>/tests/s1-sibling/ (a separate test pack). To resolve imports the
    test pack is copied INTO the mirror qlpack at <hunt>/queries/tests/s1-sibling/
    (same copy strategy as _verify_expected_baselines), then `codeql query run`
    + `codeql bqrs decode` produce the CSV. No stage YAML is written —
    q1-sibling.csv is a provenance artifact, not a stage result."""
    import csv as _csv
    mirror = hunt / "queries"
    tp_dest = mirror / "tests" / "s1-sibling"
    tp_dest.parent.mkdir(parents=True, exist_ok=True)
    if tp_dest.exists():
        shutil.rmtree(tp_dest)
    shutil.copytree(hunt / "tests" / "s1-sibling", tp_dest)
    q1_ql = tp_dest / "q1-sibling-test.ql"
    bqrs = hunt / "results" / "q1-sibling.bqrs"
    csv_p = hunt / "results" / "q1-sibling.csv"
    r = subprocess.run([CODEQL, "query", "run", "--database", str(db),
                        "--threads", "0", "--output", str(bqrs), str(q1_ql)],
                       cwd=str(mirror), capture_output=True, text=True)
    assert r.returncode == 0, f"Q1 run failed:\n{r.stdout}\n{r.stderr}"
    r = subprocess.run([CODEQL, "bqrs", "decode", "--format", "csv",
                        "--output", str(csv_p), str(bqrs)],
                       capture_output=True, text=True)
    assert r.returncode == 0, f"Q1 decode failed:\n{r.stderr}"


def test_e2e_s1_pipeline_on_fixture(tmp_path):
    skip = _need_tools()
    if skip:
        pytest.skip(skip)

    hunt, db = _build_fixture_workspace(tmp_path)

    # Step 6.5: run Q1 — emits results/q1-sibling.csv (one row per kept sibling
    # callsite, joined to siblingDiscoveryRecord). This is the I3 provenance
    # artifact the validator compares against the s1b keep set.
    _run_q1_emit_q1_sibling_csv(hunt, db)

    # Step 7: validate (full hunt completion: schema + S1 invariants + I3 +
    # canaries). With q1-sibling.csv present, check_q1_sibling_subset_s1b_keep
    # is now load-bearing.
    r = _run([sys.executable, "scripts/validate_hunt.py", str(hunt)])
    assert r.returncode == 0, f"validate failed:\n{r.stdout}\n{r.stderr}"

    # Step 8: positive-row assertions on the canonical S1a/S1b CSVs + I3.
    from sibling_csv import read_canonical, candidate_key
    a = read_canonical(hunt / "results" / "s1a.csv")
    b = read_canonical(hunt / "results" / "s1b.csv")
    a_names = {row["base_name"] for row in a}
    assert "ReadUint64" in a_names and "ReadInt32" in a_names and "ClearUifirstCache" in a_names
    keep = {row["base_name"] for row in b if row["decision"] == "keep"}
    assert "ReadUint64" in keep and "ReadInt32" in keep and "ClearUifirstCache" in keep

    # I3 directly: q1-sibling.csv {(candidate_key, role)} == s1b keep set.
    # Fixture keep_count=3 (ReadUint64+ClearUifirstCache+ReadInt32).
    import csv as _csv
    q1_pairs = []
    with (hunt / "results" / "q1-sibling.csv").open() as f:
        reader = _csv.reader(f)
        next(reader, None)  # header
        for row in reader:
            if len(row) >= 2:
                q1_pairs.append((row[0], row[1]))
    keep_pairs = {(candidate_key(r), r.get("candidate_role", ""))
                  for r in b if r.get("decision") == "keep"}
    assert len(q1_pairs) == 3, f"expected 3 q1-sibling rows, got {len(q1_pairs)}"
    assert set(q1_pairs) == keep_pairs, (
        "I3 mismatch: q1-sibling.csv keep set != s1b keep set\n"
        f"q1={set(q1_pairs)}\nkeep={keep_pairs}")

    # Step 9: VERIFY the committed .expected baselines re-verify via
    # `codeql test run` (NO --learn) against the workspace mirror's generated
    # .qll. Closes the Task-20 finding: --learn wrote the .expected, but no
    # verify step re-ran `codeql test run` afterward, so baselines could drift
    # undetected. This proves they are reproducible.
    _verify_expected_baselines(hunt)


def test_committed_expected_files_have_positive_rows():
    """The deferred .expected baselines (learned via `codeql test run --learn`)
    must exist and contain positive rows for the seed/sibling candidates."""
    d = REPO / "patterns" / "ipc-ownership-guard" / "tests" / "s1-sibling"
    expected = {
        "s1a-inventory-test.expected": {"ReadUint64", "ReadInt32", "ClearUifirstCache"},
        "s1b-classify-test.expected": {"ReadUint64", "ReadInt32", "ClearUifirstCache"},
        # q1-sibling-test.ql (Task 23) now SELECTs the q1-sibling.csv provenance
        # schema (candidate_key/role/shape_id/reason_code/...), not function-name
        # pairs — so its .expected carries role + reason_code tokens, not API
        # names. "source"/"sink" + "SOURCE_KEEP" prove the 3 keep rows.
        "q1-sibling-test.expected": {"source", "sink", "SOURCE_KEEP"},
        "q5f-test.expected": {"ReadRaw"},
    }
    for name, need in expected.items():
        p = d / name
        assert p.exists(), f"missing {name}"
        text = p.read_text()
        assert not text.startswith("ERROR"), f"{name} is an error baseline:\n{text}"
        for token in need:
            assert token in text, f"{name}: expected '{token}' in positive rows:\n{text}"


def test_expected_baselines_reverify(tmp_path):
    """Dedicated baseline-reverification (standalone form of step 9 in
    test_e2e_s1_pipeline_on_fixture): regenerate the .qll into the workspace
    mirror via the full S1 pipeline, then run `codeql test run` (NO --learn)
    and assert exit 0. The committed .expected must re-verify against the
    generated .qll — not merely exist with positive rows."""
    skip = _need_tools()
    if skip:
        pytest.skip(skip)
    hunt, _db = _build_fixture_workspace(tmp_path)
    _verify_expected_baselines(hunt)
