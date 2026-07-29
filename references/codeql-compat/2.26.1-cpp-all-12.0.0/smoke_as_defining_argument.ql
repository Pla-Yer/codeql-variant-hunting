/**
 * Smoke query: asDefiningArgument — the OUTPUT value node for a reference-
 * parameter call (e.g. ReadUint64(uint64_t& v) writes v by non-const reference).
 *
 * Use this (NOT asExpr) as the dataflow source for reference-output APIs:
 * asExpr tracks the pre-call INPUT value; asDefiningArgument tracks the value
 * WRITTEN by the call (the attacker-controlled output). For ReadUint64(uint64_t&)
 * the security-relevant source is the output value, so asDefiningArgument is
 * correct.
 *
 * Source: semmle/code/cpp/ir/dataflow/internal/DataFlowNodes.qll:426
 *   "Expr asDefiningArgument() { result = this.asDefiningArgument(_) }"
 * Doc (DataFlowNodes.qll:360): "when an argument is passed by reference, use
 *   asDefiningArgument instead [of asExpr]".
 *
 * Verified: codeql query compile --check-only PASSED on cpp-all 12.0.0.
 * Verified: rosen none DB produces ReadUint64 output nodes (biopsy E1/E4).
 *
 * Contrast with smoke_node_asExpr.ql — asExpr is for value-returning calls
 * (e.g. raw-byte read returning a pointer), NOT for reference-output calls.
 */
import cpp
import semmle.code.cpp.dataflow.new.DataFlow

from FunctionCall fc, DataFlow::Node n
where
  fc.getTarget().getName() = "ReadUint64" and
  n.asDefiningArgument() = fc.getArgument(0)
select fc.getLocation().getFile().getBaseName(), fc.getLocation().getStartLine(),
  "asDefiningArgument: ReadUint64 output node (reference write)"
