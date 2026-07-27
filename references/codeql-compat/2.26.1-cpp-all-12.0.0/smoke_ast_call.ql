/**
 * Smoke query: AST call resolution.
 *
 * Verifies that FunctionCall.getTarget().getName() compiles and resolves
 * function names. Use this pattern to find calls by function name.
 *
 * Verified: codeql query compile --check-only PASSED on cpp-all 12.0.0
 * Stage: Q0 (seed recall), Q1 (source inventory), Q3 (guard detection)
 *
 * Copy and replace the name predicate with your target function names.
 */
import cpp

from FunctionCall fc
where fc.getTarget().getName() = "ReadUint64"
select fc, "call to " + fc.getTarget().getName()
