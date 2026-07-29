#!/usr/bin/env python3
"""Run one biopsy query with process-group reaping + matrix append.
Pattern copied from scripts/probe_capabilities.py:50-110 (start_new_session +
killpg + _kill_java_orphans + clear_cache_lock). Adds --ram/-M (verified via
`codeql query run --help`) and a matrix.csv row."""
from __future__ import annotations
import argparse, csv, os, signal, subprocess, time
from pathlib import Path

CODEQL_CACHE_LOCK = "db-cpp/default/cache/.lock"

def _kill_java_orphans() -> None:
    for entry in Path("/proc").iterdir():
        if not entry.name.isdigit():
            continue
        try:
            comm = (entry / "comm").read_text()
        except (OSError, UnicodeDecodeError):
            continue
        if "java" in comm:
            try: os.kill(int(entry.name), signal.SIGKILL)
            except (ProcessLookupError, PermissionError): pass

def clear_cache_lock(db: str) -> None:
    try: (Path(db) / CODEQL_CACHE_LOCK).unlink(missing_ok=True)
    except OSError: pass

def run_with_reap(cmd: list[str], timeout: int) -> tuple[int, str, str]:
    proc = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                            text=True, start_new_session=True)
    try:
        out, err = proc.communicate(timeout=timeout)
        return proc.returncode, out, err
    except subprocess.TimeoutExpired:
        try: os.killpg(os.getpgid(proc.pid), signal.SIGKILL)
        except (ProcessLookupError, PermissionError):
            try: proc.kill()
            except ProcessLookupError: pass
        try: proc.communicate(timeout=10)
        except Exception: pass
        _kill_java_orphans()
        return -1, "", f"TIMEOUT after {timeout}s"

def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--db", required=True)
    ap.add_argument("--query", required=True)
    ap.add_argument("--label", required=True)
    ap.add_argument("--ram", type=int, default=0, help="MB (0=default)")
    ap.add_argument("--threads", type=int, default=0)
    ap.add_argument("--timeout", type=int, default=600)
    ap.add_argument("--outdir", default="results/biopsy")
    args = ap.parse_args()

    outdir = Path(args.outdir); outdir.mkdir(parents=True, exist_ok=True)
    bqrs = outdir / f"{args.label}.bqrs"; csv_p = outdir / f"{args.label}.csv"; log = outdir / f"{args.label}.log"

    # 1. compile-check
    t = time.time()
    cc = subprocess.run(["codeql","query","compile","--check-only",args.query],
                        capture_output=True, text=True, timeout=120)
    compile_s = int(time.time() - t)
    log.write_text(f"=== {args.label} ===\nDB={args.db} ram={args.ram} threads={args.threads}\n"
                   f"[compile] exit={cc.returncode} {compile_s}s\n{cc.stderr}\n")
    if cc.returncode != 0:
        _append_matrix(args, compile_s, 0, "compile_failed", "unknown")
        return 1

    # 2. run on DB
    clear_cache_lock(args.db)
    cmd = ["codeql","query","run","--database",args.db,"--output",str(bqrs),
           "--threads",str(args.threads)]
    if args.ram: cmd += ["--ram",str(args.ram)]
    cmd.append(args.query)
    t = time.time()
    code, out, err = run_with_reap(cmd, args.timeout)
    eval_s = int(time.time() - t)
    log.write_text(log.read_text() + f"[eval] exit={code} {eval_s}s\n{err}\n")

    if code == -1:
        clear_cache_lock(args.db)
        _append_matrix(args, compile_s, eval_s, "timeout", "unknown")
        return 0  # timeout is a valid experiment outcome
    if code != 0:
        _append_matrix(args, compile_s, eval_s, "error", "unknown")
        return 1

    # 3. decode
    r = subprocess.run(["codeql","bqrs","decode",str(bqrs),"--format","csv","--output",str(csv_p)],
                       capture_output=True, text=True, timeout=60)
    if r.returncode != 0:
        _append_matrix(args, compile_s, eval_s, "decode_failed", "unknown")
        return 1
    try:
        with open(csv_p) as f: count = max(0, len(f.readlines()) - 1)
    except FileNotFoundError:
        count = "unknown"
    _append_matrix(args, compile_s, eval_s, "ok", count)
    return 0

def _append_matrix(args, compile_s, eval_s, status, count):
    row = [args.label, args.db, args.ram, args.threads, compile_s, eval_s, status, count]
    p = Path("results/biopsy/matrix.csv")
    if not p.exists():
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text("label,db,ram,threads,compile_s,eval_s,status,result_count\n")
    with open(p, "a") as f: f.write(",".join(str(x) for x in row) + "\n")

if __name__ == "__main__":
    raise SystemExit(main())
