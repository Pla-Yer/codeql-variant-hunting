#!/usr/bin/env python3
"""Initialize a CodeQL hunt workspace with a pattern profile.

Copies query pack, test pack, and templates from patterns/<pattern>/
into the output directory, instantiating seed-specific parameters.

Usage:
    init_hunt.py --pattern <pattern> --output <dir> \
        --seed-id <id> --seed-file <file> --seed-line <line> \
        --source-function <name> \
        --database <db> --database-mode <mode> [options]
"""
from __future__ import annotations

import argparse
import shutil
from pathlib import Path

import yaml


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Initialize a CodeQL hunt workspace."
    )
    parser.add_argument("--pattern", required=True,
        choices=["raw-byte-dereference", "ipc-ownership-guard"])
    parser.add_argument("--output", required=True, type=Path)
    parser.add_argument("--seed-id", required=True)
    parser.add_argument("--seed-file", required=True)
    parser.add_argument("--seed-line", required=True, action="append", type=int)
    parser.add_argument("--source-function", required=True, action="append")
    parser.add_argument("--database", required=True, type=Path)
    parser.add_argument("--database-mode", required=True, choices=("none", "build"))
    parser.add_argument("--repository", default="unknown/unknown")
    parser.add_argument("--revision-bad", default="unknown")
    parser.add_argument("--codeql-version", default="unknown")
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    skill_dir = Path(__file__).resolve().parent.parent
    pattern_dir = skill_dir / "patterns" / args.pattern
    templates_dir = skill_dir / "templates"

    if not pattern_dir.exists():
        print(f"ERROR: pattern directory not found: {pattern_dir}", flush=True)
        return 1

    output = args.output.resolve()
    if output.exists():
        print(f"ERROR: refusing to overwrite existing path: {output}", flush=True)
        return 1

    # Create directory structure
    for subdir in ["queries/exploratory", "queries/high-confidence",
                   "queries/q0", "results", "candidates", "templates", "tests"]:
        (output / subdir).mkdir(parents=True, exist_ok=True)

    # Copy query files from pattern directory
    queries_dir = output / "queries"
    for src in list(pattern_dir.glob("*.ql")) + list(pattern_dir.glob("*.qll")):
        shutil.copy2(src, queries_dir / src.name)

    # Copy qlpack.yml
    qlpack_src = pattern_dir / "qlpack.yml"
    if qlpack_src.exists():
        shutil.copy2(qlpack_src, queries_dir / "qlpack.yml")

    # Copy test packs
    tests_src = pattern_dir / "tests"
    if tests_src.exists():
        for item in tests_src.iterdir():
            if item.is_dir():
                shutil.copytree(item, output / "tests" / item.name)

    # Copy templates
    for src in templates_dir.glob("*.yaml"):
        shutil.copy2(src, output / "templates" / src.name)

    # Instantiate VariantModel.qll with seed-specific parameters
    variant_model = queries_dir / "VariantModel.qll"
    if variant_model.exists():
        text = variant_model.read_text(encoding="utf-8")
        # Replace seed file and line placeholders
        text = text.replace('"__SEED_FILE__"', f'"{args.seed_file}"')
        line_list = ", ".join(str(l) for l in sorted(set(args.seed_line)))
        text = text.replace("[0]", f"[{line_list}]")
        variant_model.write_text(text, encoding="utf-8")

    # Generate seed.yaml from template
    seed_template = templates_dir / "variant-seed.yaml"
    seed_text = seed_template.read_text(encoding="utf-8")
    seed_text = seed_text.replace("SEED-ID", args.seed_id)
    seed_text = seed_text.replace("Short vulnerability title",
        f"{args.pattern} variant hunt")
    seed_text = seed_text.replace("owner/repository", args.repository)
    seed_text = seed_text.replace("commit-or-tag", args.revision_bad)
    seed_text = seed_text.replace("/path/to/codeql-db", str(args.database))
    seed_text = seed_text.replace("none-or-build", args.database_mode)
    # Add location
    locations = "\n".join(
        f"  - path: {args.seed_file}\n    line: {line}"
        for line in sorted(set(args.seed_line))
    )
    seed_text = seed_text.replace(
        "  - path: path/to/file.cpp\n    line: 0", locations
    )
    (output / "seed.yaml").write_text(seed_text, encoding="utf-8")

    # Generate hunt-ledger.yaml from template
    ledger_template = templates_dir / "hunt-ledger.yaml"
    ledger_text = ledger_template.read_text(encoding="utf-8")
    ledger_text = ledger_text.replace("HUNT-ID", f"{args.seed_id}-hunt")
    ledger_text = ledger_text.replace("SEED-ID", args.seed_id)
    ledger_text = ledger_text.replace("owner/repository", args.repository)
    ledger_text = ledger_text.replace("commit-or-tag", args.revision_bad)
    ledger_text = ledger_text.replace("/path/to/codeql-db", str(args.database))
    ledger_text = ledger_text.replace("none-or-build", args.database_mode)
    (output / "hunt-ledger.yaml").write_text(ledger_text, encoding="utf-8")

    print(f"Initialized hunt workspace at {output}")
    print(f"  Pattern: {args.pattern}")
    print(f"  Seed: {args.seed_id}")
    print(f"  Database: {args.database}")
    print(f"  Queries: {len(list(queries_dir.glob('*.ql')))} .ql files")
    print(f"  Tests: {len(list((output / 'tests').iterdir()))} test directories")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
