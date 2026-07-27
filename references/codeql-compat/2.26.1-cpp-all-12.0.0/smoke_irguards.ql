/**
 * Smoke query: IRGuards and GuardCondition.
 *
 * Verifies that semmle.code.cpp.controlflow.IRGuards compiles and exposes
 * GuardCondition. Use this for Q3 guard analysis: determine whether a
 * guard condition controls or dominates a sink.
 *
 * Verified: codeql query compile --check-only PASSED on cpp-all 12.0.0
 * Stage: Q3 (guard proof)
 *
 * GuardCondition models a condition that guards a basic block. Use it
 * to prove that a guard (e.g. ExtractPid(id) != callingPid) blocks
 * execution of the sink on the failure branch.
 *
 * Also available: semmle.code.cpp.controlflow.Guards (AST-level, imports
 * IRGuards) and semmle.code.cpp.controlflow.Dominance (basic-block
 * dominance relations).
 */
import cpp
import semmle.code.cpp.controlflow.IRGuards

from GuardCondition gc
select gc, "IRGuards smoke"
