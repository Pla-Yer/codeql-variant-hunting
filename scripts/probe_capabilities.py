#!/usr/bin/env python3
"""Run capability probe queries on a CodeQL database and generate capabilities.yaml.

For each probe query in references/capability-probes/, this script:
1. Compiles the query (compile-check)
2. Runs it on the target DB with a timeout
3. Captures the result count or timeout status
4. Maps the result to a capability value (supported/unsupported/timeout/number)

Output: capabilities.yaml with the capability matrix.

Usage:
    probe_capabilities.py --db <codeql-db> [--output capabilities.yaml] [--timeout 120]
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

CODEQL_CACHE_LOCK = "db-cpp/default/cache/.lock"


PROBE_KEY_MAP = {
    "probe_switchcase_scope": "switch_case_scope",
    "probe_localtaint_seed": "local_taint_seed",
    "probe_resolved_call_rate": "resolved_call_target_rate",
    "probe_irguards_dominance": "irguards_dominance",
    "probe_field_output_flow": "field_output_flow",
    "probe_path_query_actual": "path_query_actual",
}


def run_cmd(cmd: list[str], timeout: int | None = None) -> tuple[int, str, str]:
    """Run a command, return (exit_code, stdout, stderr)."""
    try:
        result = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)
        return result.returncode, result.stdout, result.stderr
    except subprocess.TimeoutExpired:
        return -1, "", f"TIMEOUT after {timeout}s"


def _kill_java_orphans() -> None:
    """Best-effort kill of leftover CodeQL Java engine processes.

    `codeql query run` spawns a Java grandchild that survives when the CLI
    launcher is killed by a plain timeout. The orphan holds the IMB disk-cache
    lock and poisons every subsequent probe ("cache directory is already
    locked by another running process"). We kill such orphans by scanning
    /proc/*/comm (pkill/ps hang under memory pressure)."""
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
    """Remove a stale IMB cache lock so the next probe can start cleanly."""
    lock = Path(db) / CODEQL_CACHE_LOCK
    try:
        lock.unlink(missing_ok=True)
    except OSError:
        pass


def run_probe_cmd(cmd: list[str], timeout: int) -> tuple[int, str, str]:
    """Run a query command in its own session; on timeout SIGKILL the whole
    process group so the CodeQL Java engine cannot be orphaned. Returns
    (exit_code, stdout, stderr); -1 indicates a timeout."""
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


def compile_check(query_path: str) -> bool:
    """Compile-check a query. Returns True if it passes."""
    code, _, stderr = run_cmd(
        ["codeql", "query", "compile", "--check-only", query_path],
        timeout=120,
    )
    return code == 0


def run_probe(db: str, query_path: str, timeout: int) -> tuple[str, int, str]:
    """Run a probe query on the DB. Returns (status, result_count, csv_path).
    status is 'ok', 'timeout', 'error', or 'compile_failed'."""
    # Compile check first
    if not compile_check(query_path):
        return "compile_failed", 0, ""

    # Clear any stale IMB cache lock left by a previously-killed probe so this
    # probe can acquire the cache cleanly.
    clear_cache_lock(db)

    # Run on DB in its own session; on timeout the whole process group
    # (incl. the Java engine) is SIGKILLed to avoid orphan lock holders.
    output_bqrs = f"/tmp/probe_{Path(query_path).stem}.bqrs"
    start = time.time()
    code, _, stderr = run_probe_cmd(
        ["codeql", "query", "run", "--database", db,
         "--output", output_bqrs, "--threads", "0", query_path],
        timeout=timeout,
    )
    elapsed = int(time.time() - start)

    if code == -1:
        # A timed-out probe may leave the cache locked; clear it for the next.
        clear_cache_lock(db)
        return "timeout", 0, ""

    if code != 0:
        return "error", 0, ""

    # Decode results
    output_csv = output_bqrs.replace(".bqrs", ".csv")
    run_cmd(
        ["codeql", "bqrs", "decode", output_bqrs,
         "--format", "csv", "--output", output_csv],
        timeout=60,
    )
    try:
        with open(output_csv) as f:
            lines = f.readlines()
        count = max(0, len(lines) - 1)  # subtract header
    except FileNotFoundError:
        count = 0

    return "ok", count, output_csv


def determine_capability(probe_name: str, status: str, count: int) -> str:
    """Map probe result to a capability value."""
    if probe_name == "resolved_call_target_rate":
        # Special case: count is a percentage (from the query's computed value)
        # The query returns total, resolved, percentage as strings
        # We store the rate as a number
        if status == "ok" and count > 0:
            return "ok"
        return "error"

    if status == "timeout":
        return "timeout"
    if status in ("error", "compile_failed"):
        return "unsupported"
    # status == "ok"
    if count > 0:
        return "supported"
    return "unsupported"


def _probe_matches(probe_stem: str, cap_key: str, selectors: set[str]) -> bool:
    """A probe matches if any requested selector equals its file stem, its stem
    without the probe_ prefix, or its capability key (all case-insensitive)."""
    stem = probe_stem.lower()
    stripped = stem.removeprefix("probe_")
    key = cap_key.lower()
    return (stem in selectors) or (stripped in selectors) or (key in selectors)


def _load_existing(output_path: Path) -> tuple[dict, dict]:
    """Load a prior capabilities.yaml for --resume. Returns
    (capabilities, probe_results)."""
    if not output_path.exists():
        return {}, {}
    try:
        data = yaml.safe_load(output_path.read_text(encoding="utf-8")) or {}
    except Exception:
        return {}, {}
    return data.get("capabilities", {}) or {}, data.get("probe_results", {}) or {}


# Statuses that count as "completed" for --resume (skip re-running).
# error/compile_failed are re-run — they may be transient (fixed query, cleared lock).
_TERMINAL_STATUSES = ("ok", "timeout")


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Run capability probes on a CodeQL database."
    )
    parser.add_argument("--db", required=True, help="CodeQL database path")
    parser.add_argument("--output", default="capabilities.yaml",
                        help="Output YAML file path")
    parser.add_argument("--timeout", type=int, default=120,
                        help="Per-probe timeout in seconds")
    parser.add_argument("--hunt-dir", default=".",
                        help="Hunt workspace directory (for relative output path)")
    parser.add_argument("--probes", default=None,
                        help="Comma-separated subset of probes to run, by file stem "
                             "(e.g. probe_switchcase_scope) or capability key "
                             "(e.g. switch_case_scope). Default: all probes.")
    parser.add_argument("--resume", action="store_true",
                        help="Skip probes already completed (ok/timeout) in the existing "
                             "capabilities.yaml and merge new results into it. Lets you "
                             "run probes in batches, each within a single command timeout.")
    args = parser.parse_args()

    skill_dir = Path(__file__).resolve().parent.parent
    probe_dir = skill_dir / "references" / "capability-probes"

    if not probe_dir.exists():
        print(f"ERROR: probe directory not found: {probe_dir}", file=sys.stderr)
        return 1

    all_probes = sorted(probe_dir.glob("probe_*.ql"))
    if not all_probes:
        print(f"ERROR: no probe_*.ql files found in {probe_dir}", file=sys.stderr)
        return 1

    # Optional subset selection
    if args.probes:
        selectors: set[str] = set()
        for s in args.probes.split(","):
            s = s.strip()
            if not s:
                continue
            s_low = s.lower()
            selectors.add(s_low)
            selectors.add(s_low.removeprefix("probe_"))
        probes = [p for p in all_probes
                  if _probe_matches(p.stem, PROBE_KEY_MAP.get(p.stem, p.stem), selectors)]
        if not probes:
            avail = ", ".join(sorted(
                PROBE_KEY_MAP.get(p.stem, p.stem) for p in all_probes))
            print(f"ERROR: --probes matched no probe. Available capability keys: {avail}",
                  file=sys.stderr)
            return 1
        skipped = [p.stem for p in all_probes if p not in probes]
        if skipped:
            print(f"Note: --probes selected {len(probes)}/{len(all_probes)}; "
                  f"skipped: {', '.join(skipped)}")
    else:
        probes = all_probes

    output_path = Path(args.hunt_dir) / args.output

    # --resume: reuse results already in capabilities.yaml
    if args.resume:
        capabilities, probe_results = _load_existing(output_path)
        if capabilities:
            print(f"Resume: loaded {len(capabilities)} existing capability result(s) "
                  f"from {output_path}")
    else:
        capabilities, probe_results = {}, {}

    print(f"Running {len(probes)} capability probe(s) on {args.db}")
    print(f"Timeout: {args.timeout}s per probe")
    if args.resume:
        print("Mode: resume (skipping already-completed probes)")
    print()

    for probe_path in probes:
        probe_name = PROBE_KEY_MAP.get(probe_path.stem, probe_path.stem)
        print(f"  [{probe_name}] ", end="", flush=True)

        # --resume: skip probes with a terminal result already recorded
        if args.resume and probe_name in probe_results and \
                probe_results[probe_name].get("status") in _TERMINAL_STATUSES:
            print(f"cached ({probe_results[probe_name].get('status')}) "
                  f"→ {capabilities.get(probe_name)}")
            continue

        status, count, csv_path = run_probe(args.db, str(probe_path), args.timeout)
        cap_value = determine_capability(probe_name, status, count)

        # For resolved_call_target_rate, extract the actual rate from CSV
        if probe_name == "resolved_call_target_rate" and status == "ok" and count > 0:
            try:
                with open(csv_path) as f:
                    lines = f.readlines()
                if len(lines) > 1:
                    # The query returns total, resolved, percentage
                    parts = lines[1].strip().strip('"').split('","')
                    if len(parts) >= 2:
                        total = int(parts[0])
                        resolved = int(parts[1])
                        rate = resolved / max(total, 1)
                        capabilities["resolved_call_target_rate"] = round(rate, 4)
            except Exception:
                capabilities["resolved_call_target_rate"] = 0.0
            finally:
                try:
                    Path(csv_path).unlink(missing_ok=True)
                except Exception:
                    pass
        else:
            if probe_name == "resolved_call_target_rate":
                capabilities[probe_name] = 0.0
            else:
                capabilities[probe_name] = cap_value

        # Clean up probe output files
        try:
            if csv_path:
                Path(csv_path).unlink(missing_ok=True)
                Path(csv_path.replace(".csv", ".bqrs")).unlink(missing_ok=True)
        except Exception:
            pass

        probe_results[probe_name] = {
            "status": status,
            "result_count": count,
            "capability": cap_value,
        }

        elapsed_note = f"{count} results" if status == "ok" else status
        print(f"{elapsed_note} → {cap_value}")

    # Write capabilities.yaml
    output_data = {"capabilities": capabilities, "probe_results": probe_results}
    output_path.parent.mkdir(parents=True, exist_ok=True)
    with open(output_path, "w") as f:
        yaml.dump(output_data, f, default_flow_style=False, sort_keys=True)
    print(f"\nCapabilities written to {output_path}")

    # Print summary
    print("\n=== Capability Matrix ===")
    for name, value in sorted(capabilities.items()):
        print(f"  {name}: {value}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
