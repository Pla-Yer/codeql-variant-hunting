# 安全扫描报告

**扫描目标:** `graphic_2d`
**发现问题总数:** 11
**扫描时间:** 2026-08-04 06:50

**种子漏洞:** `RSClientToRenderConnectionStub::OnRemoteRequest` 的 `CLEAR_UIFIRST_CACHE` case 从 Parcel 读取 `uint64_t nodeId` 后直接调用 `ClearUifirstCache(nodeId)`，无 `IsValidCallingPid(ExtractPid(nodeId), callingPid)` 守卫。对比同文件 `CREATE_NODE` (line 466) 有守卫。

**共享安全不变量:** IPC 操作接受 pid-encoded NodeId（高 32 位为 pid）并据此 mutate/read 进程拥有的资源时，必须校验 `ExtractPid(nodeId)` 与 IPC 框架提供的 `callingPid` 匹配。

---

## 按严重程度汇总

| 严重程度 | 数量 |
|----------|-------|
| HIGH | 4 |
| MEDIUM | 5 |
| LOW | 2 |
| **Total** | **11** |

## 按规则统计

| 规则 ID | 规则名称 | 数量 |
|----------|----------|-------|
| VULN-1 | CLEAR_UIFIRST_CACHE — 跨进程缓存清除无 PID 校验（种子） | 1 |
| VULN-2 | SET_LAYER_TOP_FOR_HARDWARE_COMPOSER — 跨进程图层置顶无 PID 校验 | 1 |
| VULN-3 | SET_WINDOW_FREEZE_IMMEDIATELY — 跨进程窗口冻结无 PID 校验 | 1 |
| VULN-4 | FREEZE_SCREEN — 跨进程屏幕冻结无 PID 校验 | 1 |
| VULN-5 | SET_POINTER_POSITION — 跨进程 HWC 节点边界篡改无 PID 校验 | 1 |
| VULN-6 | TAKE_UI_CAPTURE_IN_RANGE — 系统应用跨进程 UI 截图无所有权校验 | 1 |
| VULN-7 | TAKE_SURFACE_CAPTURE_WITH_ALL_WINDOWS — 系统应用全窗口截图无所有权校验 | 1 |
| VULN-8 | TAKE_SURFACE_CAPTURE — callingPid==0 旁路 | 1 |
| VULN-9 | TAKE_SURFACE_CAPTURE_SOLO — 系统应用独立节点截图无所有权校验 | 1 |
| VULN-10 | SET_FOCUS_APP_INFO — 焦点节点 ID 无所有权校验 | 1 |
| VULN-11 | COMMIT_TRANSACTION — log-only 守卫放大因子 | 1 |

## 按安全类别统计

| 安全类别 | 问题数 |
|---------|--------|
| 权限校验 | 11 |

---

## HIGH Severity

#### HIGH-1: CLEAR_UIFIRST_CACHE — 跨进程缓存清除无 PID 校验（种子）

**基本信息**

| 字段 | 值 |
|-------|-------|
| **规则 ID** | `VULN-1` |
| **规则名称** | CLEAR_UIFIRST_CACHE — 跨进程缓存清除无 PID 校验（种子） |
| **分类** | 权限校验 |
| **严重程度** | HIGH |
| **文件** | `rosen/modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp` |
| **行号** | 1303-1312 |
| **函数** | `OnRemoteRequest::CLEAR_UIFIRST_CACHE` |
| **CWE** | CWE-862 |

**问题描述**

【变体狩猎】【PID校验缺失】`CLEAR_UIFIRST_CACHE` case 从 Parcel 读取 `uint64_t nodeId` 后直接调用 `ClearUifirstCache(nodeId)`，无 `IsValidCallingPid(ExtractPid(nodeId), callingPid)` 守卫。Agent 层 `RSRenderPipelineAgent::ClearUifirstCache(id)` 亦无 `remotePid` 校验，直接 `RSUifirstManager::Instance().AddMarkedClearCacheNode(id)`。对比同文件 `CREATE_NODE` (line 466) 有完整守卫。

**数据流分析**

- **SOURCE**: `data.ReadUint64(nodeId)` — IPC Parcel uint64 读取（line 1305），攻击者完全控制 nodeId 值
- **PROPAGATION**: `nodeId` 直接传入 `ClearUifirstCache(nodeId)` → Agent `ClearUifirstCache(id)` → `RSUifirstManager::Instance().AddMarkedClearCacheNode(id)`，无任何中间校验
- **SINK**: `RSUifirstManager::Instance().AddMarkedClearCacheNode(id)` — 以任意 nodeId 标记清除 UI 缓存

**攻击路径**

1. **入口**: 恶意应用获取 `RSIClientToRenderConnection` IPC 代理，发送 `CLEAR_UIFIRST_CACHE` 码
2. **传播**: Parcel 携带目标进程的 nodeId（高 32 位为目标 pid，低 32 位为目标节点 id），无守卫直达 Agent
3. **利用**: `RSUifirstManager` 标记清除目标进程的 UI 缓存节点
4. **影响**: 目标进程 UI 缓存被清除，渲染异常/闪烁/黑屏

**问题代码**

```cpp
// rs_client_to_render_connection_stub.cpp:1303-1312
case static_cast<uint32_t>(RSIClientToRenderConnectionInterfaceCode::CLEAR_UIFIRST_CACHE) : {
    NodeId nodeId = {};
    if (!data.ReadUint64(nodeId)) {       // ← 攻击者控制
        ret = ERR_INVALID_DATA;
        break;
    }
    ClearUifirstCache(nodeId);             // ← 无守卫！直接调用
    break;
}
// rs_render_pipeline_agent.cpp:973-983
void RSRenderPipelineAgent::ClearUifirstCache(NodeId id) {
    auto task = [id]() -> void {
        RSUifirstManager::Instance().AddMarkedClearCacheNode(id);  // ← 无 remotePid 校验
    };
    pipeline->PostMainThreadTask(task);
}
```

**上下文代码**

```cpp
// rs_client_to_render_connection_stub.cpp:456-470 — 有守卫的兄弟 case
case static_cast<uint32_t>(RSIClientToRenderConnectionInterfaceCode::CREATE_NODE): {
    uint64_t nodeId{0};
    if (!data.ReadUint64(nodeId)) { ... }
    bool isNonSystemCalling = false;
    RSInterfaceCodeAccessVerifierBase::GetAccessType(isTokenTypeValid, isNonSystemCalling);
    if (isNonSystemCalling && !IsValidCallingPid(ExtractPid(nodeId), callingPid)) {  // ← 正确守卫
        ret = ERR_INVALID_DATA;
        break;
    }
    ...
}
```

**影响**: 恶意应用可构造任意 nodeId 跨进程清除其他进程的 UI 缓存，导致其他应用渲染异常或闪烁。

**修复建议**: 添加 `IsValidCallingPid(ExtractPid(nodeId), callingPid)` 校验，参照同文件 `CREATE_NODE` case (line 466)。

---

#### HIGH-2: SET_LAYER_TOP_FOR_HARDWARE_COMPOSER — 跨进程图层置顶无 PID 校验

**基本信息**

| 字段 | 值 |
|-------|-------|
| **规则 ID** | `VULN-2` |
| **规则名称** | SET_LAYER_TOP_FOR_HARDWARE_COMPOSER — 跨进程图层置顶无 PID 校验 |
| **分类** | 权限校验 |
| **严重程度** | HIGH |
| **文件** | `rosen/modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp` |
| **行号** | 1253-1264 |
| **函数** | `OnRemoteRequest::SET_LAYER_TOP_FOR_HARDWARE_COMPOSER` |
| **CWE** | CWE-862 |

**问题描述**

【变体狩猎】【PID校验缺失】`SET_LAYER_TOP_FOR_HARDWARE_COMPOSER` case 从 Parcel 读取 `NodeId nodeId` 后直接调用 `SetLayerTopForHWC(nodeId, isTop, topLayerZOrder)`，无 `IsValidCallingPid/ExtractPid` 守卫。Agent 层 `SetLayerTopForHWC` 查找 `RSSurfaceRenderNode` 后调用 `SetLayerTop/SetTopLayerZOrder`，无 `remotePid` 校验。**Stub 和 Agent 双层均无守卫。**

**数据流分析**

- **SOURCE**: `data.ReadUint64(nodeId)` — IPC Parcel NodeId 读取（line 1257）
- **PROPAGATION**: `nodeId` → `SetLayerTopForHWC(nodeId, isTop, topLayerZOrder)` → Agent 查找 `RSSurfaceRenderNode` → `SetLayerTop(isTop)` + `SetTopLayerZOrder(zOrder)`
- **SINK**: `surfaceNode->SetLayerTop(isTop)` / `surfaceNode->SetTopLayerZOrder(zOrder)` — 篡改目标进程 surface 节点的图层 Z-order

**攻击路径**

1. **入口**: 恶意应用发送 `SET_LAYER_TOP_FOR_HARDWARE_COMPOSER` IPC 码，Parcel 携带目标进程 nodeId
2. **传播**: nodeId 无守卫直达 Agent，Agent 按 nodeId 查找节点（不校验所属进程）
3. **利用**: 调用 `SetLayerTop` 将目标 surface 置顶/下移，`SetTopLayerZOrder` 篡改 Z-order
4. **影响**: 目标应用窗口层级被篡改，界面错乱/覆盖/遮挡

**问题代码**

```cpp
// rs_client_to_render_connection_stub.cpp:1253-1264
case static_cast<uint32_t>(RSIClientToRenderConnectionInterfaceCode::SET_LAYER_TOP_FOR_HARDWARE_COMPOSER) : {
    NodeId nodeId = {};
    bool isTop{false};
    uint32_t topLayerZOrder = 0;
    if (!data.ReadUint64(nodeId) || !data.ReadBool(isTop) || !data.ReadUint32(topLayerZOrder)) {
        ret = ERR_INVALID_DATA; break;
    }
    SetLayerTopForHWC(nodeId, isTop, topLayerZOrder);   // ← 无守卫！
    break;
}
// rs_render_pipeline_agent.cpp:918-938 — Agent 亦无校验
auto surfaceNode = context.GetNodeMap().GetRenderNode<RSSurfaceRenderNode>(nodeId);
surfaceNode->SetLayerTop(isTop, false);    // ← 直接操作其他进程节点
surfaceNode->SetTopLayerZOrder(zOrder);
```

**上下文代码**

```cpp
// rs_client_to_render_connection_stub.cpp:1265-1280 — 有守卫的兄弟 case
case static_cast<uint32_t>(RSIClientToRenderConnectionInterfaceCode::SET_WINDOW_CONTAINER) : {
    NodeId nodeId = {};
    if (!data.ReadUint64(nodeId) || !data.ReadBool(isEnabled)) { ... }
    if (!IsValidCallingPid(ExtractPid(nodeId), callingPid)) {  // ← 正确守卫
        ret = ERR_INVALID_DATA; break;
    }
    SetWindowContainer(nodeId, isEnabled);
}
```

**影响**: 恶意应用可构造其他进程的 nodeId 将其 surface 图层强制置顶或下移，篡改其他应用窗口的 Z-order 层级，导致界面错乱或覆盖。

**修复建议**: 添加 `IsValidCallingPid(ExtractPid(nodeId), callingPid)` 校验，参照 `SET_WINDOW_CONTAINER` case (line 1273)。

---

#### HIGH-3: SET_WINDOW_FREEZE_IMMEDIATELY — 跨进程窗口冻结无 PID 校验

**基本信息**

| 字段 | 值 |
|-------|-------|
| **规则 ID** | `VULN-3` |
| **规则名称** | SET_WINDOW_FREEZE_IMMEDIATELY — 跨进程窗口冻结无 PID 校验 |
| **分类** | 权限校验 |
| **严重程度** | HIGH |
| **文件** | `rosen/modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp` |
| **行号** | 996-1038 |
| **函数** | `OnRemoteRequest::SET_WINDOW_FREEZE_IMMEDIATELY` |
| **CWE** | CWE-862 |

**问题描述**

【变体狩猎】【PID校验缺失】`SET_WINDOW_FREEZE_IMMEDIATELY` case 通过 `UnmarshallingPidPlusId` 读取 `NodeId id`（明确 pid-encoded）后直接调用 `SetWindowFreezeImmediately(id, ...)`，无 `IsValidCallingPid/ExtractPid` 守卫。Agent 层查找任意 node 并调用 `SetStaticCached/ClearCacheImageByFreeze`，无 `remotePid` 校验。**使用 UnmarshallingPidPlusId 读取（明确 pid-encoded）但仍无守卫。**

**数据流分析**

- **SOURCE**: `RSMarshallingHelper::UnmarshallingPidPlusId(data, id)` — 明确 pid-encoded NodeId 读取（line 998）
- **PROPAGATION**: `id` → `SetWindowFreezeImmediately(id, isFreeze, cb, ...)` → Agent 查找 `GetRenderNode(id)` → `SetStaticCached(isFreeze)` + `Capture` 或 `ClearCacheImageByFreeze(id)`
- **SINK**: `node->SetStaticCached(isFreeze)` / `RSSurfaceCaptureTaskParallel::ClearCacheImageByFreeze(id)` — 冻结/清除目标进程节点缓存

**攻击路径**

1. **入口**: 恶意应用发送 `SET_WINDOW_FREEZE_IMMEDIATELY` IPC 码，Parcel 携带目标进程 pid-encoded nodeId
2. **传播**: nodeId 经 UnmarshallingPidPlusId 读取后无守卫直达 Agent
3. **利用**: `isFreeze=true` 冻结目标窗口；`isFreeze=false` 触发 `ClearCacheImageByFreeze(id)` 清除缓存截图
4. **影响**: 目标窗口被冻结/解冻，或缓存截图被清除，渲染异常

**问题代码**

```cpp
// rs_client_to_render_connection_stub.cpp:996-1038
case static_cast<uint32_t>(RSIClientToRenderConnectionInterfaceCode::SET_WINDOW_FREEZE_IMMEDIATELY): {
    NodeId id{0};
    if (!RSMarshallingHelper::UnmarshallingPidPlusId(data, id)) {  // ← pid-encoded 但无守卫
        ret = ERR_INVALID_DATA; break;
    }
    // ... 无 ExtractPid/IsValidCallingPid 校验 ...
    SetWindowFreezeImmediately(id, isFreeze, cb, captureConfig, blurParam);  // ← 无守卫！
    break;
}
// rs_render_pipeline_agent.cpp:758-792 — Agent 无 remotePid 校验
node->SetStaticCached(isFreeze);
RSSurfaceCaptureTaskParallel::ClearCacheImageByFreeze(id);  // ← 清除其他进程缓存
```

**上下文代码**

```cpp
// rs_client_to_render_connection_stub.cpp:1500-1514 — 有守卫的兄弟 case（同样用 UnmarshallingPidPlusId）
case static_cast<uint32_t>(...REGISTER_SURFACE_OCCLUSION_CHANGE_CALLBACK): {
    NodeId id{0};
    if (!RSMarshallingHelper::UnmarshallingPidPlusId(data, id)) { ... }
    if (!IsValidCallingPid(ExtractPid(id), callingPid)) {  // ← 正确守卫
        ret = ERR_INVALID_DATA; break;
    }
    RegisterSurfaceOcclusionChangeCallback(id, callback, partitionPoints);
}
```

**影响**: 恶意应用可冻结/解冻其他进程的窗口节点，或通过 `isFreeze=false` 触发 `ClearCacheImageByFreeze(id)` 清除其他进程缓存截图。

**修复建议**: 添加 `IsValidCallingPid(ExtractPid(id), callingPid)` 校验，参照 `REGISTER_SURFACE_OCCLUSION_CHANGE_CALLBACK` case (line 1509)。

---

#### HIGH-4: COMMIT_TRANSACTION — log-only 守卫放大因子

**基本信息**

| 字段 | 值 |
|-------|-------|
| **规则 ID** | `VULN-11` |
| **规则名称** | COMMIT_TRANSACTION — IsCallingPidValid 失败后仅日志不阻断（放大因子） |
| **分类** | 权限校验 |
| **严重程度** | HIGH |
| **文件** | `rosen/modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp` |
| **行号** | 378-383 |
| **函数** | `OnRemoteRequest::COMMIT_TRANSACTION` |
| **CWE** | CWE-862 |

**问题描述**

【变体狩猎】【放大因子-Log-only守卫】`COMMIT_TRANSACTION` case 调用 `IsCallingPidValid(callingPid, nodeMap)` 校验事务命令的 PID 合法性，但校验失败后仅 `RS_LOGE` 记日志，**不 return/break**，继续执行 `CommitTransaction(transactionData)`。该 log-only 守卫使事务中所有命令（含跨进程 nodeId 命令）在 PID 校验失败后仍被提交。此为**系统性放大因子**——一处 log-only 缺陷放大了事务内所有命令的跨进程访问风险。

**数据流分析**

- **SOURCE**: `data.ReadUint64` 读取的事务命令中携带的 nodeId（通过 `ParseTransactionData`）
- **PROPAGATION**: 事务数据经 `IsCallingPidValid` 检查（line 378），检查失败仅日志（line 379-381），无 return/break
- **SINK**: `CommitTransaction(transactionData)`（line 383）— 校验失败后仍提交全部事务命令

**攻击路径**

1. **入口**: 恶意应用通过 `COMMIT_TRANSACTION` 提交包含跨进程 nodeId 命令的事务
2. **传播**: `IsCallingPidValid` 检测到 PID 不匹配，记录日志
3. **利用**: 因无 return/break，控制流继续到 `CommitTransaction`，事务内所有命令被提交执行
4. **影响**: 事务中所有 nodeId 命令绕过 PID 校验，系统性放大跨进程访问风险

**问题代码**

```cpp
// rs_client_to_render_connection_stub.cpp:375-384
auto transactionData = RSBaseRenderUtil::ParseTransactionData(data, parcelNumber);
if (transactionData && isNonSystemAppCalling) {
    const auto& nodeMap = RSMainThread::Instance()->GetContext().GetNodeMap();
    if (!transactionData->IsCallingPidValid(callingPid, nodeMap)) {
        RS_LOGE("...COMMIT_TRANSACTION IsCallingPidValid check failed");
        // ← 仅日志！无 return/break！
    }
}
CommitTransaction(transactionData);   // ← 校验失败仍提交！
```

**上下文代码**

```cpp
// rs_client_to_render_connection_stub.cpp:446-449 — EXECUTE_SYNCHRONOUS_TASK 有正确阻断
if (!task->IsCallingPidValid(callingPid, nodeMap)) {
    ret = ERR_INVALID_STATE;
    break;   // ← 正确：失败后 break
}
```

**影响**: 所有通过 `COMMIT_TRANSACTION` 提交的事务命令（RSSurfaceRenderNode 操作、缓存操作等）在 PID 不匹配时仍被提交执行。一处 log-only 缺陷放大了事务内所有命令的跨进程访问风险。

**修复建议**: 在 `IsCallingPidValid` 失败后添加 `return ERR_INVALID_DATA` 或 `break`，阻断非法事务提交。参照 `EXECUTE_SYNCHRONOUS_TASK` case (line 446-449)。

---

## MEDIUM Severity

#### MEDIUM-1: FREEZE_SCREEN — 跨进程屏幕冻结无 PID 校验

**基本信息**

| 字段 | 值 |
|-------|-------|
| **规则 ID** | `VULN-4` |
| **规则名称** | FREEZE_SCREEN — 跨进程屏幕冻结无 PID 校验 |
| **分类** | 权限校验 |
| **严重程度** | MEDIUM |
| **文件** | `rosen/modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp` |
| **行号** | 1082-1103 |
| **函数** | `OnRemoteRequest::FREEZE_SCREEN` |
| **CWE** | CWE-862 |

**问题描述**

【变体狩猎】【PID校验缺失】`FREEZE_SCREEN` case 通过 `UnmarshallingPidPlusId` 读取 `NodeId id` 后直接调用 `FreezeScreen(id, isFreeze, needSync)`，无 `IsValidCallingPid/ExtractPid` 守卫。Agent 层查找 displayNode 并调用 `screenNode->SetForceFreeze(isFreeze)`，无 `remotePid` 校验。该操作为屏幕级冻结（影响全屏），资源类型与种子（进程级缓存）不同但同样缺乏 PID 校验。

**数据流分析**

- **SOURCE**: `RSMarshallingHelper::UnmarshallingPidPlusId(data, id)` — pid-encoded NodeId 读取（line 1084）
- **PROPAGATION**: `id` → `FreezeScreen(id, isFreeze, needSync)` → Agent 查找 displayNode → screenNode → `SetForceFreeze(isFreeze)`
- **SINK**: `screenNode->SetForceFreeze(isFreeze)` — 冻结/解冻屏幕

**攻击路径**

1. **入口**: 恶意应用发送 `FREEZE_SCREEN` IPC 码，Parcel 携带目标 display nodeId
2. **传播**: nodeId 无守卫直达 Agent，Agent 按 id 查找 display/screen 节点
3. **利用**: `SetForceFreeze(true)` 冻结屏幕，影响所有应用渲染
4. **影响**: 全屏冻结的拒绝服务攻击

**问题代码**

```cpp
// rs_client_to_render_connection_stub.cpp:1082-1103
case static_cast<uint32_t>(RSIClientToRenderConnectionInterfaceCode::FREEZE_SCREEN): {
    NodeId id { 0 };
    if (!RSMarshallingHelper::UnmarshallingPidPlusId(data, id)) {  // ← pid-encoded 无守卫
        ret = ERR_INVALID_DATA; break;
    }
    // ... 无 ExtractPid/IsValidCallingPid 校验 ...
    ret = FreezeScreen(id, isFreeze, needSync);   // ← 无守卫！
    break;
}
// rs_render_pipeline_agent.cpp:714-755 — Agent 无校验
screenNode->SetForceFreeze(isFreeze);   // ← 冻结任意屏幕
```

**上下文代码**

```cpp
// rs_client_to_render_connection_stub.cpp:787-822 — 有系统权限+PID校验的兄弟 case
case static_cast<uint32_t>(...SET_HIDE_PRIVACY_CONTENT) : {
    uint64_t id{0};
    if (!data.ReadUint64(id)) { ... }
    auto isSystemCalling = RSInterfaceCodeAccessVerifierBase::IsSystemCalling(...);
    if (!isSystemCalling) { ... break; }       // ← 系统权限校验
    if (ExtractPid(id) != callingPid) { ... break; }  // ← PID 校验
    SetHidePrivacyContent(id, needHidePrivacyContent, resCode);
}
```

**影响**: 恶意应用可冻结/解冻任意屏幕，造成全屏冻结的拒绝服务攻击，影响所有应用的渲染。

**修复建议**: 添加系统调用权限校验（`IsSystemCalling`）+ `ExtractPid` 所有权校验，参照 `SET_HIDE_PRIVACY_CONTENT` case (line 796-809)。

---

#### MEDIUM-2: SET_POINTER_POSITION — 跨进程 HWC 节点边界篡改无 PID 校验

**基本信息**

| 字段 | 值 |
|-------|-------|
| **规则 ID** | `VULN-5` |
| **规则名称** | SET_POINTER_POSITION — 跨进程 HWC 节点边界篡改无 PID 校验 |
| **分类** | 权限校验 |
| **严重程度** | MEDIUM |
| **文件** | `rosen/modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp` |
| **行号** | 1104-1122 |
| **函数** | `OnRemoteRequest::SET_POINTER_POSITION` |
| **CWE** | CWE-862 |

**问题描述**

【变体狩猎】【PID校验缺失】`SET_POINTER_POSITION` case 通过 `UnmarshallingPidPlusId` 读取 `NodeId id` 后直接调用 `SetHwcNodeBounds(id, positionX, ...)`，无 `IsValidCallingPid/ExtractPid` 守卫。Agent 层 `RSPointerWindowManager::SetHwcNodeBounds` 直接记录 `rsNodeId` 和边界坐标，无 `remotePid` 校验。

**数据流分析**

- **SOURCE**: `RSMarshallingHelper::UnmarshallingPidPlusId(data, id)` — pid-encoded NodeId 读取（line 1106）
- **PROPAGATION**: `id` → `SetHwcNodeBounds(id, positionX, ...)` → Agent → `RSPointerWindowManager::Instance().SetHwcNodeBounds(rsNodeId, ...)`
- **SINK**: `SetRsNodeId(rsNodeId)` + `SetBound(...)` — 篡改 HWC 节点边界

**攻击路径**

1. **入口**: 恶意应用发送 `SET_POINTER_POSITION` IPC 码，Parcel 携带目标 HWC nodeId + 伪造坐标
2. **传播**: nodeId 无守卫直达 PointerWindowManager
3. **利用**: `SetBound` + `SetRsNodeId` 篡改目标节点边界
4. **影响**: 影响指针渲染位置或 HWC 图层布局

**问题代码**

```cpp
// rs_client_to_render_connection_stub.cpp:1104-1122
case static_cast<uint32_t>(RSIClientToRenderConnectionInterfaceCode::SET_POINTER_POSITION): {
    NodeId id { 0 };
    if (!RSMarshallingHelper::UnmarshallingPidPlusId(data, id)) {  // ← pid-encoded 无守卫
        break;
    }
    // ... 读取 positionX/Y/Z/W ...
    SetHwcNodeBounds(id, positionX, positionY, positionZ, positionW);  // ← 无守卫！
    break;
}
// rs_render_pipeline_agent.cpp:817-835 — Agent 无校验
RSPointerWindowManager::Instance().SetHwcNodeBounds(rsNodeId, ...);   // ← 篡改任意节点边界
```

**上下文代码**

```cpp
// rs_client_to_render_connection_stub.cpp:599-610 — 有 ExtractPid 校验的兄弟 case
case static_cast<uint32_t>(...SET_BUFFER_CLEAR_LISTENER): {
    NodeId id{0};
    if (!data.ReadUint64(id)) { ... }
    if (!accessible && (ExtractPid(id) != callingPid)) {  // ← PID 校验
        break;
    }
    RegisterBufferClearListener(id, cb);
}
```

**影响**: 恶意应用可篡改其他进程 HWC 节点的边界坐标，影响指针渲染位置或 HWC 图层布局。

**修复建议**: 添加 `IsValidCallingPid(ExtractPid(id), callingPid)` 校验。

---

#### MEDIUM-3: TAKE_UI_CAPTURE_IN_RANGE — 系统应用跨进程 UI 截图无所有权校验

**基本信息**

| 字段 | 值 |
|-------|-------|
| **规则 ID** | `VULN-6` |
| **规则名称** | TAKE_UI_CAPTURE_IN_RANGE — 系统应用跨进程 UI 截图无节点所有权校验 |
| **分类** | 权限校验 |
| **严重程度** | MEDIUM |
| **文件** | `rosen/modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp` |
| **行号** | 964-995 |
| **函数** | `OnRemoteRequest::TAKE_UI_CAPTURE_IN_RANGE` |
| **CWE** | CWE-862 |

**问题描述**

【变体狩猎】【PID校验缺失】`TAKE_UI_CAPTURE_IN_RANGE` case 通过 `UnmarshallingPidPlusId` 读取 `NodeId id` 后调用 `TakeUICaptureInRange(id, cb, captureConfig, permissions)`，stub 无 `ExtractPid` 所有权校验。Agent 层仅检查 `isSystemCalling`（系统调用权限），**不校验 id 所属进程**。系统级应用可截取任意 UI 节点。

**数据流分析**

- **SOURCE**: `RSMarshallingHelper::UnmarshallingPidPlusId(data, id)` — pid-encoded NodeId（line 966）
- **PROPAGATION**: `id` → `TakeUICaptureInRange(id, ...)` → Agent `isSystemCalling` 检查 → `TakeSurfaceCaptureForUiParallel(id, ...)`
- **SINK**: `RSUiCaptureSoloTaskParallel::CaptureSoloNode(id, captureConfig)` — 截取目标节点 UI 内容

**攻击路径**

1. **入口**: 持有系统权限的应用发送 `TAKE_UI_CAPTURE_IN_RANGE` IPC 码，Parcel 携带目标进程 nodeId
2. **传播**: nodeId 无所有权校验，Agent 仅检查 `isSystemCalling` 通过
3. **利用**: `TakeSurfaceCaptureForUiParallel` 截取任意 UI 节点内容
4. **影响**: 跨进程 UI 内容信息泄露

**问题代码**

```cpp
// rs_client_to_render_connection_stub.cpp:964-995
case static_cast<uint32_t>(RSIClientToRenderConnectionInterfaceCode::TAKE_UI_CAPTURE_IN_RANGE): {
    NodeId id{0};
    if (!RSMarshallingHelper::UnmarshallingPidPlusId(data, id)) { ... }  // ← pid-encoded 无守卫
    // ... 无 ExtractPid/IsValidCallingPid 校验 ...
    TakeUICaptureInRange(id, cb, captureConfig, permissions);   // ← 无节点所有权校验
    break;
}
// rs_render_pipeline_agent.cpp:794-815 — Agent 仅检查 isSystemCalling
if (!isSystemCalling) {
    callback->OnSurfaceCapture(id, captureConfig, nullptr, CAPTURE_NO_PERMISSION);
    return;   // ← 仅系统权限，无节点 ownership 校验
}
TakeSurfaceCaptureForUiParallel(id, callback, captureConfig, {});   // ← 系统调用可截任意节点
```

**上下文代码**

```cpp
// rs_client_to_render_connection_stub.cpp:930-941 — 有 ExtractPid 校验的兄弟 case
case static_cast<uint32_t>(...TAKE_SELF_SURFACE_CAPTURE): {
    NodeId id{0};
    if (!data.ReadUint64(id)) { ... }
    if (ExtractPid(id) != callingPid) {   // ← 正确 PID 校验
        ret = ERR_INVALID_DATA; break;
    }
    TakeSelfSurfaceCapture(id, cb, captureConfig);
}
```

**影响**: 持有系统权限的应用可截取其他应用的任意 UI 节点内容，绕过节点所有权边界，造成信息泄露。

**修复建议**: Agent 层在 `isSystemCalling` 之外增加 `ExtractPid(id)` 所有权校验，或 stub 层增加 `ExtractPid(id)==callingPid` 校验。

---

#### MEDIUM-4: TAKE_SURFACE_CAPTURE_WITH_ALL_WINDOWS — 系统应用全窗口截图无所有权校验

**基本信息**

| 字段 | 值 |
|-------|-------|
| **规则 ID** | `VULN-7` |
| **规则名称** | TAKE_SURFACE_CAPTURE_WITH_ALL_WINDOWS — 系统应用全窗口截图无所有权校验 |
| **分类** | 权限校验 |
| **严重程度** | MEDIUM |
| **文件** | `rosen/modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp` |
| **行号** | 1039-1081 |
| **函数** | `OnRemoteRequest::TAKE_SURFACE_CAPTURE_WITH_ALL_WINDOWS` |
| **CWE** | CWE-862 |

**问题描述**

【变体狩猎】【PID校验缺失】`TAKE_SURFACE_CAPTURE_WITH_ALL_WINDOWS` case 通过 `UnmarshallingPidPlusId` 读取 `NodeId id` 后调用 `TakeSurfaceCaptureWithAllWindows(id, ...)`，stub 无 `ExtractPid` 所有权校验。Agent 层仅检查 `screenCapturePermission && isSystemCalling`，不校验 id 所属进程。

**数据流分析**

- **SOURCE**: `RSMarshallingHelper::UnmarshallingPidPlusId(data, id)` — pid-encoded NodeId（line 1041）
- **PROPAGATION**: `id` → `TakeSurfaceCaptureWithAllWindows(id, ...)` → Agent `hasPermission` 检查 → 查找 displayNode → `RSSurfaceCaptureTaskParallel::Capture`
- **SINK**: `RSSurfaceCaptureTaskParallel::Capture(callback, captureParam)` — 截取目标 display 节点全部窗口

**攻击路径**

1. **入口**: 持有截屏权限的系统应用发送 IPC 码，Parcel 携带目标 display nodeId
2. **传播**: nodeId 无所有权校验，Agent 仅检查 `screenCapturePermission && isSystemCalling` 通过
3. **利用**: 截取目标 display 节点全部窗口内容
4. **影响**: 跨进程全窗口内容信息泄露

**问题代码**

```cpp
// rs_client_to_render_connection_stub.cpp:1039-1081
case static_cast<uint32_t>(...TAKE_SURFACE_CAPTURE_WITH_ALL_WINDOWS): {
    NodeId id { 0 };
    if (!RSMarshallingHelper::UnmarshallingPidPlusId(data, id)) { ... }  // ← pid-encoded 无守卫
    // ... 无 ExtractPid/IsValidCallingPid 校验 ...
    ret = TakeSurfaceCaptureWithAllWindows(id, cb, captureConfig, ...);  // ← 无所有权校验
    break;
}
// rs_render_pipeline_agent.cpp:667-712 — Agent 仅检查系统权限
bool hasPermission = permissions.screenCapturePermission && permissions.isSystemCalling;
if (!hasPermission) { return ERR_PERMISSION_DENIED; }
// ← 通过后无 id 所有权校验，直接截取任意 display 节点
```

**上下文代码**

```cpp
// rs_render_pipeline_agent.cpp:542-545 — TakeSurfaceCapture 有 selfCapture 校验（对比）
auto surfaceCaptureHasPermission = blurParam.isNeedBlur ? isSystemCalling : (selfCapture || isSystemCalling);
if (... && !surfaceCaptureHasPermission) {   // ← selfCapture = ExtractPid(id)==callingPid
    return;
}
```

**影响**: 持有截屏权限的系统应用可截取任意 display 节点的全部窗口内容，绕过节点所有权边界。

**修复建议**: Agent 层在系统权限之外增加 `ExtractPid(id)` 所有权校验或节点归属验证。

---

#### MEDIUM-5: TAKE_SURFACE_CAPTURE — callingPid==0 旁路导致跨进程截图

**基本信息**

| 字段 | 值 |
|-------|-------|
| **规则 ID** | `VULN-8` |
| **规则名称** | TAKE_SURFACE_CAPTURE — callingPid==0 旁路导致跨进程截图 |
| **分类** | 权限校验 |
| **严重程度** | MEDIUM |
| **文件** | `rosen/modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp` |
| **行号** | 854-902 |
| **函数** | `OnRemoteRequest::TAKE_SURFACE_CAPTURE` |
| **CWE** | CWE-862 |

**问题描述**

【变体狩猎】【PID校验旁路】`TAKE_SURFACE_CAPTURE` case 通过 `UnmarshallingPidPlusId` 读取 `NodeId id`，`permissions.selfCapture = (ExtractPid(id) == callingPid || callingPid == 0)`。`callingPid==0` 条件导致 Linux 内核异步 binder 下 `selfCapture` 恒为 `true`，任何调用者均可截取任意节点。注释承认这是已知 workaround。

**数据流分析**

- **SOURCE**: `RSMarshallingHelper::UnmarshallingPidPlusId(data, id)` — pid-encoded NodeId（line 856）
- **PROPAGATION**: `id` → `permissions.selfCapture = (ExtractPid(id) == callingPid || callingPid == 0)` → `TakeSurfaceCapture(id, cb, ...)`
- **SINK**: `RSSurfaceCaptureTaskParallel::Capture(callback, captureParam)` — 截取任意节点内容

**攻击路径**

1. **入口**: 恶意应用发送 `TAKE_SURFACE_CAPTURE` IPC 码（Linux 内核异步 binder 场景下 callingPid=0）
2. **传播**: `selfCapture = (ExtractPid(id) == 0 || 0 == 0) = true`，旁路所有权检查
3. **利用**: Agent 的 `surfaceCaptureHasPermission = selfCapture || isSystemCalling` 通过，执行截图
4. **影响**: 跨进程 surface 内容信息泄露

**问题代码**

```cpp
// rs_client_to_render_connection_stub.cpp:892-900
RSSurfaceCapturePermissions permissions;
permissions.screenCapturePermission = accessible;
permissions.isSystemCalling = RSInterfaceCodeAccessVerifierBase::IsSystemCalling(...);
// Since GetCallingPid interface always returns 0 in async binder in Linux kernel
permissions.selfCapture = (ExtractPid(id) == callingPid || callingPid == 0);  // ← 旁路！
TakeSurfaceCapture(id, cb, captureConfig, blurParam, specifiedAreaRect, permissions);  // ← 可截任意节点
```

**上下文代码**

```cpp
// rs_render_pipeline_agent.cpp:542-545 — Agent 使用 selfCapture 但被旁路
auto surfaceCaptureHasPermission = blurParam.isNeedBlur ? isSystemCalling : (selfCapture || isSystemCalling);
// ← selfCapture 被 callingPid==0 设为 true → 此检查失效
```

**影响**: 在 Linux 内核异步 binder 场景下（callingPid 返回 0），恶意应用可截取其他进程任意 surface 节点的内容，造成跨进程信息泄露。

**修复建议**: 移除 `callingPid==0` 旁路，或使用连接创建时记录的 `remotePid_` 替代实时 `GetCallingPid()` 进行所有权校验。

---

## LOW Severity

#### LOW-1: TAKE_SURFACE_CAPTURE_SOLO — 系统应用独立节点截图无所有权校验

**基本信息**

| 字段 | 值 |
|-------|-------|
| **规则 ID** | `VULN-9` |
| **规则名称** | TAKE_SURFACE_CAPTURE_SOLO — 系统应用独立节点截图无所有权校验 |
| **分类** | 权限校验 |
| **严重程度** | LOW |
| **文件** | `rosen/modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp` |
| **行号** | 903-929 |
| **函数** | `OnRemoteRequest::TAKE_SURFACE_CAPTURE_SOLO` |
| **CWE** | CWE-862 |

**问题描述**

【变体狩猎】【PID校验缺失】`TAKE_SURFACE_CAPTURE_SOLO` case 从 Parcel 读取 `NodeId id`（`ReadUint64` 非 `UnmarshallingPidPlusId`），`permissions.selfCapture = ExtractPid(id) == callingPid`（无 `callingPid==0` 旁路）。但非系统调用者仅靠 `selfCapture` 限制，**系统调用者可截取任意节点**。Agent 层 `selfCapture||isSystemCalling` 通过即可截图。

**数据流分析**

- **SOURCE**: `data.ReadUint64(id)` — NodeId 读取（line 905）
- **PROPAGATION**: `id` → `permissions.selfCapture = ExtractPid(id) == callingPid` → `TakeSurfaceCaptureSoloNode(id, ...)` → Agent `selfCapture || isSystemCalling` 检查
- **SINK**: `RSUiCaptureSoloTaskParallel::CaptureSoloNode(id, captureConfig)` — 截取独立节点

**攻击路径**

1. **入口**: 持有系统权限的应用发送 `TAKE_SURFACE_CAPTURE_SOLO` IPC 码，Parcel 携带目标进程 nodeId
2. **传播**: `selfCapture` 为 false（不拥有节点），但 `isSystemCalling` 为 true → 通过
3. **利用**: `CaptureSoloNode` 截取任意独立节点内容
4. **影响**: 跨进程独立节点内容信息泄露（需系统权限）

**问题代码**

```cpp
// rs_client_to_render_connection_stub.cpp:903-929
case static_cast<uint32_t>(...TAKE_SURFACE_CAPTURE_SOLO): {
    NodeId id{0};
    if (!data.ReadUint64(id)) { ... }    // ← 无 ExtractPid 守卫
    permissions.selfCapture = ExtractPid(id) == callingPid;  // ← 仅 flag 非硬守卫
    pixelMapIdPairVector = TakeSurfaceCaptureSoloNode(id, captureConfig, permissions);
    break;
}
// rs_render_pipeline_agent.cpp:609-636
auto uiCaptureHasPermission = selfCapture || isSystemCalling;
if (!uiCaptureHasPermission) { return; }   // ← 系统调用者绕过 selfCapture
RSUiCaptureSoloTaskParallel::CaptureSoloNode(id, captureConfig);   // ← 截取任意节点
```

**上下文代码**

```cpp
// rs_client_to_render_connection_stub.cpp:930-941 — TAKE_SELF_SURFACE_CAPTURE 有硬守卫
if (ExtractPid(id) != callingPid) {   // ← 硬守卫 break
    ret = ERR_INVALID_DATA; break;
}
```

**影响**: 持有系统权限的应用可截取其他进程的独立 surface 节点内容。

**修复建议**: Agent 层在 `selfCapture||isSystemCalling` 之外增加节点归属校验。

---

#### LOW-2: SET_FOCUS_APP_INFO — 焦点节点 ID 无所有权校验

**基本信息**

| 字段 | 值 |
|-------|-------|
| **规则 ID** | `VULN-10` |
| **规则名称** | SET_FOCUS_APP_INFO — 焦点节点 ID 无所有权校验 |
| **分类** | 权限校验 |
| **严重程度** | LOW |
| **文件** | `rosen/modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp` |
| **行号** | 823-853 |
| **函数** | `OnRemoteRequest::SET_FOCUS_APP_INFO` |
| **CWE** | CWE-862 |

**问题描述**

【变体狩猎】【PID校验缺失】`SET_FOCUS_APP_INFO` case 通过 `UnmarshallingPidPlusId` 读取 `focusNodeId`，无 `ExtractPid/IsValidCallingPid` 守卫。`focusNodeId` 直接写入 `FocusAppInfo` 传给 `SetFocusAppInfo`，Agent 层无 `remotePid` 校验。影响为焦点状态篡改（非进程级资源访问），严重程度较低。

**数据流分析**

- **SOURCE**: `RSMarshallingHelper::UnmarshallingPidPlusId(data, focusNodeId)` — pid-encoded NodeId（line 836）
- **PROPAGATION**: `focusNodeId` → `FocusAppInfo.focusNodeId` → `SetFocusAppInfo(info, repCode)` → `mainThread->SetFocusAppInfo(info)`
- **SINK**: `mainThread->SetFocusAppInfo(info)` — 设置焦点节点

**攻击路径**

1. **入口**: 恶意应用发送 `SET_FOCUS_APP_INFO` IPC 码，Parcel 携带伪造 focusNodeId
2. **传播**: focusNodeId 无守卫直达 mainThread
3. **利用**: 焦点切换到任意节点
4. **影响**: 焦点状态篡改，影响焦点切换逻辑

**问题代码**

```cpp
// rs_client_to_render_connection_stub.cpp:823-853
case static_cast<uint32_t>(...SET_FOCUS_APP_INFO): {
    int32_t pid{0};
    if (!data.ReadInt32(pid)) { ... }
    uint64_t focusNodeId{0};
    if (!RSMarshallingHelper::UnmarshallingPidPlusId(data, focusNodeId)) { ... }  // ← 无守卫
    FocusAppInfo info = { .pid = pid, .focusNodeId = focusNodeId };
    SetFocusAppInfo(info, repCode);   // ← 无 ExtractPid 校验
    break;
}
// rs_render_pipeline_agent.cpp:431-446 — Agent 无校验
mainThread->SetFocusAppInfo(info);   // ← 直接设置
```

**上下文代码**

```cpp
// rs_client_to_render_connection_stub.cpp:456-470 — CREATE_NODE 有守卫（对比）
if (isNonSystemCalling && !IsValidCallingPid(ExtractPid(nodeId), callingPid)) {
    ret = ERR_INVALID_DATA; break;
}
```

**影响**: 恶意应用可设置任意 focusNodeId，篡改系统焦点应用信息，影响焦点切换逻辑。

**修复建议**: 添加 `ExtractPid(focusNodeId)` 与 `callingPid` 一致性校验。

---

## 扫描方法

| 维度 | 工具 | 查询/模式 | 结果 |
|------|------|----------|------|
| Sink | CodeQL | `SinkEnum.ql` — OnRemoteRequest 内按函数名匹配 sink 调用 | 19 命中（含 mutator + getter） |
| Sink | grep | 全文件逐 case 阅读 + sink 函数名反查 agent 实现 | 11 个无守卫/弱守卫 sink |
| Source | CodeQL | `SourceEnum.ql` — OnRemoteRequest 内 ReadUint64/UnmarshallingPidPlusId 枚举 | 116+ 命中（跨 4 个 stub 文件） |
| Guard | grep | 逐 case 文本对比 `IsValidCallingPid\|ExtractPid\|IsSystemCalling` | 11 guarded, 8 unguarded, 3 deferred-guard（agent 层 ExtractPid!=remotePid）, 1 log-only |
| Path | 源码审计 | stub → connection.cpp → agent (rs_render_pipeline_agent.cpp) 逐函数追踪 | 确认 8 个变体 stub→agent 双层无守卫；3 个 agent 层有 deferred guard（SubmitCanvas/CreateCanvas/ReleaseCanvas — 非变体） |
| Boundary | grep | `grep -rln OnRemoteRequest --include *_stub*.cpp` | 8 个生产 stub 文件；3 个含 uint64 源（client_to_render/seed、service_to_render/系统内部、client_to_service/有守卫） |
| Sink（发现） | codebadger/Joern | `cpg.typeDecl.name(".*Cache.*")` + `cpg.call.name(".*CallingPid.*")` 负向证据 | CPG 仅含 44 cpp 文件（stub/agent 缺失，c2cpg 覆盖限制）；0 个 CallingPid 调用（弱负向证据——守卫逻辑在 stub 文件中） |

## 交叉验证

| 发现来源 | 验证工具 | 验证内容 | 结果 |
|---------|---------|---------|------|
| CodeQL sink (19 命中) | grep guard | 各 sink 是否在 unguarded IPC case 中 | ✓ 11 个 unguarded/弱守卫 confirmed |
| grep unguarded case | 源码审计 (agent trace) | uint64 是否到达 sink 且 agent 无 deferred guard | ✓ 8 个双层无守卫；3 个有 deferred guard（排除） |
| 源码审计 "deferred guard" 判定 | grep remotePid_ | connection.cpp 是否传 remotePid_ 给 agent 且 agent 检查 | ✓ SubmitCanvas/CreateCanvas/ReleaseCanvas 有 ExtractPid!=remotePid 守卫（非变体） |
| grep "guarded" 判定 (5 guarded) | 全 5 路径检查 | 是否只检查写/释放路径 | ✓ CREATE_NODE/SET_WINDOW_CONTAINER 等守卫在 stub 硬阻断 |
| CodeQL source (116 命中) | grep sibling stubs | 其他 stub 文件是否有同模式 | △ service_to_render 是系统内部边界；client_to_service 有 10 个守卫调用 |
| 放大因子 (log-only) | 源码审计 | IsCallingPidValid 失败后是否 return/break | ✓ COMMIT_TRANSACTION 无 return；EXECUTE_SYNCHRONOUS_TASK 有 break（对比） |
| codebadger CPG | `cpg.file.name(".*stub.*")` | 目标 stub 文件是否在 CPG | ✗ CPG 仅含 .h 文件，stub .cpp 缺失（c2cpg 覆盖限制） |

## 盲区扫描

| 盲区类型 | 执行情况 | 发现 |
|---------|---------|------|
| 同文件兄弟 (3a) | 全文逐 case 审计 rs_client_to_render_connection_stub.cpp（48 个 case） | 11 个变体（含种子）；5 个 guarded；3 个 deferred-guard（非变体）；其余无 uint64 或非 pid-encoded id |
| Sink family (3b) | 显式搜索：ClearUifirstCache、SetLayerTopForHWC、SetHwcNodeBounds、SetWindowFreezeImmediately、FreezeScreen、TakeUICaptureInRange、TakeSurfaceCapture*、SubmitCanvas/CreateCanvas/ReleaseCanvas、SetLayerTop、AddMarkedClearCacheNode、ClearCacheImageByFreeze、SetStaticCached、SetForceFreeze | 全部 sink family 已搜索；SubmitCanvas/CreateCanvas/ReleaseCanvas 有 deferred guard（非变体） |
| 误报验证 (3c) | 对 3 个 deferred-guard 候选验证全部路径 | SubmitCanvasPreAllocatedBuffer: stub→connection(传 remotePid_)→agent(ExtractPid!=remotePid) ✓ 守卫有效，非变体；CreateCanvasDrawingNodeSurface: 同 ✓；ReleaseCanvasDrawingNodeSurface: 同 ✓ |
| 放大因子 (3d) | 3 类搜索：(1) IsValidCallingPid 基类 no-op → 实现为真实校验 `(callingPid==getpid())\|\|(callingPid==pid)`，非 no-op；(2) 源头无校验 → UnmarshallingPidPlusId 无校验，分布到调用点；(3) log-only 守卫 → **发现 COMMIT_TRANSACTION IsCallingPidValid 失败后仅日志不阻断**（VULN-11） |
| 边界维度 (跨 stub) | 审计 4 个 stub：client_to_render(种子)、service_to_render(系统内部)、client_to_service(有守卫)、connect_to_render_process | 种子文件为主战场；service_to_render 是系统内部 IPC 不同信任边界；client_to_service 有 10 个守卫调用 |

---

## 方法论说明与限制

1. **CodeQL none-build DB 限制**: `getDeclaringType()`/`getParameter().getType()` 可能不解析，改用函数名查询。宏门控代码（`#if defined(ROSEN_OHOS) && defined(RS_ENABLE_VK)` / `#ifdef RS_MODIFIERS_DRAW_ENABLE`）下的 sink（SubmitCanvasPreAllocatedBuffer 等）CodeQL 未匹配，通过源码审计补齐。

2. **codebadger CPG 覆盖限制**: 为 `rosen/modules/render_service/core` 生成 CPG（44 个 .cpp 文件），但 stub/agent/connection .cpp 文件缺失（c2cpg 目录级入选随机性）。负向证据（`cpg.call.name(".*CallingPid.*")` → 0 行）仅覆盖 CPG 内 44 文件，守卫逻辑实际在缺失的 stub 文件中。跨 CPG 调用链用 grep 源码补齐。

3. **Guard 维度**: CodeQL 在 Guard 维度返回 0 命中是结构性限制（`not exists` 在 case-block 级语义模糊）。Guard 维度全部由 grep 逐 case 审计完成。

4. **状态说明**: 所有发现为 `static_candidate`（静态候选），需 L5 运行时证据（IPC harness/PoC）方可晋级为 `confirmed`。
