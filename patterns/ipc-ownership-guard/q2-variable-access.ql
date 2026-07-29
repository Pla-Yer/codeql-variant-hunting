/**
 * Q2 — Variable-access fallback (DEGRADED Q2, IPC ownership-guard variant).
 *
 * This is the decision-tree LAST resort when localTaint (q2-local-taint.ql)
 * times out on giant OnRemoteRequest switch functions. It does NOT prove
 * data flow — it shows that the same Variable is used as the ReadUint64
 * reference output and the cache-operation argument, within the same
 * function. Classification max = static_candidate (NOT high_confidence).
 *
 * Honestly named "variable-access" (NOT "local-taint") because it does not
 * invoke TaintTracking::localTaint. The line-distance check (<= 15) is a
 * scoping heuristic to avoid cross-case false positives in switch bodies,
 * not a flow proof.
 *
 * [src: skill decision tree localFlow -> localTaint -> variable-access;
 *   recipe §3 per-pair scoping for giant switch functions]
 *
 * @kind table
 * @id oh/g2d/q2-variable-access
 */
import cpp
import VariantModel

from FunctionCall source, FunctionCall sink, VariableAccess srcVA,
  VariableAccess sinkVA, Variable v, Function enclosing, File file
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
  sinkVA.getTarget() = v
select
  file.getBaseName(),
  source.getLocation().getStartLine(),
  v.getName(),
  sink.getLocation().getStartLine(),
  sink.getTarget().getName(),
  "E2-variable-access"
