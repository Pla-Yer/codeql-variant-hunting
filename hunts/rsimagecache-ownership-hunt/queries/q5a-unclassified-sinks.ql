/**
 * Q5a — Unclassified sinks.
 *
 * Finds calls in IPC stubs where the first argument was read via
 * ReadUint64, but the call target is NOT in the VariantModel's
 * isCacheOperationCall sink list. These may be missed sinks.
 *
 * @kind table
 * @id oh/g2d/q5a-unclassified-sinks
 */
import cpp
import VariantModel

from FunctionCall source, FunctionCall call, VariableAccess srcVA,
  VariableAccess callVA, Variable v, Function enclosing, File file
where
  isReadUint64Call(source) and
  source.getEnclosingFunction() = enclosing and
  enclosing.getName() = "OnRemoteRequest" and
  file = source.getLocation().getFile() and
  // Source and call in same function
  call.getEnclosingFunction() = enclosing and
  source.getLocation().getStartLine() < call.getLocation().getStartLine() and
  call.getLocation().getStartLine() - source.getLocation().getStartLine() <= 15 and
  // Same variable
  srcVA = source.getArgument(0).(VariableAccess) and
  callVA = call.getArgument(0).(VariableAccess) and
  srcVA.getTarget() = v and
  callVA.getTarget() = v and
  // NOT in the sink list — this is the adversarial check
  not isCacheOperationCall(call) and
  // Exclude the guard family (ExtractPid/IsValidCallingPid). A guard naturally
  // receives the ReadUint64'd value (it must inspect it), so without this
  // filter q5a floods with "ExtractPid(...) — not in sink list" noise that
  // buries real missed sinks.
  not isOwnershipGuard(call) and
  // Exclude obvious non-sinks (logging, reply writing, etc.)
  not call.getTarget().getName().matches("Write%") and
  not call.getTarget().getName().matches("RS_LOG%") and
  not call.getTarget().getName() = "break"
select
  file.getBaseName(),
  source.getLocation().getStartLine(),
  call.getLocation().getStartLine(),
  call.getTarget().getName(),
  v.getName(),
  "UNCLASSIFIED: " + call.getTarget().getName() + "(" + v.getName() + ") — not in sink list"
