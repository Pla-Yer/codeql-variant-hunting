#!/bin/bash
# codeql_build_cmd_overlay.sh — wrapper for building the OVERLAY BASE DB.
#
# Same as codeql_build_cmd.sh but -j6 (lowered from -j8) for BASE completeness:
# the overlay base will be reused for many future overlays, so we prefer losing
# zero TUs over speed. -j6 keeps peak per-TU memory (clang+extractor ~7GiB on
# heavy render_service TUs) comfortably under the 48.8GiB cgroup limit even with
# the current higher baseline.
#
# Still: direct ninja (NOT build.sh — build.sh re-runs gn gen and reintroduces
# the duplicate-rule conflicts dedup_ninja.pl removed). Exits 0 so CodeQL
# finalizes from whatever TUs compiled (link failures don't lose .o).
set -u
OHOS=/srv/workspace/openharmony_master_default_20260714175922_huawei_308e1c0d6/code
NINJA="$OHOS/prebuilts/build-tools/linux-x86/bin/ninja"
OUT="$OHOS/out/rk3568"
# Disable ccache so ninja RE-COMPILES graphic_2d's TUs (CodeQL must trace a real
# compiler invocation; a ccache hit short-circuits without spawning clang and
# CodeQL extracts nothing -> empty DB). CCACHE_DISABLE makes ccache just exec
# the real compiler, so CodeQL still traces it. build.sh enables ccache by
# default (ohos_build_enable_ccache=true), so this guard is mandatory here.
export CCACHE_DISABLE=1
"$NINJA" -C "$OUT" -j4 -k0 graphic_2d
exit 0
