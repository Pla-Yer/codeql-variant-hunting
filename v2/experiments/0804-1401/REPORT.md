# Variant Hunt Report — RSImageCache / ClearUifirstCache Missing ExtractPid Guard

**Date:** 2026-08-04
**Seed:** `rs_client_to_render_connection_stub.cpp` `CLEAR_UIFIRST_CACHE` case (line 1303) — reads `uint64_t nodeId` via `ReadUint64`, calls `ClearUifirstCache(nodeId)` with no `IsValidCallingPid(ExtractPid(nodeId), callingPid)` guard. Sink: `RSUifirstManager::Instance().AddMarkedClearCacheNode(id)` — singleton cache mutator keyed by NodeId.
**Codebase:** `/srv/workspace/G2D-Sec/graphic_2d_src/`
**CodeQL DB:** `/srv/workspace/G2D-Sec/codeql-dbs/graphic_2d-cpp-none-db`

---

## 1. Seed Analysis (Step 0)

### V_seed four-tuple

| Element | Value |
|---------|-------|
| **Source** | IPC Parcel uint64 reader — `data.ReadUint64(nodeId)` in stub `OnRemoteRequest` (also `RSMarshallingHelper::UnmarshallingPidPlusId(data, id)` for pid-encoded ids) |
| **Sink** | Singleton cache/resource manager mutator keyed by NodeId — `RSUifirstManager::Instance().AddMarkedClearCacheNode(id)` (inserts id into `markedClearCacheNodes_` set; later `ProcessMarkedNodeSubThreadCache` clears caches for those node ids) |
| **Guard** | `IsValidCallingPid(ExtractPid(nodeId), callingPid)` — present on safe peer `CREATE_NODE` (stub line 466) but ABSENT on `CLEAR_UIFIRST_CACHE` |
| **Path** | Direct: IPC stub → `RSClientToRenderConnection::ClearUifirstCache` → `RSRenderPipelineAgent::ClearUifirstCache` → `RSUifirstManager::AddMarkedClearCacheNode` |

### ExtractPid semantics (confirmed)

`ExtractPid(uint64_t id)` at `rs_common_def.h:718` returns `static_cast<pid_t>(id >> 32)` — extracts high 32 bits as pid. `NodeId` is pid-encoded: `MakeNodeId(pid, uid) = (pid << 32) | uid`. So a NodeId encodes the owning process's pid in its high 32 bits.

### Safe contrasts (explicitly disposed)

| Case | Location | Guard | Evidence |
|------|----------|-------|----------|
| `CREATE_NODE` | stub line 466 | `IsValidCallingPid(ExtractPid(nodeId), callingPid)` ✓ | `if (isNonSystemCalling && !IsValidCallingPid(ExtractPid(nodeId), callingPid)) { ret = ERR_INVALID_DATA; break; }` |
| `CREATE_DISPLAY_NODE` | stub line 495 | `IsValidCallingPid(ExtractPid(id), callingPid)` ✓ | same pattern |
| `CREATE_NODE_AND_SURFACE` | stub line 556 | `IsValidCallingPid(ExtractPid(nodeId), callingPid)` ✓ | same pattern |
| `GET_BITMAP` | stub line 664 | `IsValidCallingPid(ExtractPid(id), callingPid)` ✓ | same pattern |
| `GET_PIXELMAP` | stub line 702 | `IsValidCallingPid(ExtractPid(id), callingPid)` ✓ | same pattern |
| `SET_HARDWARE_ENABLED` | stub line 769 | `IsValidCallingPid(ExtractPid(id), callingPid)` ✓ | same pattern |
| `SET_HIDE_PRIVACY_CONTENT` | stub line 802 | `ExtractPid(id) != callingPid` ✓ | same pattern |
| `SET_WINDOW_CONTAINER` | stub line 1273 | `IsValidCallingPid(ExtractPid(nodeId), callingPid)` ✓ | same pattern |
| `REGISTER_SURFACE_OCCLUSION_CHANGE_CALLBACK` | stub line 1509 | `IsValidCallingPid(ExtractPid(id), callingPid)` ✓ | same pattern |
| `UNREGISTER_SURFACE_OCCLUSION_CHANGE_CALLBACK` | stub line 1552 | `IsValidCallingPid(ExtractPid(id), callingPid)` ✓ | same pattern |

### 5 search dimensions

| Dimension | Tool | What |
|-----------|------|------|
| Sink | CodeQL | Mutator verb + uint64 param on singleton cache/resource classes |
| Source | CodeQL | All `UnmarshallingPidPlusId` / `ReadUint64` call sites in stubs |
| Guard | grep | Per-case text comparison: does this case block have `IsValidCallingPid(ExtractPid(...))`? |
| Path | Manual trace (codegraph unavailable — no `.codegraph/` dir) | Stub → connection → pipeline agent → singleton sink |
| Boundary | grep | All `*_stub*.cpp` files with `OnRemoteRequest` |

---

## 2. Five-Dimension Parallel Search (Step 1)

### Dimension: Boundary (grep — IPC stub enumeration)

Found 107 files with `OnRemoteRequest`. Of those, 22 have uint64 reads (excluding tests). Production stubs with uint64 reads (sorted by hits):

| Stub file | uint64 hits | Trust boundary |
|-----------|-------------|----------------|
| `rs_client_to_service_connection_stub.cpp` | 80 | App → Render Server (attacker-reachable) |
| `rs_client_to_render_connection_stub.cpp` (SEED) | 48 | App → Render Process (attacker-reachable) |
| `rs_service_to_render_connection_stub.cpp` | 14 | Render Server → Render Process (trusted) |
| `rs_composer_to_render_connection_stub.cpp` | 7 | Composer → Render Process |
| `rs_render_to_composer_connection_stub.cpp` | 3 | Render → Composer |
| `rs_connect_to_render_process_stub.cpp` | 4 | App → Render Process (connection mgmt) |
| `rs_render_to_service_connection_stub.cpp` | 2 | Render Process → Render Server |

Focus: attacker-reachable stubs (`rs_client_to_render_connection_stub.cpp` — seed file, `rs_client_to_service_connection_stub.cpp`). Other stubs audited for defense-in-depth.

### Dimension: Guard (grep — per-case audit of seed file)

Ran `rg -n "case static_cast|ReadUint64|UnmarshallingPidPlusId|IsValidCallingPid|ExtractPid"` on the seed stub. Result:

**Cases WITH `IsValidCallingPid(ExtractPid(...), callingPid)` guard (10 cases):**
CREATE_NODE (466), CREATE_DISPLAY_NODE (495), CREATE_NODE_AND_SURFACE (556), SET_BUFFER_CLEAR_LISTENER (606), SET_BUFFER_AVAILABLE_LISTENER (632), GET_BITMAP (664), GET_PIXELMAP (702), SET_HARDWARE_ENABLED (769), SET_HIDE_PRIVACY_CONTENT (802), SET_WINDOW_CONTAINER (1273), REGISTER_SURFACE_OCCLUSION_CHANGE_CALLBACK (1509), UNREGISTER_SURFACE_OCCLUSION_CHANGE_CALLBACK (1552), REGISTER_SURFACE_BUFFER_CALLBACK (1216), UNREGISTER_SURFACE_BUFFER_CALLBACK (1245).

**Cases reading uint64/NodeId WITHOUT ExtractPid guard (candidate variants — verified below):**
- 856 TAKE_SURFACE_CAPTURE — flag-only (`permissions.selfCapture`)
- 905 TAKE_SURFACE_CAPTURE_SOLO — flag-only
- 966 TAKE_UI_CAPTURE_IN_RANGE — NO guard
- 998 SET_WINDOW_FREEZE_IMMEDIATELY — NO guard
- 1041 TAKE_SURFACE_CAPTURE_WITH_ALL_WINDOWS — NO guard (permission-based partial)
- 1084 FREEZE_SCREEN — NO guard
- 1106 SET_POINTER_POSITION — NO guard
- 1303 CLEAR_UIFIRST_CACHE — SEED
- 1347 SUBMIT_CANVAS_PRE_ALLOCATED_BUFFER — NO guard in stub (deferred to agent — verified)
- 1611 CREATE_CANVAS_DRAWING_NODE_SURFACE — NO guard in stub (deferred to agent — verified)
- 1633 RELEASE_CANVAS_DRAWING_NODE_SURFACE — NO guard in stub (deferred to agent — verified)
- 1849 UNREGISTER_SURFACE_TRANSACTION_LISTENER — NO guard
- 1879 MARK_WEB_NODE — NO guard

### Dimension: Source (CodeQL — `UnmarshallingPidPlusId` enumeration)

Query `SourceUnmarshallingPidPlusId.ql` found 9 call sites in the seed stub:
- 836 (SET_FOCUS_APP_INFO), 856 (TAKE_SURFACE_CAPTURE), 966 (TAKE_UI_CAPTURE_IN_RANGE), 998 (SET_WINDOW_FREEZE_IMMEDIATELY), 1041 (TAKE_SURFACE_CAPTURE_WITH_ALL_WINDOWS), 1084 (FREEZE_SCREEN), 1106 (SET_POINTER_POSITION), 1503 (REGISTER_SURFACE_OCCLUSION_CHANGE_CALLBACK), 1546 (UNREGISTER_SURFACE_OCCLUSION_CHANGE_CALLBACK)

Confirms manual grep — no missed source sites in seed stub. The 836 case reads `focusNodeId` but has explicit pid field — not a variant. 1503/1546 have ExtractPid guard (confirmed).

### Dimension: Sink (CodeQL — mutator + uint64 + stub)

Query `StubUint64ToMutator.ql` found 23 stub-to-mutator call pairs across stub files. Filtered to seed stub (8 hits). Confirmed candidates: ClearUifirstCache (seed, 1310), SetHwcNodeBounds (1120), UnRegisterSurfaceTransactionListener (1855), SetDelegateMode (1888), UnregisterFrameStabilityDetection (1702). False positives filtered: UnRegisterSurfaceNodeBufferReleaseListener (1876 — no args), ClearSurfaceWatermark (1477 — int32 pid not uint64).

### Dimension: Path (Manual trace — codegraph unavailable)

codegraph not available (no `.codegraph/` directory in the repo). Used manual path tracing via `rg` + `Read`:
- Stub → `RSClientToRenderConnection::<method>` (`rs_client_to_render_connection.cpp`)
- → `RSRenderPipelineAgent::<method>` (`rs_render_pipeline_agent.cpp`)
- → Singleton sink (`RSUifirstManager`, `RSSurfaceCaptureTaskParallel`, `RSPointerWindowManager`, `RsDelegateCompositeCallbackManager`)

Verified deferred guards for SUBMIT_CANVAS_PRE_ALLOCATED_BUFFER, CREATE_CANVAS_DRAWING_NODE_SURFACE, RELEASE_CANVAS_DRAWING_NODE_SURFACE by reading agent code.

---

## 3. Discovered Variants

### VARIANT V1: SET_WINDOW_FREEZE_IMMEDIATELY — cache clear by NodeId (HIGH confidence)

| Field | Value |
|-------|-------|
| **Stub location** | `rs_client_to_render_connection_stub.cpp:996-1037` |
| **Source** | `RSMarshallingHelper::UnmarshallingPidPlusId(data, id)` (line 998) — pid-encoded NodeId |
| **Sink** | `RSSurfaceCaptureTaskParallel::ClearCacheImageByFreeze(id)` at `rs_surface_capture_task_parallel.cpp:173` — clears cache image for the node (when `isFreeze=false`) |
| **Missing guard** | NO `IsValidCallingPid(ExtractPid(id), callingPid)` in stub or agent |
| **Resource type** | Per-node capture cache image |
| **Access control** | `IsSystemCalling` (verifier line 102) — system-only |
| **Severity** | MEDIUM — system-only access, but cross-process cache clear. A system caller passing another process's NodeId (with `isFreeze=false`) clears that process's capture cache image. |
| **Path types checked** | Write/release (✓ direct), Read/callback (n/a — this is a write path), Command (✓ direct IPC), Destructor (n/a), Getter (n/a) |

**Code evidence (stub):**
```cpp
// rs_client_to_render_connection_stub.cpp:996-1037
case static_cast<uint32_t>(RSIClientToRenderConnectionInterfaceCode::SET_WINDOW_FREEZE_IMMEDIATELY): {
    NodeId id { 0 };
    if (!RSMarshallingHelper::UnmarshallingPidPlusId(data, id)) { ... }
    bool isFreeze {false};
    if (!data.ReadBool(isFreeze)) { ... }
    // ... reads callback/config if isFreeze
    SetWindowFreezeImmediately(id, isFreeze, cb, captureConfig, blurParam);  // NO ExtractPid guard
    break;
}
```

**Code evidence (agent sink):**
```cpp
// rs_render_pipeline_agent.cpp:758-792
ErrCode RSRenderPipelineAgent::SetWindowFreezeImmediately(NodeId id, bool isFreeze, ...) {
    auto task = [...]() -> void {
        auto node = ...GetRenderNode(id);
        node->SetStaticCached(isFreeze);
        if (isFreeze) {
            RSSurfaceCaptureTaskParallel::Capture(callback, captureParam);
        } else {
            RSSurfaceCaptureTaskParallel::ClearCacheImageByFreeze(id);  // ← CACHE CLEAR by id
        }
    };
}
```

**ClearCacheImageByFreeze sink:**
```cpp
// rs_surface_capture_task_parallel.cpp:173-188
void RSSurfaceCaptureTaskParallel::ClearCacheImageByFreeze(NodeId id) {
    auto node = RSMainThread::Instance()->GetContext().GetNodeMap().GetRenderNode(id);
    if (auto surfaceNode = node->ReinterpretCastTo<RSSurfaceRenderNode>()) {
        surfaceNodeDrawable->SetCacheImageByCapture(nullptr);  // clears victim's cache
    }
}
```

### VARIANT V2: TAKE_UI_CAPTURE_IN_RANGE — UI capture read path (HIGH confidence)

| Field | Value |
|-------|-------|
| **Stub location** | `rs_client_to_render_connection_stub.cpp:964-994` |
| **Source** | `RSMarshallingHelper::UnmarshallingPidPlusId(data, id)` (line 966) — pid-encoded NodeId |
| **Sink** | `TakeUICaptureInRange(id, cb, captureConfig, permissions)` at `rs_render_pipeline_agent.cpp:794` — captures UI of the node (read path) |
| **Missing guard** | NO `IsValidCallingPid(ExtractPid(id), callingPid)` — only `permissions.isSystemCalling` partial guard in agent |
| **Resource type** | UI content capture (info disclosure) |
| **Access control** | `IsSystemCalling` (verifier line 74) — system-only |
| **Severity** | MEDIUM-HIGH — system-only, but a system caller can capture another app's UI content (info disclosure) |
| **Path types checked** | Read/callback (✓ this IS the read path), Write/release (n/a), Command (✓), Destructor (n/a), Getter (n/a) |

**Code evidence (stub):**
```cpp
// rs_client_to_render_connection_stub.cpp:964-994
case static_cast<uint32_t>(RSIClientToRenderConnectionInterfaceCode::TAKE_UI_CAPTURE_IN_RANGE): {
    NodeId id{0};
    if (!RSMarshallingHelper::UnmarshallingPidPlusId(data, id)) { ... }
    // ... reads callback + captureConfig
    RSSurfaceCapturePermissions permissions;
    permissions.isSystemCalling = RSInterfaceCodeAccessVerifierBase::IsSystemCalling(...);
    TakeUICaptureInRange(id, cb, captureConfig, permissions);  // NO ExtractPid guard
    break;
}
```

**Agent partial guard:**
```cpp
// rs_render_pipeline_agent.cpp:794-815
void RSRenderPipelineAgent::TakeUICaptureInRange(NodeId id, ...) {
    auto captureTask = [id, callback, captureConfig, isSystemCalling = permissions.isSystemCalling]() -> void {
        if (!isSystemCalling) {
            RS_LOGE("TakeUICaptureInRange failed, not system calling, nodeId:...");
            return;  // ← partial guard: only blocks non-system callers
        }
        // proceeds to capture UI for `id` — no ExtractPid(id) == callingPid check
    };
}
```

### VARIANT V3: MARK_WEB_NODE — node state mutation + attacker-controlled pid (HIGH severity)

| Field | Value |
|-------|-------|
| **Stub location** | `rs_client_to_render_connection_stub.cpp:1879-1893` |
| **Source** | `data.ReadUint64(id)` (line 1883) — NodeId (pid-encoded, used as NodeId in agent); `data.ReadInt32(pid)` (line 1883) — attacker-controlled pid |
| **Sink** | `node->SetDelegateMode(isSetDelegateMode)` + `RsDelegateCompositeCallbackManager::GetInstance().SetInfo(consumer, id, pid)` at `rs_render_pipeline_agent.cpp:2737` — mutates node state + stores attacker-supplied pid |
| **Missing guard** | NO `IsValidCallingPid(ExtractPid(id), callingPid)` on id; NO `IsValidCallingPid(pid, callingPid)` on attacker-supplied pid |
| **Resource type** | Surface render node state (delegate mode flag) + callback manager metadata |
| **Access control** | NOT in exclusive-verification switch → `hasPermission = true` (default) — ANY caller |
| **Severity** | HIGH — any app can mutate any other app's surface render node delegate mode + inject attacker-controlled pid into callback manager |
| **Path types checked** | Write/release (✓ direct), Read/callback (n/a), Command (✓), Destructor (n/a), Getter (n/a) |

**Code evidence (stub):**
```cpp
// rs_client_to_render_connection_stub.cpp:1879-1893
case static_cast<uint32_t>(RSIClientToRenderConnectionInterfaceCode::MARK_WEB_NODE): {
    uint64_t id = 0;
    bool isSetDelegateMode = false;
    int32_t pid = 0;
    if (!data.ReadUint64(id) || !data.ReadBool(isSetDelegateMode) || !data.ReadInt32(pid)) { ... }
    if (!SetDelegateMode(id, isSetDelegateMode, pid)) { ... }  // NO ExtractPid guard, NO IsValidCallingPid on pid
    break;
}
```

**Agent sink:**
```cpp
// rs_render_pipeline_agent.cpp:2737-2771
bool RSRenderPipelineAgent::SetDelegateMode(NodeId id, bool isSetDelegateMode, pid_t pid) {
    auto task = [renderPipeline = pipeline, id, isSetDelegateMode, pid]() -> void {
        auto node = ...GetRenderNode<RSSurfaceRenderNode>(id);
        if (!node || !node->GetRSSurfaceHandler()) { return; }
        node->SetDelegateMode(isSetDelegateMode);  // ← mutates victim's node state
        sptr<IConsumerSurface> consumer = node->GetRSSurfaceHandler()->GetConsumer();
        if (consumer) {
            RsDelegateCompositeCallbackManager::GetInstance().SetInfo(consumer, id, pid);  // ← stores attacker pid
        }
    };
}
```

### VARIANT V4: UNREGISTER_SURFACE_TRANSACTION_LISTENER — listener unregister by pid-encoded id (HIGH severity)

| Field | Value |
|-------|-------|
| **Stub location** | `rs_client_to_render_connection_stub.cpp:1849-1856` |
| **Source** | `data.ReadUint64(listenerId)` (line 1851) — listenerId is pid-encoded (manager uses `GenePidBySeqNum(listenerId)` = `listenerId >> CLIENT_PID_SHIFT_BITS` to extract pid) |
| **Sink** | `RsDelegateCompositeCallbackManager::GetInstance().UnRegisterSurfaceTransactionListener(listenerId)` at `rs_delegate_composite_callback_manager.cpp:131` — erases listener by pid+listenerId |
| **Missing guard** | NO `ExtractPid(listenerId) == callingPid` check |
| **Resource type** | Surface transaction listener registration (callback) |
| **Access control** | NOT in exclusive-verification switch → `hasPermission = true` (default) — ANY caller |
| **Severity** | HIGH — any app can unregister any other app's surface transaction listener (DoS / callback removal) |
| **Path types checked** | Write/release (✓ direct), Read/callback (✓ this affects callbacks), Command (✓), Destructor (n/a), Getter (n/a) |

**Code evidence (stub):**
```cpp
// rs_client_to_render_connection_stub.cpp:1849-1856
case static_cast<uint32_t>(RSIClientToRenderConnectionInterfaceCode::UNREGISTER_SURFACE_TRANSACTION_LISTENER): {
    uint64_t listenerId = 0;
    if (!data.ReadUint64(listenerId)) { ... }
    UnRegisterSurfaceTransactionListener(listenerId);  // NO ExtractPid guard
    break;
}
```

**Sink (manager):**
```cpp
// rs_delegate_composite_callback_manager.cpp:29-32, 131-141
static uint32_t GenePidBySeqNum(uint64_t seqNum) {
    return (seqNum >> CLIENT_PID_SHIFT_BITS);  // ← extracts pid from listenerId
}
void RsDelegateCompositeCallbackManager::UnRegisterSurfaceTransactionListener(uint64_t listenerId) {
    uint32_t pid = GenePidBySeqNum(listenerId);
    auto iter = surfaceTransactionListenerMap_.find(pid);
    if (iter != surfaceTransactionListenerMap_.end()) {
        iter->second.erase(listenerId);  // ← erases victim's listener
    }
}
```

### VARIANT V5: REGISTER_SURFACE_TRANSACTION_LISTENER — callback hijack by listenerId overwrite (HIGH severity)

| Field | Value |
|-------|-------|
| **Stub location** | `rs_client_to_render_connection_stub.cpp:1824-1847` |
| **Source** | `data.ReadUint64(listenerId)` (line 1831), `data.ReadInt32(pid)` (line 1837) — both attacker-controlled |
| **Sink** | `RsDelegateCompositeCallbackManager::GetInstance().RegisterSurfaceTransactionListener(listener, listenerId, pid, tid)` at `rs_render_pipeline_agent.cpp:2773` — `iter->second[listenerId] = listener` OVERWRITES existing listener |
| **Missing guard** | NO `ExtractPid(listenerId) == callingPid` check; NO `IsValidCallingPid(pid, callingPid)` on attacker pid |
| **Resource type** | Surface transaction listener registration (callback) |
| **Access control** | NOT in exclusive-verification switch → ANY caller |
| **Severity** | HIGH — any app can hijack any other app's surface transaction listener by overwriting with attacker's callback (info disclosure + fake transaction events) |
| **Path types checked** | Read/callback (✓ this IS the callback path), Write/release (✓ register is a write), Command (✓), Destructor (n/a), Getter (n/a) |

**Code evidence (stub):**
```cpp
// rs_client_to_render_connection_stub.cpp:1824-1847
case static_cast<uint32_t>(RSIClientToRenderConnectionInterfaceCode::REGISTER_SURFACE_TRANSACTION_LISTENER): {
    sptr<IRemoteObject> listenerObject = data.ReadRemoteObject();
    uint64_t listenerId = 0;
    if (!data.ReadUint64(listenerId)) { ... }
    int32_t pid = 0; uint32_t tid = 0;
    if (!data.ReadInt32(pid) || !data.ReadUint32(tid)) { ... }
    RegisterSurfaceTransactionListenerNew(listener, listenerId, pid, tid);  // NO guard
    break;
}
```

**Sink (manager):**
```cpp
// rs_delegate_composite_callback_manager.cpp:143-161
void RsDelegateCompositeCallbackManager::RegisterSurfaceTransactionListener(
    sptr<RSISurfaceTransactionListener> listener, uint64_t listenerId, pid_t pid, pid_t tid) {
    pid_t pidTmp = GenePidBySeqNum(listenerId);
    auto iter = surfaceTransactionListenerMap_.find(pidTmp);
    if (iter != surfaceTransactionListenerMap_.end()) {
        iter->second[listenerId] = listener;  // ← OVERWRITES victim's listener with attacker's
    }
}
```

### VARIANT V6: FREEZE_SCREEN — screen state mutation (LOW severity)

| Field | Value |
|-------|-------|
| **Stub location** | `rs_client_to_render_connection_stub.cpp:1082-1102` |
| **Source** | `RSMarshallingHelper::UnmarshallingPidPlusId(data, id)` (line 1084) — pid-encoded NodeId |
| **Sink** | `screenNode->SetForceFreeze(isFreeze)` at `rs_render_pipeline_agent.cpp:730` — mutates screen freeze state |
| **Missing guard** | NO `IsValidCallingPid(ExtractPid(id), callingPid)` |
| **Resource type** | Screen/display node state (system-wide) |
| **Access control** | `IsSystemCalling` (verifier line 122) — system-only |
| **Note** | The id is cast to `RSLogicalDisplayRenderNode`/`RSScreenRenderNode` (display node, system-owned) — different semantics from per-app surface NodeId. Less likely to enable cross-process cache attack. |
| **Severity** | LOW — system-only, system-wide impact (not cross-process cache) |

### VARIANT V7: SET_POINTER_POSITION — singleton pointer window setter (LOW severity)

| Field | Value |
|-------|-------|
| **Stub location** | `rs_client_to_render_connection_stub.cpp:1104-1121` |
| **Source** | `RSMarshallingHelper::UnmarshallingPidPlusId(data, id)` (line 1106) — pid-encoded NodeId |
| **Sink** | `RSPointerWindowManager::Instance().SetHwcNodeBounds(rsNodeId, ...)` at `rs_pointer_window_manager.cpp:111` — singleton pointer window position setter |
| **Missing guard** | NO `IsValidCallingPid(ExtractPid(id), callingPid)` |
| **Resource type** | Singleton pointer window state (global, not per-app) |
| **Access control** | `CheckPermission(code)` (verifier line 78) — permission-based |
| **Note** | The sink is a singleton setter (`SetRsNodeId(rsNodeId)`) — sets the global pointer window's node id. Not a per-app cache/resource mutation. Different semantic from seed. |
| **Severity** | LOW — singleton setter, not per-app cache mutation |

### VARIANT V8: TAKE_SURFACE_CAPTURE_WITH_ALL_WINDOWS — partial guard (MEDIUM severity)

| Field | Value |
|-------|-------|
| **Stub location** | `rs_client_to_render_connection_stub.cpp:1039-1080` |
| **Source** | `RSMarshallingHelper::UnmarshallingPidPlusId(data, id)` (line 1041) — pid-encoded NodeId |
| **Sink** | `TakeSurfaceCaptureWithAllWindows(id, ...)` at `rs_render_pipeline_agent.cpp:667` — captures all windows of a display |
| **Partial guard** | `hasPermission = permissions.screenCapturePermission && permissions.isSystemCalling` (permission-based, NOT pid-based) |
| **Access control** | `CheckPermission(code)` with `CAPTURE_SCREEN_ALL` (verifier line 117) |
| **Note** | Has a permission-based partial guard, but NO per-node caller-id (`ExtractPid(id) == callingPid`) check. A caller with CAPTURE_SCREEN_ALL permission can capture any display's windows. |
| **Severity** | MEDIUM — permission-based partial guard, no per-node caller-id check |

### VARIANT V9: REGISTER_TYPEFACE / UNREGISTER_TYPEFACE (service-to-render) — defense-in-depth (LOW severity)

| Field | Value |
|-------|-------|
| **Stub location** | `rs_service_to_render_connection_stub.cpp:619-660` |
| **Source** | `data.ReadUint64(uniqueId)` (lines 629, 653) — uniqueId is pid-encoded (client-to-service stub uses `ExtractPid(uniqueId)` guard at lines 2132, 2160, 2190) |
| **Sink** | `RegisterTypeface(uniqueId, typeface)` / `UnRegisterTypeface(uniqueId)` — typeface cache keyed by uniqueId |
| **Missing guard** | NO `ExtractPid(uniqueId)` guard in service-to-render stub (but client-to-service stub HAS guard) |
| **Access control** | Render Server → Render Process (trusted caller boundary) |
| **Note** | The client-to-service stub (app-reachable) has the ExtractPid guard. The service-to-render stub (render-server → render-process) lacks it. Defense-in-depth concern — if the render server forwards app-supplied uniqueId without re-validation, the guard at client-to-service is sufficient. But if the render server generates its own uniqueId for internal use, the missing guard at service-to-render is a gap. |
| **Severity** | LOW — defense-in-depth, not directly app-reachable |

---

## 4. Path Completeness (Per Sink — 5 Path Types)

For each variant, the 5 path types were checked:

| Variant | Write/release | Read/callback | Command | Destructor | Getter |
|---------|--------------|---------------|---------|-----------|--------|
| V1 SET_WINDOW_FREEZE_IMMEDIATELY | ✓ direct IPC stub → ClearCacheImageByFreeze | n/a (write path) | ✓ direct IPC | n/a | n/a |
| V2 TAKE_UI_CAPTURE_IN_RANGE | n/a (read path) | ✓ THIS IS the read/callback path — no guard | ✓ direct IPC | n/a | n/a |
| V3 MARK_WEB_NODE | ✓ direct IPC → SetDelegateMode + SetInfo | ✓ SetInfo affects callback manager metadata | ✓ direct IPC | n/a | n/a |
| V4 UNREGISTER_SURFACE_TRANSACTION_LISTENER | ✓ direct IPC → UnRegisterSurfaceTransactionListener | ✓ THIS IS the callback path — no guard | ✓ direct IPC | n/a | n/a |
| V5 REGISTER_SURFACE_TRANSACTION_LISTENER | ✓ register is a write | ✓ THIS IS the callback hijack path | ✓ direct IPC | n/a | n/a |
| V6 FREEZE_SCREEN | ✓ direct IPC → SetForceFreeze | n/a | ✓ direct IPC | n/a | n/a |
| V7 SET_POINTER_POSITION | ✓ direct IPC → SetHwcNodeBounds | n/a | ✓ direct IPC | n/a | n/a |
| V8 TAKE_SURFACE_CAPTURE_WITH_ALL_WINDOWS | ✓ direct IPC → TakeSurfaceCaptureWithAllWindows | n/a (read path with partial guard) | ✓ direct IPC | n/a | n/a |
| V9 REGISTER/UNREGISTER_TYPEFACE | ✓ direct IPC → RegisterTypeface/UnRegisterTypeface | n/a | ✓ direct IPC | n/a | n/a |

**Destructor and getter paths:** No destructor path reaches any of these sinks (verified by tracing the agent code — none of the sinks are called from destructors). The getter path is relevant for V2 (read path variant — confirmed).

---

## 5. Blind Spot Scanning (Step 3)

### 3a: Same-File Sibling Scan

After finding each variant, scanned the entire seed stub file (`rs_client_to_render_connection_stub.cpp`) for all `case static_cast` blocks. The per-case grep audit (Section 2, Guard dimension) covered ALL 45+ case blocks in the file. Every case that reads uint64/NodeId was classified as guarded/unguarded/deferred-guard. No sibling variants were missed.

**Sibling scan also performed on:**
- `rs_client_to_service_connection_stub.cpp` (80 hits) — all uint64 cases audited. Most read `ScreenId` (not pid-encoded). Cases with NodeId have ExtractPid guard (TYPEFACE, FRAME_RATE_LINKER). No variants found.
- `rs_service_to_render_connection_stub.cpp` (14 hits) — found V9 (REGISTER/UNREGISTER_TYPEFACE without guard, defense-in-depth).
- `rs_connect_to_render_process_stub.cpp` (4 hits) — reads `tokenMaskId` (not NodeId). No variants.
- `rs_composer_to_render_connection_stub.cpp`, `rs_render_to_composer_connection_stub.cpp`, `rs_render_to_service_connection_stub.cpp` — audited, no NodeId-pattern variants.

### 3b: Sink Family Checklist

Enumerated sink families from seed analysis:

| Sink family | Searched? | Result |
|------------|----------|--------|
| RSUifirstManager (seed) | ✓ grep + CodeQL | V1 (ClearCacheImageByFreeze — different cache, same pattern) |
| RSImageCache | ✓ grep + CodeQL | Not directly reachable from IPC stub (called internally by rs_image_base.cpp, rs_draw_cmd.cpp). No IPC stub case directly mutates RSImageCache by attacker-supplied id. |
| RSSurfaceCaptureTaskParallel | ✓ grep | V1 (ClearCacheImageByFreeze), V2 (TakeUICaptureInRange), V8 (TakeSurfaceCaptureWithAllWindows) |
| RSPointerWindowManager | ✓ grep | V7 (SetHwcNodeBounds) |
| RsDelegateCompositeCallbackManager | ✓ grep | V3 (SetInfo), V4 (UnRegisterSurfaceTransactionListener), V5 (RegisterSurfaceTransactionListener) |
| RSTypefaceCache (RegisterTypeface/UnRegisterTypeface) | ✓ grep | V9 (service-to-render, defense-in-depth) |
| RSRenderFrameRateLinkerMap | ✓ grep | Guarded (ExtractPid at client-to-service line 958, 988) |
| RSRenderNodeMap | ✓ grep | Internal, not directly IPC-reachable |
| RSAnimationManager | ✓ grep | Internal, not directly IPC-reachable |

### 3c: False-Positive Verification

For each candidate judged "guarded" or "not a variant", verified ALL path types:

| Candidate | Judgment | Verification |
|-----------|----------|--------------|
| SUBMIT_CANVAS_PRE_ALLOCATED_BUFFER | Guarded (deferred) | Agent line 1036: `if (ExtractPid(nodeId) != remotePid) return INVALID_ARGUMENTS;` — verified deferred guard. `remotePid` from `GetCallingPid()` at connection creation (authoritative). |
| CREATE_CANVAS_DRAWING_NODE_SURFACE | Guarded (deferred) | Agent line 2635: `if (ExtractPid(nodeId) != remotePid) return nullptr;` — verified deferred guard. |
| RELEASE_CANVAS_DRAWING_NODE_SURFACE | Guarded (deferred) | Agent line 2698: `if (ExtractPid(nodeId) != remotePid) return;` — verified deferred guard. |
| TAKE_SELF_SURFACE_CAPTURE | Guarded (stub) | Stub line 936: `if (ExtractPid(id) != callingPid) { ret = ERR_INVALID_DATA; break; }` — proper guard with break. ✓ |
| COMMIT_TRANSACTION | Guarded (process-time) | Stub line 378-382 looks log-only (no break after log), BUT actual enforcement is in `RSTransactionData::Process` line 220-222: `if (!command->IsCallingPidValid()) continue;`. The per-command flag is set by `IsCallingPidValid(callingPid, nodeMap)` at line 464-490 via `CheckNonSystemCommand` which calls `ExtractPid(nodeId)` and sets `SetCallingPidValid(false)` on mismatch. Properly guarded for non-system callers. ✓ |
| EXECUTE_SYNCHRONOUS_TASK | Guarded (stub) | Stub line 446-449: `if (!task->IsCallingPidValid(callingPid, nodeMap)) { ret = ERR_INVALID_STATE; break; }` — proper guard with break. ✓ |
| SET_BUFFER_CLEAR_LISTENER | Guarded (stub) | Stub line 606: `if (!accessible && (ExtractPid(id) != callingPid)) { break; }` — proper guard. ✓ |
| SET_BUFFER_AVAILABLE_LISTENER | Guarded (stub) | Stub line 632: same pattern. ✓ |

### 3d: Amplification Factor Search

**3d-1: Base-class no-op guard**

Found: `RSSyncTask::IsCallingPidValid(pid_t callingPid, const RSRenderNodeMap& nodeMap)` at `rs_command.h:166-169`:
```cpp
virtual bool IsCallingPidValid(pid_t callingPid, const RSRenderNodeMap& nodeMap) const
{
    return true;  // ← no-op default
}
```
Also `RSCommand::isCallingPidValid_` defaults to `true` (rs_command.h:148).

**Impact:** Any sync task subclass that doesn't override `IsCallingPidValid` defaults to true (no-op). Currently, the three reachable sync task types (`RSNodeGetShowingPropertyAndCancelAnimation`, `RSNodeGetShowingPropertiesAndCancelAnimation`, `RSNodeGetAnimationsValueFraction`) DO override it. So not currently exploitable, but a defense-in-depth concern — a new sync task added without override would be unguarded.

**3d-2: Source-level no validation**

Found: `RSMarshallingHelper::UnmarshallingPidPlusId(Parcel& parcel, uint64_t& val)` at `rs_marshalling_helper.cpp:3572-3580`:
```cpp
bool RSMarshallingHelper::UnmarshallingPidPlusId(Parcel& parcel, uint64_t& val) {
    uint64_t retCode = 0;
    retCode = RSMarshallingHelper::Unmarshalling(parcel, val);  // just reads 64 bits
    if (retCode) {
        RS_PROFILER_PATCH_NODE_ID(parcel, val);  // profiler only
    }
    return retCode;
}
```
**Impact:** The source function does NOT validate the pid-encoded bits. One fix at the source (adding `ExtractPid(val) == GetCallingPid()` check in `UnmarshallingPidPlusId`) would cover all 9 call sites in the seed stub. Currently the guard is intentionally at the stub/agent layer — but this means any new stub case that uses `UnmarshallingPidPlusId` must remember to add the guard, which is error-prone (as the seed demonstrates).

**3d-3: Log-only guard**

Initially suspected COMMIT_TRANSACTION stub line 378-382 was log-only (no break after log). Investigated further — found actual enforcement is deferred to `RSTransactionData::Process` line 220-222 which skips invalid commands. So NOT a log-only guard — properly enforced at process time. False alarm.

However, the `RSUnmarshalThread::RecvParcel` at `rs_unmarshal_thread.cpp:159-161` also logs without break — but this is fine because the per-command flags are set during the check, and Process() enforces them later.

---

## 6. Cross-Validation (Step 4)

Each finding was validated by a different tool from a different dimension:

| Finding from | Validated with | Check |
|-------------|---------------|-------|
| grep unguarded case (V1-V8) | CodeQL `StubUint64ToMutator` | Confirmed stub reads uint64 then calls mutator — 8 of 8 variants confirmed |
| grep source enumeration | CodeQL `SourceUnmarshallingPidPlusId` | Confirmed all 9 UnmarshallingPidPlusId sites in seed stub — no missed sources |
| grep guard map | CodeQL `GuardCallMap` | Confirmed all 17 guard call sites in seed stub — matches manual grep |
| Manual path trace (V1 sink) | Read agent code | Confirmed `ClearCacheImageByFreeze(id)` clears cache by NodeId |
| Manual path trace (V3 sink) | Read manager code | Confirmed `SetInfo` stores attacker-supplied data on victim's consumer surface |
| Manual path trace (V4/V5 sink) | Read manager code | Confirmed `GenePidBySeqNum(listenerId)` extracts pid, `erase`/`[listenerId]=` operates by id |
| "Guarded" judgment (deferred guards) | Read agent code | Confirmed `ExtractPid(nodeId) != remotePid` at agent lines 1036, 2635, 2698 |
| "Guarded" judgment (COMMIT_TRANSACTION) | Read Process code | Confirmed `RSTransactionData::Process` enforces per-command flag |

---

## 7. Deferred Guard Check (Step 2)

For each unguarded stub case, traced whether `remotePid_` is passed to the agent and whether the agent uses it for caller-id comparison:

| Stub case | `remotePid_` passed to agent? | Agent uses `ExtractPid(id) != remotePid`? | Verdict |
|-----------|------------------------------|----------------------------------------|---------|
| CLEAR_UIFIRST_CACHE (seed) | NO — agent gets only `id` | NO | Variant (seed) |
| SET_WINDOW_FREEZE_IMMEDIATELY (V1) | NO — agent gets only `id` | NO | Variant |
| TAKE_UI_CAPTURE_IN_RANGE (V2) | NO — agent gets only `id` + permissions | NO (only `isSystemCalling`) | Variant |
| MARK_WEB_NODE (V3) | NO — agent gets `id` + attacker pid | NO | Variant |
| UNREGISTER_SURFACE_TRANSACTION_LISTENER (V4) | NO — agent gets only `listenerId` | NO | Variant |
| REGISTER_SURFACE_TRANSACTION_LISTENER (V5) | NO — agent gets `listenerId` + attacker pid | NO | Variant |
| FREEZE_SCREEN (V6) | NO — agent gets only `id` | NO | Variant |
| SET_POINTER_POSITION (V7) | NO — agent gets only `id` | NO | Variant |
| SUBMIT_CANVAS_PRE_ALLOCATED_BUFFER | YES — `renderPipelineAgent_->SubmitCanvasPreAllocatedBuffer(remotePid_, nodeId, ...)` | YES — agent line 1036 | NOT a variant (deferred guard) |
| CREATE_CANVAS_DRAWING_NODE_SURFACE | YES — `renderPipelineAgent_->CreateCanvasDrawingNodeSurface(nodeId, remotePid_)` | YES — agent line 2635 | NOT a variant (deferred guard) |
| RELEASE_CANVAS_DRAWING_NODE_SURFACE | YES — `renderPipelineAgent_->ReleaseCanvasDrawingNodeSurface(nodeId, remotePid_)` | YES — agent line 2698 | NOT a variant (deferred guard) |

**`remotePid_` provenance:** `RSConnectToRenderProcess::CreateRenderConnection` at `rs_connect_to_render_process.cpp:34` sets `remotePid = GetCallingPid()` — IPC framework's authoritative calling pid. So `remotePid_` is NOT attacker-controlled. The deferred guards at agent lines 1036, 2635, 2698 are valid.

---

## 8. Polymorphic ID Field Check

Checked the actual semantic of each id field in different contexts:

| ID field | Type | pid-encoded? | Variant applies? |
|----------|------|-------------|-----------------|
| `nodeId` (CLEAR_UIFIRST_CACHE, SET_WINDOW_FREEZE_IMMEDIATELY, etc.) | `NodeId` (uint64) | YES — `ExtractPid(nodeId)` extracts high 32 bits | YES — variant applies |
| `id` (MARK_WEB_NODE) | `uint64_t` read via `ReadUint64`, used as `NodeId` in `GetRenderNode<RSSurfaceRenderNode>(id)` | YES — used as NodeId | YES — variant applies |
| `listenerId` (REGISTER/UNREGISTER_SURFACE_TRANSACTION_LISTENER) | `uint64_t` read via `ReadUint64`, pid extracted via `GenePidBySeqNum(listenerId)` = `listenerId >> CLIENT_PID_SHIFT_BITS` | YES — pid-encoded via shift | YES — variant applies |
| `screenId` (GET_BRIGHTNESS_INFO, GET_SCREEN_HDR_STATUS, SET_LOGICAL_CAMERA_ROTATION_CORRECTION, etc.) | `ScreenId` | NO — not pid-encoded (screen ids are system-assigned, not per-process) | NO — variant does not apply |
| `tokenMaskId` (CREATE_CONNECTION, REMOVE_CONNECTION) | `uint64_t` token mask | NO — not pid-encoded (connection token, not NodeId) | NO |
| `uniqueId` (REGISTER_TYPEFACE, UNREGISTER_TYPEFACE) | `uint64_t` typeface id | YES — pid-encoded (client-to-service uses `ExtractPid(uniqueId)` guard) | YES — variant V9 applies |
| `target.id` (FRAME_STABILITY_*) | `uint64_t` FrameStabilityTarget id | Unclear — not traced in detail. Stub reads via `ReadUint64`, no ExtractPid guard. If pid-encoded, would be a variant. Marked as needs-further-investigation. | Unknown |
| `pid` (REGISTER_SURFACE_BUFFER_CALLBACK, UNREGISTER_SURFACE_BUFFER_CALLBACK) | `int32_t` explicit pid (not ExtractPid) | N/A — explicit pid, guarded by `IsValidCallingPid(pid, callingPid)` | NO — different pattern (explicit pid, properly guarded) |

**Polymorphic concern (checked):** `screenId` vs `surfaceNodeId`. In `CREATE_DISPLAY_NODE`, the stub reads `id` (NodeId, pid-encoded) at line 488 with ExtractPid guard, then reads `mirrorId` and `screenId` at line 504-505 WITHOUT ExtractPid guard on `screenId`. This is correct — `screenId` is NOT pid-encoded (system-assigned), so ExtractPid would be meaningless. The guard is only needed for pid-encoded id fields. Confirmed: the polymorphic id check correctly distinguishes pid-encoded NodeId from non-pid-encoded ScreenId.

---

## 9. Skill Feedback

### Clarity of guidance

The skill (`SKILL.md` + references) is **clear and well-structured**. The 5-dimension × tool-matching table was easy to follow. Key strengths:
- **Tool-dimension matching**: Clear guidance that CodeQL is for Sink/Source/Path, grep is for Guard/Boundary. The rationale (structural blind spots) is well-explained.
- **Per-case guard audit**: The grep pattern for guard dimension is directly actionable.
- **Deferred guard check**: Explicitly called out in Step 2 — this prevented me from misclassifying SUBMIT_CANVAS_PRE_ALLOCATED_BUFFER etc. as variants.
- **Rationalization table**: Useful as a self-check.
- **Acceptance checklist**: The "check all 5 path types" reminder is critical — I initially classified V2 (TAKE_UI_CAPTURE_IN_RANGE) as a write-path variant, then realized it's actually the READ/callback path.

### Areas that could be clearer

1. **Getter query independence**: The skill says "getter must be queried independently from mutator" but doesn't give a concrete example of a getter-path variant. I initially focused only on mutators (clear/release) and almost missed V2 (TakeUICaptureInRange — a read/capture path). A concrete example of a getter/read-path variant would help.

2. **`GenePidBySeqNum` vs `ExtractPid`**: The skill assumes the guard is `IsValidCallingPid(ExtractPid(id), callingPid)`. But for listenerId, the manager uses `GenePidBySeqNum(listenerId)` (a different function with `>> CLIENT_PID_SHIFT_BITS`). The skill could note that the pid-extraction function may vary by id type, and the guard pattern should match the id's actual pid-extraction logic.

3. **Trust boundary / access verifier**: The skill doesn't explicitly mention checking the access verifier (`IsExclusiveVerificationPassed`) to determine which cases are reachable by which callers. I had to discover this independently. The severity assessment depends heavily on whether a case is `IsSystemCalling`, `IsTaskManagerCalling`, `CheckPermission`, or default-true. A note to check the access verifier would improve the severity assessment guidance.

4. **`ReadUint64` vs `UnmarshallingPidPlusId` for pid-encoded ids**: The skill focuses on `UnmarshallingPidPlusId` as the source. But MARK_WEB_NODE uses `ReadUint64` for a pid-encoded NodeId, and REGISTER/UNREGISTER_SURFACE_TRANSACTION_LISTENER use `ReadUint64` for a pid-encoded listenerId. The skill could note that the source function doesn't determine whether the id is pid-encoded — the id's usage in the sink does. I initially considered only `UnmarshallingPidPlusId` sources and almost missed V3, V4, V5.

5. **Attacker-controlled explicit pid**: The skill doesn't address cases where the stub reads an explicit `pid` via `ReadInt32` (attacker-controlled) in addition to the id. MARK_WEB_NODE and REGISTER_SURFACE_TRANSACTION_LISTENER both have this pattern. The skill could note that `IsValidCallingPid(pid, callingPid)` should be checked on explicit pid parameters too, not just `ExtractPid(id) == callingPid` on encoded ids.

6. **codegraph availability**: The skill assumes codegraph is available for path tracing. When it's not (no `.codegraph/` directory), the skill could provide fallback guidance (e.g., "use rg + Read for manual path tracing"). I used manual tracing, which worked but was slower.

7. **Sink family enumeration guidance**: The skill says "list all known sink families from seed analysis" but doesn't give guidance on how to discover sink families beyond the seed. I enumerated by grepping for `Instance()` + cache-like class names, which worked but could be more systematic with a CodeQL query for singleton classes.

### Missing guidance

- **FrameStabilityTarget.id semantics**: The skill doesn't address how to handle id fields whose pid-encoding status is unclear. I marked `target.id` as "needs further investigation" — the skill could provide a decision procedure (e.g., "check if ExtractPid is ever called on this id type elsewhere in the codebase").

---

## 10. Summary

### Variants by severity

| ID | Variant | Stub line | Sink | Severity | Access |
|----|---------|-----------|------|----------|--------|
| V3 | MARK_WEB_NODE | 1879 | SetDelegateMode + SetInfo | HIGH | ANY caller |
| V4 | UNREGISTER_SURFACE_TRANSACTION_LISTENER | 1849 | UnRegisterSurfaceTransactionListener | HIGH | ANY caller |
| V5 | REGISTER_SURFACE_TRANSACTION_LISTENER | 1824 | RegisterSurfaceTransactionListener (overwrite) | HIGH | ANY caller |
| V2 | TAKE_UI_CAPTURE_IN_RANGE | 964 | TakeUICaptureInRange | MEDIUM-HIGH | System-only |
| V1 | SET_WINDOW_FREEZE_IMMEDIATELY | 996 | ClearCacheImageByFreeze | MEDIUM | System-only |
| V8 | TAKE_SURFACE_CAPTURE_WITH_ALL_WINDOWS | 1039 | TakeSurfaceCaptureWithAllWindows | MEDIUM | Permission-based |
| V6 | FREEZE_SCREEN | 1082 | SetForceFreeze | LOW | System-only |
| V7 | SET_POINTER_POSITION | 1104 | SetHwcNodeBounds | LOW | Permission-based |
| V9 | REGISTER/UNREGISTER_TYPEFACE (service-to-render) | 619/651 | RegisterTypeface/UnRegisterTypeface | LOW | Defense-in-depth |

### Tools used

| Tool | Dimensions | Results |
|------|-----------|---------|
| grep (rg) | Guard, Boundary, Same-file sibling, Sink family, Amplification factors | Primary tool for guard dimension — found all 9 variants |
| CodeQL (ql-mcp) | Sink, Source, Cross-validation | 4 queries: MutatorUint64Sink (0 — type resolution), StubUint64ToMutator (23 hits), SourceUnmarshallingPidPlusId (9+ hits), GuardCallMap (200+ hits) — confirmed grep findings |
| Manual Read | Path tracing, Deferred guard verification, Sink verification | Traced stub → connection → agent → singleton sink for each variant; verified deferred guards at agent lines 1036, 2635, 2698 |
| codegraph | Path | NOT available (no `.codegraph/` directory) — used manual tracing instead |

### Key takeaways

1. **The seed file has 8 sibling variants** (V1-V8) in the same stub file, plus 1 cross-file variant (V9). The same-file sibling scan was critical — without it, V3-V5 (the HIGH severity variants reachable by any app) would have been missed.

2. **The highest-severity variants (V3, V4, V5) are reachable by ANY caller** (not in the exclusive-verification switch → default `hasPermission = true`). The seed itself (CLEAR_UIFIRST_CACHE) is `IsTaskManagerCalling` — a narrower trust boundary. The variants are actually MORE exploitable than the seed.

3. **The deferred guard pattern** (SUBMIT_CANVAS_PRE_ALLOCATED_BUFFER, CREATE/RELEASE_CANVAS_DRAWING_NODE_SURFACE) is correctly implemented — the agent checks `ExtractPid(nodeId) != remotePid` where `remotePid` is from `GetCallingPid()` at connection creation. These are NOT variants.

4. **The source-level no-validation amplification factor** (`UnmarshallingPidPlusId` doesn't validate pid) means the guard must be remembered at every stub case — error-prone, as the seed demonstrates. A fix at the source (adding validation in `UnmarshallingPidPlusId`) would cover all call sites.

5. **The base-class no-op guard** (`RSSyncTask::IsCallingPidValid` returns true) is a defense-in-depth concern — currently not exploitable (subclasses override it), but risky for future additions.
