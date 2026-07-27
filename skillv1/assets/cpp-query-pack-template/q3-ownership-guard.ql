/**
 * Q3 — Ownership guard proof with case-block scope.
 *
 * Finds ReadUint64 calls in IPC stubs that have NO effective ownership guard
 * (ExtractPid/IsValidCallingPid) in the same case block that checks the same
 * semantic value reaching the sink.
 *
 * Uses oh-ipc-case-scope for AST-based case-block scoping (not line proximity)
 * and ownership-guard for sameSemanticValue binding (via localFlow).
 *
 * For blocking/non-blocking analysis, extend with IRGuards and dominance.
 *
 * @name q3-ownership-guard
 * @description Unguarded ReadUint64 with no effective ownership guard in case
 * @kind problem
 * @id oh/g2d/q3-ownership-guard
 * @problem.severity error
 * @tags security external/cwe/cwe-639
 */

import cpp
import VariantModel
import oh_ipc_case_scope
import ownership_guard

from FunctionCall readCall, FunctionCall opCall
where
  isReadUint64Call(readCall) and
  isCacheOperationCall(opCall) and
  readCall.getEnclosingFunction() = opCall.getEnclosingFunction() and
  sameCaseBlock(readCall, opCall) and
  // No effective guard in the same case block that checks the same value
  not exists(FunctionCall guardCall |
    effectiveGuard(readCall, opCall, guardCall)
  )
select readCall,
  "Q3: no effective ownership guard for " + opCall.getTarget().getName() +
  " in case at line " + readCall.getLocation().getStartLine().toString()
