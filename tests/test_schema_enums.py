import json
import yaml
from pathlib import Path

SCHEMA = Path("schemas/canonical-model.yaml")
STAGE_STATUS_SCHEMA = Path("schemas/stage-status.schema.json")

def test_stage_enum_has_s1a_s1b():
    m = yaml.safe_load(SCHEMA.read_text())
    stages = m["stage"]["fields"]["stage"]["enum"]
    assert "S1a" in stages and "S1b" in stages
    # backward compat
    for s in ["P0","R0","Q0","Q1","Q2","Q3","Q4a","Q4b","Q5","A6","V7"]:
        assert s in stages

def test_status_enum_keeps_compile_failed_and_adds_new():
    m = yaml.safe_load(SCHEMA.read_text())
    statuses = m["stage"]["fields"]["status"]["enum"]
    for s in ["compile_failed","pending","running","query_complete","blocked","invalidated","complete","degraded","timeout","error","not_applicable"]:
        assert s in statuses

def test_profile_has_sibling_discovery_field():
    m = yaml.safe_load(SCHEMA.read_text())
    fields = m["profile"]["fields"]
    assert "sibling_discovery" in fields

def test_stage_status_schema_stage_enum_has_s1a_s1b():
    # I-2: the JSON schema enum must match canonical-model.yaml (Task 1 added
    # S1a/S1b to the canonical model but not to the JSON schema files).
    s = json.loads(STAGE_STATUS_SCHEMA.read_text())
    stages = s["properties"]["stage"]["enum"]
    assert "S1a" in stages and "S1b" in stages
    # backward compat
    for st in ["P0","R0","Q0","Q1","Q2","Q3","Q4a","Q4b","Q5","A6","V7"]:
        assert st in stages

def test_stage_status_schema_status_enum_has_query_complete_blocked_invalidated():
    # I-2: status enum must carry the S1/materialization statuses from the
    # canonical model while keeping the existing ones (incl. compile_failed).
    s = json.loads(STAGE_STATUS_SCHEMA.read_text())
    statuses = s["properties"]["status"]["enum"]
    for st in ["query_complete","blocked","invalidated","pending","running"]:
        assert st in statuses
    # keep existing incl. compile_failed
    for st in ["compile_failed","complete","degraded","timeout","error","not_applicable"]:
        assert st in statuses

def test_stage_status_schema_has_s1b_specific_optional_fields():
    # Concern #2: the S1b-specific fields written by
    # materialize_sibling_model._finalize (materialization_status, reason_code,
    # reason_detail, manifest, blocked_by) must be defined as OPTIONAL fields so
    # additionalProperties:false accepts them. method/artifacts stay REQUIRED
    # (the materializer must emit them) — they are NOT relaxed.
    s = json.loads(STAGE_STATUS_SCHEMA.read_text())
    props = s["properties"]
    for field in ["materialization_status", "reason_code",
                  "reason_detail", "manifest", "blocked_by"]:
        assert field in props, f"{field} missing from stage-status schema properties"
    for req in ["method", "artifacts"]:
        assert req in s["required"], f"{req} must stay required (not relaxed)"
    assert s["additionalProperties"] is False

def test_canonical_model_has_s1b_specific_optional_fields():
    # Concern #2: canonical-model.yaml stage fields must mirror the JSON schema
    # — the S1b-specific fields are optional, method/artifacts stay required.
    m = yaml.safe_load(SCHEMA.read_text())
    fields = m["stage"]["fields"]
    for field in ["materialization_status", "reason_code",
                  "reason_detail", "manifest", "blocked_by"]:
        assert field in fields, f"{field} missing from canonical-model stage fields"
    for req in ["method", "artifacts"]:
        assert req in m["stage"]["required"], f"{req} must stay required (not relaxed)"
    assert m["stage"]["additionalProperties"] is False
