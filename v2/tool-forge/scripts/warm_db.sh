#!/usr/bin/env bash
# warm_db.sh — background-warm a CodeQL C++ DB's dataflow cache.
#
# Run this immediately after Step 0 selects a CodeQL DB. It launches a minimal
# dataflow query in the background that triggers the CodeQL C++ dataflow library
# foundation (the expensive ~5.7min-build / ~11min-no-build one-time setup) so
# the shared on-disk cache is hot by the time relationship queries begin.
#
# Critically, it reuses the ql-mcp server's OWN --common-caches dir (detected
# from `ps`), so subsequent MCP `codeql_query_run` calls HIT the warmed cache
# (~20s) instead of timing out on cold setup.
#
# Usage:  scripts/warm_db.sh <db-path> [codeql-binary]
# Prints: PID + LOGDIR + a ready-to-paste poll command.
#
# Then proceed with seed/project modeling and non-CodeQL boundary/source review.
# Before the first real CodeQL query on this DB, poll for completion with the
# printed command. IMB lock: do NOT launch another `codeql query run` on the
# same DB until this one finishes.

set -euo pipefail

DB="${1:?usage: warm_db.sh <db-path> [codeql-binary]}"
CQL="${2:-${CODEQL:-/opt/codeql/2.26.1/codeql/codeql}}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

[ -x "$CQL" ] || { echo "codeql binary not found/executable: $CQL" >&2; exit 1; }
[ -d "$DB" ]   || { echo "DB dir not found: $DB" >&2; exit 1; }

# 1) Ensure the warmup qlpack dependencies are installed (idempotent, fast if cached).
"$CQL" pack install --no-strict-mode -- "$HERE" >/dev/null 2>&1 || true

# 2) Detect the ql-mcp server's --common-caches dir so the warm-up shares its cache.
#    Falls back to CodeQL default cache if no MCP cli-server is running (then later
#    MCP queries may NOT hit the warm cache — prefer running with MCP server up).
MCP_CACHE="$(ps -eo args= 2>/dev/null \
  | grep -F 'codeql execute cli-server' \
  | grep -oP '(?<=--common-caches=)\S+' \
  | head -1 || true)"

# 3) Launch the warm-up query in the background.
LOGDIR="$(mktemp -d /tmp/codeql-warm-XXXX)"
CACHE_FLAG=()
if [ -n "$MCP_CACHE" ]; then
  CACHE_FLAG=(--common-caches="$MCP_CACHE")
  echo "[warm] reusing MCP cache: $MCP_CACHE" >&2
else
  echo "[warm] WARN: no MCP cli-server --common-caches detected; using CodeQL default cache." >&2
  echo "[warm]       Later MCP codeql_query_run calls may NOT hit this warm cache." >&2
  echo "[warm]       Best results: keep the ql-mcp server UP and re-run this script." >&2
fi

nohup "$CQL" query run \
  --database="$DB" \
  "${CACHE_FLAG[@]}" \
  --output="$LOGDIR/results.bqrs" \
  "$HERE/warmup_dataflow.ql" \
  > "$LOGDIR/warm.log" 2>&1 &
PID=$!

cat >&2 <<EOF
[warm] PID=$PID
[warm] LOGDIR=$LOGDIR
[warm] warmup query: $HERE/warmup_dataflow.ql
[warm] DB: $DB

[warm] Poll-for-done command (paste before your first real Step-1 CodeQL query):
  while kill -0 $PID 2>/dev/null; do sleep 30; done; \\
  { [ -f $LOGDIR/results.bqrs ] && echo "WARM: cache hot, real queries ~20s now" || { echo "WARM FAILED:"; tail -20 $LOGDIR/warm.log; }; }

[warm] Quick progress peek anytime:
  tail -2 $LOGDIR/warm.log
EOF

# Print just the LOGDIR on stdout for tooling; everything else is stderr.
echo "$LOGDIR"
