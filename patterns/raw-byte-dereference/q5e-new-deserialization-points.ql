/**
 * Q5e — New deserialization points.
 *
 * Finds functions that call Unmarshalling/Deserialize/ReadFromParcel
 * and also have reinterpret_cast dereferences — these are new
 * deserialization entry points not yet covered by the hunt.
 *
 * @kind table
 * @id rbd/q5e-new-deserialization-points
 */
import cpp
import VariantModel

from FunctionCall unmarshalCall, ReinterpretCast cast,
  PointerDereferenceExpr deref, Function enclosing, File file
where
  (
    unmarshalCall.getTarget().getName().matches("Unmarshall%") or
    unmarshalCall.getTarget().getName().matches("Deserialize%") or
    unmarshalCall.getTarget().getName().matches("ReadFromParcel%") or
    unmarshalCall.getTarget().getName().matches("Read%Buffer%")
  ) and
  unmarshalCall.getEnclosingFunction() = enclosing and
  isDereferencedReinterpretCast(cast, deref) and
  cast.getEnclosingFunction() = enclosing and
  file = cast.getLocation().getFile()
select
  file.getBaseName(),
  unmarshalCall.getLocation().getStartLine(),
  cast.getLocation().getStartLine(),
  unmarshalCall.getTarget().getName(),
  "NEW-DESERIALIZE: " + unmarshalCall.getTarget().getName() + " + reinterpret_cast deref"
