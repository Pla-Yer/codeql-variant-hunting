#!/usr/bin/env python3
"""Run a CodeQL query with budget control and auto-generate stage YAML.

Execution ladder:
  1. codeql query compile --check-only (fast API validation)
  2. Run on real DB with timeout
  3. Decode results to CSV
  4. Auto-generate stage-<STAGE>.yaml

If compile fails: exit with API error, no DB execution.
If timeout: record timeout, do NOT retry unchanged.

Usage:
  run_query_with_budget.py --db <db> --query <query.ql> --stage Q2 \
    --method localTaint --scope file-level --output results/q2.bqrs \
    [--timeout 600] [--additional-packs <pack>] [--threads 0]

Outputs:
  - <output>.bqrs (query results)
  - <output>.csv (decoded results)
  - stage-<STAGE>.yaml (auto-generated execution metadata)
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

try:
    import yaml
except ImportError:
    print("ERROR: PyYAML not installed. Run: pip install pyyaml", file=sys.stderr)
    sys.exit(2)


def run_cmd(cmd: list[str], timeout: int | None = None) -> tuple[int, str, str]:
    """Run a command, return (exit_code, stdout, stderr)."""
    try:
        result = subprocess.run(
            cmd, capture_output=True, text=True, timeout=timeout
        )
        return result.returncode, result.stdout, result.stderr
    except subprocess.TimeoutExpired:
        return -1, "", f"TIMEOUT after {timeout}s"


CODEQL_CACHE_LOCK = "db-cpp/default/cache/.lock"


def _kill_java_orphans() -> None:
    """Best-effort kill of leftover CodeQL Java engine processes.

    `codeql query run` spawns a Java grandchild that survives when the CLI
    launcher is killed by a plain timeout. The orphan holds the IMB disk-cache
    lock and poisons every subsequent query ("cache directory is already
    locked by another running process"). We kill such orphans by scanning
    /proc/*/comm (pkill/ps hang under memory pressure).
    [src: probe_capabilities.py:50-70 (canonical orphan reaping)]"""
    proc_dir = Path("/proc")
    for entry in proc_dir.iterdir():
        if not entry.name.isdigit():
            continue
        try:
            comm = (entry / "comm").read_text()
        except (OSError, UnicodeDecodeError):
            continue
        if "java" in comm:
            try:
                os.kill(int(entry.name), signal.SIGKILL)
            except (ProcessLookupError, PermissionError):
                pass


def clear_cache_lock(db: str) -> None:
    """Remove a stale IMB cache lock so the next query can start cleanly.
    [src: probe_capabilities.py:73-79 (canonical lock clearing)]"""
    lock = Path(db) / CODEQL_CACHE_LOCK
    try:
        lock.unlink(missing_ok=True)
    except OSError:
        pass


def run_with_reap(cmd: list[str], timeout: int) -> tuple[int, str, str]:
    """Run a query command in its own session; on timeout SIGKILL the whole
    process group so the CodeQL Java engine cannot be orphaned. Returns
    (exit_code, stdout, stderr); -1 indicates a timeout.
    [src: probe_capabilities.py:82-110 (start_new_session + killpg + reap)]"""
    try:
        proc = subprocess.Popen(
            cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
            text=True, start_new_session=True,
        )
    except OSError as exc:
        return 1, "", str(exc)
    try:
        out, err = proc.communicate(timeout=timeout)
        return proc.returncode, out, err
    except subprocess.TimeoutExpired:
        # Kill the entire process group (CLI launcher + Java grandchild).
        try:
            os.killpg(os.getpgid(proc.pid), signal.SIGKILL)
        except (ProcessLookupError, PermissionError):
            try:
                proc.kill()
            except ProcessLookupError:
                pass
        try:
            proc.communicate(timeout=10)
        except Exception:
            pass
        _kill_java_orphans()
        return -1, "", f"TIMEOUT after {timeout}s"


def compile_check(query_path: str, additional_packs: str | None) -> tuple[bool, str]:
    """Step 1: compile-check the query (fast, no DB)."""
    cmd = ["codeql", "query", "compile", "--check-only"]
    if additional_packs:
        cmd.extend(["--additional-packs", additional_packs])
    cmd.append(query_path)
    code, _, stderr = run_cmd(cmd, timeout=120)
    if code != 0:
        return False, stderr
    return True, ""


def run_query(
    db: str, query_path: str, output: str,
    additional_packs: str | None, threads: int, timeout: int
) -> tuple[int, int, bool]:
    """Step 2: run query on DB. Returns (exit_code, elapsed_seconds, timed_out).

    Uses start_new_session + killpg(SIGKILL) + _kill_java_orphans +
    clear_cache_lock so a timeout cannot orphan the Java engine or poison the
    IMB cache lock for later queries.
    [src: probe_capabilities.py:122-147 (clear lock before+after; run_with_reap)]"""
    cmd = [
        "codeql", "query", "run",
        "--database", db,
        "--output", output,
    ]
    if additional_packs:
        cmd.extend(["--additional-packs", additional_packs])
    if threads is not None:
        cmd.extend(["--threads", str(threads)])
    cmd.append(query_path)

    # Clear any stale IMB cache lock left by a previously-killed query so this
    # query can acquire the cache cleanly.
    clear_cache_lock(db)

    start = time.time()
    code, _, stderr = run_with_reap(cmd, timeout=timeout)
    elapsed = int(time.time() - start)

    if code == -1:
        # A timed-out query may leave the cache locked; clear it for the next.
        clear_cache_lock(db)
        return -1, elapsed, True
    return code, elapsed, False


def decode_results(bqrs_path: str, csv_path: str) -> int:
    """Step 3: decode BQRS to CSV. Returns result count."""
    cmd = [
        "codeql", "bqrs", "decode",
        bqrs_path,
        "--format", "csv",
        "--output", csv_path,
    ]
    code, _, _ = run_cmd(cmd, timeout=60)
    if code != 0:
        return -1
    # Count non-header lines
    try:
        with open(csv_path) as f:
            lines = f.readlines()
        # First line is header, rest are results
        return max(0, len(lines) - 1)
    except FileNotFoundError:
        return 0


def generate_stage_yaml(
    stage: str, method: str, scope: str, elapsed: int,
    result_count, status: str, artifacts: list[str],
    fallback_reason: str | None = None, limitations: list[str] | None = None,
    hunt_dir: str = "."
):
    """Step 4: auto-generate stage YAML.

    status is one of: complete | timeout | error | compile_failed.
    result_count is an int (ok) or the string 'unknown'
    (timeout/error/compile_failed) — a timeout is NOT recorded as 0, because
    absence of evidence is not evidence of absence.
    [src: M5 from biopsy recipe — timeout≠0; honest status; D2 from docs/codeql-better-utilization-plan.md §4C]"""
    stage_data = {
        "stage": stage,
        "status": status,
        "method": method,
        "scope": scope,
        "runtime_seconds": elapsed,
        "result_count": result_count,
        "timeout": status == "timeout",
        "artifacts": artifacts,
        "fallback_reason": fallback_reason,
        "limitations": limitations or [],
    }
    path = Path(hunt_dir) / f"stage-{stage}.yaml"
    with open(path, "w") as f:
        yaml.dump(stage_data, f, default_flow_style=False, sort_keys=False)
    print(f"  Generated: {path}")
    return path


def main():
    parser = argparse.ArgumentParser(
        description="Run a CodeQL query with budget control."
    )
    parser.add_argument("--db", required=True, help="CodeQL database path")
    parser.add_argument("--query", required=True, help="Query .ql file path")
    parser.add_argument("--stage", required=True, help="Stage name (e.g. Q2)")
    parser.add_argument("--method", required=True, help="Method name (e.g. localTaint)")
    parser.add_argument("--scope", default="full-DB", help="Evaluation scope")
    parser.add_argument("--output", required=True, help="Output .bqrs path")
    parser.add_argument("--additional-packs", help="Additional qlpack path")
    parser.add_argument("--threads", type=int, default=None, help="Thread count (0=all cores)")
    parser.add_argument("--timeout", type=int, default=600, help="Timeout in seconds")
    parser.add_argument("--hunt-dir", default=".", help="Hunt workspace directory")
    parser.add_argument("--fallback-reason", default=None, help="Pre-set fallback reason")
    parser.add_argument("--limitations", nargs="*", default=[], help="Known limitations")
    args = parser.parse_args()

    csv_path = args.output.replace(".bqrs", ".csv")
    artifacts = [args.query, args.output, csv_path]

    # Step 1: compile check
    print(f"[1/4] Compile check: {args.query}")
    ok, err = compile_check(args.query, args.additional_packs)
    if not ok:
        print(f"  FAIL: API error. Aborting before DB execution.")
        print(err)
        generate_stage_yaml(
            args.stage, args.method, args.scope, 0, "unknown", "compile_failed",
            artifacts, "compile-check failed: API error",
            ["compile-check failed — query has API errors, do not retry unchanged"],
            args.hunt_dir,
        )
        sys.exit(1)
    print("  PASS")

    # Step 2: run on DB
    print(f"[2/4] Run on DB: {args.db} (timeout={args.timeout}s)")
    code, elapsed, timed_out = run_query(
        args.db, args.query, args.output,
        args.additional_packs, args.threads, args.timeout,
    )
    if timed_out:
        print(f"  TIMEOUT after {elapsed}s")
        generate_stage_yaml(
            args.stage, args.method, args.scope, elapsed, "unknown", "timeout",
            artifacts,
            args.fallback_reason or f"Query timed out after {args.timeout}s; do NOT retry unchanged",
            args.limitations + ["Timed out — narrow scope or downgrade method before retrying"],
            args.hunt_dir,
        )
        sys.exit(1)
    if code != 0:
        print(f"  ERROR (exit code {code})")
        generate_stage_yaml(
            args.stage, args.method, args.scope, elapsed, "unknown", "error",
            artifacts, f"Query execution failed (exit {code})",
            args.limitations, args.hunt_dir,
        )
        sys.exit(1)
    print(f"  Done in {elapsed}s")

    # Step 3: decode results
    print(f"[3/4] Decode: {csv_path}")
    result_count = decode_results(args.output, csv_path)
    if result_count == -1:
        result_count = "unknown"
    print(f"  {result_count} results")

    # Step 4: generate stage YAML
    print(f"[4/4] Generate: stage-{args.stage}.yaml")
    generate_stage_yaml(
        args.stage, args.method, args.scope, elapsed,
        result_count, "complete", artifacts,
        args.fallback_reason, args.limitations, args.hunt_dir,
    )
    print("  Complete")


if __name__ == "__main__":
    main()
