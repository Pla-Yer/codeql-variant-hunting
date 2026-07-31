/**
 * Q3 — Ownership guard proof (IRGuards primary).
 *
 * Finds ReadUint64 -> cache-operation pairs with NO effective ownership
 * guard (GuardCondition that controls the sink's basic block and checks
 * the same semantic value).
 *
 * Scoping: localTaint pairing (asDefiningArgument source → sink arg), IDENTICAL
 * to Q2 — so every Q2-proven pair is in scope here. The previous variable-access
 * pairing (same Variable) was narrower and silently dropped pairs whose args
 * were not the same Variable, leaving their guard status indeterminate. On a
 * small (none-mode) DB localTaint completes in ~40s (see budget-protocol.md).
 *
 * @kind problem
 * @id oh/g2d/q3-ownership-guard
 * @problem.severity error
 * @tags security external/cwe/cwe-639
 */
import cpp
import semmle.code.cpp.dataflow.new.DataFlow
import semmle.code.cpp.dataflow.new.TaintTracking
import SiblingModel
import guard_model

from FunctionCall source, FunctionCall sink, Function enclosing,
  DataFlow::Node sourceNode, DataFlow::Node sinkNode
where
  isSiblingSourceCall(source) and
  isSiblingSinkCall(sink) and
  source.getEnclosingFunction() = enclosing and
  sink.getEnclosingFunction() = enclosing and
  source.getLocation().getStartLine() < sink.getLocation().getStartLine() and
  // Same localTaint pairing as Q2 (asDefiningArgument source → sink arg). This
  // is the flow pairing only; the guard check is the `not exists effectiveGuard`
  // below. See q3-verify-guarded.ql for the complementary GUARDED set.
  sourceNode.asDefiningArgument() = source.getArgument(0) and
  sinkNode.asExpr() = sink.getArgument(0) and
  TaintTracking::localTaint(sourceNode, sinkNode) and
  not exists(GuardCondition gc | effectiveGuard(source, sink, gc))
select sink,
  "Q3: no effective ownership guard for " + sink.getTarget().getName() +
  " at line " + sink.getLocation().getStartLine().toString() +
  " (source ReadUint64 at line " + source.getLocation().getStartLine().toString() +
  " in " + enclosing.getLocation().getFile().getBaseName() + ")"
