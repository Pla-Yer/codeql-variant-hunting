/**
 * Capability probe: IRGuards GuardCondition.controls().
 *
 * Tests whether GuardCondition.controls(BasicBlock, boolean) produces
 * any results on the target DB. If 0, IRGuards-based Q3 guard proof
 * is unsupported — fall back to AST sameCaseBlock or line-proximity.
 *
 * @kind table
 * @id probe/irguards-dominance
 */
import cpp
import semmle.code.cpp.controlflow.IRGuards

from GuardCondition gc, BasicBlock bb, boolean testIsTrue
where
  gc.controls(bb, testIsTrue)
select
  gc.getLocation().getFile().getBaseName(),
  gc.getLocation().getStartLine(),
  testIsTrue.toString(),
  "irguards-controls-result"
