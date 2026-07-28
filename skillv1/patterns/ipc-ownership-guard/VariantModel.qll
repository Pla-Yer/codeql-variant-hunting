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

// ---------- Q0 seed anchor ----------
// These placeholders are replaced by init_hunt.py during workspace initialization.
// "__SEED_FILE__" is a valid QL string that matches nothing until replaced.
predicate isSeedReadCall(FunctionCall fc) {
  fc.getTarget().getName() = "ReadUint64" and
  fc.getEnclosingFunction().getName() = "OnRemoteRequest" and
  fc.getLocation().getFile().getBaseName() = "__SEED_FILE__" and
  fc.getLocation().getStartLine() in [0]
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
