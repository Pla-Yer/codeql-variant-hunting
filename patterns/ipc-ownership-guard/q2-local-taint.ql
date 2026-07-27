/**
 * Q2 — Local flow proof (variable-access fallback for large functions).
 * Uses variable-access tracing when localTaint times out on giant
 * OnRemoteRequest functions.
 * @kind table
 * @id oh/g2d/q2-local-taint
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
  v.getName(),
  "E2-variable-access"
