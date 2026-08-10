import cpp
import semmle.code.cpp.dataflow.new.DataFlow
import semmle.code.cpp.dataflow.new.TaintTracking
import VariantModel
from FunctionCall source, ReinterpretCast cast, PointerDereferenceExpr deref, DataFlow::Node src, DataFlow::Node sink
where
  source.getTarget().getName() = "readRaw" and
  isDereferencedReinterpretCast(cast, deref) and
  source.getEnclosingFunction() = cast.getEnclosingFunction() and
  src.asExpr() = source and
  sink.asExpr() = cast.getExpr() and
  TaintTracking::localTaint(src, sink)
select source.getEnclosingFunction().getName(), source.getLocation().getStartLine(), cast.getLocation().getStartLine()
