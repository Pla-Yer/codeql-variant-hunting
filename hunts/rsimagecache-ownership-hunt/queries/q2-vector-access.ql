/**
 * Q2-vec — Variable-access flow for the ReadUInt64Vector -> AvcodecVideoStop
 * pairs (the vector-source alternative shape flagged by Q5c, outside the
 * ReadUint64 source model of q2-variable-access.ql). Establishes E2
 * (bounded, variable-access) for the AvcodecVideoStop candidates.
 *
 * Source: data.ReadUInt64Vector(&uniqueIdList) — writes a std::vector by
 * reference (address-of argument). Sink: AvcodecVideoStop(uniqueIdList, ...).
 * Same-variable binding strips the address-of UnaryOp on the source side.
 *
 * @kind table
 * @id oh/g2d/q2-vector-access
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
  // source arg is &(uniqueIdList) — reach the operand VariableAccess via
  // Operation.getAnOperand() (address-of is a unary Operation). Fallback:
  // direct VariableAccess (if the API takes the vector by value).
  (
    srcVA = source.getArgument(0).(Operation).getAnOperand().(VariableAccess)
    or srcVA = source.getArgument(0).(VariableAccess)
  ) and
  sinkVA = sink.getArgument(0).(VariableAccess) and
  srcVA.getTarget() = v and
  sinkVA.getTarget() = v
select
  file.getBaseName(),
  source.getLocation().getStartLine(),
  v.getName(),
  sink.getLocation().getStartLine(),
  sink.getTarget().getName(),
  "E2-variable-access-vector"
