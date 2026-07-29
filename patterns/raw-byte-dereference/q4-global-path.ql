/**
 * Q4b — Global path query (raw-byte variant, proper path-problem structure).
 *
 * Uses DataFlow::ConfigSig + Global + PathGraph + flowPath + @kind path-problem.
 * Source = raw-byte read RETURN VALUE (DataFlow::exprNode(fc) = asExpr, NOT
 * asDefiningArgument — the raw-byte source is a return value, not a
 * reference-write). Sink = operand of a dereferenced reinterpret_cast.
 *
 * This is the CORRECT path query structure. MUST import PathGraph — without
 * it, no path edges are generated and a warning is produced.
 *
 * Only attempt after Q2 localFlow/localTaint succeeds on scoped candidates.
 * On large DBs, scope isSource/isSink to specific files.
 * [src: VariantModel.qll isRawReadOutput/isDereferencedReinterpretCast; recipe §5]
 *
 * @name q4-global-path
 * @description Global path from raw-byte read to dereferenced reinterpret_cast
 * @kind path-problem
 * @id oh/g2d/q4-global-path
 * @problem.severity error
 * @tags security external/cwe/cwe-119
 */

import cpp
import semmle.code.cpp.dataflow.new.DataFlow
import VariantModel

module PathConfig implements DataFlow::ConfigSig {
  predicate isSource(DataFlow::Node source) {
    exists(FunctionCall fc |
      isRawReadFunction(fc.getTarget()) and
      source = DataFlow::exprNode(fc)
    )
  }

  predicate isSink(DataFlow::Node sink) {
    exists(ReinterpretCast cast, PointerDereferenceExpr dereference |
      isDereferencedReinterpretCast(cast, dereference) and
      sink = DataFlow::exprNode(cast.getExpr())
    )
  }
}

module PathFlow = DataFlow::Global<PathConfig>;

import PathFlow::PathGraph

from PathFlow::PathNode source, PathFlow::PathNode sink
where PathFlow::flowPath(source, sink)
select sink.getNode(), source, sink,
  "path from " + source.getNode().asExpr().(FunctionCall).getTarget().getName() +
  " to dereferenced reinterpret_cast"
