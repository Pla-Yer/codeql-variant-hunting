/**
 * Q5a — Unclassified dereferences.
 *
 * Finds raw-byte reads flowing to dereferences that are NOT
 * reinterpret_cast-based (e.g., direct pointer dereference, array
 * indexing). These may be missed sinks.
 *
 * @kind table
 * @id rbd/q5a-unclassified-dereferences
 */
import cpp
import VariantModel

from FunctionCall source, PointerDereferenceExpr derefExpr,
  Function enclosing, File file
where
  isRawReadFunction(source.getTarget()) and
  source.getEnclosingFunction() = enclosing and
  file = source.getLocation().getFile() and
  // Find a dereference expression in the same function
  derefExpr.getEnclosingFunction() = enclosing and
  source.getLocation().getStartLine() < derefExpr.getLocation().getStartLine() and
  // NOT a reinterpret_cast dereference (not in the sink model)
  not exists(ReinterpretCast c | isDereferencedReinterpretCast(c, derefExpr))
select
  file.getBaseName(),
  source.getLocation().getStartLine(),
  derefExpr.getLocation().getStartLine(),
  derefExpr.toString(),
  "UNCLASSIFIED: dereference not via reinterpret_cast"
