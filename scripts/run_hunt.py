#!/usr/bin/env python3
"""CodeQL Variant Hunt Orchestrator — sole supported entry point for formal evidence.

Subcommands:
    init     Initialize a hunt workspace with a pattern profile
    probe    Run capability probes on the target DB
    profile  Run relation-scale profiling before Q2
    execute  Run a CodeQL query with budget control (compile-check → run → decode → stage YAML)
    validate Validate hunt workspace completion
    export   Convert candidates to G2D-Sec RawIssue JSON

Usage:
    run_hunt.py init --pattern <p> --output <dir> ...
    run_hunt.py probe --db <db> --hunt-dir <dir>
    run_hunt.py profile --db <db> --hunt-dir <dir>
    run_hunt.py execute --db <db> --query <ql> --stage <S> --hunt-dir <dir>
    run_hunt.py validate --hunt-dir <dir>
    run_hunt.py export --hunt-dir <dir> [--output rawissues.json]

Direct `codeql` CLI calls are for diagnostics/query development only.
Formal hunt results must pass through this orchestrator.
"""
from __future__ import annotations

import argparse
import json
import os
import signal
import subprocess
import sys
import time
from pathlib import Path

import yaml

SKILL_DIR = Path(__file__).resolve().parent.parent


def _kill_process_group(proc: subprocess.Popen) -> None:
    """Kill a process and its entire group (including Java grandchildren)."""
    try:
        os.killpg(os.getpgid(proc.pid), signal.SIGKILL)
    except (ProcessLookupError, PermissionError):
        pass


def _run_subprocess(cmd: list[str], timeout: int | None = None) -> tuple[int, str, str]:
    """Run a subprocess with proper group kill on timeout."""
    try:
        proc = subprocess.Popen(
            cmd,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
            start_new_session=True,  # Create new process group for clean kill
        )
        stdout, stderr = proc.communicate(timeout=timeout)
        return proc.returncode, stdout, stderr
    except subprocess.TimeoutExpired:
        _kill_process_group(proc)
        return -1, "", f"TIMEOUT after {timeout}s"
    except Exception as e:
        return -1, "", str(e)


def _clean_db_locks(db_path: str) -> None:
    """Remove stale IMB cache lock files."""
    lock_path = Path(db_path) / "db-cpp" / "default" / "cache" / ".lock"
    try:
        lock_path.unlink(missing_ok=True)
    except Exception:
        pass


def codeql_resource_args(args: argparse.Namespace) -> list[str]:
    """Build CodeQL resource-limit CLI flags shared across query subcommands.

    Returns flags in ``--key=value`` form so they sit before any ``--`` separator
    that precedes a positional argument. A flag is emitted only when its
    attribute is set (not None).
    """
    flags: list[str] = []
    threads = getattr(args, "threads", None)
    if threads is not None:
        flags.append(f"--threads={threads}")
    ram = getattr(args, "ram", None)
    if ram is not None:
        flags.append(f"--ram={ram}")
    return flags


# ========== init subcommand ==========

def cmd_init(args: argparse.Namespace) -> int:
    """Initialize a hunt workspace using init_hunt.py."""
    init_script = SKILL_DIR / "scripts" / "init_hunt.py"
    cmd = [
        sys.executable, str(init_script),
        "--pattern", args.pattern,
        "--output", args.output,
        "--seed-id", args.seed_id,
        "--seed-file", args.seed_file,
        "--database", args.database,
        "--database-mode", args.database_mode,
    ]
    for line in args.seed_line:
        cmd.extend(["--seed-line", str(line)])
    for fn in args.source_function:
        cmd.extend(["--source-function", fn])
    if args.repository:
        cmd.extend(["--repository", args.repository])
    if args.revision_bad:
        cmd.extend(["--revision-bad", args.revision_bad])

    code, stdout, stderr = _run_subprocess(cmd, timeout=60)
    print(stdout, end="")
    if stderr:
        print(stderr, end="", file=sys.stderr)
    return code


# ========== probe subcommand ==========

def cmd_probe(args: argparse.Namespace) -> int:
    """Run capability probes using probe_capabilities.py."""
    probe_script = SKILL_DIR / "scripts" / "probe_capabilities.py"
    cmd = [
        sys.executable, str(probe_script),
        "--db", args.db,
        "--output", "capabilities.yaml",
        "--hunt-dir", args.hunt_dir,
        "--timeout", str(args.timeout),
    ]
    # Clean stale locks before running
    _clean_db_locks(args.db)
    code, stdout, stderr = _run_subprocess(cmd, timeout=args.timeout * 7 + 60)
    print(stdout, end="")
    if stderr:
        print(stderr, end="", file=sys.stderr)
    return code


# ========== profile subcommand ==========

def cmd_profile(args: argparse.Namespace) -> int:
    """Run relation-scale profiling using profile_relation_scale.py."""
    profile_script = SKILL_DIR / "scripts" / "profile_relation_scale.py"
    cmd = [
        sys.executable, str(profile_script),
        "--db", args.db,
        "--output", "profiling.yaml",
        "--hunt-dir", args.hunt_dir,
        "--timeout", str(args.timeout),
    ]
    _clean_db_locks(args.db)
    code, stdout, stderr = _run_subprocess(cmd, timeout=args.timeout * 2 + 60)
    print(stdout, end="")
    if stderr:
        print(stderr, end="", file=sys.stderr)
    return code


# ========== execute subcommand ==========

def cmd_execute(args: argparse.Namespace) -> int:
    """Run a CodeQL query with budget control.

    Steps: compile-check → run on DB → decode to CSV → auto-generate stage YAML.
    This is the ONLY supported way to produce formal query results.
    """
    hunt_dir = Path(args.hunt_dir)
    query_path = Path(args.query)

    # Resolve relative paths
    if not query_path.is_absolute():
        query_path = hunt_dir / query_path

    output_bqrs = str(hunt_dir / "results" / f"{args.stage.lower()}.bqrs")
    output_csv = output_bqrs.replace(".bqrs", ".csv")
    (hunt_dir / "results").mkdir(parents=True, exist_ok=True)

    # Step 1: compile check
    print(f"[1/4] Compile check: {query_path}")
    code, _, stderr = _run_subprocess(
        ["codeql", "query", "compile", "--check-only", str(query_path)],
        timeout=120,
    )
    if code != 0:
        print(f"  FAIL: {stderr}", file=sys.stderr)
        _generate_stage_yaml(args, hunt_dir, 0, 0, True, [str(query_path), output_bqrs, output_csv],
                             fallback_reason="compile-check failed: API error",
                             limitations=["compile-check failed — query has API errors, do not retry unchanged"])
        return 1
    print("  PASS")

    # Step 2: run on DB
    _clean_db_locks(args.db)
    print(f"[2/4] Run on DB: {args.db} (timeout={args.timeout}s)")
    start = time.time()
    cmd = [
        "codeql", "query", "run",
        "--database", args.db,
        "--output", output_bqrs,
    ]
    cmd.extend(codeql_resource_args(args))
    if args.additional_packs:
        cmd.extend(["--additional-packs", args.additional_packs])
    cmd.append("--")
    cmd.append(str(query_path))

    code, _, stderr = _run_subprocess(cmd, timeout=args.timeout)
    elapsed = int(time.time() - start)

    if code == -1:
        print(f"  TIMEOUT after {elapsed}s", file=sys.stderr)
        _generate_stage_yaml(args, hunt_dir, elapsed, 0, True,
                             [str(query_path), output_bqrs, output_csv],
                             fallback_reason=f"Query timed out after {args.timeout}s; do NOT retry unchanged",
                             limitations=["Timed out — narrow scope or downgrade method before retrying"])
        return 1

    if code != 0:
        print(f"  ERROR (exit code {code}): {stderr}", file=sys.stderr)
        _generate_stage_yaml(args, hunt_dir, elapsed, 0, False,
                             [str(query_path), output_bqrs, output_csv],
                             fallback_reason=f"Query execution failed (exit {code})")
        return 1

    print(f"  Done in {elapsed}s")

    # Step 3: decode results
    print(f"[3/4] Decode: {output_csv}")
    code, _, _ = _run_subprocess(
        ["codeql", "bqrs", "decode", output_bqrs,
         "--format", "csv", "--output", output_csv],
        timeout=60,
    )
    if code != 0:
        print(f"  ERROR decoding results", file=sys.stderr)
        result_count = 0
    else:
        try:
            with open(output_csv) as f:
                result_count = max(0, len(f.readlines()) - 1)
        except FileNotFoundError:
            result_count = 0
    print(f"  {result_count} results")

    # Step 4: auto-generate stage YAML
    print(f"[4/4] Generate: stage-{args.stage}.yaml")
    _generate_stage_yaml(args, hunt_dir, elapsed, result_count, False,
                         [str(query_path), output_bqrs, output_csv])
    print("  Complete")
    return 0


def _generate_stage_yaml(
    args: argparse.Namespace, hunt_dir: Path,
    elapsed: int, result_count: int, timed_out: bool,
    artifacts: list[str],
    fallback_reason: str | None = None,
    limitations: list[str] | None = None,
) -> Path:
    """Auto-generate a stage YAML file."""
    stage_data = {
        "stage": args.stage,
        "status": "degraded" if (timed_out or fallback_reason) else "complete",
        "method": args.method or "unknown",
        "scope": args.scope or "full-DB",
        "runtime_seconds": elapsed,
        "result_count": result_count,
        "timeout": timed_out,
        "ram_mb": getattr(args, "ram", None),
        "artifacts": artifacts,
        "fallback_reason": fallback_reason,
        "limitations": limitations or [],
    }
    # S1b: query success is NOT materialization complete (spec §16.2)
    if args.stage == "S1b" and not (timed_out or fallback_reason):
        stage_data["status"] = "query_complete"
        stage_data["materialization_status"] = "pending"
    path = hunt_dir / f"stage-{args.stage}.yaml"
    with open(path, "w") as f:
        yaml.dump(stage_data, f, default_flow_style=False, sort_keys=False)
    print(f"  Generated: {path}")
    return path


# ========== validate subcommand ==========

def cmd_validate(args: argparse.Namespace) -> int:
    """Validate hunt workspace using validate_hunt.py."""
    validate_script = SKILL_DIR / "scripts" / "validate_hunt.py"
    cmd = [sys.executable, str(validate_script), args.hunt_dir]
    code, stdout, stderr = _run_subprocess(cmd, timeout=30)
    print(stdout, end="")
    if stderr:
        print(stderr, end="", file=sys.stderr)
    return code


# ========== export subcommand ==========

def cmd_export(args: argparse.Namespace) -> int:
    """Export candidates to RawIssue JSON using convert_to_rawissues.py."""
    export_script = SKILL_DIR / "scripts" / "convert_to_rawissues.py"
    cmd = [sys.executable, str(export_script), args.hunt_dir]
    if args.output:
        cmd.extend(["--output", args.output])
    code, stdout, stderr = _run_subprocess(cmd, timeout=30)
    print(stdout, end="")
    if stderr:
        print(stderr, end="", file=sys.stderr)
    return code


# ========== main ==========

def main() -> int:
    parser = argparse.ArgumentParser(
        description="CodeQL Variant Hunt Orchestrator — sole supported entry point for formal evidence."
    )
    subparsers = parser.add_subparsers(dest="command", required=True)

    # init
    p_init = subparsers.add_parser("init", help="Initialize a hunt workspace")
    p_init.add_argument("--pattern", required=True,
        choices=["raw-byte-dereference", "ipc-ownership-guard"])
    p_init.add_argument("--output", required=True)
    p_init.add_argument("--seed-id", required=True)
    p_init.add_argument("--seed-file", required=True)
    p_init.add_argument("--seed-line", required=True, action="append", type=int)
    p_init.add_argument("--source-function", required=True, action="append")
    p_init.add_argument("--database", required=True)
    p_init.add_argument("--database-mode", required=True, choices=("none", "build"))
    p_init.add_argument("--repository", default="")
    p_init.add_argument("--revision-bad", default="")
    p_init.set_defaults(func=cmd_init)

    # probe
    p_probe = subparsers.add_parser("probe", help="Run capability probes")
    p_probe.add_argument("--db", required=True)
    p_probe.add_argument("--hunt-dir", required=True)
    p_probe.add_argument("--timeout", type=int, default=180)
    p_probe.set_defaults(func=cmd_probe)

    # profile
    p_profile = subparsers.add_parser("profile", help="Run relation-scale profiling")
    p_profile.add_argument("--db", required=True)
    p_profile.add_argument("--hunt-dir", required=True)
    p_profile.add_argument("--timeout", type=int, default=120)
    p_profile.set_defaults(func=cmd_profile)

    # execute
    p_exec = subparsers.add_parser("execute", help="Run a query with budget control")
    p_exec.add_argument("--db", required=True)
    p_exec.add_argument("--query", required=True, help="Query .ql file path")
    p_exec.add_argument("--stage", required=True, help="Stage name (e.g. Q2)")
    p_exec.add_argument("--method", default="unknown", help="Method name")
    p_exec.add_argument("--scope", default="full-DB", help="Evaluation scope")
    p_exec.add_argument("--hunt-dir", required=True)
    p_exec.add_argument("--timeout", type=int, default=600)
    p_exec.add_argument("--additional-packs", default=None)
    p_exec.add_argument("--threads", type=int, default=0,
        help="Thread limit passed to CodeQL (0 = use all cores)")
    p_exec.add_argument("--ram", type=int, default=32768,
        help="RAM limit passed to CodeQL in MB")
    p_exec.set_defaults(func=cmd_execute)

    # validate
    p_val = subparsers.add_parser("validate", help="Validate hunt workspace")
    p_val.add_argument("--hunt-dir", required=True)
    p_val.set_defaults(func=cmd_validate)

    # export
    p_exp = subparsers.add_parser("export", help="Export to RawIssue JSON")
    p_exp.add_argument("--hunt-dir", required=True)
    p_exp.add_argument("--output", default=None)
    p_exp.set_defaults(func=cmd_export)

    args = parser.parse_args()
    return args.func(args)


if __name__ == "__main__":
    raise SystemExit(main())
