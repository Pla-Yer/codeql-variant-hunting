/**
 * Capability probe: SwitchCase scope.
 *
 * Tests whether SwitchCase instances in OnRemote* functions are reachable AND
 * can enumerate their statements, via the CORRECT top-down traversal:
 *   sc = ss.getASwitchCase()   (case of this switch)
 *   s  = sc.getAStmt+()        (a statement under this case, transitive)
 *
 * Do NOT use `sc.getEnclosingStmt*() = ss` — getEnclosingStmt() is a self-loop
 * on the base Stmt class and returns 0 on ALL DBs (see
 * references/codeql-compat/.../smoke_switchcase_getastmt.ql).
 *
 * A 0 result here is now HONEST: it means the stub's case bodies are
 * `{}`-wrapped (`case X: { ... }`) and `SwitchCase.getAStmt+()` does not
 * descend into the wrapping BlockStmt — a real limitation for that stub
 * shape, not a broken-traversal artifact. case_scope_diag.qll has a
 * block-wrapped fallback for this case.
 *
 * @kind table
 * @id probe/switchcase-scope
 */
import cpp

from SwitchStmt ss, SwitchCase sc, Stmt s
where
  ss.getEnclosingFunction().getName().matches("OnRemote%") and
  sc = ss.getASwitchCase() and
  s = sc.getAStmt+()
select
  sc.getLocation().getFile().getBaseName(),
  sc.getLocation().getStartLine(),
  s.getLocation().getStartLine(),
  "switchcase-stmt-reachable"
