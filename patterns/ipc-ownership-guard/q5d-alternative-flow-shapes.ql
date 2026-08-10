/**
 * Q5d — Alternative flow shapes.
 *
 * Finds ReadUint64 -> sink pairs where the connection is NOT a direct
 * variable (i.e., via field access, cast, or alias). These shapes
 * would be missed by variable-access Q2 fallback.
 *
 * @kind table
 * @id oh/g2d/q5d-alternative-flow-shapes
 */
import cpp
import VariantModel

from FunctionCall source, FunctionCall sink, Function enclosing, File file,
  VariableAccess srcVA
where
  isReadUint64Call(source) and
  isCacheOperationCall(sink) and
  source.getEnclosingFunction() = enclosing and
  sink.getEnclosingFunction() = enclosing and
  file = source.getLocation().getFile() and
  source.getLocation().getStartLine() < sink.getLocation().getStartLine() and
  sink.getLocation().getStartLine() - source.getLocation().getStartLine() <= 15 and
  // The source's first argument IS a VariableAccess (we know the source)
  srcVA = source.getArgument(0).(VariableAccess) and
  // The sink's first argument is NOT a simple VariableAccess
  // (it's a FieldAccess, cast, or other complex expression)
  not exists(VariableAccess sva |
    sva = sink.getArgument(0).(VariableAccess))
select
  file.getBaseName(),
  source.getLocation().getStartLine(),
  source.getArgument(0).toString(),
  sink.getLocation().getStartLine(),
  sink.getTarget().getName(),
  sink.getArgument(0).toString(),
  "ALT-FLOW: " + sink.getTarget().getName() + "(" + sink.getArgument(0).toString() + ") — non-variable sink arg"
