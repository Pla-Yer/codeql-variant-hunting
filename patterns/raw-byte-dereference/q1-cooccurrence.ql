/**
 * Q1 exploratory inventory: a configured raw-read call and a dereferenced
 * reinterpret_cast occur in the same function.
 *
 * This is co-occurrence evidence only. It deliberately does not claim flow.
 */
import cpp
import VariantModel

from
  Function enclosing, FunctionCall source, ReinterpretCast cast,
  PointerDereferenceExpr dereference
where
  isRawReadFunction(source.getTarget()) and
  source.getEnclosingFunction() = enclosing and
  isDereferencedReinterpretCast(cast, dereference) and
  cast.getEnclosingFunction() = enclosing
select cast,
  source,
  enclosing.getName(),
  source.getTarget().getName(),
  cast.getType().toString(),
  "cooccurrence-only"
