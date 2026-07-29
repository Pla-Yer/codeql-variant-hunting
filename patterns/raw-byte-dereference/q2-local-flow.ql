/**
 * Q2 — Local value-preserving flow (raw-byte variant).
 *
 * Tracks the RETURN VALUE of a configured raw-byte read to the operand
 * of a dereferenced reinterpret_cast, using DataFlow::localFlow
 * (value-preserving). This is the decision-tree FIRST try.
 *
 * Contract: INTRA-function propagation only. Uses the modular local API
 * (semmle.code.cpp.dataflow.new.*) so no deprecation warnings pollute
 * the test .expected. Do NOT convert to Global/flowPath here — global
 * reachability is the Q4 concern.
 *
 * DECISION TREE (must follow):
 * 1. Try DataFlow::localFlow (this query) — value-preserving, faster.
 * 2. Upgrade to TaintTracking::localTaint (q2-local-source-to-dereference.ql)
 *    only if localFlow misses a known positive.
 * 3. Fall back to variable-access tracing if localTaint times out; record
 *    status=degraded with fallback_reason.
 *
 * Source node = asExpr() (the call's RETURN VALUE), NOT asDefiningArgument
 * (which is for reference-output APIs like ReadUint64(uint64_t&)). Confusing
 * the two yields zero results on return-value sources.
 * [src: VariantModel.qll isRawReadOutput; recipe §5 raw-byte=asExpr]
 *
 * @name q2-local-value-flow
 * @description Local value flow: raw-byte read return value to dereferenced reinterpret_cast
 * @kind problem
 * @id oh/g2d/q2-local-value-flow
 * @problem.severity warning
 */
import cpp
import semmle.code.cpp.dataflow.new.DataFlow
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
  DataFlow::localFlow(sourceNode, sinkNode)
select cast,
  "Q2 localFlow: " + source.getTarget().getName() + "@" +
  source.getLocation().getStartLine().toString() +
  " -> dereferenced reinterpret_cast@" + cast.getLocation().getStartLine().toString()
