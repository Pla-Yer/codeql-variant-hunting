/**
 * Q1-sibling — Source/sink co-occurrence driven by the MATERIALIZED
 * SiblingModel (isSiblingSourceCall/isSiblingSinkCall), NOT VariantModel's
 * name lists. Tests whether the S1 sibling-discovery pipeline, when actually
 * wired into Q1, finds a different/broader candidate set than the
 * VariantModel ReadUint64/22-sink-name approach.
 *
 * @kind table
 * @id oh/g2d/q1-cooccurrence-sibling
 */
import cpp
import SiblingModel

from FunctionCall source, FunctionCall sink, Function enclosing, File file
where
  isSiblingSourceCall(source) and
  isSiblingSinkCall(sink) and
  source.getEnclosingFunction() = enclosing and
  sink.getEnclosingFunction() = enclosing and
  file = source.getLocation().getFile()
select
  file.getBaseName(),
  source.getLocation().getStartLine(),
  source.getTarget().getName(),
  sink.getLocation().getStartLine(),
  sink.getTarget().getName(),
  sink.getArgument(0).toString(),
  "cooccurrence-sibling"
