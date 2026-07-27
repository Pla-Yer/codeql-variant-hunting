/**
 * Q3 — Ownership guard proof (IRGuards primary).
 *
 * Finds ReadUint64 -> cache-operation pairs with NO effective ownership
 * guard (GuardCondition that controls the sink's basic block and checks
 * the same semantic value).
 *
 * @name q3-ownership-guard
 * @description Unguarded ReadUint64 -> cache operation
 * @kind problem
 * @id oh/g2d/q3-ownership-guard
 * @problem.severity error
 * @tags security external/cwe/cwe-639
 */
import cpp
import VariantModel
import guard_model

from FunctionCall source, FunctionCall sink, VariableAccess srcVA,
  VariableAccess sinkVA, Variable v, Function enclosing, File file
where
  isReadUint64Call(source) and
  isCacheOperationCall(sink) and
  source.getEnclosingFunction() = enclosing and
  sink.getEnclosingFunction() = enclosing and
  file = source.getLocation().getFile() and
  source.getLocation().getStartLine() < sink.getLocation().getStartLine() and
  sink.getLocation().getStartLine() - source.getLocation().getStartLine() <= 15 and
  srcVA = source.getArgument(0).(VariableAccess) and
  sinkVA = sink.getArgument(0).(VariableAccess) and
  srcVA.getTarget() = v and
  sinkVA.getTarget() = v and
  not exists(GuardCondition gc | effectiveGuard(source, sink, gc))
select sink,
  "Q3: no effective ownership guard for " + sink.getTarget().getName() +
  " at line " + sink.getLocation().getStartLine().toString() +
  " (source ReadUint64(" + v.getName() + ") at line " +
  source.getLocation().getStartLine().toString() + " in " + file.getBaseName() + ")"
