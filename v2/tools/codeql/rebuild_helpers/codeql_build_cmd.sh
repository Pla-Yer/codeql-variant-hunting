#!/bin/bash
# codeql_build_cmd.sh — wrapper used as `codeql database create --command=...`.
#
# Runs the graphic_2d part build with BOUNDED parallelism (-j8: each heavy
# render_service TU + CodeQL extractor can reach ~7GiB; higher -j risks
# cgroup OOM-kill which drops that TU from the DB) and keep-going (-k0 so a
# few non-essential link failures don't abort the build). Exits 0 so CodeQL
# finalizes the DB from whatever TUs compiled (link failures don't lose .o).
#
# IMPORTANT: ninja must be invoked DIRECTLY (not via build.sh), because
# build.sh re-runs `gn gen` which regenerates toolchain.ninja and reintroduces
# the duplicate-rule conflicts that dedup_ninja.pl removed.
set -u
OHOS=/srv/workspace/openharmony_master_default_20260714175922_huawei_308e1c0d6/code
NINJA="$OHOS/prebuilts/build-tools/linux-x86/bin/ninja"
OUT="$OHOS/out/rk3568"
"$NINJA" -C "$OUT" -j8 -k0 graphic_2d
exit 0
