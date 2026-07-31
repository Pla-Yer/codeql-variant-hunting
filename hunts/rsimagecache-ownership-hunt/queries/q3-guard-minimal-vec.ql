/**
 * Q3-vec (DEGRADED) — guard-absence for ReadUInt64Vector -> AvcodecVideoStop.
 * Same guard-ABSENCE logic as q3-guard-minimal.ql but for the vector source
 * (ReadUInt64Vector) flagged by Q5c. A pair is UNGUARDED if NO
 * ExtractPid/IsValidCallingPid call exists in (source, sink] same function.
 * @kind table
 * @id oh/g2d/q3-guard-minimal-vec
 * @tags security external/cwe/cwe-639
 */
import cpp
import VariantModel

from FunctionCall source, FunctionCall sink, Function enclosing,
  VariableAccess srcVA, VariableAccess sinkVA, Variable v, File file
where
  source.getTarget().getName() = "ReadUInt64Vector" and
  isCacheOperationCall(sink) and
  source.getEnclosingFunction() = enclosing and
  sink.getEnclosingFunction() = enclosing and
  file = source.getLocation().getFile() and
  source.getLocation().getStartLine() < sink.getLocation().getStartLine() and
  sink.getLocation().getStartLine() - source.getLocation().getStartLine() <= 15 and
  (
    srcVA = source.getArgument(0).(Operation).getAnOperand().(VariableAccess)
    or srcVA = source.getArgument(0).(VariableAccess)
  ) and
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
  "E3-unguarded-minimal-vec"
