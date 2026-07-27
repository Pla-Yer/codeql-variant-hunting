/**
 * @name q3-guard-test
 * @description Q3 guard effectiveness test (simplified AST-based)
 * @kind problem
 * @id test/q3-guard
 * @problem.severity warning
 *
 * NOTE: This test uses simplified AST variable matching, not the full
 * IRGuards + dominance approach. It tests the case-scope + variable-binding
 * logic. The full Q3 template (q3-ownership-guard.ql) uses ownership_guard.qll
 * which includes sameSemanticValue (via localTaint) and oh_ipc_case_scope.
 * A future IRGuards-based test should verify blocking/non-blocking dominance.
 */
import cpp

predicate isReadUint64Call(FunctionCall fc) {
  fc.getTarget().getName() = "ReadUint64"
}

predicate isSinkCall(FunctionCall fc) {
  fc.getTarget().getName() = "ReleaseDrawingImageCache"
}

predicate isGuardCall(FunctionCall fc) {
  fc.getTarget().getName() = "ExtractPid" or
  fc.getTarget().getName() = "IsValidCallingPid"
}

/** Checks if a guard in the same case block checks the same variable
 *  as the sink argument. This is a simplified Q3 test — full Q3 uses
 *  IRGuards for dominance, but this tests the case-scope + variable-binding
 *  logic. */
predicate hasEffectiveGuard(FunctionCall readCall, FunctionCall sinkCall) {
  exists(FunctionCall guardCall |
    isGuardCall(guardCall) and
    guardCall.getEnclosingFunction() = readCall.getEnclosingFunction() and
    guardCall.getLocation().getStartLine() > readCall.getLocation().getStartLine() and
    guardCall.getLocation().getStartLine() < sinkCall.getLocation().getStartLine() + 100 and
    // Check that guard's argument is the same variable as sink's argument
    guardCall.getArgument(0).getAChild*().(VariableAccess).getTarget() =
      sinkCall.getArgument(0).(VariableAccess).getTarget()
  )
}

from FunctionCall readCall, FunctionCall sinkCall
where
  isReadUint64Call(readCall) and
  isSinkCall(sinkCall) and
  readCall.getEnclosingFunction() = sinkCall.getEnclosingFunction() and
  not hasEffectiveGuard(readCall, sinkCall)
select readCall, "Q3: no effective guard at line " + readCall.getLocation().getStartLine().toString()
