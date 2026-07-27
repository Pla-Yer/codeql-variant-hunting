/**
 * Smoke query: local expression-level flow.
 *
 * Verifies that DataFlow::localExprFlow(Expr, Expr) compiles. This is a
 * convenience wrapper around localFlow that takes Expr directly instead
 * of DataFlow::Node, avoiding the need for exprNode() conversion.
 *
 * Verified: codeql query compile --check-only PASSED on cpp-all 12.0.0
 * Stage: Q2 (local flow)
 */
import cpp
import semmle.code.cpp.dataflow.new.DataFlow

from Expr src, Expr sink
where DataFlow::localExprFlow(src, sink)
select src, "localExprFlow smoke"
