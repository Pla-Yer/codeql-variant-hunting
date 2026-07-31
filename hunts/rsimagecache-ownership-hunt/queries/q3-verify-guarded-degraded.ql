/**
 * Q3 (DEGRADED) — Ownership guard: GUARDED pairs (excluded_with_proof).
 *
 * Complementary to q3-guard-degraded.ql. Finds Q2-variable-access pairs
 * that HAVE an effective ownership guard, and proves the guard DOMINATES
 * the sink's basic block via IRGuards GuardCondition.controls() (the Q3
 * primary proof method, supported per P0 capability matrix).
 *
 * localTaint (used by guard_model.qll effectiveGuard for same-semantic-
 * value binding) is UNSUPPORTED on this DB; here the binding is by
 * variable identity instead. The dominance proof (controls) does NOT use
 * localTaint and is proof-tier (E3).
 *
 * @kind table
 * @id oh/g2d/q3-verify-guarded-degraded
 * @tags security external/cwe/cwe-639
 */
import cpp
import VariantModel
import case_scope_diag
import semmle.code.cpp.controlflow.IRGuards
import semmle.code.cpp.controlflow.ControlFlowGraph

Expr getGuardedValue(FunctionCall guardCall) {
  isExtractPidCall(guardCall) and result = guardCall.getArgument(0)
  or
  isIsValidCallingPidCall(guardCall) and
    exists(FunctionCall inner | inner = guardCall.getArgument(0).(FunctionCall) |
      isExtractPidCall(inner) and result = inner.getArgument(0)
    )
}

predicate sameVariable(Expr a, Expr b) {
  exists(VariableAccess va, VariableAccess vb, Variable v |
    va = a and vb = b and va.getTarget() = v and vb.getTarget() = v
  )
}

/** A GuardCondition that is (or contains) an ownership guard call. */
predicate isOwnershipGuardCondition(GuardCondition gc) {
  exists(FunctionCall fc |
    isOwnershipGuard(fc) and fc = gc.(FunctionCall)
  )
  or
  exists(FunctionCall fc |
    isOwnershipGuard(fc) and gc = fc.getParent+()
  )
}

from FunctionCall source, FunctionCall sink, Function enclosing,
  VariableAccess srcVA, VariableAccess sinkVA, Variable v, File file,
  FunctionCall guardCall, GuardCondition gc, BasicBlock controlledBlock
where
  isReadUint64Call(source) and
  isCacheOperationCall(sink) and
  source.getEnclosingFunction() = enclosing and
  sink.getEnclosingFunction() = enclosing and
  file = source.getLocation().getFile() and
  source.getLocation().getStartLine() < sink.getLocation().getStartLine() and
  sink.getLocation().getStartLine() - source.getLocation().getStartLine() <= 15 and
  srcVA = source.getArgument(0).(VariableAccess) and
  sinkVA = sink.getArgument(0).(VariableAccess) and
  srcVA.getTarget() = v and
  sinkVA.getTarget() = v and
  isOwnershipGuard(guardCall) and
  guardInSameCase(source, guardCall) and
  sameVariable(getGuardedValue(guardCall), sink.getArgument(0)) and
  guardCall.getLocation().getStartLine() <= sink.getLocation().getStartLine() and
  exists(IfStmt ifs | guardCall.getParent+() = ifs.getCondition()) and
  isOwnershipGuardCondition(gc) and
  (gc.(FunctionCall) = guardCall or gc = guardCall.getParent+()) and
  gc.controls(controlledBlock, _) and
  sink.getEnclosingStmt().getBasicBlock() = controlledBlock
select
  file.getBaseName(),
  source.getLocation().getStartLine(),
  v.getName(),
  sink.getLocation().getStartLine(),
  sink.getTarget().getName(),
  "E3-guarded-IRGuards-controls"
