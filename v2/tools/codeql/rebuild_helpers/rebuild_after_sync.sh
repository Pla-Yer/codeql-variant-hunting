#!/bin/bash
# rebuild_after_sync.sh — rebuild the graphic_2d CodeQL DB after a `repo sync`.
#
# WHY THIS SCRIPT: CodeQL 2.26.1's --overlay-base is an experimental no-op
# (verified: overlayBaseDatabase stays false), so the cheap "overlay per sync"
# workflow is NOT available. Each sync therefore needs a full rebuild. This
# script encodes the reliable clean-rebuild flow developed on 2026-08-10:
#   - stale out/ is the root cause of gn-gen failures (innerapi "not found",
#     BUILDCONFIG regeneration errors) -> delete out/ and let build.sh rebuild
#     parts_info + build.ninja cleanly.
#   - dedup_ninja.pl was FIXED to handle multi-output build edges (the old
#     regex only saw the first output and missed ui2abc_annotate.stamp-style
#     conflicts).
#   - CodeQL build wrapper disables ccache (CCACHE_DISABLE=1) so the tracer
#     sees real compiles instead of ccache hits (which would yield an empty DB).
#
# PREREQ: run `repo sync -j16` FIRST. Then run this script.
# TIME: ~1-1.5h (plain build ccache-accelerated for unchanged deps; CodeQL
# extraction -j4 is the slow part on heavy render_service TUs).
# MEM: cgroup 48.8 GiB limit; baseline ~34 GiB. -j8 plain / -j4 CodeQL keep
# peak under the limit. If OOM-kill storms, lower the -j values.
set -euo pipefail

OHOS=/srv/workspace/openharmony_master_default_20260714175922_huawei_308e1c0d6/code
G2D=$OHOS/foundation/graphic/graphic_2d
OUT=$OHOS/out/rk3568
DB=$OHOS/codeql/graphic_2d_db
CQL=/opt/codeql/2.26.1/codeql/codeql
NINJA=$OHOS/prebuilts/build-tools/linux-x86/bin/ninja
H=$OHOS/codeql/rebuild_helpers
LOGDIR=/tmp/codeql_rebuild

mkdir -p "$LOGDIR"

echo "===[0/7] baseline mem]"
awk -v c=$(cat /sys/fs/cgroup/memory/memory.usage_in_bytes) 'BEGIN{printf "cgroup used=%.1f GiB / 48.8\n", c/1073741824}'

echo "===[1/7] delete out/ (stale out is root cause of gn-gen failures)]"
rm -rf "$OHOS/out"

echo "===[2/7] build.sh --build-only-gn (preloader regenerates parts_info + clean gn gen)]"
cd "$OHOS" && ./build.sh --product-name rk3568 -T graphic_2d --build-only-gn \
  > "$LOGDIR/01_gnonly.log" 2>&1 || { echo "gn gen FAILED; see $LOGDIR/01_gnonly.log"; exit 1; }

echo "===[3/7] dedup ninja rules (fixed: handles multi-output edges)]"
perl "$H/dedup_ninja.pl" "$OUT" 2>&1 | tail -3
"$NINJA" -C "$OUT" -n -j1 graphic_2d >/dev/null 2>&1 && echo "ninja loads OK" \
  || { echo "ninja still has conflicts; check dedup"; exit 1; }

echo "===[4/7] plain build -j8 -k0 graphic_2d (ccache-accelerated; ~30-60min)]"
nohup "$NINJA" -C "$OUT" -j8 -k0 graphic_2d > "$LOGDIR/02_plain_build.log" 2>&1 &
PLAIN_PID=$!
echo "plain build PID=$PLAIN_PID; monitor: grep -oE '\\[[0-9]+/[0-9]+\\]' $LOGDIR/02_plain_build.log | tail -1"
wait $PLAIN_PID || echo "(plain build had failures [-k0]; .o compiles usually still OK for CodeQL)"
echo "graphic_2d .o compiled: $(find "$OUT/obj/foundation/graphic/graphic_2d" -name '*.o' 2>/dev/null | wc -l)"

echo "===[5/7] delete graphic_2d .o (force CodeQL re-trace)]"
find "$OUT/obj/foundation/graphic/graphic_2d" -name '*.o' -delete
echo "remaining .o: $(find "$OUT/obj/foundation/graphic/graphic_2d" -name '*.o' 2>/dev/null | wc -l) (expect 0)"

echo "===[6/7] CodeQL DB build (wrapper -j4 + CCACHE_DISABLE=1, import --ram=12288 -j2; ~1h)]"
# NOTE: --overlay-base/--cache-cleanup=overlay omitted (no-op in 2.26.1).
rm -rf "$DB"
nohup "$CQL" database create "$DB" \
  --language=cpp \
  --source-root="$G2D" \
  --working-dir="$OHOS" \
  --command="$H/codeql_build_cmd_overlay.sh" \
  --ram=12288 -j 2 --overwrite \
  > "$LOGDIR/03_codeql_build.log" 2>&1 &
CQL_PID=$!
echo "codeql build PID=$CQL_PID; monitor: tail -f $LOGDIR/03_codeql_build.log"
wait $CQL_PID
grep -E "Successfully created database|TRAP import complete" "$LOGDIR/03_codeql_build.log" | tail -3

echo "===[7/7] verify]"
"$CQL" database print-baseline "$DB" 2>&1 | tail -1
echo "SHA: $(grep -A1 'creationMetadata:' "$DB/codeql-database.yml" | grep sha | awk '{print $2}')"
echo "DONE. DB: $DB"

# === RESCUE PATH (if Step 6 import OOM-stalls: memory pinned at ~48.8 GiB, no progress) ===
# Uncomment / run manually if import hangs:
#   pkill -f "codeql.*graphic_2d_db"; sleep 3
#   rm -rf "$DB/db-cpp"                      # keep extracted trap/
#   "$CQL" database finalize --ram=12288 -j 1 "$DB"   # re-import only, ~25min
