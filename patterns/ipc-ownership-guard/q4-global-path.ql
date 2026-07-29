/**
 * Q4b — Global path query (proper path-problem structure).
 *
 * Uses DataFlow::ConfigSig + Global + PathGraph + flowPath + @kind path-problem.
 * This is the CORRECT path query structure. MUST import PathGraph — without it,
 * no path edges are generated and a warning is produced.
 *
 * Source = asDefiningArgument (the value written BY ReadUint64 to its
 * uint64_t& reference parameter, NOT the pre-call input via exprNode).
 * Global flow cannot connect reference-writes without asDefiningArgument;
 * using exprNode(getArgument(0)) yields 0 results. Source is file-scoped
 * to the known IPC stub files (unscoped Global flow yields 0 on rosen).
 * [src: recipe §4 source=asDefiningArgument, §7 E7b-global-flowpath 8
 * results, §12.4; task: scope isSource to specific files on large DBs]
 *
 * Only attempt after Q2 localFlow succeeds on scoped candidates.
 * On large DBs, scope isSource/isSink to specific files.
 *
 * @name q4-global-path
 * @description Global path from IPC read to cache operation
 * @kind path-problem
 * @id oh/g2d/q4-global-path
 * @problem.severity error
 * @tags security external/cwe/cwe-639
 */

import cpp
import semmle.code.cpp.dataflow.new.DataFlow
import VariantModel

module PathConfig implements DataFlow::ConfigSig {
  predicate isSource(DataFlow::Node source) {
    exists(FunctionCall fc |
      isReadUint64Call(fc) and
      fc.getLocation().getFile().getBaseName() in [
        "rs_client_to_render_connection_stub.cpp",
        "rs_client_to_service_connection_stub.cpp"
      ] and
      source.asDefiningArgument() = fc.getArgument(0)
    )
  }

  predicate isSink(DataFlow::Node sink) {
    exists(FunctionCall fc |
      isCacheOperationCall(fc) and
      sink = DataFlow::exprNode(fc.getArgument(0))
    )
  }
}

module PathFlow = DataFlow::Global<PathConfig>;

import PathFlow::PathGraph

from PathFlow::PathNode source, PathFlow::PathNode sink
where PathFlow::flowPath(source, sink)
select sink.getNode(), source, sink,
  "path from ReadUint64 output to cache operation"
