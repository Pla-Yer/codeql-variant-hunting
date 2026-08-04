/**
 * @name IPC Stub Sink Enumeration (name-based)
 * @description Enumerate calls from OnRemoteRequest handlers to sink-like functions
 *              that take a uint64/NodeId parameter. Targets none-build DB where
 *              type resolution is partial — uses function-name matching.
 * @kind problem
 * @id cpp/ipc-stub-sink-enum
 * @problem.severity warning
 */

import cpp

/**
 * A function that looks like a sink: takes a uint64-ish first parameter
 * and has a mutator/getter verb name. We match by name since none-build DB
 * may not resolve types/declaring classes.
 */
predicate isSinkName(string name) {
  name in [
    "ClearUifirstCache", "SetLayerTopForHWC", "SetHwcNodeBounds",
    "SetWindowFreezeImmediately", "FreezeScreen", "TakeUICaptureInRange",
    "TakeSurfaceCapture", "TakeSurfaceCaptureSoloNode", "TakeSurfaceCaptureWithAllWindows",
    "TakeSelfSurfaceCapture", "SubmitCanvasPreAllocatedBuffer",
    "CreateCanvasDrawingNodeSurface", "ReleaseCanvasDrawingNodeSurface",
    "SetLayerTop", "AddMarkedClearCacheNode", "ClearCacheImageByFreeze",
    "SetStaticCached", "SetForceFreeze", "SetTopLayerZOrder",
    "SetWindowContainer", "SetHardwareEnabled", "SetHidePrivacyContent",
    "GetBitmap", "GetPixelmap", "RegisterBufferClearListener",
    "RegisterBufferAvailableListener"
  ]
}

/**
 * An OnRemoteRequest-style function (IPC stub dispatcher).
 */
predicate isOnRemoteRequest(Function f) {
  f.getName() = "OnRemoteRequest"
}

from FunctionCall fc, Function enclosing, Function callee
where
  isOnRemoteRequest(enclosing) and
  fc.getEnclosingFunction() = enclosing and
  callee = fc.getTarget() and
  isSinkName(callee.getName())
select fc, "Sink call '" + callee.getName() + "' in IPC stub " + enclosing.getName()
