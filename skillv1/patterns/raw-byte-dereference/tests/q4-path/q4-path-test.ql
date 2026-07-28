/**
 * @name q4-path-test
 * @description Q4 global path query test (proper PathGraph structure)
 * @kind path-problem
 * @id test/q4-path
 * @problem.severity warning
 */
import cpp
import semmle.code.cpp.dataflow.new.DataFlow

module TestConfig implements DataFlow::ConfigSig {
  predicate isSource(DataFlow::Node source) {
    source.asExpr().(FunctionCall).getTarget().getName() = "ReadUint64"
  }
  predicate isSink(DataFlow::Node sink) {
    sink.asExpr().(FunctionCall).getTarget().getName() = "ReleaseDrawingImageCache"
  }
}

module TestFlow = DataFlow::Global<TestConfig>;

import TestFlow::PathGraph

from TestFlow::PathNode source, TestFlow::PathNode sink
where TestFlow::flowPath(source, sink)
select sink.getNode(), source, sink, "path from ReadUint64 to Release"
