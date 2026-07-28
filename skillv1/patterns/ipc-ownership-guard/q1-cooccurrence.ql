/**
 * Q1 — Source/sink co-occurrence in the same IPC stub function.
 * CO-occurrence evidence (E1); does NOT claim flow.
 * @kind table
 * @id oh/g2d/q1-cooccurrence
 */
import cpp
import VariantModel

from FunctionCall source, FunctionCall sink, Function enclosing, File file
where
  isReadUint64Call(source) and
  isCacheOperationCall(sink) and
  source.getEnclosingFunction() = enclosing and
  sink.getEnclosingFunction() = enclosing and
  file = source.getLocation().getFile()
select
  file.getBaseName(),
  source.getLocation().getStartLine(),
  source.getArgument(0).toString(),
  sink.getLocation().getStartLine(),
  sink.getTarget().getName(),
  sink.getArgument(0).toString(),
  "cooccurrence"
