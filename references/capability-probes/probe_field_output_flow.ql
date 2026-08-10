/**
 * Capability probe: Field/output flow (strictly bounded).
 *
 * Tests whether TaintTracking::localTaint can trace from a ReadUint64
 * output (via asDefiningArgument) to a subsequent read of the SAME
 * field on the SAME base object, when the argument is a FieldAccess.
 *
 * Scenario:
 *   Target obj;
 *   data.ReadUint64(obj.id);   // writes obj.id via non-const reference
 *   ReleaseDrawingImageCache(obj.id);  // reads obj.id
 *
 * This probe is NOT "any field flow." It binds source and sink to the
 * same Field declaration and the same base object (qualifier), creating
 * a minimal relation.
 *
 * If localTaint returns 0 here, the built-in dataflow does NOT handle
 * reference-parameter field writes. A custom flow summary step is needed
 * in the pattern's ConfigSig:
 *
 *   predicate isAdditionalFlowStep(DataFlow::Node from, DataFlow::Node to) {
 *     exists(FunctionCall fc, FieldAccess fa |
 *       fc.getTarget().getName() = "ReadUint64" and
 *       fa = fc.getArgument(0).getUnconverted() and
 *       from.asDefiningArgument() = fc.getArgument(0) and
 *       to = DataFlow::exprNode(fa)
 *     )
 *   }
 *
 * This flow summary says: "when ReadUint64 writes to obj.field via
 * reference, there's a flow from the output node to the obj.field
 * value node," allowing subsequent reads to be reachable.
 *
 * Diagnostic columns:
 * - field_declaration: which Field is written
 * - base_object: the qualifier expression (e.g., variable obj)
 * - call_location: where ReadUint64 was called
 * - definition_node: the asDefiningArgument node (post-call value)
 * - subsequent_read: where the same field is read later
 *
 * @kind table
 * @id probe/field-output-flow
 */
import cpp
import semmle.code.cpp.dataflow.new.DataFlow
import semmle.code.cpp.dataflow.new.TaintTracking

from
  FunctionCall readCall,
  FieldAccess argField,
  DataFlow::Node srcOutput,
  FunctionCall sinkCall,
  FieldAccess sinkField,
  Function enclosing,
  File file
where
  // 1. Find ReadUint64 where argument 0 is a FieldAccess (e.g., obj.field)
  readCall.getTarget().getName() = "ReadUint64" and
  argField = readCall.getArgument(0).getUnconverted() and
  readCall.getEnclosingFunction() = enclosing and
  file = readCall.getLocation().getFile() and
  // Scope to IPC stub files
  file.getBaseName() in [
    "rs_client_to_render_connection_stub.cpp",
    "rs_service_to_render_connection_stub.cpp",
    "rs_client_to_service_connection_stub.cpp"
  ] and
  // 2. Source: the post-call definition node (value WRITTEN by ReadUint64)
  srcOutput.asDefiningArgument() = readCall.getArgument(0) and
  // 3. Sink: a cache operation in the same function, AFTER the read call
  sinkCall.getEnclosingFunction() = enclosing and
  sinkCall.getTarget().getName() in [
    "ClearUifirstCache", "ReleaseDrawingImageCache",
    "ReleasePixelMapCache", "GetDrawingImageCache"
  ] and
  sinkCall.getLocation().getStartLine() > readCall.getLocation().getStartLine() and
  // 4. Sink argument is also a FieldAccess
  sinkField = sinkCall.getArgument(0).getUnconverted() and
  // 5. SAME field on the SAME base object — this is the strict binding
  sinkField.getTarget() = argField.getTarget() and
  // 6. Can localTaint trace from the output to the sink argument?
  TaintTracking::localTaint(
    srcOutput,
    DataFlow::exprNode(sinkCall.getArgument(0))
  )
select
  file.getBaseName(),
  readCall.getLocation().getStartLine(),
  argField.getTarget().getName(),
  argField.getQualifier().toString(),
  sinkCall.getLocation().getStartLine(),
  sinkField.getQualifier().toString(),
  "field-output-flow: " + argField.getTarget().getName() + " bound to " + argField.getQualifier().toString()
