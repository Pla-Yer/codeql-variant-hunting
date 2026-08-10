#!/bin/bash
# kill_build.sh — kill a running codeql build + ninja + extractors.
# Patterns live in this FILE (not in any interactive shell argv) so that
# pgrep -f does not match the killing process itself (which is what makes a
# naive `pkill -f 'ninja -C.*graphic_2d'` kill your own terminal).
for pat in 'codeql/codeql database' 'rebuild_helpers/codeql_build_cmd.sh' 'codeql_build_cmd.sh' '/codeql/cpp/tools/linux64/extractor'; do
  for p in $(pgrep -f "$pat"); do kill -9 "$p" 2>/dev/null; done
done
for p in $(pgrep -x ninja); do kill -9 "$p" 2>/dev/null; done
sleep 2
echo "ninja remaining:      $(pgrep -x ninja | wc -l)"
echo "extractor remaining:  $(pgrep -f '/codeql/cpp/tools/linux64/extractor' | wc -l)"
echo "codeql remaining:     $(pgrep -f 'codeql/codeql database' | wc -l)"
