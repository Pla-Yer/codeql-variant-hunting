# 安全扫描报告

**扫描目标:** `graphic_2d` (OpenHarmony Render Service)
**发现问题总数:** 14
**扫描时间:** 2026-08-04 12:00
**种子漏洞:** CLEAR_UIFIRST_CACHE — RSImageCache/UifirstCache 跨进程访问，uniqueId 高 32 位 pid 未校验 callingPid

## 按严重程度汇总

| 严重程度 | 数量 |
|----------|-------|
| CRITICAL | 0 |
| HIGH | 5 |
| MEDIUM | 5 |
| LOW | 4 |
| **Total** | **14** |

## 按规则统计

| 规则 ID | 规则名称 | 数量 |
|----------|----------|-------|
| VULN-01 | Missing PID validation in CLEAR_UIFIRST_CACHE | 1 |
| VULN-02 | Missing PID validation in SET_POINTER_POSITION | 1 |
| VULN-03 | Missing PID validation in SET_LAYER_TOP_FOR_HARDWARE_COMPOSER | 1 |
| VULN-04 | Missing PID validation in FREEZE_SCREEN | 1 |
| VULN-05 | Missing PID validation in MARK_WEB_NODE | 1 |
| VULN-06 | Missing PID validation in SET_WINDOW_FREEZE_IMMEDIATELY | 1 |
| VULN-07 | Broken PID validation in SET_SURFACE_WATERMARK | 1 |
| VULN-08 | Broken PID validation in CLEAR_SURFACE_WATERMARK_FOR_NODES | 1 |
| VULN-09 | Missing PID validation in REGISTER_SURFACE_TRANSACTION_LISTENER | 1 |
| VULN-10 | Missing PID validation in UNREGISTER_SURFACE_TRANSACTION_LISTENER | 1 |
| VULN-11 | Partial PID validation in REGISTER_FRAME_STABILITY_DETECTION | 1 |
| VULN-12 | Missing ownership check in UNREGISTER_FRAME_STABILITY_DETECTION | 1 |
| VULN-13 | Partial PID validation in START_FRAME_STABILITY_COLLECTION | 1 |
| VULN-14 | Partial PID validation in UPDATE_FRAME_STABILITY_DETECTION | 1 |

## 按安全类别统计

| 安全类别 | 问题数 |
|---------|--------|
| 权限校验 (CWE-862) | 14 |

---

## HIGH Severity

#### HIGH-1: Missing PID validation in CLEAR_UIFIRST_CACHE — cross-process cache clear

**基本信息**

| 字段 | 值 |
|-------|-------|
| **规则 ID** | `VULN-01` |
| **规则名称** | Missing PID validation in CLEAR_UIFIRST_CACHE — cross-process cache access |
| **分类** | 权限校验 |
| **严重程度** | HIGH |
| **文件** | `rosen/modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp` |
| **行号** | 1303-1312 |
| **函数** | `RSClientToRenderConnectionStub::OnRemoteRequest::CLEAR_UIFIRST_CACHE` |
| **CWE** | CWE-862 (Missing Authorization) |

**问题描述**

【变体狩猎】【种子漏洞】CLEAR_UIFIRST_CACHE case 从 Parcel 读取 `uint64_t nodeId` 后直接调用 `ClearUifirstCache(nodeId)`。数据流路径：Stub → RSClientToRenderConnection::ClearUifirstCache → RSRenderPipelineAgent::ClearUifirstCache → `RSUifirstManager::Instance().AddMarkedClearCacheNode(id)`。全链路无 `IsValidCallingPid(ExtractPid(nodeId), callingPid)` 守卫。对比同文件 CREATE_NODE (line 466) 有 `isNonSystemCalling && !IsValidCallingPid(ExtractPid(nodeId), callingPid)` 守卫。

`ExtractPid` (rs_common_def.h:718) 提取 uint64 的高 32 位作为 pid。`IsValidCallingPid` (stub:263) 检查 `callingPid == getpid() || callingPid == pid`。种子漏洞缺失该校验。

**数据流分析**

- **SOURCE**: `data.ReadUint64(nodeId)` — Parcel 读取攻击者控制的 uint64 nodeId (stub:1305)
- **PROPAGATION**: `ClearUifirstCache(nodeId)` → `renderPipelineAgent_->ClearUifirstCache(id)` → `RSUifirstManager::Instance().AddMarkedClearCacheNode(id)` (agent:980)
- **SINK**: `markedClearCacheNodes_.insert(id)` — RSUifirstManager 内部 set 插入，标记其他进程节点缓存为待清除

**攻击路径**

1. **入口**: 攻击者应用通过 IPC 调用 `RSIClientToRenderConnectionInterfaceCode::CLEAR_UIFIRST_CACHE`
2. **传播**: Parcel 中的 nodeId 直接传入 ClearUifirstCache → RSUifirstManager::AddMarkedClearCacheNode
3. **利用**: 攻击者构造 nodeId = (victim_pid << 32) | victim_local_id，将其他进程节点标记为待清除缓存
4. **影响**: 其他进程的 Uifirst 渲染缓存被恶意清除，导致渲染异常、卡顿或首帧重绘

**问题代码**

```cpp
// rs_client_to_render_connection_stub.cpp:1303-1312
case static_cast<uint32_t>(RSIClientToRenderConnectionInterfaceCode::CLEAR_UIFIRST_CACHE) : {
    NodeId nodeId = {};
    if (!data.ReadUint64(nodeId)) {      // ← 攻击者控制
        RS_LOGE("CLEAR_UIFIRST_CACHE : read data err!");
        ret = ERR_INVALID_DATA;
        break;
    }
    ClearUifirstCache(nodeId);             // ← 无守卫！直接调用
    break;
}
```

**上下文代码**

```cpp
// rs_client_to_render_connection_stub.cpp:456-470 — 有守卫的兄弟 case (CREATE_NODE)
case static_cast<uint32_t>(RSIClientToRenderConnectionInterfaceCode::CREATE_NODE): {
    uint64_t nodeId{0};
    if (!data.ReadUint64(nodeId)) {
        ret = ERR_INVALID_DATA;
        break;
    }
    bool isNonSystemCalling = false;
    RSInterfaceCodeAccessVerifierBase::GetAccessType(isTokenTypeValid, isNonSystemCalling);
    if (isNonSystemCalling && !IsValidCallingPid(ExtractPid(nodeId), callingPid)) {  // ← 正确守卫
        ret = ERR_INVALID_DATA;
        break;
    }
    CreateNode(config, success);
    break;
}
```

**影响**: 恶意应用可跨进程清除其他进程的 Uifirst 缓存，导致其他应用渲染异常或性能降级。

**修复建议**: 添加 `IsValidCallingPid(ExtractPid(nodeId), callingPid)` 校验，参照同文件 CREATE_NODE case (line 466)。

---

#### HIGH-2: Missing PID validation in SET_POINTER_POSITION — cross-process pointer manipulation

**基本信息**

| 字段 | 值 |
|-------|-------|
| **规则 ID** | `VULN-02` |
| **规则名称** | Missing PID validation in SET_POINTER_POSITION — cross-process pointer manipulation |
| **分类** | 权限校验 |
| **严重程度** | HIGH |
| **文件** | `rosen/modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp` |
| **行号** | 1104-1121 |
| **函数** | `RSClientToRenderConnectionStub::OnRemoteRequest::SET_POINTER_POSITION` |
| **CWE** | CWE-862 |

**问题描述**

【变体狩猎】【PID校验缺失】SET_POINTER_POSITION case 从 Parcel 读取 `uint64 id` (via `UnmarshallingPidPlusId`) 后直接调用 `SetHwcNodeBounds(id, positionX, positionY, positionZ, positionW)`。Stub 无 `IsValidCallingPid` 守卫。Connection 层(rs_client_to_render_connection.cpp:496-502)不传 `remotePid_`。Agent 层(rs_render_pipeline_agent.cpp:817-835)无 `ExtractPid` 守卫，直接调用 `RSPointerWindowManager::Instance().SetHwcNodeBounds(rsNodeId, ...)`。

**数据流分析**

- **SOURCE**: `RSMarshallingHelper::UnmarshallingPidPlusId(data, id)` — Parcel 读取 pid+id (stub:1106)
- **PROPAGATION**: `SetHwcNodeBounds(id, ...)` → `renderPipelineAgent_->SetHwcNodeBounds(rsNodeId, ...)` (connection:502) → `RSPointerWindowManager::Instance().SetHwcNodeBounds(rsNodeId, ...)` (agent:833)
- **SINK**: `RSPointerWindowManager::SetHwcNodeBounds` — 修改其他进程 HWC 指针节点边界

**攻击路径**

1. **入口**: 攻击者通过 IPC 调用 `SET_POINTER_POSITION`，传入 victim 的 NodeId
2. **传播**: nodeId 经 Stub → Connection → Agent → RSPointerWindowManager，无任何 pid 校验
3. **利用**: 修改其他进程 HWC 节点的位置边界参数
4. **影响**: 指针渲染位置异常，可能导致 UI 错位或功能异常

**问题代码**

```cpp
// rs_client_to_render_connection_stub.cpp:1104-1121
case static_cast<uint32_t>(RSIClientToRenderConnectionInterfaceCode::SET_POINTER_POSITION): {
    NodeId id { 0 };
    if (!RSMarshallingHelper::UnmarshallingPidPlusId(data, id)) {  // ← 攻击者控制
        break;
    }
    // ... read positionX/Y/Z/W ...
    SetHwcNodeBounds(id, positionX, positionY, positionZ, positionW);  // ← 无守卫！
    break;
}
```

**上下文代码**

```cpp
// rs_client_to_render_connection_stub.cpp:1265-1278 — SET_WINDOW_CONTAINER (有守卫的兄弟 case)
case SET_WINDOW_CONTAINER:
    NodeId nodeId = {};
    if (!data.ReadUint64(nodeId)) { break; }
    if (!IsValidCallingPid(ExtractPid(nodeId), callingPid)) {  // ← 正确
        ret = ERR_INVALID_DATA;
        break;
    }
    SetWindowContainer(nodeId, isEnabled);
```

**影响**: 恶意应用可跨进程修改其他应用的 HWC 指针节点边界位置。

**修复建议**: 添加 `IsValidCallingPid(ExtractPid(id), callingPid)` 校验。

---

#### HIGH-3: Missing PID validation in SET_LAYER_TOP_FOR_HARDWARE_COMPOSER — cross-process layer manipulation

**基本信息**

| 字段 | 值 |
|-------|-------|
| **规则 ID** | `VULN-03` |
| **规则名称** | Missing PID validation in SET_LAYER_TOP_FOR_HARDWARE_COMPOSER |
| **分类** | 权限校验 |
| **严重程度** | HIGH |
| **文件** | `rosen/modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp` |
| **行号** | 1253-1263 |
| **函数** | `OnRemoteRequest::SET_LAYER_TOP_FOR_HARDWARE_COMPOSER` |
| **CWE** | CWE-862 |

**问题描述**

【变体狩猎】【PID校验缺失】SET_LAYER_TOP_FOR_HARDWARE_COMPOSER case 从 Parcel 读取 `uint64 nodeId` 后直接调用 `SetLayerTopForHWC(nodeId, isTop, topLayerZOrder)`。Stub 无守卫。Connection 层不传 `remotePid_`。Agent 层(agent:918-938)无 `ExtractPid` 守卫，直接操作 `surfaceNode->SetLayerTop(isTop)` 和 `surfaceNode->SetTopLayerZOrder(zOrder)`。

**数据流分析**

- **SOURCE**: `data.ReadUint64(nodeId)` (stub:1257)
- **PROPAGATION**: `SetLayerTopForHWC(nodeId, isTop, zOrder)` → `renderPipelineAgent_->SetLayerTopForHWC(...)` (connection:560) → agent:924 lambda
- **SINK**: `surfaceNode->SetLayerTop(isTop)` + `surfaceNode->SetTopLayerZOrder(zOrder)` — 修改其他进程 surface 的 HWC 图层置顶状态

**攻击路径**

1. **入口**: 攻击者通过 IPC 调用 `SET_LAYER_TOP_FOR_HARDWARE_COMPOSER`，传入 victim 的 nodeId
2. **传播**: nodeId → Stub → Connection → Agent → surfaceNode 操作，无 pid 校验
3. **利用**: 将其他进程的 surface 设为/取消 HWC 置顶，修改 Z 序
4. **影响**: 渲染层级混乱，其他应用窗口可能被覆盖或显示异常

**问题代码**

```cpp
// :1253-1263
case SET_LAYER_TOP_FOR_HARDWARE_COMPOSER:
    NodeId nodeId = {};
    bool isTop{false};
    uint32_t topLayerZOrder = 0;
    if (!data.ReadUint64(nodeId) || !data.ReadBool(isTop) || !data.ReadUint32(topLayerZOrder)) {
        break;                            // ← nodeId 攻击者控制
    }
    SetLayerTopForHWC(nodeId, isTop, topLayerZOrder);  // ← 无守卫！
    break;
```

**上下文代码**

```cpp
// :1265-1278 — SET_WINDOW_CONTAINER (有守卫的兄弟 case)
case SET_WINDOW_CONTAINER:
    if (!data.ReadUint64(nodeId)) { break; }
    if (!IsValidCallingPid(ExtractPid(nodeId), callingPid)) {  // ← 正确
        ret = ERR_INVALID_DATA; break;
    }
```

**影响**: 跨进程修改其他应用 surface 的 HWC 图层置顶状态和 Z 序。

**修复建议**: 添加 `IsValidCallingPid(ExtractPid(nodeId), callingPid)` 校验。

---

#### HIGH-4: Missing PID validation in FREEZE_SCREEN — cross-process screen freeze

**基本信息**

| 字段 | 值 |
|-------|-------|
| **规则 ID** | `VULN-04` |
| **规则名称** | Missing PID validation in FREEZE_SCREEN |
| **分类** | 权限校验 |
| **严重程度** | HIGH |
| **文件** | `rosen/modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp` |
| **行号** | 1082-1102 |
| **函数** | `OnRemoteRequest::FREEZE_SCREEN` |
| **CWE** | CWE-862 |

**问题描述**

【变体狩猎】【PID校验缺失】FREEZE_SCREEN case 从 Parcel 读取 `uint64 id` (via `UnmarshallingPidPlusId`) 后直接调用 `FreezeScreen(id, isFreeze, needSync)`。Stub 无守卫。Connection 层不传 `remotePid_`。Agent 层(agent:714-756)无 `ExtractPid` 守卫，直接调用 `screenNode->SetForceFreeze(isFreeze)`。

**数据流分析**

- **SOURCE**: `RSMarshallingHelper::UnmarshallingPidPlusId(data, id)` (stub:1084)
- **PROPAGATION**: `FreezeScreen(id, ...)` → `renderPipelineAgent_->FreezeScreen(id, ...)` (connection:470) → agent:721 lambda
- **SINK**: `screenNode->SetForceFreeze(isFreeze)` — 冻结/解冻其他进程的屏幕渲染节点

**攻击路径**

1. **入口**: 攻击者通过 IPC 调用 `FREEZE_SCREEN`，传入 victim 的 DisplayNode id
2. **传播**: id → Stub → Connection → Agent → SetForceFreeze，无 pid 校验
3. **利用**: 冻结其他进程的屏幕渲染，或取消冻结
4. **影响**: 其他应用画面冻结或卡死

**问题代码**

```cpp
// :1082-1102
case FREEZE_SCREEN:
    NodeId id { 0 };
    if (!RSMarshallingHelper::UnmarshallingPidPlusId(data, id)) { break; }  // ← 攻击者控制
    // ... read isFreeze, needSync ...
    ret = FreezeScreen(id, isFreeze, needSync);  // ← 无守卫！
    break;
```

**上下文代码**

```cpp
// :456-470 — CREATE_NODE (有守卫的兄弟 case)
case CREATE_NODE:
    if (!data.ReadUint64(nodeId)) { break; }
    if (isNonSystemCalling && !IsValidCallingPid(ExtractPid(nodeId), callingPid)) {  // ← 正确
        ret = ERR_INVALID_DATA; break;
    }
```

**影响**: 恶意应用可跨进程冻结/解冻其他进程的屏幕渲染节点。

**修复建议**: 添加 `IsValidCallingPid(ExtractPid(id), callingPid)` 校验。

---

#### HIGH-5: Missing PID validation in MARK_WEB_NODE — cross-process delegate mode manipulation

**基本信息**

| 字段 | 值 |
|-------|-------|
| **规则 ID** | `VULN-05` |
| **规则名称** | Missing PID validation in MARK_WEB_NODE — cross-process delegate mode |
| **分类** | 权限校验 |
| **严重程度** | HIGH |
| **文件** | `rosen/modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp` |
| **行号** | 1879-1893 |
| **函数** | `OnRemoteRequest::MARK_WEB_NODE` |
| **CWE** | CWE-862 |

**问题描述**

【变体狩猎】【PID校验缺失】MARK_WEB_NODE case 从 Parcel 读取 `uint64 id` 和 `int32 pid` (均为攻击者可控) 后直接调用 `SetDelegateMode(id, isSetDelegateMode, pid)`。Connection 层(connection:768-774)将攻击者提供的 `pid` 直接传给 agent，而非使用 `remotePid_`。Agent 层(agent:2737-2771)无 `ExtractPid` 守卫，直接操作 `node->SetDelegateMode(isSetDelegateMode)` 和 `RsDelegateCompositeCallbackManager::GetInstance().SetInfo(consumer, id, pid)`。

**数据流分析**

- **SOURCE**: `data.ReadUint64(id)` + `data.ReadInt32(pid)` (stub:1883) — 均攻击者可控
- **PROPAGATION**: `SetDelegateMode(id, isSetDelegateMode, pid)` → `renderPipelineAgent_->SetDelegateMode(id, isSetDelegateMode, pid)` (connection:773) — 注意不传 remotePid_，传攻击者的 pid
- **SINK**: `node->SetDelegateMode(isSetDelegateMode)` + `RsDelegateCompositeCallbackManager::GetInstance().SetInfo(consumer, id, pid)` (agent:2753-2756)

**攻击路径**

1. **入口**: 攻击者通过 IPC 调用 `MARK_WEB_NODE`，传入 victim 的 id 和伪造的 pid
2. **传播**: id 和 pid 经 Stub → Connection → Agent，无 pid 校验
3. **利用**: 修改其他进程 surface 的 Delegate 模式状态，影响合成路径
4. **影响**: 渲染合成路径被篡改，其他应用渲染异常

**问题代码**

```cpp
// :1879-1893
case MARK_WEB_NODE:
    uint64_t id = 0;
    bool isSetDelegateMode = false;
    int32_t pid = 0;
    if (!data.ReadUint64(id) || !data.ReadBool(isSetDelegateMode) ||
        !data.ReadInt32(pid)) { break; }      // ← id 和 pid 均攻击者控制
    SetDelegateMode(id, isSetDelegateMode, pid);  // ← 无守卫！pid 非 callingPid
    break;
```

**上下文代码**

```cpp
// :599-610 — SET_BUFFER_CLEAR_LISTENER (有守卫的兄弟 case)
case SET_BUFFER_CLEAR_LISTENER:
    if (!data.ReadUint64(id)) { break; }
    if (!accessible && (ExtractPid(id) != callingPid)) {  // ← 用 callingPid 正确
        ret = ERR_INVALID_DATA; break;
    }
```

**影响**: 跨进程修改其他应用 surface 的 Delegate 模式，影响合成路径和渲染行为。

**修复建议**: 添加 `IsValidCallingPid(ExtractPid(id), callingPid)` 校验，且 pid 应使用 `callingPid` 而非 Parcel 读取值。

---

## MEDIUM Severity

#### MEDIUM-1: Missing PID validation in SET_WINDOW_FREEZE_IMMEDIATELY — cross-process window freeze

**基本信息**

| 字段 | 值 |
|-------|-------|
| **规则 ID** | `VULN-06` |
| **规则名称** | Missing PID validation in SET_WINDOW_FREEZE_IMMEDIATELY |
| **分类** | 权限校验 |
| **严重程度** | MEDIUM |
| **文件** | `rosen/modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp` |
| **行号** | 996-1037 |
| **函数** | `OnRemoteRequest::SET_WINDOW_FREEZE_IMMEDIATELY` |
| **CWE** | CWE-862 |

**问题描述**

【变体狩猎】【PID校验缺失】SET_WINDOW_FREEZE_IMMEDIATELY case 从 Parcel 读取 `uint64 id` (via `UnmarshallingPidPlusId`) 后调用 `SetWindowFreezeImmediately(id, ...)`。Stub 无 `ExtractPid` 守卫。Connection 层传入 `isSystemCalling` 标志但不传 `remotePid_`。Agent 层(agent:758-789)的 lambda 捕获 `isSystemCalling` 但未在冻结操作前做阻断检查——`node->SetStaticCached(isFreeze)` 在 `isSystemCalling` 检查之前执行。

**数据流分析**

- **SOURCE**: `RSMarshallingHelper::UnmarshallingPidPlusId(data, id)` (stub:998)
- **PROPAGATION**: `SetWindowFreezeImmediately(id, ...)` → connection:482 → agent:766 lambda
- **SINK**: `node->SetStaticCached(isFreeze)` (agent:776) — 冻结其他进程窗口渲染状态

**攻击路径**

1. **入口**: 攻击者通过 IPC 调用 `SET_WINDOW_FREEZE_IMMEDIATELY`，传入 victim 的 id
2. **传播**: id → Stub → Connection → Agent → SetStaticCached，无 ExtractPid 校验
3. **利用**: 冻结其他进程的窗口渲染状态
4. **影响**: 其他应用画面冻结

**问题代码**

```cpp
// :996-1037
case SET_WINDOW_FREEZE_IMMEDIATELY:
    NodeId id{0};
    if (!RSMarshallingHelper::UnmarshallingPidPlusId(data, id)) { break; }  // ← 攻击者控制
    // ... read isFreeze, callback, config ...
    SetWindowFreezeImmediately(id, isFreeze, cb, captureConfig, blurParam);  // ← 无 ExtractPid 守卫！
    break;
```

**上下文代码**

```cpp
// :658-664 — GET_BITMAP (有守卫的兄弟 case)
case GET_BITMAP:
    if (!data.ReadUint64(id)) { break; }
    if (!IsValidCallingPid(ExtractPid(id), callingPid)) {  // ← 正确
        ret = ERR_INVALID_DATA; break;
    }
```

**影响**: 跨进程冻结其他应用窗口渲染状态。

**修复建议**: 添加 `IsValidCallingPid(ExtractPid(id), callingPid)` 校验。

---

#### MEDIUM-2: Broken PID validation in SET_SURFACE_WATERMARK — attacker-controlled pid bypass

**基本信息**

| 字段 | 值 |
|-------|-------|
| **规则 ID** | `VULN-07` |
| **规则名称** | Broken PID validation in SET_SURFACE_WATERMARK — attacker-controlled pid |
| **分类** | 权限校验 |
| **严重程度** | MEDIUM |
| **文件** | `rosen/modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp` |
| **行号** | 1379-1440 |
| **函数** | `OnRemoteRequest::SET_SURFACE_WATERMARK` |
| **CWE** | CWE-862 |

**问题描述**

【变体狩猎】【PID校验失效】SET_SURFACE_WATERMARK case 从 Parcel 读取 `int32 pid` (攻击者可控) 和 `vector<NodeId> nodeIdList`，传入 `SetSurfaceWatermark`。水印辅助类 `RSSurfaceWatermarkHelper` (rs_surface_watermark.cpp:229) 检查 `!isSystemCalling && pid != ExtractPid(nodeId)`，但 `pid` 是攻击者从 Parcel 提供的值而非 `callingPid`。攻击者可设 `pid = ExtractPid(victim_nodeId)`（等于 victim 的进程 ID）绕过检查。

**数据流分析**

- **SOURCE**: `data.ReadInt32(pid)` (stub:1384) — 攻击者可控的 pid + `data.ReadUInt64Vector(&nodeIdList)` (stub:1405)
- **PROPAGATION**: `SetSurfaceWatermark(pid, name, watermark, nodeIdList, ...)` → connection:618 → agent:2430 → main thread → `RSSurfaceWatermarkHelper`
- **SINK**: `TraverseAndOperateNodeList` — 对每个 nodeId 执行水印操作，守卫检查 `pid != ExtractPid(nodeId)` 但 pid 来自攻击者

**攻击路径**

1. **入口**: 攻击者通过 IPC 调用 `SET_SURFACE_WATERMARK`，传入 victim 的 nodeIdList 和伪造的 `pid = ExtractPid(victim_nodeId)`
2. **传播**: 攻击者的 pid 和 nodeIdList 传入水印辅助类
3. **利用**: 绕过 `pid != ExtractPid(nodeId)` 检查（因为 pid 是攻击者自己设的，设为 victim 的 pid 即可）
4. **影响**: 为其他应用 surface 设置非预期水印

**问题代码**

```cpp
// :1379-1440
case SET_SURFACE_WATERMARK:
    pid_t pid;
    if (!data.ReadInt32(pid)) { break; }      // ← 攻击者控制的 pid！
    // ... read name, watermark, nodeIdList ...
    auto errCode = SetSurfaceWatermark(pid, name, watermark,
        nodeIdList, watermarkType, rowCount, colCount);  // ← 用攻击者 pid 做守卫
    break;
```

**上下文代码**

```cpp
// rs_surface_watermark.cpp:229 — 破损的守卫
// 检查用攻击者控制的 pid 而非 callingPid
bool isErrorPermission = (!isSystemCalling && pid != ExtractPid(nodeId));
// ← pid 来自 Parcel，攻击者可设 pid = ExtractPid(victim_nodeId) 绕过！
// 正确应为: callingPid != ExtractPid(nodeId)
```

**影响**: 恶意应用可伪造 pid 绕过水印权限检查，跨进程为其他应用 surface 设置水印。

**修复建议**: `pid` 参数应使用 `callingPid (GetCallingPid())` 而非 Parcel 读取值，或增加 `IsValidCallingPid(ExtractPid(nodeId), callingPid)` 校验。

---

#### MEDIUM-3: Broken PID validation in CLEAR_SURFACE_WATERMARK_FOR_NODES — attacker-controlled pid bypass

**基本信息**

| 字段 | 值 |
|-------|-------|
| **规则 ID** | `VULN-08` |
| **规则名称** | Broken PID validation in CLEAR_SURFACE_WATERMARK_FOR_NODES |
| **分类** | 权限校验 |
| **严重程度** | MEDIUM |
| **文件** | `rosen/modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp` |
| **行号** | 1442-1462 |
| **函数** | `OnRemoteRequest::CLEAR_SURFACE_WATERMARK_FOR_NODES` |
| **CWE** | CWE-862 |

**问题描述**

【变体狩猎】【PID校验失效】CLEAR_SURFACE_WATERMARK_FOR_NODES case 与 VULN-07 同模式：从 Parcel 读取攻击者可控的 `pid` 和 `nodeIdList`，传入 `ClearSurfaceWatermarkForNodes`。水印辅助类用攻击者提供的 `pid` 做 `ExtractPid(nodeId)` 比较，可被绕过。

**数据流分析**

- **SOURCE**: `data.ReadInt32(pid)` (stub:1446) + `data.ReadUInt64Vector(&nodeIdList)` (stub:1456)
- **PROPAGATION**: `ClearSurfaceWatermarkForNodes(pid, name, nodeIdList)` → connection:631 → agent:2445 → main thread → `RSSurfaceWatermarkHelper`
- **SINK**: 水印清除操作，守卫检查 `pid != ExtractPid(nodeId)` 但 pid 来自攻击者

**攻击路径**

1. **入口**: 攻击者传入 victim 的 nodeIdList 和伪造的 `pid = ExtractPid(victim_nodeId)`
2. **传播**: 攻击者的 pid 和 nodeIdList 传入水印辅助类
3. **利用**: 绕过权限检查，清除其他应用 surface 的水印
4. **影响**: 其他应用水印被非预期清除

**问题代码**

```cpp
// :1442-1462
case CLEAR_SURFACE_WATERMARK_FOR_NODES:
    pid_t pid;
    if (!data.ReadInt32(pid)) { break; }      // ← 攻击者控制的 pid！
    // ... read name, nodeIdList ...
    ClearSurfaceWatermarkForNodes(pid, name, nodeIdList);  // ← 破损守卫
    break;
```

**上下文代码**

```cpp
// :599-610 — SET_BUFFER_CLEAR_LISTENER (正确模式，用 callingPid)
case SET_BUFFER_CLEAR_LISTENER:
    if (!data.ReadUint64(id)) { break; }
    if (!accessible && (ExtractPid(id) != callingPid)) {  // ← 用 callingPid 正确
        ret = ERR_INVALID_DATA; break;
    }
```

**影响**: 恶意应用可伪造 pid 绕过权限检查，跨进程清除其他应用 surface 的水印。

**修复建议**: `pid` 参数应使用 `callingPid` 而非 Parcel 读取值。

---

#### MEDIUM-4: Missing PID validation in REGISTER_SURFACE_TRANSACTION_LISTENER — cross-process listener registration

**基本信息**

| 字段 | 值 |
|-------|-------|
| **规则 ID** | `VULN-09` |
| **规则名称** | Missing PID validation in REGISTER_SURFACE_TRANSACTION_LISTENER |
| **分类** | 权限校验 |
| **严重程度** | MEDIUM |
| **文件** | `rosen/modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp` |
| **行号** | 1824-1847 |
| **函数** | `OnRemoteRequest::REGISTER_SURFACE_TRANSACTION_LISTENER` |
| **CWE** | CWE-862 |

**问题描述**

【变体狩猎】【PID校验缺失】REGISTER_SURFACE_TRANSACTION_LISTENER case 从 Parcel 读取 `uint64 listenerId` 和 `int32 pid / uint32 tid` (均攻击者可控)，直接调用 `RegisterSurfaceTransactionListenerNew(listener, listenerId, pid, tid)`。Connection 层(connection:784-791)将攻击者提供的 `pid/tid` 直接传给 agent。Agent 层(agent:2773-2783)直接传给 `RsDelegateCompositeCallbackManager::GetInstance().RegisterSurfaceTransactionListener`，无 `ExtractPid` 校验。

**数据流分析**

- **SOURCE**: `data.ReadUint64(listenerId)` + `data.ReadInt32(pid)` + `data.ReadUint32(tid)` (stub:1831-1837) — 均攻击者可控
- **PROPAGATION**: `RegisterSurfaceTransactionListenerNew(...)` → connection:790 → agent:2777
- **SINK**: `RsDelegateCompositeCallbackManager::GetInstance().RegisterSurfaceTransactionListener(listener, listenerId, pid, tid)`

**攻击路径**

1. **入口**: 攻击者传入伪造的 pid/tid 和 listenerId 注册监听
2. **传播**: 攻击者 pid/tid 直接传入 RsDelegateCompositeCallbackManager
3. **利用**: 使用伪造身份注册 Surface Transaction Listener
4. **影响**: 监听其他应用的 Surface 事务

**问题代码**

```cpp
// :1824-1847
case REGISTER_SURFACE_TRANSACTION_LISTENER:
    uint64_t listenerId = 0;
    if (!data.ReadUint64(listenerId)) { break; }  // ← 攻击者控制
    int32_t pid = 0;
    uint32_t tid = 0;
    if (!data.ReadInt32(pid) || !data.ReadUint32(tid)) { break; }  // ← 攻击者控制
    RegisterSurfaceTransactionListenerNew(listener, listenerId, pid, tid);  // ← 无守卫！
    break;
```

**上下文代码**

```cpp
// :1207-1218 — REGISTER_SURFACE_BUFFER_CALLBACK (有守卫的兄弟 case)
case REGISTER_SURFACE_BUFFER_CALLBACK:
    int32_t pid{0};
    uint64_t uid{0};
    if (!data.ReadInt32(pid) || !data.ReadUint64(uid)) { break; }
    if (!IsValidCallingPid(pid, callingPid)) {  // ← 正确
        ret = ERR_INVALID_DATA; break;
    }
```

**影响**: 使用伪造 pid/tid 注册 Surface Transaction Listener，监听其他应用事务。

**修复建议**: pid 应使用 `callingPid`，并增加 listenerId 与 callingPid 的关联校验。

---

#### MEDIUM-5: Missing PID validation in UNREGISTER_SURFACE_TRANSACTION_LISTENER — cross-process listener removal

**基本信息**

| 字段 | 值 |
|-------|-------|
| **规则 ID** | `VULN-10` |
| **规则名称** | Missing PID validation in UNREGISTER_SURFACE_TRANSACTION_LISTENER |
| **分类** | 权限校验 |
| **严重程度** | MEDIUM |
| **文件** | `rosen/modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp` |
| **行号** | 1849-1856 |
| **函数** | `OnRemoteRequest::UNREGISTER_SURFACE_TRANSACTION_LISTENER` |
| **CWE** | CWE-862 |

**问题描述**

【变体狩猎】【PID校验缺失】UNREGISTER_SURFACE_TRANSACTION_LISTENER case 从 Parcel 读取 `uint64 listenerId` 后直接调用 `UnRegisterSurfaceTransactionListener(listenerId)`，无任何调用者身份校验。Agent 层(agent:2785-2792)直接传给 `RsDelegateCompositeCallbackManager::GetInstance().UnRegisterSurfaceTransactionListener(listenerId)`，无 `ExtractPid` 校验。

**数据流分析**

- **SOURCE**: `data.ReadUint64(listenerId)` (stub:1851)
- **PROPAGATION**: `UnRegisterSurfaceTransactionListener(listenerId)` → connection:798 → agent:2788
- **SINK**: `RsDelegateCompositeCallbackManager::GetInstance().UnRegisterSurfaceTransactionListener(listenerId)`

**攻击路径**

1. **入口**: 攻击者传入其他应用的 listenerId
2. **传播**: listenerId 直接传入 RsDelegateCompositeCallbackManager
3. **利用**: 注销其他应用的 Surface Transaction Listener
4. **影响**: 其他应用无法接收 Surface 事务回调

**问题代码**

```cpp
// :1849-1856
case UNREGISTER_SURFACE_TRANSACTION_LISTENER:
    uint64_t listenerId = 0;
    if (!data.ReadUint64(listenerId)) { break; }  // ← 攻击者控制
    UnRegisterSurfaceTransactionListener(listenerId);  // ← 无守卫！
    break;
```

**上下文代码**

```cpp
// :1236-1247 — UNREGISTER_SURFACE_BUFFER_CALLBACK (有守卫的兄弟 case)
case UNREGISTER_SURFACE_BUFFER_CALLBACK:
    if (!data.ReadInt32(pid) || !data.ReadUint64(uid)) { break; }
    if (!IsValidCallingPid(pid, callingPid)) {  // ← 正确
        ret = ERR_INVALID_DATA; break;
    }
```

**影响**: 跨进程注销其他应用的 Surface Transaction Listener。

**修复建议**: 增加 listenerId 与 callingPid 的关联校验，确保只有注册者才能注销。

---

## LOW Severity

#### LOW-1: Partial PID validation in REGISTER_FRAME_STABILITY_DETECTION — existence check without ownership

**基本信息**

| 字段 | 值 |
|-------|-------|
| **规则 ID** | `VULN-11` |
| **规则名称** | Partial PID validation in REGISTER_FRAME_STABILITY_DETECTION |
| **分类** | 权限校验 |
| **严重程度** | LOW |
| **文件** | `rosen/modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp` |
| **行号** | 1642-1685 |
| **函数** | `OnRemoteRequest::REGISTER_FRAME_STABILITY_DETECTION` |
| **CWE** | CWE-862 |

**问题描述**

【变体狩猎】【PID校验不完整】REGISTER_FRAME_STABILITY_DETECTION case 从 Parcel 读取 `uint64 target.id`。Connection 层传递 `remotePid_` 给 agent。Agent 层(agent:2525-2548)调用 `ValidateTargetId(nodeMap, target.id)` 验证 target.id 在 nodeMap 中**存在**(存在性校验)，但不检查 `ExtractPid(target.id) == remotePid` **所有权关系**。`pid` (即 remotePid_) 传给 `RSFrameStabilityManager` 但仅作为元数据。

**数据流分析**

- **SOURCE**: `data.ReadUint64(target.id)` (stub:1645)
- **PROPAGATION**: `RegisterFrameStabilityDetection(target, config, callback)` → connection:705 (传 remotePid_) → agent:2525 → `ValidateTargetId(nodeMap, target.id)` → `RSFrameStabilityManager::GetInstance().RegisterFrameStabilityDetection(pid, target, config, callback)`
- **SINK**: `RSFrameStabilityManager` 注册帧稳定性检测，target.id 可属于其他进程

**攻击路径**

1. **入口**: 攻击者传入 victim 的 target.id
2. **传播**: target.id 通过 ValidateTargetId 存在性检查（通过，因为 victim 节点确实存在）
3. **利用**: 为其他进程节点注册帧稳定性检测
4. **影响**: 非预期的性能监控和回调触发

**问题代码**

```cpp
// :1642-1685
case REGISTER_FRAME_STABILITY_DETECTION:
    FrameStabilityTarget target;
    if (!data.ReadUint64(target.id)) { break; }  // ← 攻击者控制
    // ... read typeValue, config, callback ...
    RegisterFrameStabilityDetection(target, config, callback);  // ← 无 ExtractPid 守卫！
    break;
```

**上下文代码**

```cpp
// rs_render_pipeline_agent.cpp:2538 — 仅验证存在性，不验证所有权
if (ValidateTargetId(nodeMap, target.id)) {  // ← 只查存在，不查 ExtractPid == pid
    repCode = RSFrameStabilityManager::GetInstance()
        .RegisterFrameStabilityDetection(pid, target, config, callback);
}
// 应增加: if (ExtractPid(target.id) != pid) return INVALID_ID;
```

**影响**: 跨进程为其他进程节点注册帧稳定性检测。

**修复建议**: 在 agent 的 ValidateTargetId 中增加 `ExtractPid(target.id) == pid` 所有权校验。

---

#### LOW-2: Missing ownership check in UNREGISTER_FRAME_STABILITY_DETECTION

**基本信息**

| 字段 | 值 |
|-------|-------|
| **规则 ID** | `VULN-12` |
| **规则名称** | Missing ownership check in UNREGISTER_FRAME_STABILITY_DETECTION |
| **分类** | 权限校验 |
| **严重程度** | LOW |
| **文件** | `rosen/modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp` |
| **行号** | 1687-1707 |
| **函数** | `OnRemoteRequest::UNREGISTER_FRAME_STABILITY_DETECTION` |
| **CWE** | CWE-862 |

**问题描述**

【变体狩猎】【PID校验缺失】UNREGISTER_FRAME_STABILITY_DETECTION case 从 Parcel 读取 `uint64 target.id`。Agent 层(agent:2550-2562)直接传给 `RSFrameStabilityManager::GetInstance().UnregisterFrameStabilityDetection(pid, target)`，连 `ValidateTargetId` 存在性检查都没有，更无 `ExtractPid` 所有权校验。

**数据流分析**

- **SOURCE**: `data.ReadUint64(target.id)` (stub:1690)
- **PROPAGATION**: `UnregisterFrameStabilityDetection(target)` → connection:713 (传 remotePid_) → agent:2550
- **SINK**: `RSFrameStabilityManager::GetInstance().UnregisterFrameStabilityDetection(pid, target)` — 无任何校验直接注销

**攻击路径**

1. **入口**: 攻击者传入 victim 的 target.id
2. **传播**: target.id 直接传入 RSFrameStabilityManager
3. **利用**: 注销其他进程的帧稳定性检测注册
4. **影响**: 其他进程的帧稳定性监控被中断

**问题代码**

```cpp
// :1687-1707
case UNREGISTER_FRAME_STABILITY_DETECTION:
    FrameStabilityTarget target;
    if (!data.ReadUint64(target.id)) { break; }  // ← 攻击者控制
    // ... read typeValue ...
    UnregisterFrameStabilityDetection(target);  // ← 无所有权校验！
    break;
```

**上下文代码**

```cpp
// rs_render_pipeline_agent.cpp:2557 — Register 有 ValidateTargetId，Unregister 连这都没有
// Register:
if (ValidateTargetId(nodeMap, target.id)) { ... }
// Unregister (line 2557):
auto task = [pid, target, &repCode]() -> void {
    repCode = RSFrameStabilityManager::GetInstance()
        .UnregisterFrameStabilityDetection(pid, target);  // ← 直接调用
};
```

**影响**: 跨进程注销其他进程的帧稳定性检测注册。

**修复建议**: 在 agent 中增加 `ValidateTargetId` + `ExtractPid(target.id) == pid` 所有权校验。

---

#### LOW-3: Partial PID validation in START_FRAME_STABILITY_COLLECTION

**基本信息**

| 字段 | 值 |
|-------|-------|
| **规则 ID** | `VULN-13` |
| **规则名称** | Partial PID validation in START_FRAME_STABILITY_COLLECTION |
| **分类** | 权限校验 |
| **严重程度** | LOW |
| **文件** | `rosen/modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp` |
| **行号** | 1710-1741 |
| **函数** | `OnRemoteRequest::START_FRAME_STABILITY_COLLECTION` |
| **CWE** | CWE-862 |

**问题描述**

【变体狩猎】【PID校验不完整】与 VULN-11 同模式：agent 仅调用 `ValidateTargetId` 验证 target.id 存在性，不检查 `ExtractPid(target.id) == remotePid` 所有权。

**数据流分析**

- **SOURCE**: `data.ReadUint64(target.id)` (stub:1713)
- **PROPAGATION**: → connection:723 → agent:2564 → `ValidateTargetId` → `RSFrameStabilityManager::GetInstance().StartFrameStabilityCollection(pid, target, config)`
- **SINK**: 启动帧稳定性数据采集，target.id 可属于其他进程

**攻击路径**

1. **入口**: 攻击者传入 victim 的 target.id
2. **传播**: 通过 ValidateTargetId 存在性检查
3. **利用**: 启动其他进程节点的帧稳定性采集
4. **影响**: 非预期的性能数据采集

**问题代码**

```cpp
// :1710-1741
case START_FRAME_STABILITY_COLLECTION:
    FrameStabilityTarget target;
    if (!data.ReadUint64(target.id)) { break; }  // ← 攻击者控制
    // ... read typeValue, config ...
    StartFrameStabilityCollection(target, config);  // ← 无 ExtractPid 守卫！
    break;
```

**上下文代码**

```cpp
// rs_render_pipeline_agent.cpp:2576 — 仅验证存在性
if (ValidateTargetId(nodeMap, target.id)) {  // ← 只查存在
    repCode = RSFrameStabilityManager::GetInstance()
        .StartFrameStabilityCollection(pid, target, config);
}
```

**影响**: 跨进程启动其他进程节点的帧稳定性数据采集。

**修复建议**: 在 ValidateTargetId 中增加 `ExtractPid(target.id) == pid` 所有权校验。

---

#### LOW-4: Partial PID validation in UPDATE_FRAME_STABILITY_DETECTION

**基本信息**

| 字段 | 值 |
|-------|-------|
| **规则 ID** | `VULN-14` |
| **规则名称** | Partial PID validation in UPDATE_FRAME_STABILITY_DETECTION |
| **分类** | 权限校验 |
| **严重程度** | LOW |
| **文件** | `rosen/modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp` |
| **行号** | 1777-1811 |
| **函数** | `OnRemoteRequest::UPDATE_FRAME_STABILITY_DETECTION` |
| **CWE** | CWE-862 |

**问题描述**

【变体狩猎】【PID校验不完整】UPDATE_FRAME_STABILITY_DETECTION case 从 Parcel 读取 `uint64 oldTarget.id` 和 `newTarget.id`。Agent 层(agent:2601-2617)仅对 `newTarget.id` 调用 `ValidateTargetId` 验证存在性，不检查 `ExtractPid == remotePid` 所有权，且 `oldTarget.id` 完全不校验。

**数据流分析**

- **SOURCE**: `data.ReadUint64(oldTarget.id)` (stub:1780) + `data.ReadUint64(newTarget.id)` (stub:1794)
- **PROPAGATION**: → connection:741 → agent:2601 → `ValidateTargetId(nodeMap, newTarget.id)` (仅 newTarget)
- **SINK**: `RSFrameStabilityManager::GetInstance().UpdateFrameStabilityDetection(pid, oldTarget, newTarget)`

**攻击路径**

1. **入口**: 攻击者传入 victim 的 oldTarget.id 和任意 newTarget.id
2. **传播**: oldTarget.id 不校验，newTarget.id 仅验证存在性
3. **利用**: 修改其他进程的帧稳定性检测目标
4. **影响**: 帧稳定性监控目标被篡改

**问题代码**

```cpp
// :1777-1811
case UPDATE_FRAME_STABILITY_DETECTION:
    FrameStabilityTarget oldTarget;
    if (!data.ReadUint64(oldTarget.id)) { break; }  // ← 攻击者控制，不校验！
    // ... read oldTypeValue ...
    FrameStabilityTarget newTarget;
    if (!data.ReadUint64(newTarget.id)) { break; }  // ← 攻击者控制
    // ... read newTypeValue ...
    UpdateFrameStabilityDetection(oldTarget, newTarget);  // ← 无 ExtractPid 守卫！
    break;
```

**上下文代码**

```cpp
// rs_render_pipeline_agent.cpp:2613 — 仅验证 newTarget.id 存在性
if (ValidateTargetId(nodeMap, newTarget.id)) {  // ← 只查 newTarget 存在
    repCode = RSFrameStabilityManager::GetInstance()
        .UpdateFrameStabilityDetection(pid, oldTarget, newTarget);
}
// oldTarget.id 完全不校验！
```

**影响**: 跨进程修改其他进程的帧稳定性检测目标。

**修复建议**: 对 `oldTarget.id` 和 `newTarget.id` 都增加 `ExtractPid == pid` 所有权校验。

---

## 扫描方法

### Step 0: 种子分析

从种子 `CLEAR_UIFIRST_CACHE` 提取四元组：

| 元素 | 提取内容 |
|------|----------|
| **Source** | `data.ReadUint64(nodeId)` — Parcel uint64 读取 (stub:1305) |
| **Sink** | `RSUifirstManager::Instance().AddMarkedClearCacheNode(id)` — 单例 + uint64 键缓存操作 |
| **Guard** | `IsValidCallingPid(ExtractPid(nodeId), callingPid)` — 在 CREATE_NODE (line 466) 存在，在 CLEAR_UIFIRST_CACHE 缺失 |
| **Path** | Stub → Connection → Agent → RSUifirstManager (直接路径，无守卫) |

### Step 0.5: 项目理解

**项目文档阅读**: 读取 README_zh.md，理解 Graphic 子系统架构 (Render Service / Drawing / Animation / Effect / 显示与内存管理)。读取 docs/knowledge/ 下的文档目录。

**Guard 函数发现**:
- `IsValidCallingPid(pid, callingPid)` — stub 文件内定义 (stub:263)，检查 `callingPid == getpid() || callingPid == pid`
- `ExtractPid(uint64_t id)` — rs_common_def.h:718，提取高 32 位作为 pid
- `IsCallingPidValid(callingPid, nodeMap)` — RSTransactionData 方法，用于 COMMIT_TRANSACTION
- `ExtractPid(id) != callingPid` — 直接比较模式 (SET_BUFFER_CLEAR_LISTENER 等)
- `!accessible && (ExtractPid(id) != callingPid)` — accessibility-gated 模式
- `permissions.selfCapture = ExtractPid(id) == callingPid` — 权限标志模式
- `ValidateTargetId(nodeMap, target.id)` — FrameStability 存在性校验 (非所有权)
- agent 层 `ExtractPid(nodeId) != remotePid` — deferred guard (SubmitCanvasPreAllocatedBuffer, CreateCanvasDrawingNodeSurface, ReleaseCanvasDrawingNodeSurface)

**Source 函数发现**:
- `data.ReadUint64(id)` — 直接 Parcel uint64 读取
- `RSMarshallingHelper::UnmarshallingPidPlusId(data, id)` — pid+id 辅助读取
- `RSMarshallingHelper::UnmarshallingPidPlusIdNoChangeIfZero(data, id)` — 变体
- `data.ReadUInt64Vector(&nodeIdList)` — 向量读取

**Sink Family 发现**:
1. **RSUifirstManager** — 单例，NodeId 键 set/map 操作 (AddMarkedClearCacheNode, AddProcessDoneNode, AddPurgedNode 等)
2. **RSPointerWindowManager** — SetHwcNodeBounds(rsNodeId, ...)
3. **RSSurfaceRenderNode** — SetLayerTop, SetTopLayerZOrder, SetForceFreeze, SetStaticCached, SetDelegateMode
4. **RSFrameStabilityManager** — Register/Unregister/Start/Update(pid, target)
5. **RsDelegateCompositeCallbackManager** — RegisterSurfaceTransactionListener, SetInfo
6. **RSSurfaceWatermarkHelper** — SetSurfaceWatermark, ClearSurfaceWatermarkForNodes (有破损守卫)

### Step 1: 五维度并行搜索

| 维度 | 工具 | 查询/模式 | 结果 |
|------|------|----------|------|
| **Sink** | grep | `ClearUifirstCache\|SetHwcNodeBounds\|SetLayerTopForHWC\|FreezeScreen\|SetDelegateMode\|SetSurfaceWatermark\|ClearSurfaceWatermarkForNodes\|RegisterSurfaceTransactionListener\|FrameStability` | 14 个候选 sink |
| **Source** | grep | `ReadUint64\|UnmarshallingPidPlusId` (seed stub file) | 40+ 个 uint64 读取点 |
| **Guard** | grep | `IsValidCallingPid\|ExtractPid.*callingPid\|callingPid.*ExtractPid\|IsCallingPidValid` (逐 case 审计) | 15 guarded, 14 unguarded (seed file) |
| **Path** | grep + codegraph | Stub → Connection → Agent 三层调用链追踪 | 14 个完整路径确认 |
| **Boundary** | grep | `OnRemoteRequest` in `*_stub*.cpp` — 7 个主 stub 文件 | 1 个 stub (seed file) 有变体; client_to_service 主要为 ScreenId 操作 |

### Step 2: 路径完整性检查 (每 sink 5 路径类型)

| Sink | Write/Release | Read/Callback | Command | Destructor | Getter |
|------|--------------|---------------|---------|------------|--------|
| ClearUifirstCache | unguarded (stub→agent) | N/A | N/A | N/A | N/A |
| SetHwcNodeBounds | unguarded (stub→agent) | N/A | N/A | N/A | N/A |
| SetLayerTopForHWC | unguarded (stub→agent) | N/A | N/A | N/A | N/A |
| FreezeScreen | unguarded (stub→agent) | N/A | N/A | N/A | N/A |
| SetDelegateMode | unguarded (stub→agent, attacker pid) | N/A | N/A | N/A | N/A |
| SetWindowFreezeImmediately | isSystemCalling (non-blocking) | N/A | N/A | N/A | N/A |
| SetSurfaceWatermark | broken guard (attacker pid) | N/A | N/A | N/A | N/A |
| ClearSurfaceWatermarkForNodes | broken guard (attacker pid) | N/A | N/A | N/A | N/A |
| RegisterSurfaceTransactionListener | unguarded (attacker pid/tid) | N/A | N/A | N/A | N/A |
| UnRegisterSurfaceTransactionListener | unguarded | N/A | N/A | N/A | N/A |
| FrameStability (5 ops) | partial (existence only) | N/A | N/A | N/A | N/A |

**Deferred guard check 结果**: SubmitCanvasPreAllocatedBuffer, CreateCanvasDrawingNodeSurface, ReleaseCanvasDrawingNodeSurface 在 agent 层有 `ExtractPid(nodeId) != remotePid` 守卫 (agent:1036, 2635, 2698) — 这些是 **false positives** (stub 无守卫但 agent 有 deferred guard)。连接层正确传递了 `remotePid_`。

---

## 交叉验证

| 发现来源 | 验证工具 | 验证内容 | 结果 |
|---------|---------|---------|------|
| grep unguarded stub case (CLEAR_UIFIRST_CACHE) | 代码审计 (agent 层) | agent 是否有 deferred guard? | ✓ 确认 agent (agent:973) 无守卫 → 真变体 |
| grep unguarded stub case (SET_POINTER_POSITION) | 代码审计 (agent 层) | agent 是否有 deferred guard? | ✓ 确认 agent (agent:817) 无守卫 → 真变体 |
| grep unguarded stub case (SET_LAYER_TOP_FOR_HARDWARE_COMPOSER) | 代码审计 (agent 层) | agent 是否有 deferred guard? | ✓ 确认 agent (agent:918) 无守卫 → 真变体 |
| grep unguarded stub case (FREEZE_SCREEN) | 代码审计 (agent 层) | agent 是否有 deferred guard? | ✓ 确认 agent (agent:714) 无守卫 → 真变体 |
| grep unguarded stub case (MARK_WEB_NODE) | 代码审计 (connection 层) | connection 是否传 remotePid_? | ✓ 确认传攻击者 pid (connection:773) → 真变体 |
| grep unguarded stub case (SUBMIT_CANVAS_PRE_ALLOCATED_BUFFER) | 代码审计 (agent 层) | agent 是否有 deferred guard? | ✗ agent (agent:1036) 有守卫 → false positive |
| grep unguarded stub case (CREATE_CANVAS_DRAWING_NODE_SURFACE) | 代码审计 (agent 层) | agent 是否有 deferred guard? | ✗ agent (agent:2635) 有守卫 → false positive |
| grep unguarded stub case (RELEASE_CANVAS_DRAWING_NODE_SURFACE) | 代码审计 (agent 层) | agent 是否有 deferred guard? | ✗ agent (agent:2698) 有守卫 → false positive |
| grep broken guard (SET_SURFACE_WATERMARK) | 代码审计 (watermark helper) | 守卫是否用 callingPid? | ✓ 确认用攻击者 pid (rs_surface_watermark.cpp:229) → 破损守卫 |
| grep partial guard (FrameStability) | 代码审计 (ValidateTargetId) | ValidateTargetId 是否检查所有权? | ✓ 确认仅检查存在性 (agent:127-143) → partial guard |

---

## 盲区扫描

### 3a: 同文件兄弟扫描

| 扫描范围 | 执行情况 | 发现 |
|---------|---------|------|
| seed stub 文件全部 case | 逐 case 审计 60+ case 的 ReadUint64 + guard | 14 个 unguarded/broken-guard 变体; 15 个 guarded (安全); 3 个 false positive (agent deferred guard) |

### 3b: Sink Family 发现 + 检查

| Sink Family | 发现方式 | 是否搜索 | 发现变体 |
|------------|---------|---------|---------|
| RSUifirstManager | grep `ClearUifirstCache` + 读 rs_uifirst_manager.h | ✓ | VULN-01 (种子) |
| RSPointerWindowManager | grep `SetHwcNodeBounds` | ✓ | VULN-02 |
| RSSurfaceRenderNode | grep `SetLayerTop\|SetForceFreeze\|SetStaticCached\|SetDelegateMode` | ✓ | VULN-03, 04, 05, 06 |
| RSSurfaceWatermarkHelper | grep `SetSurfaceWatermark\|ClearSurfaceWatermark` | ✓ | VULN-07, 08 |
| RsDelegateCompositeCallbackManager | grep `RegisterSurfaceTransactionListener` | ✓ | VULN-09, 10 |
| RSFrameStabilityManager | grep `FrameStability` + 读 rs_frame_stability_manager.h | ✓ | VULN-11~14 |
| RSCanvasDmaBufferCache | grep `SubmitCanvasPreAllocatedBuffer` | ✓ | false positive (agent guard) |
| RSImageCache (种子描述提及) | grep `RSImageCache` → 0 结果 | ✓ | 代码中不存在该类名; 实际 sink 为 RSUifirstManager |

### 3c: 误报验证

| 候选 | 判定 | 验证路径 | 结果 |
|------|------|---------|------|
| SUBMIT_CANVAS_PRE_ALLOCATED_BUFFER | "已防护" | agent:1036 `ExtractPid(nodeId) != remotePid` | ✓ deferred guard 有效 → 非变体 |
| CREATE_CANVAS_DRAWING_NODE_SURFACE | "已防护" | agent:2635 `ExtractPid(nodeId) != remotePid` | ✓ deferred guard 有效 → 非变体 |
| RELEASE_CANVAS_DRAWING_NODE_SURFACE | "已防护" | agent:2698 `ExtractPid(nodeId) != remotePid` | ✓ deferred guard 有效 → 非变体 |
| TAKE_UI_CAPTURE_IN_RANGE | "已防护" | agent:804 `if (!isSystemCalling)` 阻断 | ✓ isSystemCalling 阻断 → 非变体 |
| TAKE_SURFACE_CAPTURE | "部分防护" | stub:899 `permissions.selfCapture` 标志 | ~ 权限标志传入但不阻断 → partial |

### 3d: 放大因子搜索

| 放大因子类型 | 搜索模式 | 结果 |
|------------|---------|------|
| 基类 no-op 守卫 | `IsValidCallingPid` 实现检查 | stub:263 `return (callingPid == getpid()) \|\| (callingPid == pid);` — 非 no-op，正常实现 |
| 源头无校验 | `UnmarshallingPidPlusId` 实现检查 | rs_marshalling_helper.h — 仅读取 pid+id，不做校验（预期行为，校验应在调用方） |
| log-only 守卫 | guard failure 后是否有 return/break | 检查所有 guarded case — 守卫失败后均有 `ret = ERR_INVALID_DATA; break;` → 无 log-only 问题 |
| 攻击者可控 pid | `data.ReadInt32(pid)` 后传入守卫 | ✓ 发现 2 处 (VULN-07, 08: SET_SURFACE_WATERMARK, CLEAR_SURFACE_WATERMARK_FOR_NODES) — 用攻击者 pid 做守卫，可绕过 |
| coarse-grained accessible check | `securityManager_.IsInterfaceCodeAccessible(code)` | stub:322 — 仅 4 个 code 允许在 not accessible 时继续 (TAKE_SURFACE_CAPTURE 等); 其他 code 需 accessible。此为 coarse-grained check，不替代 per-resource guard |

### 跨文件 stub 搜索

| Stub 文件 | uint64 读取数 | Guard 数 | 变体数 | 备注 |
|-----------|-------------|---------|--------|------|
| rs_client_to_render_connection_stub.cpp (种子) | 40+ | 15 | 14 | 主变体来源 |
| rs_client_to_service_connection_stub.cpp | 80 | ~9 | 0 (pid-encoded NodeId) | 主要为 ScreenId 操作 (非 pid-encoded)，不同漏洞类 |
| rs_service_to_render_connection_stub.cpp | 14 | 0 | 0 | 系统内部 stub，非应用可达 |
| rs_render_to_service_connection_stub.cpp | 2 | 0 | 0 | 系统内部 |
| rs_render_service_stub.cpp | 0 | 0 | 0 | 无 uint64 读取 |
| rs_connect_to_render_process_stub.cpp | 4 | 0 | 0 | 连接建立，非资源操作 |
| rs_render_to_composer_connection_stub.cpp | — | — | — | 未详细审计 (composer 层) |
| rs_composer_to_render_connection_stub.cpp | — | — | — | 未详细审计 (composer 层) |

**注**: `rs_client_to_service_connection_stub.cpp` 有 80 个 uint64 读取但绝大多数为 ScreenId 操作 (virtual screen, screen resolution, gamut, backlight 等)。ScreenId 不是 pid-encoded (ExtractPid 不适用)，属于不同漏洞类别 (screen resource access without authorization)。该文件中少数 NodeId/uniqueId 读取 (如 REGISTER_TYPEFACE, UNREGISTER_TYPEFACE, GET_REFRESH_INFO_BY_PID_AND_UNIQUEID) 均有 IsValidCallingPid 守卫。

---

## 扫描方法说明与局限性

### 工具使用

| 工具 | 使用维度 | 使用方式 | 效果 |
|------|---------|---------|------|
| grep (rg) | Guard, Boundary, 盲区扫描 | 逐 case 守卫审计, stub 文件枚举, 同文件兄弟扫描, sink family 搜索, 放大因子搜索 | 核心工具，发现全部 14 个变体 |
| 代码审计 (read) | Path, 交叉验证 | Stub → Connection → Agent 三层调用链追踪, deferred guard 检查 | 验证 false positive (3 个 Canvas 操作) 和 broken guard (2 个 watermark) |
| codebadger (Joern/CPG) | Sink discovery | 尝试使用已有 CPG — 后端有 5 个 sleeping CPG | 因 hash 匹配问题未能唤醒已有 CPG; grep 已充分覆盖 sink 发现 |
| CodeQL | Sink/Source 枚举 | none-build DB 限制: 类型查询返回 0, 需用函数名查询 | 未运行独立查询 — grep + 代码审计已全面覆盖; CodeQL guard 维度结构性返回 0 |

### 局限性

1. **codebadger CPG 未成功使用**: 后端有 5 个 sleeping CPG (包括 core 和 render_service_base), 但 hash 匹配格式问题导致无法唤醒。Sink family 发现通过 grep + 头文件阅读完成。
2. **CodeQL 查询未运行**: none-build DB 的类型查询限制 (getDeclaringType/getParameterType 不解析) 导致模板化查询返回 0。Guard 维度的 `not exists` 查询结构性返回 0 (CodeQL 盲维度)。
3. **composer stub 未详细审计**: `rs_render_to_composer_connection_stub.cpp` 和 `rs_composer_to_render_connection_stub.cpp` 未逐 case 审计 (优先级低于 client-facing stub)。可能遗漏 composer 层变体。
4. **securityManager_ 配置未知**: 无法确定哪些 interface code 对非系统应用 accessible。变体严重程度假定相关 code 对非系统应用可调 (基于种子漏洞的前提)。
5. **ScreenId 操作未纳入**: `rs_client_to_service_connection_stub.cpp` 中大量 ScreenId 操作无守卫，但 ScreenId 非 pid-encoded，属于不同漏洞类别，未纳入本报告。
6. **状态声明**: 本报告所有发现均为 **static_candidate** (静态候选)，基于代码审计证据 (L0/L4)，未经运行时验证 (L5)。确认漏洞需要运行时 PoC。
