/**
 * Q2 — Local value-preserving flow.
 *
 * CAUTION: DataFlow::localFlow does NOT trace through reference-parameter
 * writes (e.g. ReadUint64(uint64_t& v) writes to v via reference, but
 * localFlow models the "in" value, not the post-call "out" value).
 *
 * For IPC Parcel read patterns (ReadUint64, ReadInt32, etc.), use
 * q2-local-taint.ql instead — localTaint handles reference parameters.
 *
 * This template is for value-preserving ASSIGNMENT patterns only:
 *   var = source();  sink(var);
 *
 * @name q2-local-value-flow
 * @description Local value flow (assignments only, not reference params)
 * @kind problem
 * @id oh/g2d/q2-local-value-flow
 * @problem.severity warning
 */

import cpp
import semmle.code.cpp.dataflow.new.DataFlow
import VariantModel
import oh_ipc_case_scope

from FunctionCall readCall, FunctionCall opCall, DataFlow::Node src, DataFlow::Node sink
where
  isReadUint64Call(readCall) and
  isCacheOperationCall(opCall) and
  readCall.getEnclosingFunction() = opCall.getEnclosingFunction() and
  src = DataFlow::exprNode(readCall.getArgument(0)) and
  sink = DataFlow::exprNode(opCall.getArgument(0)) and
  DataFlow::localFlow(src, sink)
select opCall,
  "Q2 localFlow: ReadUint64:" + readCall.getLocation().getStartLine().toString() +
  " -> " + opCall.getTarget().getName() + ":" + opCall.getLocation().getStartLine().toString()
