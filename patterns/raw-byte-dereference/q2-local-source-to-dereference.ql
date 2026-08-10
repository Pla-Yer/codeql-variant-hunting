/**
 * Q2 local flow: the return value of a configured raw-byte read reaches the
 * operand of a reinterpret_cast that is then dereferenced.
 *
 * Contract: INTRA-function propagation only. Uses the current modular local
 * API (semmle.code.cpp.dataflow.new.*) so no deprecation warnings pollute the
 * test .expected. Do NOT convert this to TaintTracking::Global / flowPath:
 * global reachability is the Q4 concern and is slower, lower-precision here.
 *
 * DECISION TREE (must follow):
 * 1. Try DataFlow::localFlow(sourceNode, sinkNode) FIRST — value-preserving, faster.
 * 2. Only upgrade to TaintTracking::localTaint if localFlow misses a known positive.
 * 3. If localTaint times out on large DB: fall back to variable-access tracing
 *    and record as status=degraded with fallback_reason.
 *
 * API reference: see references/codeql-compat/2.26.1-cpp-all-12.0.0/ for
 * compile-verified smoke queries.
 */
import cpp
import semmle.code.cpp.dataflow.new.DataFlow
import semmle.code.cpp.dataflow.new.TaintTracking
import VariantModel

from
  FunctionCall source, ReinterpretCast cast, PointerDereferenceExpr dereference,
  DataFlow::Node sourceNode, DataFlow::Node sinkNode
where
  isRawReadFunction(source.getTarget()) and
  isDereferencedReinterpretCast(cast, dereference) and
  source.getEnclosingFunction() = cast.getEnclosingFunction() and
  sourceNode.asExpr() = source and
  sinkNode.asExpr() = cast.getExpr() and
  TaintTracking::localTaint(sourceNode, sinkNode)
select cast,
  source,
  source.getTarget().getName(),
  cast.getExpr().toString(),
  cast.getType().toString(),
  "local-taint-to-dereferenced-reinterpret-cast"
