/**
 * @name Find calls to ExtractPid and IsValidCallingPid (guard map)
 * @description Maps where guard functions are called in IPC stub files — use to identify
 *              which stub cases have guards vs those missing guards.
 * @kind problem
 * @id cpp/guard-call-map
 * @problem.severity info
 */

import cpp

from FunctionCall fc
where
  fc.getTarget().hasName("ExtractPid") or
  fc.getTarget().hasName("IsValidCallingPid")
select fc, "Guard call " + fc.getTarget().getName() + " at " + fc.getLocation().getFile().getBaseName() + ":" + fc.getLocation().getStartLine().toString()
