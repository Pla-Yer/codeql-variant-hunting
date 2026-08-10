/**
 * Q3-verify-guarded — Complement to q3-guard.
 *
 * Finds ReadUint64 -> cache-operation pairs (localTaint-scoped, same pairing as
 * Q2/q3-guard) WITH an effective ownership guard — the excluded_with_proof set.
 * Together with q3-guard (unguarded, `not exists effectiveGuard`) this covers
 * all Q2-proven pairs via set-difference, leaving no pair with indeterminate
 * guard status.
 *
 * Use after q3-guard to classify the "in Q2 but not in q3-unguarded" residue:
 * pairs appearing here are GUARDED (excluded_with_proof); pairs in neither are
 * truly unresolved and need per-pair recheck.
 *
 * @kind table
 * @id oh/g2d/q3-verify-guarded
 */
import cpp
import semmle.code.cpp.dataflow.new.DataFlow
import semmle.code.cpp.dataflow.new.TaintTracking
import VariantModel
import guard_model

from FunctionCall source, FunctionCall sink, Function enclosing,
  DataFlow::Node sourceNode, DataFlow::Node sinkNode, GuardCondition gc
where
  isReadUint64Call(source) and
  isCacheOperationCall(sink) and
  source.getEnclosingFunction() = enclosing and
  sink.getEnclosingFunction() = enclosing and
  source.getLocation().getStartLine() < sink.getLocation().getStartLine() and
  sourceNode.asDefiningArgument() = source.getArgument(0) and
  sinkNode.asExpr() = sink.getArgument(0) and
  TaintTracking::localTaint(sourceNode, sinkNode) and
  effectiveGuard(source, sink, gc)
select
  enclosing.getLocation().getFile().getBaseName(),
  source.getLocation().getStartLine(),
  sink.getLocation().getStartLine(),
  sink.getTarget().getName(),
  "GUARDED — excluded_with_proof"
