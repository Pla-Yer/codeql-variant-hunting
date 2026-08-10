#!/usr/bin/env python3
"""Generate JSON schemas from canonical-model.yaml.

Reads schemas/canonical-model.yaml and generates:
- schemas/stage-status.schema.json
- schemas/candidate-evidence.schema.json
- schemas/capability-matrix.schema.json
- schemas/profile.schema.json

Usage:
    python3 scripts/generate_schemas.py
"""
from __future__ import annotations

import json
from pathlib import Path

import yaml

SCHEMA_BASE = "https://opencode.ai/skills/codeql-variant-hunting"


def _field_to_schema(field_def: dict | str) -> dict:
    """Convert a canonical-model field definition to JSON Schema fragment."""
    if isinstance(field_def, str):
        return {"type": field_def}
    result: dict = {}
    raw_type = field_def.get("type")
    if isinstance(raw_type, list):
        result["type"] = [t if t != "null" else "null" for t in raw_type]
    elif raw_type:
        result["type"] = raw_type
    if "enum" in field_def:
        result["enum"] = field_def["enum"]
    if "items" in field_def:
        result["items"] = _field_to_schema(field_def["items"])
    if "fields" in field_def:
        result["type"] = "object"
        result["properties"] = {
            k: _field_to_schema(v) for k, v in field_def["fields"].items()
        }
        if "required" in field_def:
            result["required"] = field_def["required"]
        result["additionalProperties"] = field_def.get("additionalProperties", False)
    return result


def _generate_object_schema(definition: dict, title: str) -> dict:
    """Generate a top-level JSON Schema object from a canonical-model section."""
    properties = {
        fname: _field_to_schema(fdef)
        for fname, fdef in definition.get("fields", {}).items()
    }
    return {
        "$schema": "https://json-schema.org/draft/2020-12/schema",
        "$id": f"{SCHEMA_BASE}/{title}.schema.json",
        "title": title,
        "description": definition.get("description", ""),
        "type": "object",
        "required": definition.get("required", []),
        "properties": properties,
        "additionalProperties": definition.get("additionalProperties", False),
    }


def main() -> int:
    skill_dir = Path(__file__).resolve().parent.parent
    model_path = skill_dir / "schemas" / "canonical-model.yaml"
    with open(model_path) as f:
        model = yaml.safe_load(f)

    schemas_dir = skill_dir / "schemas"

    # Stage status
    stage_schema = _generate_object_schema(model["stage"], "stage-status")
    (schemas_dir / "stage-status.schema.json").write_text(
        json.dumps(stage_schema, indent=2) + "\n", encoding="utf-8"
    )

    # Candidate evidence
    cand_schema = _generate_object_schema(model["candidate"], "candidate-evidence")
    (schemas_dir / "candidate-evidence.schema.json").write_text(
        json.dumps(cand_schema, indent=2) + "\n", encoding="utf-8"
    )

    # Capability matrix
    cap_model = model.get("capability_matrix", {})
    cap_properties = {
        name: _field_to_schema(fdef)
        for name, fdef in cap_model.get("capabilities", {}).items()
    }
    cap_schema = {
        "$schema": "https://json-schema.org/draft/2020-12/schema",
        "$id": f"{SCHEMA_BASE}/capability-matrix.schema.json",
        "title": "capability-matrix",
        "type": "object",
        "properties": cap_properties,
    }
    (schemas_dir / "capability-matrix.schema.json").write_text(
        json.dumps(cap_schema, indent=2) + "\n", encoding="utf-8"
    )

    # Profile
    profile_schema = _generate_object_schema(model["profile"], "profile")
    (schemas_dir / "profile.schema.json").write_text(
        json.dumps(profile_schema, indent=2) + "\n", encoding="utf-8"
    )

    print("Generated 4 schemas from canonical-model.yaml")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
