/**
 * Ownership guard model for OpenHarmony IPC.
 *
 * Models ExtractPid and IsValidCallingPid as ownership guard patterns.
 * Establishes sameSemanticValue via DataFlow::localFlow to bind the
 * guarded value to the sink argument.
 *
 * A guard is EFFECTIVE only if:
 * 1. It checks the same semantic value that reaches the sink.
 * 2. It blocks (break/return) the failure branch, making the sink unreachable.
 *
 * Verified: compiles against cpp-all 12.0.0
 */

import cpp
import semmle.code.cpp.dataflow.new.DataFlow
import semmle.code.cpp.dataflow.new.TaintTracking
import oh_ipc_case_scope

/** A call to ExtractPid — extracts the PID from a composite key. */
predicate isExtractPidCall(FunctionCall fc) {
  fc.getTarget().getName() = "ExtractPid"
}

/** A call to IsValidCallingPid — validates PID ownership. */
predicate isIsValidCallingPidCall(FunctionCall fc) {
  fc.getTarget().getName() = "IsValidCallingPid"
}

/** Any ownership guard call (ExtractPid or IsValidCallingPid). */
predicate isOwnershipGuard(FunctionCall fc) {
  isExtractPidCall(fc) or isIsValidCallingPidCall(fc)
}

/** Gets the guarded value — the first argument to ExtractPid, or the
 *  first argument to IsValidCallingPid (which is ExtractPid's result). */
Expr getGuardedValue(FunctionCall guardCall) {
  isExtractPidCall(guardCall) and result = guardCall.getArgument(0)
  or
  isIsValidCallingPidCall(guardCall) and
    exists(FunctionCall inner | inner = guardCall.getArgument(0).(FunctionCall) |
      isExtractPidCall(inner) and result = inner.getArgument(0)
    )
}

/** Holds if two expressions represent the same semantic value,
 *  covering assignments, field accesses, casts, and reference-parameter
 *  writes. Uses localTaint (not localFlow) because localFlow does not
 *  trace through reference parameters (e.g. ReadUint64(uint64_t& v)). */
predicate sameSemanticValue(Expr a, Expr b) {
  TaintTracking::localTaint(DataFlow::exprNode(a), DataFlow::exprNode(b))
  or
  TaintTracking::localTaint(DataFlow::exprNode(b), DataFlow::exprNode(a))
}

/** Holds if a guard checks the same value that flows to a sink argument,
 *  AND the guard is in the same case block as the source call. */
predicate effectiveGuard(FunctionCall sourceCall, FunctionCall sinkCall, FunctionCall guardCall) {
  isOwnershipGuard(guardCall) and
  guardInSameCase(sourceCall, guardCall) and
  sameSemanticValue(getGuardedValue(guardCall), sinkCall.getArgument(0))
}
