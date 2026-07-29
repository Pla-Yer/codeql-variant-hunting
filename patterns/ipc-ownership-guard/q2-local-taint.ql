/**
 * Q2 — Local taint PROOF (IPC ownership-guard variant).
 *
 * REAL localTaint: proves the ReadUint64 output value (written by reference
 * via asDefiningArgument) taints the cache-operation's first argument.
 * This is the E2 flow proof — NOT a line-proximity or variable-access
 * heuristic.
 *
 * Source node = asDefiningArgument (the value written BY ReadUint64 to its
 * uint64_t& reference parameter — the attacker-controlled OUTPUT, not the
 * pre-call input). Sink node = the cache-operation call's first argument.
 *
 * Scoping: same enclosing function + source before sink (semantic-proximity
 * pinning, DB-independent — works on rosen 1284/1289 and build 1305/1310
 * where line numbers drift). This scoping is NOT the flow proof;
 * TaintTracking::localTaint is the proof.
 *
 * [src: biopsy E1-rosen-def — real localTaint connects seed src@1284 ->
 *   sink ClearUifirstCache@1289 in 29s on rosen; recipe §4 source=
 *   asDefiningArgument; recipe §11 semantic-proximity pinning]
 *
 * @kind table
 * @id oh/g2d/q2-local-taint
 */
import cpp
import semmle.code.cpp.dataflow.new.DataFlow
import semmle.code.cpp.dataflow.new.TaintTracking
import VariantModel

from FunctionCall source, FunctionCall sink, Function enclosing,
  DataFlow::Node sourceNode, DataFlow::Node sinkNode
where
  isReadUint64Call(source) and
  isCacheOperationCall(sink) and
  source.getEnclosingFunction() = enclosing and
  sink.getEnclosingFunction() = enclosing and
  source.getLocation().getStartLine() < sink.getLocation().getStartLine() and
  sourceNode.asDefiningArgument() = source.getArgument(0) and
  sinkNode.asExpr() = sink.getArgument(0) and
  TaintTracking::localTaint(sourceNode, sinkNode)
select
  enclosing.getLocation().getFile().getBaseName(),
  source.getLocation().getStartLine(),
  source.getTarget().getName(),
  sink.getLocation().getStartLine(),
  sink.getTarget().getName(),
  "E2-local-taint"
