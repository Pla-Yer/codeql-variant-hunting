/**
 * Q3 (MINIMAL probe) — isolate the guard-detection cost.
 * Q2 pairs + NOT exists ANY ownership guard call in the line window
 * (source < guard <= sink), same function. No if-condition, no
 * variable-identity binding. Diagnostic to locate the timeout source.
 * @kind table
 * @id oh/g2d/q3-guard-minimal-probe
 */
import cpp
import VariantModel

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
  not exists(FunctionCall g |
    isOwnershipGuard(g) and
    g.getEnclosingFunction() = enclosing and
    source.getLocation().getStartLine() < g.getLocation().getStartLine() and
    g.getLocation().getStartLine() <= sink.getLocation().getStartLine()
  )
select
  file.getBaseName(),
  source.getLocation().getStartLine(),
  v.getName(),
  sink.getLocation().getStartLine(),
  sink.getTarget().getName(),
  "E3-unguarded-minimal"
