/**
 * Capability probe: localTaint on seed function.
 *
 * Tests whether TaintTracking::localTaint produces results when run
 * on a function named OnRemoteRequest, using the CORRECT source
 * modeling (asDefiningArgument for reference parameter output).
 *
 * If this query times out (>120s), localTaint is unsupported on this
 * DB's large functions — Q2 must use variable-access fallback directly.
 *
 * FIX (v1.6.1): Source node now uses asDefiningArgument() instead of
 * exprNode(getArgument(0)). ReadUint64 writes via non-const reference;
 * the source is the OUTPUT value (post-call), not the INPUT value
 * (pre-call). See docs/probe-failure-analysis.md §3.
 *
 * @kind table
 * @id probe/localtaint-seed
 */
import cpp
import semmle.code.cpp.dataflow.new.DataFlow
import semmle.code.cpp.dataflow.new.TaintTracking

/** Source: the value WRITTEN by ReadUint64 to its reference parameter. */
predicate isSource(DataFlow::Node n) {
  exists(FunctionCall fc |
    fc.getTarget().getName() = "ReadUint64" and
    n.asDefiningArgument() = fc.getArgument(0)
  )
}

from DataFlow::Node src, DataFlow::Node sink, Function enclosing
where
  enclosing.getName().matches("OnRemote%") and
  isSource(src) and
  src.asDefiningArgument().getEnclosingFunction() = enclosing and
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
