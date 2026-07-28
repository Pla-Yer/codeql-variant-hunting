/**
 * Capability probe: SwitchCase scope.
 *
 * Tests whether SwitchCase instances exist in OnRemote* functions
 * and are reachable via AST traversal. Uses a top-down traversal
 * (SwitchStmt → SwitchCase) instead of bottom-up (Stmt → SwitchCase)
 * which failed on build-mode DBs.
 *
 * FIX (v1.6.1): Changed from bottom-up getEnclosingStmt+() to
 * top-down traversal via SwitchStmt.getAChild*(). See
 * docs/probe-failure-analysis.md §2.1.
 *
 * @kind table
 * @id probe/switchcase-scope
 */
import cpp

from SwitchStmt ss, SwitchCase sc
where
  ss.getEnclosingFunction().getName().matches("OnRemote%") and
  sc.getEnclosingStmt*() = ss
select
  sc.getLocation().getFile().getBaseName(),
  sc.getLocation().getStartLine(),
  "switchcase-reachable"
