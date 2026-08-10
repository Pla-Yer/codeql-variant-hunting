# scripts/run_spec_api_smoke.py
"""L0: compile + positive-row gate for smoke_spec_apis.ql against a DB."""
import argparse, subprocess, sys, tempfile, csv
from pathlib import Path

CODEQL = "codeql"
SMOKE = Path("references/sibling-discovery/smoke_spec_apis.ql")

def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--db", required=True)
    ap.add_argument("--search-path", default="references/sibling-discovery")
    args = ap.parse_args()
    # compile
    c = subprocess.run([CODEQL, "query", "compile", "--check-only", str(SMOKE),
                        "--search-path", args.search_path],
                       capture_output=True, text=True)
    if c.returncode != 0:
        print(f"SMOKE COMPILE FAILED:\n{c.stderr}", file=sys.stderr)
        return 2
    # run
    with tempfile.TemporaryDirectory() as td:
        bqrs = Path(td) / "smoke.bqrs"; csvp = Path(td) / "smoke.csv"
        r = subprocess.run([CODEQL, "query", "run", "--database", args.db,
                            "--threads", "0", "--ram=32768", "--output", str(bqrs),
                            str(SMOKE)], capture_output=True, text=True)
        if r.returncode != 0:
            print(f"SMOKE RUN FAILED:\n{r.stderr}", file=sys.stderr)
            return 3
        subprocess.run([CODEQL, "bqrs", "decode", str(bqrs), "--format", "csv",
                         "--output", str(csvp)], capture_output=True, text=True)
        rows = list(csv.reader(csvp.open())) if csvp.exists() else []
    if len(rows) <= 1:
        print("SMOKE: no positive rows", file=sys.stderr)
        return 4
    print(f"SMOKE OK: {len(rows)-1} positive rows")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
