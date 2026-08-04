/**
 * @name UnmarshallingPidPlusId call sites (source dimension)
 * @description Find all calls to UnmarshallingPidPlusId — these read a pid-encoded uint64
 *              from IPC Parcel. Each is a candidate source for missing-ExtractPid-guard variant.
 * @kind problem
 * @id cpp/source-unmarshalling-pid-plus-id
 * @problem.severity info
 */

import cpp

from FunctionCall fc, Function enclosing
where
  fc.getTarget().hasName("UnmarshallingPidPlusId") or
  fc.getTarget().hasName("UnmarshallingPidPlusIdNoChangeIfZero")
select fc, "UnmarshallingPidPlusId at " + fc.getLocation().getFile().getBaseName() + ":" + fc.getLocation().getStartLine().toString()
