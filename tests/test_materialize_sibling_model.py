# tests/test_materialize_sibling_model.py
import sys; sys.path.insert(0, "scripts")
from pathlib import Path
import json, yaml, shutil, csv, subprocess
import pytest

def _write_csv(p, fields, rows):
    with p.open("w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=fields, extrasaction="ignore")
        w.writeheader(); w.writerows(rows)

COMMON = ["relative_file","start_line","start_column","end_line","end_column",
          "candidate_role","shape_id","declaration_kind","qualified_name",
          "namespace_qualified_name","declaring_type_qualified_name","base_name","return_type",
          "ordered_parameter_types","parameter_count","member_this_type","ref_qualifier",
          "declaration_relative_file","declaration_start_line","declaration_start_column"]
S1B_FIELDS = COMMON + ["decision","reason_code","reason_detail","receiver_class","receiver_reason"]

ROW = {"relative_file":"a.cpp","start_line":"10","start_column":"3","end_line":"10","end_column":"20",
       "candidate_role":"source","shape_id":"writable_first_lvalue_ref","declaration_kind":"member",
       "qualified_name":"OHOS::MessageParcel::ReadInt32","namespace_qualified_name":"OHOS",
       "declaring_type_qualified_name":"OHOS::MessageParcel","base_name":"ReadInt32","return_type":"void",
       "ordered_parameter_types":"int32_t &","parameter_count":"1","member_this_type":"OHOS::MessageParcel*",
       "ref_qualifier":"none","declaration_relative_file":"a.cpp","declaration_start_line":"5",
       "declaration_start_column":"1","decision":"keep","reason_code":"SOURCE_KEEP",
       "reason_detail":"x","receiver_class":"input","receiver_reason":"RECEIVER_DIRECT_INPUT"}

NONE_STUB = ("import cpp\nimport SiblingIdentity\n"
             "predicate isSiblingSourceCall(FunctionCall fc) { none() }\n"
             "predicate isSiblingSinkCall(FunctionCall fc) { none() }\n"
             "predicate siblingDiscoveryRecord(FunctionCall fc, string candidateKey, string candidateRole, string shapeId, string reasonCode) { none() }\n")

def test_candidate_set_mismatch_fails(tmp_path, monkeypatch):
    h = tmp_path / "hunt"; (h/"results").mkdir(parents=True)
    (h/"queries").mkdir(parents=True)
    (h/"queries"/"SiblingModel.qll").write_text(NONE_STUB)
    (h/"stage-S1a.yaml").write_text(yaml.dump({"stage":"S1a","status":"complete"}))
    (h/"stage-S1b.yaml").write_text(yaml.dump({"stage":"S1b","status":"query_complete"}))
    _write_csv(h/"results"/"s1a.csv", COMMON, [ROW])
    # s1b has a DIFFERENT candidate (extra row) -> set mismatch
    extra = dict(ROW, start_line="99")
    _write_csv(h/"results"/"s1b.csv", S1B_FIELDS, [ROW, extra])
    import materialize_sibling_model as m
    monkeypatch.setattr(m, "_compile_check", lambda model: 0)
    monkeypatch.setattr(m, "_semantic_probe", lambda hunt, keep: (0, set()))
    rc = m.materialize(h)
    assert rc != 0
    s = yaml.safe_load((h/"stage-S1b.yaml").read_text())
    assert s["status"] == "error"
    # I1 failure must install the none() stub as the active model
    assert "none()" in (h/"queries"/"SiblingModel.qll").read_text()

def test_compile_failure_installs_none_stub(tmp_path, monkeypatch):
    h = tmp_path / "hunt"; (h/"results").mkdir(parents=True); (h/"queries").mkdir(parents=True)
    (h/"queries"/"SiblingModel.qll").write_text("import cpp\n")
    (h/"stage-S1a.yaml").write_text(yaml.dump({"stage":"S1a","status":"complete"}))
    (h/"stage-S1b.yaml").write_text(yaml.dump({"stage":"S1b","status":"query_complete"}))
    _write_csv(h/"results"/"s1a.csv", COMMON, [ROW])
    _write_csv(h/"results"/"s1b.csv", S1B_FIELDS, [ROW])
    import materialize_sibling_model as m
    monkeypatch.setattr(m, "_compile_check", lambda model: 1)  # compile fail
    monkeypatch.setattr(m, "_semantic_probe", lambda hunt, keep: (0, set()))
    rc = m.materialize(h)
    assert rc != 0
    s = yaml.safe_load((h/"stage-S1b.yaml").read_text())
    assert s["status"] == "compile_failed"
    assert "none()" in (h/"queries"/"SiblingModel.qll").read_text()

def test_failure_archives_prior_model(tmp_path, monkeypatch):
    h = tmp_path / "hunt"; (h/"results").mkdir(parents=True)
    (h/"queries").mkdir(parents=True)
    prior = ("import cpp\nimport SiblingIdentity\n"
             "predicate isSiblingSourceCall(FunctionCall fc) { someClause(fc) }\n")
    (h/"queries"/"SiblingModel.qll").write_text(prior)
    (h/"stage-S1a.yaml").write_text(yaml.dump({"stage":"S1a","status":"complete"}))
    (h/"stage-S1b.yaml").write_text(yaml.dump({"stage":"S1b","status":"query_complete"}))
    _write_csv(h/"results"/"s1a.csv", COMMON, [ROW])
    # s1b has a DIFFERENT candidate (extra row) -> set mismatch -> failure path
    extra = dict(ROW, start_line="99")
    _write_csv(h/"results"/"s1b.csv", S1B_FIELDS, [ROW, extra])
    import materialize_sibling_model as m
    monkeypatch.setattr(m, "_compile_check", lambda model: 0)
    monkeypatch.setattr(m, "_semantic_probe", lambda hunt, keep: (0, set()))
    rc = m.materialize(h)
    assert rc != 0
    # prior active model archived for forensics
    arch_dir = h / "diagnostics" / "previous-sibling-model"
    assert arch_dir.is_dir()
    archived = list(arch_dir.glob("SiblingModel.*.qll"))
    assert len(archived) == 1
    assert archived[0].read_text() == prior
    # active model is the none() stub (safety preserved)
    assert (h/"queries"/"SiblingModel.qll").read_text() == NONE_STUB

def test_archive_failure_still_installs_none_stub(tmp_path, monkeypatch):
    """F-1 regression: a forensics IO failure (permissions, disk full) inside
    _archive_prior must NEVER block the safety-critical none() stub from being
    installed (spec 12.4: diagnostics != active). _archive_prior is best-effort;
    if copy2 raises, the prior/broken model must NOT stay active."""
    h = tmp_path / "hunt"; (h/"results").mkdir(parents=True)
    (h/"queries").mkdir(parents=True)
    prior = ("import cpp\nimport SiblingIdentity\n"
             "predicate isSiblingSourceCall(FunctionCall fc) { someClause(fc) }\n")
    (h/"queries"/"SiblingModel.qll").write_text(prior)
    (h/"stage-S1a.yaml").write_text(yaml.dump({"stage":"S1a","status":"complete"}))
    (h/"stage-S1b.yaml").write_text(yaml.dump({"stage":"S1b","status":"query_complete"}))
    _write_csv(h/"results"/"s1a.csv", COMMON, [ROW])
    # s1b has a DIFFERENT candidate (extra row) -> set mismatch -> failure path
    extra = dict(ROW, start_line="99")
    _write_csv(h/"results"/"s1b.csv", S1B_FIELDS, [ROW, extra])
    import materialize_sibling_model as m
    monkeypatch.setattr(m, "_compile_check", lambda model: 0)
    monkeypatch.setattr(m, "_semantic_probe", lambda hunt, keep: (0, set()))
    def _boom(*a, **kw):
        raise OSError("disk full")
    monkeypatch.setattr(m.shutil, "copy2", _boom)
    # (b) no exception may propagate out of materialize
    rc = m.materialize(h)
    assert rc != 0
    # (a) active model is the none() stub, NOT the prior/broken model
    assert (h/"queries"/"SiblingModel.qll").read_text() == NONE_STUB

def test_real_compile_path_end_to_end(tmp_path):
    """Real (non-monkeypatched) codeql compile: proves the materializer's
    compile path genuinely works end-to-end. Generates a real SiblingModel.qll
    from mock keep rows, co-locates the sibling-identity qlpack from
    references/sibling-discovery/, runs materialize() with the REAL
    _compile_check, then runs a real `codeql query compile --check-only` on a
    probe importing the final model. Asserts exit 0 throughout."""
    if not shutil.which("codeql"):
        pytest.skip("codeql CLI not available; cannot verify real compile path")
    ref = Path("references/sibling-discovery")
    h = tmp_path / "hunt"
    (h / "results").mkdir(parents=True)
    (h / "queries").mkdir(parents=True)
    for name in ("SiblingIdentity.qll", "qlpack.yml", "codeql-pack.lock.yml"):
        shutil.copy(ref / name, h / "queries" / name)
    (h / "queries" / "SiblingModel.qll").write_text(NONE_STUB, encoding="utf-8")
    (h / "stage-S1a.yaml").write_text(yaml.dump({"stage": "S1a", "status": "complete"}))
    (h / "stage-S1b.yaml").write_text(yaml.dump({"stage": "S1b", "status": "query_complete"}))
    _write_csv(h / "results" / "s1a.csv", COMMON, [ROW])
    _write_csv(h / "results" / "s1b.csv", S1B_FIELDS, [ROW])
    import materialize_sibling_model as m
    rc = m.materialize(h)
    assert rc == 0, f"materialize failed rc={rc}"
    s = yaml.safe_load((h / "stage-S1b.yaml").read_text())
    assert s["status"] == "complete"
    model = (h / "queries" / "SiblingModel.qll").read_text()
    assert "matchesCandidate_" in model
    assert (h / "results" / "sibling-model-manifest.json").exists()
    manifest = json.loads((h / "results" / "sibling-model-manifest.json").read_text())
    assert manifest["keep_candidate_count"] == 1
    probe = h / "queries" / "probe.ql"
    probe.write_text(
        "import SiblingModel\n"
        "from FunctionCall fc\nwhere isSiblingSourceCall(fc)\nselect fc, \"probe\"\n",
        encoding="utf-8")
    r = subprocess.run(["codeql", "query", "compile", "--check-only",
                        str(probe), "--search-path", str(h / "queries")],
                       capture_output=True, text=True)
    assert r.returncode == 0, f"real probe compile failed:\nSTDOUT:{r.stdout}\nSTDERR:{r.stderr}"

def test_none_stub_has_all_three_predicates():
    """I-1 regression (content half): the materializer's failure-path NONE_STUB
    must carry all three SiblingModel predicates (spec §12.1) — isSiblingSourceCall,
    isSiblingSinkCall, siblingDiscoveryRecord — each as none(). init_hunt.py's stub
    has all three; the materializer's NONE_STUB must match, else Q1
    (q1-sibling-test.ql: `import SiblingModel` + `siblingDiscoveryRecord(...)`)
    cannot compile against the failure-path stub (§16.3 seed-only-after-failure)."""
    import re
    import materialize_sibling_model as m
    stub = m.NONE_STUB
    for pred in ("isSiblingSourceCall", "isSiblingSinkCall", "siblingDiscoveryRecord"):
        assert f"predicate {pred}(" in stub, f"NONE_STUB missing predicate {pred}"
    # Every predicate body in the stub must be exactly none() (no real clauses).
    bodies = re.findall(r"predicate\s+\w+\([^)]*\)\s*\{\s*none\(\)\s*\}", stub)
    assert len(bodies) == 3, (
        f"expected 3 none()-bodied predicates, found {len(bodies)} in:\n{stub}")

def test_none_stub_compiles_with_sibling_discovery_record_probe(tmp_path):
    """I-1 regression (compile half): the materializer's failure-path NONE_STUB
    must be compile-valid AND export a callable `siblingDiscoveryRecord`, so Q1
    (q1-sibling-test.ql: `import SiblingModel` + `siblingDiscoveryRecord(...)`)
    compiles against the stub after a materialization failure (§16.3). Mirrors
    the real-compile path in test_real_compile_path_end_to_end."""
    if not shutil.which("codeql"):
        pytest.skip("codeql CLI not available; cannot verify NONE_STUB compiles")
    ref = Path("references/sibling-discovery")
    qd = tmp_path / "queries"
    qd.mkdir(parents=True)
    for name in ("SiblingIdentity.qll", "qlpack.yml", "codeql-pack.lock.yml"):
        shutil.copy(ref / name, qd / name)
    import materialize_sibling_model as m
    (qd / "SiblingModel.qll").write_text(m.NONE_STUB, encoding="utf-8")
    # Probe mirrors q1-sibling-test.ql's usage: import SiblingModel + call
    # siblingDiscoveryRecord(fc, candidateKey, candidateRole, shapeId, reasonCode).
    (qd / "probe.ql").write_text(
        "import SiblingModel\n"
        "from FunctionCall fc, string candidateKey, string candidateRole,\n"
        "     string shapeId, string reasonCode\n"
        "where siblingDiscoveryRecord(fc, candidateKey, candidateRole, shapeId, reasonCode)\n"
        "select candidateKey, candidateRole, shapeId, reasonCode\n",
        encoding="utf-8")
    r = subprocess.run(["codeql", "query", "compile", "--check-only",
                        str(qd / "probe.ql"), "--search-path", str(qd)],
                       capture_output=True, text=True)
    assert r.returncode == 0, f"NONE_STUB probe compile failed:\nSTDOUT:{r.stdout}\nSTDERR:{r.stderr}"
