// references/sibling-discovery/scope_path_format_probe.ql
// L0 P0 probe: assert raw File.getRelativePath() format. NO profile imports.
// Emits every file's raw relative path. The Python runner asserts:
//   non-empty, no leading '/', at least one path matches a configured include.
import cpp

from File f
where exists(f.getRelativePath())
select f.getRelativePath()
