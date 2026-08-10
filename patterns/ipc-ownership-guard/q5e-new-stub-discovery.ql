/**
 * Q5e — New stub discovery.
 *
 * Finds OnRemoteRequest functions that contain ReadUint64 + cache
 * operation co-occurrence but are NOT in the known stub file list.
 * These may be new IPC entry points not yet covered by the hunt.
 *
 * @kind table
 * @id oh/g2d/q5e-new-stub-discovery
 */
import cpp
import VariantModel

from FunctionCall source, FunctionCall sink, Function enclosing, File file
where
  isReadUint64Call(source) and
  isCacheOperationCall(sink) and
  source.getEnclosingFunction() = enclosing and
  sink.getEnclosingFunction() = enclosing and
  enclosing.getName() = "OnRemoteRequest" and
  file = source.getLocation().getFile() and
  // NOT in the known stub file list
  not file.getBaseName() in [
    "rs_client_to_render_connection_stub.cpp",
    "rs_service_to_render_connection_stub.cpp",
    "rs_client_to_service_connection_stub.cpp"
  ]
select
  file.getBaseName(),
  enclosing.getName(),
  source.getLocation().getStartLine(),
  sink.getTarget().getName(),
  sink.getLocation().getStartLine(),
  "NEW-STUB: " + file.getBaseName() + " has ReadUint64->" + sink.getTarget().getName() + " but not in target list"
