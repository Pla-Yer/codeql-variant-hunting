/**
 * OpenHarmony IPC switch-case scope.
 *
 * Models case-block scope within a giant OnRemoteRequest switch statement.
 * Two calls are "in the same case block" if they share the same SwitchCase.
 *
 * Two traversal strategies:
 *   1. AST top-down (SwitchCase.getAStmt+): works for UNWRAPPED case bodies
 *      (`case X: fc();`). Verified: returns statements on none-mode/build DBs
 *      (see references/codeql-compat/.../smoke_switchcase_getastmt.ql).
 *   2. Nearest-preceding case label: the SwitchCase whose source line is the
 *      greatest line ≤ the statement's line, in the same switch. This handles
 *      `{}`-wrapped case bodies (`case X: { fc(); }`) where the body BlockStmt
 *      is a SIBLING of the case label under the switch body — so
 *      `SwitchCase.getAStmt+()` returns 0 (it cannot descend into the sibling
 *      block). The nearest-preceding-case model reaches those statements.
 *
 * Do NOT use `Stmt.getEnclosingStmt+()` to reach a SwitchCase: it is a
 * self-loop on the base Stmt class and returns 0 on ALL DBs.
 *
 * NOTE: case_scope_diag is DIAGNOSTIC ONLY. The Q3 guard PROOF uses IRGuards
 * (guard_model.qll effectiveGuard), which is unaffected by wrapped case bodies.
 * Use sameCaseBlock only for the ownership_guard.qll diagnostic sameCaseBlock
 * path, never as a guard proof substitute.
 *
 * Assumes a FLAT OnRemoteRequest switch (the IPC stub shape). For nested
 * switches refine to the innermost case.
 */
import cpp

/** Gets the SwitchCase whose body (transitive) contains statement s.
 *  Tries AST traversal first (unwrapped bodies), then nearest-preceding
 *  case label (handles {}-wrapped bodies where AST traversal returns 0). */
SwitchCase getEnclosingCase(Stmt s) {
  // 1. AST top-down: s is transitively a statement of this case (unwrapped bodies).
  exists(SwitchStmt ss |
    result = ss.getASwitchCase() and
    s = result.getAStmt+()
  )
  or
  // 2. Nearest-preceding case label in the same switch + file + function:
  //    handles {}-wrapped bodies (`case X: { ... }`) that AST traversal misses.
  exists(SwitchStmt ss |
    result = ss.getASwitchCase() and
    s.getEnclosingFunction() = ss.getEnclosingFunction() and
    s.getLocation().getFile() = ss.getLocation().getFile() and
    result.getLocation().getStartLine() <= s.getLocation().getStartLine() and
    // result is the NEAREST preceding case: no other case label sits between
    // result and s in the same switch.
    not exists(SwitchCase mid |
      mid = ss.getASwitchCase() and
      mid.getLocation().getStartLine() > result.getLocation().getStartLine() and
      mid.getLocation().getStartLine() <= s.getLocation().getStartLine()
    )
  )
}

/** Holds if two function calls are in the same IPC case block. */
predicate sameCaseBlock(FunctionCall a, FunctionCall b) {
  getEnclosingCase(a.getEnclosingStmt()) = getEnclosingCase(b.getEnclosingStmt())
}

/** Holds if a guard call is in the same case block as a source call,
 *  and the guard appears AFTER the source. */
predicate guardInSameCase(FunctionCall sourceCall, FunctionCall guardCall) {
  sameCaseBlock(sourceCall, guardCall) and
  sourceCall.getLocation().getStartLine() < guardCall.getLocation().getStartLine()
}
