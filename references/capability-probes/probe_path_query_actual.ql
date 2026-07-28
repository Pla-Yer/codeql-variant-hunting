/**
 * Capability probe: Path query actual paths.
 *
 * Tests whether a global path query with PathGraph produces real
 * path results on the target DB, using the CORRECT source modeling
 * (asDefiningArgument for reference parameter output).
 *
 * If 0, global path proof (Q4b) is unsupported — skip Q4b and label
 * as limitation.
 *
 * FIX (v1.6.1): Source now uses asDefiningArgument(). Also scoped to
 * the 3 known IPC stub files instead of full-DB. See
 * docs/probe-failure-analysis.md §3-4.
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
      source.asDefiningArgument() = fc.getArgument(0) and
      fc.getLocation().getFile().getBaseName() in [
        "rs_client_to_render_connection_stub.cpp",
        "rs_service_to_render_connection_stub.cpp",
        "rs_client_to_service_connection_stub.cpp"
      ]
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
select sink.getNode(), source, sink, "probe: actual path from ReadUint64 output to cache op"
