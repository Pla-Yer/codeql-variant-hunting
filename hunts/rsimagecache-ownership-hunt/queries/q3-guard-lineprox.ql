/**
 * Q3 (DEGRADED, line-proximity) — Ownership guard: UNGUARDED pairs.
 *
 * localTaint UNSUPPORTED on this DB's giant OnRemoteRequest (P0 timeout).
 * The AST sameCaseBlock variant (q3-guard-degraded.ql) ALSO timed out:
 * getEnclosingCase traversal over a ~1989-line switch is too expensive.
 *
 * This leaner variant uses LINE-PROXIMITY guard detection: a pair is
 * UNGUARDED if there is NO ownership guard call (ExtractPid /
 * IsValidCallingPid) inside an IfStmt condition, in the same function,
 * whose line is strictly between the source ReadUint64 and the sink
 * (source < guard <= sink). No case-scope traversal — O(pairs * guards)
 * in a tight line window.
 *
 * Method cap: line_proximity heuristic → max static_candidate. E2
 * (variable_access, bounded) ALSO caps at static_candidate, so the
 * realized class is static_candidate regardless. This is the honest
 * result of localTaint + sameCaseBlock both being unavailable.
 *
 * @kind table
 * @id oh/g2d/q3-guard-lineprox
 * @tags security external/cwe/cwe-639
 */
import cpp
import VariantModel

predicate sameVariable(Expr a, Expr b) {
  exists(VariableAccess va, VariableAccess vb, Variable v |
    va = a and vb = b and va.getTarget() = v and vb.getTarget() = v
  )
}

Expr getGuardedValue(FunctionCall guardCall) {
  isExtractPidCall(guardCall) and result = guardCall.getArgument(0)
  or
  isIsValidCallingPidCall(guardCall) and
    exists(FunctionCall inner | inner = guardCall.getArgument(0).(FunctionCall) |
      isExtractPidCall(inner) and result = inner.getArgument(0)
    )
}

/** An ownership guard call (in an IfStmt condition) whose line is between
 *  source and sink, checking the same Variable as the sink argument. */
predicate ownershipGuardBetween(FunctionCall sourceCall, FunctionCall sinkCall, FunctionCall guardCall) {
  isOwnershipGuard(guardCall) and
  guardCall.getEnclosingFunction() = sourceCall.getEnclosingFunction() and
  sourceCall.getLocation().getStartLine() < guardCall.getLocation().getStartLine() and
  guardCall.getLocation().getStartLine() <= sinkCall.getLocation().getStartLine() and
  sameVariable(getGuardedValue(guardCall), sinkCall.getArgument(0)) and
  exists(IfStmt ifs | guardCall.getParent+() = ifs.getCondition())
}

from FunctionCall source, FunctionCall sink, Function enclosing,
  VariableAccess srcVA, VariableAccess sinkVA, Variable v, File file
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
  not exists(FunctionCall guardCall | ownershipGuardBetween(source, sink, guardCall))
select
  file.getBaseName(),
  source.getLocation().getStartLine(),
  v.getName(),
  sink.getLocation().getStartLine(),
  sink.getTarget().getName(),
  "E3-unguarded-lineprox"
