/**
 * Smoke query: DataFlow::Node.asExpr() conversion.
 *
 * Verifies that DataFlow::Node.asExpr() compiles. This converts a
 * DataFlow::Node back to an Expr, useful for selecting the source/sink
 * expression in query results.
 *
 * Verified: codeql query compile --check-only PASSED on cpp-all 12.0.0
 * Stage: Q2, Q4 (flow queries)
 *
 * Note: To convert Expr to DataFlow::Node, use DataFlow::exprNode(expr).
 * Do NOT cast Expr to DataFlow::Node directly — they are unrelated types.
 */
import cpp
import semmle.code.cpp.dataflow.new.DataFlow

from DataFlow::Node n, Expr e
where n.asExpr() = e
select n, "asExpr smoke"
