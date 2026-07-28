/**
 * Capability probe: IRGuards GuardCondition.controls().
 *
 * Tests whether GuardCondition.controls(BasicBlock, boolean) produces
 * any results on the target DB, scoped to functions that contain
 * ReadUint64 calls (candidate functions from Q1).
 *
 * If 0, IRGuards-based Q3 guard proof is unsupported — fall back to
 * AST sameCaseBlock or line-proximity.
 *
 * FIX (v1.6.1): Scoped to candidate functions (those containing
 * ReadUint64) instead of full-DB. See docs/probe-failure-analysis.md
 * §2.2 and §4.
 *
 * @kind table
 * @id probe/irguards-dominance
 */
import cpp
import semmle.code.cpp.controlflow.IRGuards

from GuardCondition gc, BasicBlock bb, boolean testIsTrue
where
  gc.controls(bb, testIsTrue) and
  // Scope to files containing ReadUint64 calls (candidate files)
  exists(FunctionCall fc |
    fc.getTarget().getName() = "ReadUint64" and
    fc.getLocation().getFile() = gc.getLocation().getFile()
  )
select
  gc.getLocation().getFile().getBaseName(),
  gc.getLocation().getStartLine(),
  testIsTrue.toString(),
  "irguards-controls-result"
