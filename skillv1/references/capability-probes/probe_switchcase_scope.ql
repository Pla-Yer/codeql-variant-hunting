/**
 * Capability probe: SwitchCase scope.
 *
 * Tests whether getEnclosingStmt+() can traverse from a statement
 * inside a switch case to the enclosing SwitchCase. If this returns
 * 0 results on the target DB, sameCaseBlock-based guard scoping is
 * unsupported and Q3 must fall back to IRGuards or line-proximity.
 *
 * @kind table
 * @id probe/switchcase-scope
 */
import cpp

from SwitchCase sc, Stmt s
where
  sc.getEnclosingFunction().getName().matches("OnRemote%") and
  s.getEnclosingStmt+() = sc
select
  sc.getLocation().getFile().getBaseName(),
  sc.getLocation().getStartLine(),
  "switchcase-reachable"
