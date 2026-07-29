/**
 * Smoke query: SwitchStmt.getASwitchCase / SwitchCase.getAStmt+ — the CORRECT
 * way to traverse switch-case scope (statements under a case).
 *
 * Do NOT use Stmt.getEnclosingStmt+() to reach SwitchCase: getEnclosingStmt()
 * is a self-loop on the base Stmt class (only Initializer overrides it), and
 * SwitchCase is a "sibling label" (the case-body BlockStmt's parent is the
 * switch-body BlockStmt, bypassing the SwitchCase node). The prescription
 * `sc.getEnclosingStmt*() = ss` returns 0 on ALL DBs.
 *
 * Correct traversal (top-down via the case):
 *   sc = ss.getASwitchCase()      // a case of this switch
 *   s  = sc.getAStmt+()           // a statement under this case (transitive)
 *   fc.getEnclosingStmt() = sc.getAStmt+()   // a call inside this case
 *
 * Source: biopsy E8 v2 working query — verified rosen none DB = 12 results,
 *   build DB = 749 results (vs 0 for the getEnclosingStmt* prescription).
 *
 * Verified: codeql query compile --check-only PASSED on cpp-all 12.0.0.
 */
import cpp

from SwitchStmt ss, SwitchCase sc, Stmt s
where
  sc = ss.getASwitchCase() and
  s = sc.getAStmt+()
select sc.getLocation().getStartLine(), s.getLocation().getStartLine(),
  "getAStmt: statement under switch case"
