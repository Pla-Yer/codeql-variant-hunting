import yaml
from pathlib import Path

SCHEMA = Path("schemas/canonical-model.yaml")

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
