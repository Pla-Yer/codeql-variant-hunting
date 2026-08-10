/**
 * @name q2-flow-test
 * @description Q2 local flow test (direct, field, cast, multi-hop)
 * @kind problem
 * @id test/q2-flow
 * @problem.severity warning
 */
import cpp
import semmle.code.cpp.dataflow.new.DataFlow
import semmle.code.cpp.dataflow.new.TaintTracking

predicate isSource(DataFlow::Node n) {
  exists(FunctionCall fc |
    fc.getTarget().getName() = "ReadUint64" and
    n = DataFlow::exprNode(fc.getArgument(0))
  )
}

predicate isSink(DataFlow::Node n) {
  exists(FunctionCall fc |
    fc.getTarget().getName() in ["ReleaseDrawingImageCache", "ClearUifirstCache"] and
    n = DataFlow::exprNode(fc.getArgument(0))
  )
}

from DataFlow::Node src, DataFlow::Node sink
where
  isSource(src) and
  isSink(sink) and
  TaintTracking::localTaint(src, sink)
select sink, "Q2 flow test match at line " + sink.asExpr().getLocation().getStartLine().toString()
