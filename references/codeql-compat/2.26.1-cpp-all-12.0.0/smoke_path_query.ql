/**
 * Smoke query: global path query (ConfigSig + Global + PathGraph + flowPath).
 *
 * Verifies that the modular global flow API compiles with @kind path-problem.
 * This is the CORRECT path query structure — do NOT just add @kind path-problem
 * without importing PathGraph, which produces a warning and no path edges.
 *
 * Verified: codeql query compile --check-only PASSED on cpp-all 12.0.0
 * Stage: Q4b (path proof)
 *
 * Required structure for a path query:
 * 1. Define a module implementing DataFlow::ConfigSig (isSource, isSink)
 * 2. Instantiate DataFlow::Global<YourConfig>
 * 3. import YourFlow::PathGraph  (REQUIRED — generates path edges)
 * 4. select sink, source, sink, "message"  (4 columns for path-problem)
 *
 * Limitation: Global flow is expensive. Only attempt after Q2 localFlow
 * succeeds on scoped candidates. On DBs >10M LoC, scope isSource/isSink
 * to specific files to reduce evaluation cost.
 */
/**
 * @name smoke-path
 * @description Global path query smoke test
 * @kind path-problem
 * @id smoke/path
 * @problem.severity warning
 */
import cpp
import semmle.code.cpp.dataflow.new.DataFlow

module MyConfig implements DataFlow::ConfigSig {
  predicate isSource(DataFlow::Node source) {
    source.asExpr().(FunctionCall).getTarget().getName() = "ReadUint64"
  }
  predicate isSink(DataFlow::Node sink) {
    sink.asExpr().(FunctionCall).getTarget().getName() = "ReleaseDrawingImageCache"
  }
}

module MyFlow = DataFlow::Global<MyConfig>;

import MyFlow::PathGraph

from MyFlow::PathNode source, MyFlow::PathNode sink
where MyFlow::flowPath(source, sink)
select sink.getNode(), source, sink, "path from ReadUint64 to Release"
