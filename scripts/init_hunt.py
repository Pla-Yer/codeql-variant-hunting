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
import csv
import json
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

import yaml


def _ql_string(value: str) -> str:
    """Return a double-quoted QL string literal (JSON scalars are valid QL strings)."""
    return json.dumps(value, ensure_ascii=False)


def _codeql() -> str:
    """Resolve the codeql CLI binary (PATH, then known install paths)."""
    in_path = shutil.which("codeql")
    if in_path:
        return in_path
    for candidate in ("/opt/codeql/2.26.1/codeql/codeql", "/opt/codeql/codeql"):
        if Path(candidate).exists():
            return candidate
    return "codeql"


# Per-pattern default source-API name for --auto-locate-seed. raw-byte-dereference
# has no fixed source API (it is seed-specific) → user must pass --source-api.
_DEFAULT_SOURCE_API = {
    "ipc-ownership-guard": "ReadUint64",
}


def _locate_seed_query(seed_file: str, source_api: str, sink: str | None) -> str:
    """Generate a pattern-agnostic locate query (`import cpp` only — no VariantModel,
    so it runs before seed-line instantiation). Finds source-API calls in the seed
    file; if `sink` is given, restricts to pairs where the source precedes that sink
    within 15 lines in the same function (disambiguates multi-case stubs)."""
    sf = _ql_string(seed_file)
    sa = _ql_string(source_api)
    if sink:
        sk = _ql_string(sink)
        return f"""import cpp

from FunctionCall src, FunctionCall snk, Function enc
where
  src.getTarget().getName() = {sa} and
  snk.getTarget().getName() = {sk} and
  src.getEnclosingFunction() = enc and snk.getEnclosingFunction() = enc and
  src.getLocation().getFile().getBaseName() = {sf} and
  src.getLocation().getStartLine() < snk.getLocation().getStartLine() and
  snk.getLocation().getStartLine() - src.getLocation().getStartLine() <= 15
select src.getLocation().getStartLine(), snk.getTarget().getName(), "seed"
"""
    return f"""import cpp

from FunctionCall src, File f
where
  src.getTarget().getName() = {sa} and
  f = src.getLocation().getFile() and
  f.getBaseName() = {sf}
select src.getLocation().getStartLine(), src.getEnclosingFunction().getName(), "seed"
"""


def _auto_locate_seed(db: Path, queries_dir: Path, seed_file: str,
                      source_api: str, sink: str | None, timeout: int = 120) -> list[int]:
    """Run the locate query inside the workspace qlpack; return the sorted unique
    source-API call lines in the seed file (scoped to `sink` if given)."""
    locate_path = queries_dir / "locate_seed.ql"
    locate_path.write_text(_locate_seed_query(seed_file, source_api, sink),
                           encoding="utf-8")
    codeql = _codeql()
    with tempfile.TemporaryDirectory() as td:
        bqrs = Path(td) / "locate.bqrs"
        csv_p = Path(td) / "locate.csv"
        cc = subprocess.run([codeql, "query", "compile", "--check-only", str(locate_path)],
                            capture_output=True, text=True, timeout=60)
        if cc.returncode != 0:
            raise RuntimeError(f"locate query compile-check failed:\n{cc.stderr}")
        run = subprocess.run([codeql, "query", "run", "--database", str(db),
                              "--threads", "0", "--output", str(bqrs), str(locate_path)],
                             capture_output=True, text=True, timeout=timeout)
        if run.returncode != 0:
            raise RuntimeError(f"locate query run failed:\n{run.stderr}")
        subprocess.run([codeql, "bqrs", "decode", "--format", "csv",
                        "--output", str(csv_p), str(bqrs)],
                       capture_output=True, text=True, timeout=60)
        lines: list[int] = []
        if csv_p.exists():
            with open(csv_p) as f:
                reader = csv.reader(f)
                next(reader, None)  # skip header
                for row in reader:
                    if row:
                        try:
                            lines.append(int(row[0]))
                        except ValueError:
                            pass
        return sorted(set(lines))


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Initialize a CodeQL hunt workspace."
    )
    parser.add_argument("--pattern", required=True,
        choices=["raw-byte-dereference", "ipc-ownership-guard"])
    parser.add_argument("--output", required=True, type=Path)
    parser.add_argument("--seed-id", required=True)
    parser.add_argument("--seed-file", required=True)
    parser.add_argument("--seed-line", action="append", type=int,
        help="Seed source-API call line in the target DB. Required unless "
             "--auto-locate-seed is given (DB line drifts from build-tree source).")
    parser.add_argument("--source-function", required=True, action="append")
    parser.add_argument("--database", required=True, type=Path)
    parser.add_argument("--database-mode", required=True, choices=("none", "build"))
    parser.add_argument("--repository", default="unknown/unknown")
    parser.add_argument("--revision-bad", default="unknown")
    parser.add_argument("--codeql-version", default="unknown")
    parser.add_argument("--auto-locate-seed", action="store_true",
        help="Run a pattern-agnostic AST query on --database to find the seed's "
             "real line number, avoiding build-vs-DB line drift. Requires the DB to "
             "exist; pair with --sink to disambiguate among multiple source-API calls "
             "in a multi-case stub.")
    parser.add_argument("--sink", default=None,
        help="Sink function name (e.g. ClearUifirstCache) used by --auto-locate-seed "
             "to pick the source-API call that flows to this specific sink. "
             "Recommended for multi-case IPC stubs.")
    parser.add_argument("--source-api", default=None,
        help="Source-API call name to locate (e.g. ReadUint64). Defaults per pattern; "
             "required for raw-byte-dereference (seed-specific source).")
    parser.add_argument("--locate-timeout", type=int, default=120,
        help="Per-run timeout (seconds) for the --auto-locate-seed query.")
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

    # --- Sibling discovery: stub + identity + scope ---
    # SiblingIdentity.qll (L0 generic) — always copied.
    identity_src = skill_dir / "references" / "sibling-discovery" / "SiblingIdentity.qll"
    if identity_src.exists():
        shutil.copy2(identity_src, queries_dir / "SiblingIdentity.qll")

    # SiblingModel.qll stub: profile-shipped if present, else synthesized.
    model_src = pattern_dir / "SiblingModel.qll"
    if model_src.exists():
        shutil.copy2(model_src, queries_dir / "SiblingModel.qll")
    else:
        (queries_dir / "SiblingModel.qll").write_text(
            "import cpp\n"
            "predicate isSiblingSourceCall(FunctionCall fc) { none() }\n"
            "predicate isSiblingSinkCall(FunctionCall fc) { none() }\n"
            "predicate siblingDiscoveryRecord(FunctionCall fc, string a, string b, string c, string d) { none() }\n",
            encoding="utf-8")

    # SiblingScope.qll: generated from profile sibling_discovery.scope if enabled.
    profile_yaml = pattern_dir / "profile.yaml"
    if profile_yaml.exists():
        prof = yaml.safe_load(profile_yaml.read_text())
        sd = (prof or {}).get("sibling_discovery")
        if sd and sd.get("enabled"):
            sys.path.insert(0, str(skill_dir / "scripts"))
            from generate_sibling_scope import generate_sibling_scope
            generate_sibling_scope(sd, queries_dir / "SiblingScope.qll")
        # Copy profile.yaml into the hunt workspace so validate_hunt's
        # _profile_sibling_enabled / _load_canaries can read it on real hunts
        # (otherwise the S1 invariants stay dormant after init).
        shutil.copy2(profile_yaml, output / "profile.yaml")

    # Copy codeql-pack.lock.yml so the workspace qlpack resolves codeql/cpp-all
    # without needing a separate `codeql resolve packs` step (queries run from
    # the workspace directly).
    lock_src = pattern_dir / "codeql-pack.lock.yml"
    if lock_src.exists():
        shutil.copy2(lock_src, queries_dir / "codeql-pack.lock.yml")

    # Copy test packs
    tests_src = pattern_dir / "tests"
    if tests_src.exists():
        for item in tests_src.iterdir():
            if item.is_dir():
                shutil.copytree(item, output / "tests" / item.name)

    # Copy templates
    for src in templates_dir.glob("*.yaml"):
        shutil.copy2(src, output / "templates" / src.name)

    # Resolve the seed line(s): either auto-locate on the DB (avoids build-vs-DB
    # line drift) or use the explicitly-passed --seed-line.
    if args.auto_locate_seed:
        source_api = args.source_api or _DEFAULT_SOURCE_API.get(args.pattern)
        if not source_api:
            print(f"ERROR: --auto-locate-seed requires --source-api for pattern "
                  f"'{args.pattern}' (no default source API).", file=sys.stderr)
            return 1
        if not args.database.exists():
            print(f"ERROR: --auto-locate-seed needs --database to exist: {args.database}",
                  file=sys.stderr)
            return 1
        try:
            located = _auto_locate_seed(args.database, queries_dir, args.seed_file,
                                        source_api, args.sink, args.locate_timeout)
        except Exception as exc:
            print(f"ERROR: --auto-locate-seed failed: {exc}", file=sys.stderr)
            return 1
        if not located:
            sink_note = f" (sink={args.sink})" if args.sink else ""
            print(f"ERROR: --auto-locate-seed found no {source_api} call in "
                  f"{args.seed_file}{sink_note}. Pass --seed-line manually.", file=sys.stderr)
            return 1
        if len(located) > 1:
            print(f"WARNING: --auto-locate-seed found {len(located)} candidate lines "
                  f"{located}; using the first ({located[0]}). Pass --sink to "
                  f"disambiguate or --seed-line to pin.", file=sys.stderr)
        seed_lines_resolved = located
        print(f"  Auto-located seed line(s): {seed_lines_resolved}")
    elif args.seed_line:
        seed_lines_resolved = args.seed_line
    else:
        print("ERROR: --seed-line is required (or use --auto-locate-seed).",
              file=sys.stderr)
        return 1

    # Instantiate VariantModel.qll with seed-specific parameters
    variant_model = queries_dir / "VariantModel.qll"
    if variant_model.exists():
        text = variant_model.read_text(encoding="utf-8")
        # Replace seed file and line placeholders
        text = text.replace('"__SEED_FILE__"', f'"{args.seed_file}"')
        line_list = ", ".join(str(l) for l in sorted(set(seed_lines_resolved)))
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
        for line in sorted(set(seed_lines_resolved))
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
