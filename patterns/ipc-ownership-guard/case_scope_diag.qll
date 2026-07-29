/**
 * OpenHarmony IPC switch-case scope.
 *
 * Models case-block scope within a giant OnRemoteRequest switch statement.
 * Two calls are "in the same case block" if they share the same SwitchCase.
 *
 * CORRECTED: the previous version used `result.(SwitchCase) =
 * s.getEnclosingStmt+()` — this returns 0 on ALL DBs because
 * `Stmt.getEnclosingStmt()` is a self-loop (only Initializer overrides it) and
 * SwitchCase is a "sibling label" (case-body BlockStmt's parent is the
 * switch-body, bypassing SwitchCase). The "Verified: compiles" comment was
 * misleading — compile ≠ runtime correctness.
 *
 * Correct traversal is top-down via the case:
 *   SwitchStmt.getASwitchCase() -> SwitchCase; SwitchCase.getAStmt+() -> Stmt
 * See references/codeql-compat/2.26.1-cpp-all-12.0.0/smoke_switchcase_getastmt.ql
 * and docs/codeql-biopsy-experiment-plan.md E8 (rosen 12 / build 749 results).
 *
 * Verified: rosen none DB — sameCaseBlock produces 2423 matches (was 0 before fix);
 *   toy 正负语义 test: 5 same-case pairs, 0 cross-case (aa-bb match, aa-cc/bb-cc empty).
 * NOTE: assumes a FLAT OnRemoteRequest switch with UNWRAPPED case bodies
 *   (calls directly under `case X:`, not `case X: { ... }`) — the IPC stub shape.
 *   `{}`-wrapped case bodies need block-traversal added (returns 0 for wrapped
 *   bodies because SwitchCase is a sibling label, not a parent in the AST chain).
 *   For nested switches refine to innermost case if needed.
 */
import cpp

/** Gets the SwitchCase whose body (transitive) contains statement s.
 *  For a flat OnRemoteRequest switch this is the innermost case. */
SwitchCase getEnclosingCase(Stmt s) {
  exists(SwitchStmt ss |
    result = ss.getASwitchCase() and
    s = result.getAStmt+()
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
