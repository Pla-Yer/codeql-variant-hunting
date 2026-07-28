/**
 * Q5d — Alternative cast shapes.
 *
 * Finds dereferences using cast types other than reinterpret_cast
 * (e.g., static_cast, C-style cast) on raw buffer data. These are
 * variant shapes not covered by the reinterpret_cast sink model.
 *
 * @kind table
 * @id rbd/q5d-alternative-cast-shapes
 */
import cpp
import VariantModel

from Cast castExpr, PointerDereferenceExpr deref,
  FunctionCall source, Function enclosing
where
  isRawReadFunction(source.getTarget()) and
  source.getEnclosingFunction() = enclosing and
  // Find C-style cast or static_cast (not reinterpret_cast)
  not castExpr instanceof ReinterpretCast and
  deref.getOperand() = castExpr and
  deref.getEnclosingFunction() = enclosing and
  source.getLocation().getStartLine() < deref.getLocation().getStartLine()
select
  castExpr.getLocation().getFile().getBaseName(),
  source.getLocation().getStartLine(),
  deref.getLocation().getStartLine(),
  castExpr.toString(),
  "ALT-CAST: " + castExpr.toString() + " - non-reinterpret cast on raw buffer"
