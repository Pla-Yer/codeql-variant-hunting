/**
 * Capability probe: localTaint on seed function.
 *
 * Tests whether TaintTracking::localTaint produces results when run
 * on a function named OnRemoteRequest. If this query times out
 * (>120s), localTaint is unsupported on this DB's large functions —
 * Q2 must use variable-access fallback directly.
 *
 * @kind table
 * @id probe/localtaint-seed
 */
import cpp
import semmle.code.cpp.dataflow.new.DataFlow
import semmle.code.cpp.dataflow.new.TaintTracking

from DataFlow::Node src, DataFlow::Node sink, Function enclosing
where
  enclosing.getName().matches("OnRemote%") and
  exists(FunctionCall fc |
    fc.getTarget().getName() = "ReadUint64" and
    fc.getEnclosingFunction() = enclosing and
    src = DataFlow::exprNode(fc.getArgument(0))
  ) and
  exists(FunctionCall fc2 |
    fc2.getTarget().getName() = "ClearUifirstCache" and
    fc2.getEnclosingFunction() = enclosing and
    sink = DataFlow::exprNode(fc2.getArgument(0))
  ) and
  TaintTracking::localTaint(src, sink)
select
  enclosing.getLocation().getFile().getBaseName(),
  enclosing.getLocation().getStartLine(),
  "localtaint-seed-result"
