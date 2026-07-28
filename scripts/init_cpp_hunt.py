#!/usr/bin/env python3
"""Initialize an auditable C++ raw-read-to-dereference CodeQL hunt."""

from __future__ import annotations

import argparse
import json
import re
import shutil
from pathlib import Path


PACK_NAME = re.compile(r"^[a-z0-9][a-z0-9_.-]*/[a-z0-9][a-z0-9_.-]*$")
CPP_IDENTIFIER = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*$")


def ql_string(value: str) -> str:
    """Return a double-quoted QL string literal."""
    return json.dumps(value, ensure_ascii=False)


def yaml_scalar(value: object) -> str:
    """JSON scalars are valid YAML scalars and avoid hand-written escaping."""
    return json.dumps(value, ensure_ascii=False)


def unique(values: list[str]) -> list[str]:
    return list(dict.fromkeys(values))


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description=(
            "Create a CodeQL hunt workspace for a raw-byte read flowing to a "
            "dereferenced reinterpret_cast."
        )
    )
    parser.add_argument("--output", required=True, type=Path)
    parser.add_argument("--pack-name", required=True)
    parser.add_argument("--seed-id", required=True)
    parser.add_argument("--repository", required=True)
    parser.add_argument("--revision-bad", required=True)
    parser.add_argument("--revision-fixed")
    parser.add_argument("--database", required=True, type=Path)
    parser.add_argument("--database-mode", required=True, choices=("none", "build"))
    parser.add_argument("--seed-file", required=True)
    parser.add_argument("--seed-line", required=True, action="append", type=int)
    parser.add_argument("--source-function", required=True, action="append")
    parser.add_argument("--codeql-version", default="unknown")
    return parser.parse_args()


def render_seed(args: argparse.Namespace) -> str:
    fixed = yaml_scalar(args.revision_fixed)
    source_functions = "\n".join(
        f"      - {yaml_scalar(name)}" for name in unique(args.source_function)
    )
    locations = "\n".join(
        f"  - path: {yaml_scalar(args.seed_file)}\n    line: {line}"
        for line in sorted(set(args.seed_line))
    )
    return f"""schema_version: 1
id: {yaml_scalar(args.seed_id)}
title: {yaml_scalar("Raw-byte read to dereferenced reinterpret_cast seed")}
repository: {yaml_scalar(args.repository)}
revision_bad: {yaml_scalar(args.revision_bad)}
revision_fixed: {fixed}
seed_status: confirmed
database:
  path: {yaml_scalar(str(args.database))}
  language: cpp
  mode: {yaml_scalar(args.database_mode)}
  codeql_cli_version: {yaml_scalar(args.codeql_version)}
  query_pack_versions: {{}}
  coverage:
    seed_file_extracted: unknown
    seed_function_extracted: unknown
    source_set_nonempty: unknown
    sink_set_nonempty: unknown
    gaps: []
locations:
{locations}
mechanism:
  source_or_controller:
    kind: raw-byte-read-return
    function_names:
{source_functions}
  transformations:
    - local assignments, aliases, or casts
  sink: dereferenced reinterpret_cast
required_invariants:
  - destination type and buffer representation are compatible
  - the read buffer covers the dereferenced object
missing_or_ineffective_guards:
  - unresolved
consequence:
  - unresolved-memory-safety-impact
security_context:
  trust_boundary: unresolved
  attacker_control: unresolved
  impact: unresolved
variant_dimensions:
  - renamed read wrappers
  - declaration initializers and multi-hop local propagation
  - sibling generic deserializers and concrete type instantiations
fixed_oracle:
  available: {str(args.revision_fixed is not None).lower()}
  revision: {fixed}
  expected_query_result: must-not-match
"""


def render_ledger(args: argparse.Namespace) -> str:
    return f"""schema_version: 1
hunt_id: {yaml_scalar(args.seed_id + "-hunt")}
seed_id: {yaml_scalar(args.seed_id)}
repository: {yaml_scalar(args.repository)}
source_revision: {yaml_scalar(args.revision_bad)}
database:
  path: {yaml_scalar(str(args.database))}
  language: cpp
  extraction_mode: {yaml_scalar(args.database_mode)}
  scope_notes: []
toolchain:
  codeql_cli_version: {yaml_scalar(args.codeql_version)}
  query_pack_versions: {{}}
runs: []
coverage:
  seed_file_extracted: unknown
  seed_function_extracted: unknown
  conditional_or_generated_gaps: []
completion:
  exploratory_query_saved: false
  high_confidence_query_saved: false
  fixed_oracle_checked: false
  regression_tests_passed: false
  limitations_recorded: false
  next_validation_selected: false
"""


def main() -> int:
    import sys
    print("WARNING: init_cpp_hunt.py is deprecated. Use init_hunt.py instead.",
          file=sys.stderr)
    print("  Example: python3 scripts/init_hunt.py --pattern ipc-ownership-guard ...",
          file=sys.stderr)
    args = parse_args()
    if not PACK_NAME.fullmatch(args.pack_name):
        raise SystemExit(
            "--pack-name must use a lowercase scoped name such as "
            "g2d-sec/rs-marshalling-variants"
        )
    if any(line < 1 for line in args.seed_line):
        raise SystemExit("--seed-line values must be positive")
    invalid_sources = [
        name for name in unique(args.source_function) if not CPP_IDENTIFIER.fullmatch(name)
    ]
    if invalid_sources:
        raise SystemExit(
            "--source-function values must be unqualified C++ identifiers; "
            f"invalid: {', '.join(invalid_sources)}"
        )

    output = args.output.resolve()
    if output.exists():
        raise SystemExit(f"refusing to overwrite existing path: {output}")

    skill_root = Path(__file__).resolve().parent.parent
    template = skill_root / "assets" / "cpp-query-pack-template"
    test_template = skill_root / "assets" / "cpp-query-test-pack-template"
    queries = output / "queries"
    shutil.copytree(template, queries)
    tests = output / "tests"
    shutil.copytree(test_template, tests)
    (output / "results").mkdir(parents=True)
    candidates = output / "candidates"
    candidates.mkdir()
    shutil.copy2(
        skill_root / "assets" / "variant-candidate.yaml",
        candidates / "variant-candidate.template.yaml",
    )

    pack_scope, pack_leaf = args.pack_name.split("/", 1)
    replacements = {
        "__PACK_NAME__": args.pack_name,
        "__TEST_PACK_NAME__": f"{pack_scope}/{pack_leaf}-tests",
        # VariantModel.qll uses quoted placeholders: "__SEED_FILE__" and ["__SOURCE_FUNCTION__"]
        # Replace the full quoted form to avoid double-quoting
        '"__SEED_FILE__"': ql_string(args.seed_file),
        '"__SOURCE_FUNCTION__"': ql_string(unique(args.source_function)[0]),
        # Also handle the bare form for any remaining legacy templates
        "__SEED_FILE__": ql_string(args.seed_file),
        "__SEED_LINES__": ", ".join(str(line) for line in sorted(set(args.seed_line))),
        "__SOURCE_FUNCTION_NAMES__": ", ".join(
            ql_string(name) for name in unique(args.source_function)
        ),
        "__TEST_SOURCE_FUNCTION__": unique(args.source_function)[0],
    }
    for path in output.rglob("*"):
        if not path.is_file():
            continue
        text = path.read_text(encoding="utf-8")
        for token, value in replacements.items():
            text = text.replace(token, value)
        path.write_text(text, encoding="utf-8")

    (output / "seed.yaml").write_text(render_seed(args), encoding="utf-8")
    (output / "hunt-ledger.yaml").write_text(render_ledger(args), encoding="utf-8")
    print(output)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
