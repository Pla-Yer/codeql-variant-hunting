/**
 * Capability probe: Field/output flow.
 *
 * Tests whether TaintTracking::localTaint traces through a reference-
 * parameter write to a struct field. If 0 results, field-access flow
 * is unsupported — Q2 variable-access fallback is the only option for
 * field-access patterns.
 *
 * @kind table
 * @id probe/field-output-flow
 */
import cpp
import semmle.code.cpp.dataflow.new.DataFlow
import semmle.code.cpp.dataflow.new.TaintTracking

from DataFlow::Node src, DataFlow::Node sink
where
  exists(FunctionCall fc |
    fc.getTarget().getName() = "ReadUint64" and
    fc.getArgument(0).(VariableAccess).getTarget().getAnAccess().(FieldAccess) = src.asExpr()
  ) and
  TaintTracking::localTaint(src, sink) and
  sink.asExpr() instanceof FieldAccess
select
  src.getLocation().getFile().getBaseName(),
  src.getLocation().getStartLine(),
  sink.getLocation().getStartLine(),
  "field-flow-result"
