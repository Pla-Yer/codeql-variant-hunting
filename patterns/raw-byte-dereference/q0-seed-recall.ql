/**
 * Q0 coverage oracle: require the known seed to be both a reinterpret_cast
 * and the exact operand of a built-in pointer dereference.
 */
import cpp
import VariantModel

from ReinterpretCast cast, PointerDereferenceExpr dereference, Function enclosing
where
  isSeedCast(cast) and
  isDereferencedReinterpretCast(cast, dereference) and
  cast.getEnclosingFunction() = enclosing
select cast,
  enclosing.getName(),
  cast.getExpr().toString(),
  cast.getType().toString(),
  dereference.toString(),
  "seed-recall"
