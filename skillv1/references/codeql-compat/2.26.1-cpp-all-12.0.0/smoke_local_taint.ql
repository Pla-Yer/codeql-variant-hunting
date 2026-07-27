/**
 * Smoke query: local taint tracking.
 *
 * Verifies that TaintTracking::localTaint(Node, Node) compiles. This is
 * the UPGRADE from localFlow when the bug pattern requires non-value-
 * preserving propagation (arithmetic, string conversion, encoding).
 *
 * Decision tree: try localFlow FIRST; only upgrade to localTaint when
 * localFlow misses a known positive.
 *
 * Verified: codeql query compile --check-only PASSED on cpp-all 12.0.0
 * Stage: Q2 (local flow, upgrade path)
 *
 * Limitation: IR-based localTaint is expensive. On DBs >10M LoC it may
 * time out (>15 min). If so, fall back to variable-access tracing and
 * document as degraded Q2 with explicit limitations.
 */
import cpp
import semmle.code.cpp.dataflow.new.DataFlow
import semmle.code.cpp.dataflow.new.TaintTracking

from DataFlow::Node src, DataFlow::Node sink
where TaintTracking::localTaint(src, sink)
select src, "localTaint smoke"
