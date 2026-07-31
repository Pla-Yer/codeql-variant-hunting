/**
 * Q5b — Unknown composite-ID consumers.
 *
 * Finds functions that accept a uint64_t parameter and are called
 * from IPC stubs (OnRemoteRequest), but are NOT in the sink list.
 * These may be unrecognized cache/resource operations.
 *
 * @kind table
 * @id oh/g2d/q5b-unknown-consumers
 */
import cpp
import VariantModel

from FunctionCall call, Function target, Function enclosing, File file
where
  call.getEnclosingFunction() = enclosing and
  enclosing.getName() = "OnRemoteRequest" and
  file = call.getLocation().getFile() and
  target = call.getTarget() and
  // Target function accepts a uint64_t as first parameter
  target.getParameter(0).getUnderlyingType().getName() in ["uint64_t", "unsigned long long"] and
  // NOT in the sink list
  not isCacheOperationCall(call) and
  // Exclude obvious non-sinks
  not target.getName().matches("Write%") and
  not target.getName().matches("Read%") and
  not target.getName() = "GetCallingPid"
select
  file.getBaseName(),
  call.getLocation().getStartLine(),
  target.getName(),
  target.getParameter(0).getName(),
  "UNKNOWN-CONSUMER: " + target.getName() + "(uint64_t " + target.getParameter(0).getName() + ")"
