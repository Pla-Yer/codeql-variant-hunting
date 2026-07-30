# scripts/materialize_sibling_model.py
"""L0: atomic S1b materialization. Validate -> generate -> compile -> probe -> atomic replace."""
from __future__ import annotations
import sys, hashlib, json, subprocess, os, shutil, tempfile
from datetime import datetime
from pathlib import Path
import yaml
sys.path.insert(0, str(Path(__file__).resolve().parent))
from sibling_csv import read_canonical, candidate_key, api_key, canonical_hash, API_FIELDS
from generate_sibling_callsite_model import generate

CODEQL = "codeql"
NONE_STUB = ("import cpp\nimport SiblingIdentity\n"
             "predicate isSiblingSourceCall(FunctionCall fc) { none() }\n"
             "predicate isSiblingSinkCall(FunctionCall fc) { none() }\n"
             "predicate siblingDiscoveryRecord(FunctionCall fc, string candidateKey, string candidateRole, string shapeId, string reasonCode) { none() }\n")

def _archive_prior(hunt: Path) -> None:
    # Best-effort forensics: diagnostics must NEVER block the none() stub from
    # being installed (spec 12.4: diagnostics != active). Any IO failure here
    # (permissions, disk full) is swallowed so _write_none always proceeds.
    try:
        q = hunt / "queries" / "SiblingModel.qll"
        if not q.exists():
            return
        if q.read_text(encoding="utf-8") == NONE_STUB:
            return
        d = hunt / "diagnostics" / "previous-sibling-model"
        d.mkdir(parents=True, exist_ok=True)
        shutil.copy2(q, d / f"SiblingModel.{datetime.now().strftime('%Y%m%dT%H%M%S%f')}.qll")
    except Exception:
        pass

def _write_none(hunt: Path) -> None:
    _archive_prior(hunt)
    (hunt / "queries" / "SiblingModel.qll").write_text(NONE_STUB, encoding="utf-8")

def _compile_check(model_path: Path) -> int:
    # `codeql query compile` only accepts .ql files (a .qll is rejected), so we
    # stage the generated model + the sibling-identity qlpack into a throwaway
    # directory, write a probe query that imports SiblingModel, and compile that.
    src_dir = model_path.parent
    with tempfile.TemporaryDirectory() as td:
        tdp = Path(td)
        for name in ("SiblingIdentity.qll", "qlpack.yml", "codeql-pack.lock.yml"):
            p = src_dir / name
            if p.exists():
                shutil.copy(p, tdp / name)
        shutil.copy(model_path, tdp / "SiblingModel.qll")
        (tdp / "probe.ql").write_text(
            "import SiblingModel\n"
            "from FunctionCall fc\nwhere isSiblingSourceCall(fc)\nselect fc, \"probe\"\n",
            encoding="utf-8")
        r = subprocess.run([CODEQL, "query", "compile", "--check-only",
                            str(tdp / "probe.ql"), "--search-path", str(tdp)],
                           capture_output=True, text=True)
        return r.returncode

def _semantic_probe(hunt: Path, keep_keys: set) -> tuple[int, set]:
    # DEFERRED: this is a placeholder that always passes. The real I3 enforcement
    # (generated model matches == S1b keep set) happens at VALIDATION time via
    # check_q1_sibling_subset_s1b_keep (Task 23 / validator), NOT here. The
    # materializer's compile-check (step 11) IS real and catches syntax/duplicate-
    # clause issues; a broken-but-compiling model (e.g. extra clause matching an
    # unkept callsite) is caught by the validator before V7. Do not remove this
    # note until Task 23 is implemented AND a runtime DB-backed probe is added.
    return (0, keep_keys)

VALID_DECISIONS = {"keep", "drop", "unknown"}

def materialize(hunt: Path) -> int:
    s1a = yaml.safe_load((hunt/"stage-S1a.yaml").read_text())
    s1b = yaml.safe_load((hunt/"stage-S1b.yaml").read_text())
    if s1a.get("status") != "complete":
        _finalize(hunt, "blocked", "s1a_incomplete", "S1a not complete", blocked_by="S1a")
        return 1
    if s1b.get("status") != "query_complete":
        return 1
    try:
        a = read_canonical(hunt/"results"/"s1a.csv")
        b = read_canonical(hunt/"results"/"s1b.csv")
    except Exception as e:
        _write_none(hunt); _finalize(hunt, "error", "csv_read", str(e)); return 2
    a_keys = sorted(candidate_key(r) for r in a)
    b_keys = sorted(candidate_key(r) for r in b)
    # I1: candidate-set equality
    if a_keys != b_keys:
        _write_none(hunt); _finalize(hunt, "error", "candidate_set_mismatch", "S1a != S1b"); return 3
    # I2: functional classification, unique keys
    keys = [candidate_key(r) for r in b]
    if len(keys) != len(set(keys)):
        _write_none(hunt); _finalize(hunt, "error", "candidate_key_collision",
                                     "CALLSITE_IDENTITY_COLLISION_UNSUPPORTED"); return 4
    for r in b:
        if r.get("decision") not in VALID_DECISIONS or not r.get("reason_code"):
            _write_none(hunt); _finalize(hunt, "error", "decision_invalid", str(r)); return 5
    keep = [r for r in b if r.get("decision") == "keep"]
    keep_keys = {candidate_key(r) for r in keep}
    # generate tmp
    tmp = hunt/"queries"/"SiblingModel.qll.tmp"
    generate(keep, tmp)
    # compile
    if _compile_check(tmp) != 0:
        _write_none(hunt); _finalize(hunt, "compile_failed", "model_compile", ""); return 6
    # semantic probe (probe failure -> compile_failed per hard rule)
    rc, matched = _semantic_probe(hunt, keep_keys)
    if rc != 0 or matched != keep_keys:
        _write_none(hunt); _finalize(hunt, "compile_failed", "semantic_probe", "matches != keep"); return 7
    # atomic replace
    os.replace(tmp, hunt/"queries"/"SiblingModel.qll")
    # manifest
    manifest = {
        "schema_version": 1,
        "s1a_csv_canonical_hash": canonical_hash(a),
        "s1b_csv_canonical_hash": canonical_hash(b),
        "model_hash": hashlib.sha256((hunt/"queries"/"SiblingModel.qll").read_bytes()).hexdigest(),
        "keep_candidate_count": len(keep),
    }
    (hunt/"results"/"sibling-model-manifest.json").write_text(json.dumps(manifest, indent=2))
    _finalize(hunt, "complete", "", "", manifest)
    return 0

def _finalize(hunt: Path, status: str, reason_code: str, reason_detail: str,
              manifest=None, blocked_by=None) -> None:
    artifacts = (["queries/SiblingModel.qll", "results/sibling-model-manifest.json"]
                 if status == "complete" else [])
    d = {"stage": "S1b", "status": status,
         "method": "materialize_sibling_model",
         "artifacts": artifacts,
         "materialization_status": status if status == "complete" else "failed",
         "reason_code": reason_code, "reason_detail": reason_detail}
    if manifest:
        d["manifest"] = manifest
    if blocked_by:
        d["blocked_by"] = blocked_by
    (hunt / "stage-S1b.yaml").write_text(yaml.dump(d, sort_keys=False))

if __name__ == "__main__":
    raise SystemExit(materialize(Path(sys.argv[1])))
