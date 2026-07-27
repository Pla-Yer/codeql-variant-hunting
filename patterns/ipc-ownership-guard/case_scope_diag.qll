/**
 * OpenHarmony IPC switch-case scope.
 *
 * Models case-block scope within a giant OnRemoteRequest switch statement.
 * Two calls are "in the same case block" if they share the same innermost
 * SwitchCase. This replaces line-proximity heuristics with AST-based scope.
 *
 * Verified: compiles against cpp-all 12.0.0
 */

import cpp

/** Gets the innermost SwitchCase enclosing a statement (transitive). */
SwitchCase getEnclosingCase(Stmt s) {
  result.(SwitchCase) = s.getEnclosingStmt+()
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
