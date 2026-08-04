/**
 * @name IPC Stub uint64 Source Enumeration
 * @description Find all ReadUint64 / UnmarshallingPidPlusId calls inside
 *              OnRemoteRequest handlers — these are attacker-controlled uint64
 *              entry points (pid-encoded NodeId sources).
 * @kind problem
 * @id cpp/ipc-stub-uint64-source
 * @problem.severity info
 */

import cpp

predicate isOnRemoteRequest(Function f) {
  f.getName() = "OnRemoteRequest"
}

from FunctionCall fc, Function enclosing, Function callee
where
  isOnRemoteRequest(enclosing) and
  fc.getEnclosingFunction() = enclosing and
  callee = fc.getTarget() and
  callee.getName() in ["ReadUint64", "UnmarshallingPidPlusId", "UnmarshallingPidPlusIdNoChangeIfZero"]
select fc, "uint64 source '" + callee.getName() + "' in " + enclosing.getName() + " at line " +
  fc.getLocation().getStartLine().toString()
