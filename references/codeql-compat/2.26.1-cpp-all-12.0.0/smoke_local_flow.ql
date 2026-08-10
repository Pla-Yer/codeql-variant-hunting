/**
 * Smoke query: local value-preserving flow.
 *
 * Verifies that DataFlow::localFlow(Node, Node) compiles. This is the
 * PREFERRED Q2 method for value-preserving propagation (assignments,
 * field accesses, casts that preserve the value). It is faster and more
 * precise than TaintTracking::localTaint.
 *
 * Verified: codeql query compile --check-only PASSED on cpp-all 12.0.0
 * Stage: Q2 (local flow)
 *
 * Usage: Replace isSource/isSink with your seed's source/sink predicates.
 * Limitation: On DBs >10M LoC, scope to specific files first.
 */
import cpp
import semmle.code.cpp.dataflow.new.DataFlow

from DataFlow::Node src, DataFlow::Node sink
where DataFlow::localFlow(src, sink)
select src, "localFlow smoke"
