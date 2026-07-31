/**
 * Q3 (DEGRADED) — Ownership guard: UNGUARDED pairs.
 *
 * localTaint is UNSUPPORTED on this DB's giant OnRemoteRequest function
 * (P0 capability probe probe_localtaint_seed: timeout at 300s). The
 * full q3-guard.ql / q3-verify-guarded.ql pair source→sink and bind the
 * guard's checked value via TaintTracking::localTaint, which times out.
 *
 * This degraded query pairs source→sink by VARIABLE IDENTITY (same
 * Variable as ReadUint64 reference-output and cache-op argument, same
 * function, source before sink within 15 lines — identical scoping to
 * q2-variable-access.ql so every Q2-proven pair is in scope here). The
 * same-semantic-value guard binding is likewise replaced by variable
 * identity. The guard must be an ExtractPid/IsValidCallingPid call that
 * sits in the CONDITION of an IfStmt in the SAME case block as the
 * source (refines ownership_guard.qll which would otherwise match a
 * non-guard ExtractPid used for logging/GetBundleName).
 *
 * The UNGUARDED determination (NOT exists such a guard) does NOT require
 * localTaint: if no ownership guard exists in the case block, none can
 * be effective. Guarded pairs are reported by q3-verify-guarded-degraded.
 *
 * Method: IRGuards-family guard ABSENCE proof (no guard present) +
 * variable-identity binding (localTaint unavailable). Per budget-protocol
 * degradation ladder; recorded as fallback in stage-Q3.yaml.
 * Classification cap: E2=variable-access(bounded) → static_candidate.
 *
 * @kind table
 * @id oh/g2d/q3-guard-degraded
 * @tags security external/cwe/cwe-639
 */
import cpp
import VariantModel
import case_scope_diag

/** Gets the guarded value — first arg to ExtractPid, or ExtractPid's arg
 *  when wrapped in IsValidCallingPid(ExtractPid(x), callingPid). */
Expr getGuardedValue(FunctionCall guardCall) {
  isExtractPidCall(guardCall) and result = guardCall.getArgument(0)
  or
  isIsValidCallingPidCall(guardCall) and
    exists(FunctionCall inner | inner = guardCall.getArgument(0).(FunctionCall) |
      isExtractPidCall(inner) and result = inner.getArgument(0)
    )
}

/** Two expressions reference the same Variable (degraded sameSemanticValue,
 *  replacing localTaint which is unsupported on this DB). */
predicate sameVariable(Expr a, Expr b) {
  exists(VariableAccess va, VariableAccess vb, Variable v |
    va = a and vb = b and va.getTarget() = v and vb.getTarget() = v
  )
}

/** An ownership guard (ExtractPid/IsValidCallingPid) that:
 *  - is in the same case block as the source, after the source,
 *  - checks the same Variable as the sink argument,
 *  - sits inside the condition of an IfStmt (the guard shape; excludes
 *    ExtractPid calls used only for logging / GetBundleName). */
predicate effectiveOwnershipGuard(FunctionCall sourceCall, FunctionCall sinkCall, FunctionCall guardCall) {
  isOwnershipGuard(guardCall) and
  guardInSameCase(sourceCall, guardCall) and
  sameVariable(getGuardedValue(guardCall), sinkCall.getArgument(0)) and
  guardCall.getLocation().getStartLine() <= sinkCall.getLocation().getStartLine() and
  // guard call is within an IfStmt condition (the blocking-guard shape)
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
  not exists(FunctionCall guardCall | effectiveOwnershipGuard(source, sink, guardCall))
select
  file.getBaseName(),
  source.getLocation().getStartLine(),
  v.getName(),
  sink.getLocation().getStartLine(),
  sink.getTarget().getName(),
  "E3-unguarded-degraded"
