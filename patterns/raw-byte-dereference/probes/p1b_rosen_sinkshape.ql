import cpp
import VariantModel
from ReinterpretCast cast, PointerDereferenceExpr deref
where isDereferencedReinterpretCast(cast, deref)
select cast.getLocation().getFile().getBaseName(), cast.getLocation().getStartLine(), deref.getLocation().getStartLine()
