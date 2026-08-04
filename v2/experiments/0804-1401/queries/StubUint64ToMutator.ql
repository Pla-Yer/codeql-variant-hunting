/**
 * @name Stub cases reading uint64 then forwarding to mutator
 * @description Find IPC stub functions that read uint64 from MessageParcel then call a mutator
 *              with the read value — candidate for missing-ExtractPid-guard variant.
 * @kind problem
 * @id cpp/stub-uint64-to-mutator
 * @problem.severity info
 */

import cpp

from FunctionCall readCall, FunctionCall mutCall, Function stubFn
where
  stubFn.getName().regexpMatch("(?i).*Stub.*OnRemoteRequest|OnRemoteRequest") and
  readCall.getEnclosingFunction() = stubFn and
  readCall.getTarget().hasName("ReadUint64") and
  mutCall.getEnclosingFunction() = stubFn and
  mutCall.getTarget().getName().regexpMatch("(?i).*(release|erase|clear|remove|discard|unregister|decrease|destroy|purge|SetDelegate|SetForce|SetHwcNode|SetStaticCached|AddMarked).*")
select mutCall, "Stub " + stubFn.getName() + " reads uint64 then calls " + mutCall.getTarget().getName() + " at " + mutCall.getLocation().getFile().getBaseName() + ":" + mutCall.getLocation().getStartLine().toString()
