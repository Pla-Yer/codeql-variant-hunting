/**
 * Capability probe: Path query actual paths.
 *
 * Tests whether a global path query with PathGraph produces real
 * path results on the target DB. If 0, global path proof (Q4b) is
 * unsupported — skip Q4b and label as limitation.
 *
 * @kind path-problem
 * @id probe/path-query-actual
 * @problem.severity info
 */
import cpp
import semmle.code.cpp.dataflow.new.DataFlow

module ProbeConfig implements DataFlow::ConfigSig {
  predicate isSource(DataFlow::Node source) {
    exists(FunctionCall fc |
      fc.getTarget().getName() = "ReadUint64" and
      source = DataFlow::exprNode(fc.getArgument(0))
    )
  }
  predicate isSink(DataFlow::Node sink) {
    exists(FunctionCall fc |
      fc.getTarget().getName() in ["ClearUifirstCache", "ReleaseDrawingImageCache"] and
      sink = DataFlow::exprNode(fc.getArgument(0))
    )
  }
}

module ProbeFlow = DataFlow::Global<ProbeConfig>;
import ProbeFlow::PathGraph

from ProbeFlow::PathNode source, ProbeFlow::PathNode sink
where ProbeFlow::flowPath(source, sink)
select sink.getNode(), source, sink, "probe: actual path from ReadUint64 to cache op"
