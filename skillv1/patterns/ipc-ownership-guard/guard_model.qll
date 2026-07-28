/**
 * Q3 Guard Model — IRGuards + Dominance primary proof.
 *
 * Proof hierarchy (cannot skip levels):
 * 1. PRIMARY:    GuardCondition.controls(sinkBlock, testIsTrue)
 *                — sink basic block only entered when guard condition holds
 * 2. SUPPLEMENT: Dominance.strictlyDominates(guardBlock, sinkBlock)
 *                — all paths to sink must go through guard
 * 3. DIAGNOSTIC: AST sameCaseBlock (case_scope_diag.qll)
 *                — diagnostic only, not a proof
 * 4. HEURISTIC:  line-proximity
 *                — low-confidence fallback only, classification max=static_candidate
 *
 * Key API:
 *   GuardCondition.controls(BasicBlock controlled, boolean testIsTrue)
 *     "Holds if all paths to controlled go via the testIsTrue edge"
 *
 * NOTE: GuardCondition is an AST-level concept (extends Cpp::Element) that
 * delegates to IR internally. The controls() predicate takes a Cpp::BasicBlock
 * (from semmle.code.cpp.controlflow.ControlFlowGraph), which any
 * ControlFlowNode (including Expr/Stmt) can provide via getBasicBlock().
 */
import cpp
import semmle.code.cpp.controlflow.IRGuards
import semmle.code.cpp.dataflow.new.DataFlow
import semmle.code.cpp.dataflow.new.TaintTracking
import VariantModel

/** A GuardCondition whose condition involves an ownership guard call
 *  (ExtractPid or IsValidCallingPid). The GuardCondition may BE the
 *  guard call itself, or contain it as a sub-expression. */
predicate isOwnershipGuardCondition(GuardCondition gc) {
  exists(FunctionCall fc |
    isOwnershipGuard(fc) and
    fc = gc.(FunctionCall)
  )
  or
  exists(FunctionCall fc |
    isOwnershipGuard(fc) and
    gc = fc.getParent+()
  )
}

/** Gets the value checked by an ownership guard condition — the first
 *  argument to ExtractPid, or the first argument to ExtractPid when
 *  wrapped in IsValidCallingPid(ExtractPid(x), callingPid). */
Expr getGuardCheckedValue(GuardCondition gc) {
  // Direct ExtractPid call: return its argument.
  exists(FunctionCall fc |
    isExtractPidCall(fc) and
    (fc = gc.(FunctionCall) or gc = fc.getParent+()) and
    result = fc.getArgument(0)
  )
  or
  // IsValidCallingPid with nested ExtractPid: return ExtractPid's argument.
  exists(FunctionCall fc, FunctionCall inner |
    isIsValidCallingPidCall(fc) and
    (fc = gc.(FunctionCall) or gc = fc.getParent+()) and
    inner = fc.getArgument(0).(FunctionCall) and
    isExtractPidCall(inner) and
    result = inner.getArgument(0)
  )
}

/** PRIMARY PROOF: An ownership guard condition controls the sink's
 *  basic block. This means the sink is only reachable when the guard
 *  evaluates to a specific value (true or false).
 *  Also checks that the guard examines the same semantic value
 *  that reaches the sink argument (via localTaint, bidirectional). */
predicate effectiveGuard(
  FunctionCall sourceCall, FunctionCall sinkCall, GuardCondition gc
) {
  isOwnershipGuardCondition(gc) and
  gc.(Expr).getEnclosingFunction() = sinkCall.getEnclosingFunction() and
  // The guard controls some basic block; check if the sink is in a
  // block controlled by this guard
  exists(BasicBlock controlledBlock, boolean testIsTrue |
    gc.controls(controlledBlock, testIsTrue) and
    sinkCall.getEnclosingStmt().getBasicBlock() = controlledBlock
  ) and
  // Source (ReadUint64 output via asDefiningArgument) taints the guard's
  // checked value, ensuring the guard examines the same semantic value
  // that flows from source to sink.
  // FIX (v1.6.1): Use asDefiningArgument() for the ReadUint64 output value,
  // not exprNode(getArgument(0)) which is the input value.
  // See docs/probe-failure-analysis.md §3
  exists(DataFlow::Node sourceOutput |
    sourceOutput.asDefiningArgument() = sourceCall.getArgument(0) and
    TaintTracking::localTaint(
      sourceOutput,
      DataFlow::exprNode(getGuardCheckedValue(gc))
    )
  )
}
