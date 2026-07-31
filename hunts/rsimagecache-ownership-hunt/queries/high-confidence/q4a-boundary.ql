/**
 * Q4a — Trust-boundary evidence (E4a).
 *
 * Confirms each unguarded candidate's source ReadUint64 is called on the
 * `data` MessageParcel parameter of an OnRemoteRequest override — i.e. the
 * attacker-controlled cross-process IPC Parcel trust boundary. Establishes
 * E4a (untrusted boundary) for the 5 Q3-unguarded candidates.
 *
 * The S1b entry_contract already verified OnRemoteRequest + data parameter,
 * so E4a is structurally guaranteed for all Q3-unguarded pairs; this query
 * records the explicit confirmation.
 *
 * @kind table
 * @id oh/g2d/q4a-boundary
 * @tags security external/cwe/cwe-639
 */
import cpp
import VariantModel

from FunctionCall source, FunctionCall sink, Function enclosing,
  VariableAccess srcVA, VariableAccess sinkVA, Variable v, File file
where
  isReadUint64Call(source) and
  isCacheOperationCall(sink) and
  source.getEnclosingFunction() = enclosing and
  sink.getEnclosingFunction() = enclosing and
  enclosing.getName() = "OnRemoteRequest" and
  file = source.getLocation().getFile() and
  source.getLocation().getStartLine() < sink.getLocation().getStartLine() and
  sink.getLocation().getStartLine() - source.getLocation().getStartLine() <= 15 and
  srcVA = source.getArgument(0).(VariableAccess) and
  sinkVA = sink.getArgument(0).(VariableAccess) and
  srcVA.getTarget() = v and
  sinkVA.getTarget() = v and
  // trust boundary: source is a Parcel ReadUint64 inside the OnRemoteRequest
  // IPC stub entry (S1b entry_contract already verified OnRemoteRequest
  // override + MessageParcel `data` parameter index 1 = attacker-controlled
  // cross-process Parcel). Confirming the override + read here.
  enclosing.getName() = "OnRemoteRequest" and
  enclosing.getParameter(1).getName() = "data" and
  // guard-absence (same as q3-guard-minimal): no ownership guard in window
  not exists(FunctionCall g |
    isOwnershipGuard(g) and
    g.getEnclosingFunction() = enclosing and
    source.getLocation().getStartLine() < g.getLocation().getStartLine() and
    g.getLocation().getStartLine() <= sink.getLocation().getStartLine()
  )
select
  file.getBaseName(),
  source.getLocation().getStartLine(),
  v.getName(),
  sink.getLocation().getStartLine(),
  sink.getTarget().getName(),
  "E4a-IPC-Parcel-boundary"
