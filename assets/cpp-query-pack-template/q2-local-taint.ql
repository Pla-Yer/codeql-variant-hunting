/**
 * Q2 — Local taint (UPGRADE from localFlow).
 *
 * Use ONLY when q2-local-value-flow.ql (localFlow) misses a known positive.
 * TaintTracking::localTaint adds non-value-preserving propagation (arithmetic,
 * string conversion, encoding). More expensive; may time out on large DBs.
 *
 * Decision tree: localFlow → localTaint → variable-access fallback.
 *
 * @name q2-local-taint
 * @description Local taint from ReadUint64 to cache operation (upgrade)
 * @kind problem
 * @id oh/g2d/q2-local-taint
 * @problem.severity warning
 */

import cpp
import semmle.code.cpp.dataflow.new.DataFlow
import semmle.code.cpp.dataflow.new.TaintTracking
import VariantModel
import oh_ipc_case_scope

from FunctionCall readCall, FunctionCall opCall, DataFlow::Node src, DataFlow::Node sink
where
  isReadUint64Call(readCall) and
  isCacheOperationCall(opCall) and
  readCall.getEnclosingFunction() = opCall.getEnclosingFunction() and
  src = DataFlow::exprNode(readCall.getArgument(0)) and
  sink = DataFlow::exprNode(opCall.getArgument(0)) and
  TaintTracking::localTaint(src, sink)
select opCall,
  "Q2 localTaint: ReadUint64:" + readCall.getLocation().getStartLine().toString() +
  " -> " + opCall.getTarget().getName() + ":" + opCall.getLocation().getStartLine().toString()
