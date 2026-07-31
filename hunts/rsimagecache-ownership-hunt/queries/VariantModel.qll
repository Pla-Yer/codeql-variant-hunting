/**
 * Variant model for the IPC ownership-guard variant hunt.
 *
 * Seed: CLEAR_UIFIRST_CACHE case in rs_client_to_render_connection_stub.cpp
 *   ReadUint64(nodeId) -> ClearUifirstCache(nodeId) with no
 *   ExtractPid/IsValidCallingPid guard.
 *
 * Source family: MessageParcel::ReadUint64 (writes uint64_t by reference)
 * Sink family:   cache operations keyed by uint64_t uniqueId / NodeId
 * Guard family:  ExtractPid / IsValidCallingPid
 */
import cpp
import semmle.code.cpp.dataflow.new.DataFlow

// ---------- DataFlow source model ----------
// ReadUint64(uint64_t& v) writes v by non-const reference. The output
// value (post-call) is the attacker-controlled uint64 we need to track.
// Use asDefiningArgument() — NOT asExpr() — because the source is the
// value written BY the call, not the value passed TO the call.

/** A DataFlow::Node representing the value written by ReadUint64 to
 *  its reference parameter. This is the correct source node for
 *  dataflow/taint queries — the output value, not the input value. */
predicate isReadUint64Output(DataFlow::Node n) {
  exists(FunctionCall fc |
    isReadUint64Call(fc) and
    n.asDefiningArgument() = fc.getArgument(0)
  )
}

// ---------- Q0 seed anchor ----------
// These placeholders are replaced by init_hunt.py during workspace initialization.
// "rs_client_to_render_connection_stub.cpp" is a valid QL string that matches nothing until replaced.
predicate isSeedReadCall(FunctionCall fc) {
  fc.getTarget().getName() = "ReadUint64" and
  fc.getEnclosingFunction().getName() = "OnRemoteRequest" and
  fc.getLocation().getFile().getBaseName() = "rs_client_to_render_connection_stub.cpp" and
  fc.getLocation().getStartLine() in [1284]
}

// ---------- Source family ----------

predicate isReadUint64Call(FunctionCall fc) {
  fc.getTarget().getName() = "ReadUint64"
}

// ---------- Sink family ----------

predicate isCacheOperationCall(FunctionCall fc) {
  fc.getTarget().getName() in [
    "ReleaseDrawingImageCache", "GetDrawingImageCache",
    "ReleasePixelMapCache", "GetPixelMapCache",
    "IncreaseDrawingImageCacheRefCount", "IncreasePixelMapCacheRefCount",
    "ReleaseDrawingImageCacheByPixelMapId",
    "DecreaseRefCountAndDiscardEditablePixelMapCache",
    "DecreaseRefCountAndReleaseEditablePixelMapCache",
    "DiscardEditablePixelMapCache", "CacheDrawingImage", "CachePixelMap",
    "ClearUifirstCache",
    "ReleaseCanvasDrawingNodeSurface", "CreateCanvasDrawingNodeSurface",
    "RegisterTypeface", "UnRegisterTypeface", "HasTypeface",
    "AvcodecVideoGet", "AvcodecVideoStop"
  ]
}

// ---------- Guard family ----------

predicate isExtractPidCall(FunctionCall fc) {
  fc.getTarget().getName() = "ExtractPid"
}

predicate isIsValidCallingPidCall(FunctionCall fc) {
  fc.getTarget().getName() = "IsValidCallingPid"
}

predicate isOwnershipGuard(FunctionCall fc) {
  isExtractPidCall(fc) or isIsValidCallingPidCall(fc)
}

// ---------- Canonical seed interface for Q1 ----------
// Wraps the existing seed predicates so Q1 can reference a stable
// canonical name regardless of profile. A source-only profile defines
// isSeedSinkCall as none().
predicate isSeedSourceCall(FunctionCall fc) {
  isReadUint64Call(fc)
}

predicate isSeedSinkCall(FunctionCall fc) {
  isCacheOperationCall(fc)
}
