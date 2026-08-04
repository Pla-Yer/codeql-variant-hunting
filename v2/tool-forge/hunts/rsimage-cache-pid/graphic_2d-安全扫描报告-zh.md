# 安全扫描报告

**扫描目标:** `graphic_2d`
**发现问题总数:** 3
**扫描时间:** 2026-08-04 09:15
**扫描方法:** FORGE 变体狩猎（CodeQL CPG + grep 逐 case 守卫审计 + 路径完整性分析 + 盲区扫描）

## 种子漏洞分析

**种子:** RSImageCache 所有操作方法只接受 `uniqueId`（uint64，高 32 位为 pid）作为键，不校验 `ExtractPid(uniqueId)` 与 IPC 框架提供的真实 `callingPid` 是否匹配，恶意应用可跨进程访问/释放其他进程缓存。

**V_seed = (Source, Sink, Guard, Path)**

| 要素 | 内容 |
|------|------|
| **Source** | `UnmarshallingPidPlusId(parcel, uniqueId)` — 从 IPC Parcel 读取攻击者可控的 uint64 uniqueId（高 32 位编码 pid） |
| **Sink** | `RSImageCache::Instance()` 的所有操作方法（CachePixelMap / GetPixelMapCache / ReleasePixelMapCache / CacheDrawingImage / GetDrawingImageCache / ReleaseDrawingImageCache / CacheEditablePixelMap / GetEditablePixelMapCache / DiscardEditablePixelMapCache / DecreaseRefCountAndDiscardEditablePixelMapCache / DecreaseRefCountAndReleaseEditablePixelMapCache / CollectUniqueId / CacheRenderDrawingImageByPixelMapId / GetRenderDrawingImageCacheByPixelMapId / IncreaseDrawingImageCacheRefCount / IncreasePixelMapCacheRefCount / IncreaseEditablePixelMapCacheRefCount / CheckRefCntAndReleaseImageCache）—— 均以 `uint64_t uniqueId` 为键 |
| **Guard** | `IsValidCallingPid(ExtractPid(uniqueId), callingPid)` — 代码库中已存在（定义于 `rs_client_to_service_connection_stub.cpp:317` 和 `rs_client_to_render_connection_stub.cpp:263`），typeface IPC cases 已使用，但 RSImageCache 路径未使用 |
| **Path** | IPC Parcel (COMMIT_TRANSACTION) → 事务数据反序列化 → draw command → `RSMarshallingHelper::Unmarshalling(RSImage)` → `RSImageBase::Unmarshalling` → `UnmarshallingPidPlusId(parcel, uniqueId)` → `RSImageCache::Instance().{CachePixelMap|GetPixelMapCache|...}(uniqueId)` |

### 5 维搜索维度

| 维度 | 工具 | 查询/模式 | 结果 |
|------|------|----------|------|
| **Sink** | CodeQL + grep | singleton + uint64 key + cache verb | RSImageCache(20+ 方法), RSTypefaceCache(已守卫), RSUifirstManager(未守卫) |
| **Source** | CodeQL | `UnmarshallingPidPlusId` 调用全集 | 27 命中（none-build DB 部分覆盖）；grep 补充 rs_image_base.cpp:411 |
| **Guard** | grep | 逐 case 守卫审计（`IsValidCallingPid` / `ExtractPid` 对比） | render connection stub: 12 guarded / 36+ unguarded；service connection stub: 8 guarded (typeface) |
| **Path** | codegraph + grep | 5 路径类型检查 | RSImageCache 全部 5 路径无守卫 |
| **Boundary** | grep | 所有 IPC stub 文件枚举 + uint64 读取 | 8 个主要 stub 审计完成 |

---

## 按严重程度汇总

| 严重程度 | 数量 |
|----------|-------|
| CRITICAL | 1 |
| HIGH | 0 |
| MEDIUM | 2 |
| LOW | 0 |
| **Total** | **3** |

## 按规则统计

| 规则 ID | 规则名称 | 数量 |
|----------|----------|-------|
| VULN-1 | Missing PID validation in RSImageCache via RSImage unmarshalling | 1 |
| VULN-2 | Missing PID validation in CLEAR_UIFIRST_CACHE | 1 |
| VULN-3 | Missing PID validation in SET_LAYER_TOP_FOR_HARDWARE_COMPOSER | 1 |

## 按安全类别统计

| 安全类别 | 问题数 |
|---------|--------|
| 权限校验 | 3 |

---

## CRITICAL Severity

#### CRITICAL-1: Missing PID validation in RSImageCache via RSImage unmarshalling — cross-process cache access/release

**基本信息**

| 字段 | 值 |
|-------|-------|
| **规则 ID** | `VULN-1` |
| **规则名称** | Missing PID validation in RSImageCache via RSImage unmarshalling — cross-process cache access/release |
| **分类** | 权限校验 |
| **严重程度** | CRITICAL |
| **文件** | `rosen/modules/render_service_base/src/render/rs_image_base.cpp` |
| **行号** | 411-466 |
| **函数** | `RSImageBase::Unmarshalling` |
| **CWE** | CWE-862 (Missing Authorization) |

**问题描述**

【变体狩猎】RSImage 反序列化路径中 `UnmarshallingPidPlusId(parcel, uniqueId)` 读取攻击者可控的 uint64 `uniqueId`（高 32 位编码 pid）后，直接传入 `RSImageCache::Instance()` 的所有操作方法，未校验 `ExtractPid(uniqueId)` 与 IPC 框架提供的真实 `callingPid` 是否匹配。

`COMMIT_TRANSACTION` 接口在 `rs_iclient_to_render_connection_ipc_interface_code_access_verifier.cpp` 的 `IsExclusiveVerificationPassed` 中未列出（default `hasPermission = true`），即**对所有应用开放**。任意应用均可通过发送携带伪造 `uniqueId` 的 RSImage 事务，跨进程操作其他进程的 RSImageCache 缓存。

RSImageCache 的 `CachePixelMap` 方法（rs_image_cache.cpp:77）和 `ReleasePixelMapCache` 方法（rs_image_cache.cpp:145）均以 `uniqueId` 直接作为 `std::unordered_map<uint64_t, ...>` 的键，且内部通过 `uniqueId >> 32` 提取 pid（rs_image_cache.cpp:85,159），说明代码知道 uniqueId 编码了 pid，但**从未在入口处校验该 pid 与 callingPid 匹配**。

事务数据的 `IsCallingPidValid`（rs_transaction_data.cpp:464）只校验 command 的 `nodeId`，**不校验 RSImage 内嵌的 `uniqueId`**——uniqueId 是 RSImage 序列化数据中独立于 command nodeId 的另一个 uint64。

**数据流分析**

- **SOURCE**: `RSMarshallingHelper::UnmarshallingPidPlusId(parcel, uniqueId)`（rs_image_base.cpp:411）—— 从 IPC Parcel 读取攻击者可控的 uint64 uniqueId
- **PROPAGATION**: `uniqueId` → `RSImageBase::Unmarshalling`（rs_image_base.cpp:502）→ `UnmarshallingDrawingImageAndPixelMap(parcel, uniqueId, ...)`（rs_image_base.cpp:516）→ 传入多个 RSImageCache 方法
- **SINK**: `RSImageCache::Instance().{CachePixelMap|GetPixelMapCache|ReleasePixelMapCache|CacheDrawingImage|GetDrawingImageCache|CacheEditablePixelMap|GetEditablePixelMapCache|DiscardEditablePixelMapCache|...}(uniqueId)` —— 全部以 uniqueId 为键，无 `IsValidCallingPid(ExtractPid(uniqueId), callingPid)` 守卫

**攻击路径**

1. **入口**: 恶意应用通过 `COMMIT_TRANSACTION` IPC 接口向 RenderService 发送事务数据，事务中包含一个 draw command，command 携带一个 RSImage
2. **传播**: RenderService 反序列化事务数据 → draw command → `RSMarshallingHelper::Unmarshalling(parcel, rsImage_)`（rs_draw_cmd.cpp:279）→ `RSImage::Unmarshalling`（rs_image.cpp:954）→ `UnmarshallingIdAndRect`（rs_image_base.cpp:409）→ `UnmarshallingPidPlusId(parcel, uniqueId)` 读取攻击者构造的 uniqueId（高 32 位为目标进程 pid）
3. **利用**: `UnmarshallingDrawingImageAndPixelMap` 将 uniqueId 传入 RSImageCache 各方法：
   - `GetPixelMapCache(uniqueId)` —— **读取**目标进程的缓存 PixelMap（信息泄露）
   - `CachePixelMap(uniqueId, pixelMap)` —— **污染**目标进程缓存（注入伪造数据）
   - `ReleasePixelMapCache(uniqueId)` —— **释放**目标进程缓存（DoS / 潜在 UAF，若目标进程仍持有引用）
   - `DiscardEditablePixelMapCache(uniqueId)` —— **丢弃**目标进程的可编辑 PixelMap 缓存
4. **影响**: 跨进程缓存读取（信息泄露）、缓存污染、缓存释放（拒绝服务/潜在 UAF/双重释放）

**问题代码**

```cpp
// rs_image_base.cpp:409-424 — SOURCE: 读取攻击者可控 uniqueId
static bool UnmarshallingIdAndRect(Parcel& parcel, uint64_t& uniqueId, RectF& srcRect, RectF& dstRect)
{
    if (!RSMarshallingHelper::UnmarshallingPidPlusId(parcel, uniqueId)) {  // ← 攻击者可控
        return false;
    }
    ...
}

// rs_image_base.cpp:426-466 — SINK: uniqueId 直达 RSImageCache，无守卫
bool RSImageBase::UnmarshallingDrawingImageAndPixelMap(Parcel& parcel, uint64_t uniqueId, ...)
{
    ...
    img = RSImageCache::Instance().GetDrawingImageCache(uniqueId);     // ← 无守卫！getter 路径
    ...
    RSImageCache::Instance().CachePixelMap(uniqueId, pixelMap);        // ← 无守卫！cache 路径
    ...
    RSImageCache::Instance().DiscardEditablePixelMapCache(uniqueId);   // ← 无守卫！release 路径
}
```

**上下文代码**

```cpp
// rs_client_to_service_connection_stub.cpp:2122-2142 — 有守卫的 typeface case（对比）
case NEED_REGISTER_TYPEFACE: {
    uint64_t uniqueId{0};
    uint32_t hash{0};
    if (!data.ReadUint64(uniqueId) || !data.ReadUint32(hash)) { break; }
    if (IsValidCallingPid(ExtractPid(uniqueId), callingPid)) {  // ← 正确：守卫
        result = RSTypefaceCache::Instance().HasTypeface(uniqueId, hash);
    } else {
        RS_LOGE("...no permission NEED_REGISTER_TYPEFACE");
    }
    break;
}
```

**影响**: 任意应用可跨进程读取/污染/释放其他进程的 RSImageCache 缓存（PixelMap、Drawing::Image），导致信息泄露、渲染异常、拒绝服务，潜在 UAF/双重释放。

**修复建议**: 在 `RSImageBase::Unmarshalling` 读取 `uniqueId` 后、调用 RSImageCache 前，添加 `IsValidCallingPid(ExtractPid(uniqueId), callingPid)` 校验；或在 `RSMarshallingHelper::Unmarshalling(PixelMap, uniqueId)` 层添加校验。参照 `rs_client_to_service_connection_stub.cpp:2132` 的 `NEED_REGISTER_TYPEFACE` case。

---

## MEDIUM Severity

#### MEDIUM-1: Missing PID validation in CLEAR_UIFIRST_CACHE — cross-process UIFirst cache clear

**基本信息**

| 字段 | 值 |
|-------|-------|
| **规则 ID** | `VULN-2` |
| **规则名称** | Missing PID validation in CLEAR_UIFIRST_CACHE — cross-process UIFirst cache clear |
| **分类** | 权限校验 |
| **严重程度** | MEDIUM |
| **文件** | `rosen/modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp` |
| **行号** | 1303-1311 |
| **函数** | `RSClientToRenderConnectionStub::CLEAR_UIFIRST_CACHE` |
| **CWE** | CWE-862 (Missing Authorization) |

**问题描述**

【变体狩猎】【PID校验缺失】`CLEAR_UIFIRST_CACHE` case 读取 uint64 `nodeId` 后直接调用 `ClearUifirstCache(nodeId)`，无 `IsValidCallingPid(ExtractPid(nodeId), callingPid)` 守卫。连接层 `RSClientToRenderConnection::ClearUifirstCache`（rs_client_to_render_connection.cpp:580）**未传 `remotePid_`**，agent 层 `RSRenderPipelineAgent::ClearUifirstCache`（rs_render_pipeline_agent.cpp:973）也**无 `ExtractPid` 检查**，直接将 `nodeId` 传入 `RSUifirstManager::Instance().AddMarkedClearCacheNode(id)`。

该接口在 `rs_iclient_to_render_connection_ipc_interface_code_access_verifier.cpp:109` 中仅允许 TaskManager 调用（`IsTaskManagerCalling`），但 TaskManager 的 pid 与目标 NodeId 中编码的 pid 不同，`IsValidCallingPid(ExtractPid(nodeId), callingPid)` 会返回 false——然而该守卫不存在，因此 TaskManager 可清除任意进程的 UIFirst 子线程渲染缓存。

对比同文件 `SET_WINDOW_CONTAINER` case（line 1265）有 `IsValidCallingPid(ExtractPid(nodeId), callingPid)` 守卫；`ReleaseCanvasDrawingNodeSurface`（rs_render_pipeline_agent.cpp:2698）有 deferred guard `ExtractPid(nodeId) != remotePid`。

**数据流分析**

- **SOURCE**: `data.ReadUint64(nodeId)`（rs_client_to_render_connection_stub.cpp:1305）—— 从 IPC Parcel 读取攻击者可控的 uint64 nodeId
- **PROPAGATION**: `ClearUifirstCache(nodeId)` → `RSClientToRenderConnection::ClearUifirstCache(id)`（未传 remotePid_）→ `RSRenderPipelineAgent::ClearUifirstCache(id)`（无 ExtractPid 检查）
- **SINK**: `RSUifirstManager::Instance().AddMarkedClearCacheNode(id)`（rs_render_pipeline_agent.cpp:980）→ `ProcessMarkedNodeSubThreadCache`（rs_uifirst_manager.cpp:2519）→ `rsSubThreadCache.ClearCacheSurfaceOnly()`（rs_uifirst_manager.cpp:2538）

**攻击路径**

1. **入口**: TaskManager Service 通过 `CLEAR_UIFIRST_CACHE` IPC 接口发送任意 `nodeId`
2. **传播**: stub → `ClearUifirstCache(nodeId)` → 连接层（未传 remotePid_）→ agent 层（无 ExtractPid 检查）→ `RSUifirstManager::Instance().AddMarkedClearCacheNode(id)`
3. **利用**: `AddMarkedClearCacheNode` 将 nodeId 加入 `markedClearCacheNodes_` 集合，`ProcessMarkedNodeSubThreadCache` 遍历该集合并对每个 nodeId 执行 `ClearCacheSurfaceOnly()` 和 `ResetCacheReuseCount()`
4. **影响**: 跨进程 UIFirst 缓存清除，导致其他进程渲染性能降级

**问题代码**

```cpp
// rs_client_to_render_connection_stub.cpp:1303-1311 — 无守卫
case CLEAR_UIFIRST_CACHE: {
    NodeId nodeId = {};
    if (!data.ReadUint64(nodeId)) {       // ← 攻击者可控
        break;
    }
    ClearUifirstCache(nodeId);             // ← 无守卫！
    break;
}

// rs_client_to_render_connection.cpp:580-586 — 未传 remotePid_
void RSClientToRenderConnection::ClearUifirstCache(NodeId id) {
    renderPipelineAgent_->ClearUifirstCache(id);  // ← 对比 SubmitCanvasPreAllocatedBuffer 传 remotePid_
}

// rs_render_pipeline_agent.cpp:973-983 — 无 ExtractPid 检查
void RSRenderPipelineAgent::ClearUifirstCache(NodeId id) {
    auto task = [id]() -> void {
        RSUifirstManager::Instance().AddMarkedClearCacheNode(id);  // ← 无 ExtractPid(id) != remotePid 检查！
    };
}
```

**上下文代码**

```cpp
// rs_client_to_render_connection_stub.cpp:1265-1279 — 有守卫的兄弟 case（对比）
case SET_WINDOW_CONTAINER: {
    NodeId nodeId = {};
    if (!data.ReadUint64(nodeId) || !data.ReadBool(isEnabled)) { break; }
    if (!IsValidCallingPid(ExtractPid(nodeId), callingPid)) {  // ← 正确：守卫
        break;
    }
    SetWindowContainer(nodeId, isEnabled);
}

// rs_render_pipeline_agent.cpp:2698 — deferred guard（对比）
void RSRenderPipelineAgent::ReleaseCanvasDrawingNodeSurface(NodeId nodeId, pid_t remotePid) {
    if (ExtractPid(nodeId) != remotePid) {  // ← 正确：deferred guard
        return;
    }
    ...
}

// rs_client_to_render_connection.cpp:597-604 — 正确传 remotePid_（对比）
int32_t SubmitCanvasPreAllocatedBuffer(NodeId nodeId, ...) {
    return renderPipelineAgent_->SubmitCanvasPreAllocatedBuffer(remotePid_, nodeId, ...);  // ← 传 remotePid_
}
```

**影响**: TaskManager Service 可清除任意进程的 UIFirst 子线程渲染缓存，导致其他进程渲染性能降级。

**修复建议**: 在 stub case 或 `RSClientToRenderConnection::ClearUifirstCache` 中添加 `IsValidCallingPid(ExtractPid(nodeId), callingPid)` 校验；或参照 `ReleaseCanvasDrawingNodeSurface` 传递 `remotePid_` 并在 agent 层检查 `ExtractPid(nodeId) != remotePid`。

---

#### MEDIUM-2: Missing PID validation in SET_LAYER_TOP_FOR_HARDWARE_COMPOSER — cross-process layer manipulation

**基本信息**

| 字段 | 值 |
|-------|-------|
| **规则 ID** | `VULN-3` |
| **规则名称** | Missing PID validation in SET_LAYER_TOP_FOR_HARDWARE_COMPOSER — cross-process layer manipulation |
| **分类** | 权限校验 |
| **严重程度** | MEDIUM |
| **文件** | `rosen/modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp` |
| **行号** | 1253-1262 |
| **函数** | `RSClientToRenderConnectionStub::SET_LAYER_TOP_FOR_HARDWARE_COMPOSER` |
| **CWE** | CWE-862 (Missing Authorization) |

**问题描述**

【变体狩猎】【PID校验缺失】`SET_LAYER_TOP_FOR_HARDWARE_COMPOSER` case 读取 uint64 `nodeId` 后直接调用 `SetLayerTopForHWC(nodeId, isTop, topLayerZOrder)`，无 `IsValidCallingPid(ExtractPid(nodeId), callingPid)` 守卫。连接层 `RSClientToRenderConnection::SetLayerTopForHWC`（rs_client_to_render_connection.cpp:555）**未传 `remotePid_`**，agent 层 `RSRenderPipelineAgent::SetLayerTopForHWC`（rs_render_pipeline_agent.cpp:918）也**无 `ExtractPid` 检查**，直接按 `nodeId` 查找 `RSSurfaceRenderNode` 并修改其图层属性。

该接口在 `rs_iclient_to_render_connection_ipc_interface_code_access_verifier.cpp:97` 中仅允许 StylusService 调用（`IsStylusServiceCalling`），但 StylusService 的 pid 与目标 NodeId 中编码的 pid 不同，无守卫则可操作任意进程的 Surface 节点图层。

**数据流分析**

- **SOURCE**: `data.ReadUint64(nodeId)`（rs_client_to_render_connection_stub.cpp:1257）—— 从 IPC Parcel 读取攻击者可控的 uint64 nodeId
- **PROPAGATION**: `SetLayerTopForHWC(nodeId, isTop, topLayerZOrder)` → `RSClientToRenderConnection::SetLayerTopForHWC`（未传 remotePid_）→ `RSRenderPipelineAgent::SetLayerTopForHWC`（无 ExtractPid 检查）
- **SINK**: `context.GetNodeMap().GetRenderNode<RSSurfaceRenderNode>(nodeId)` → `surfaceNode->SetLayerTop(isTop, false)` + `surfaceNode->SetTopLayerZOrder(zOrder)`（rs_render_pipeline_agent.cpp:930-931）

**攻击路径**

1. **入口**: StylusService 通过 `SET_LAYER_TOP_FOR_HARDWARE_COMPOSER` IPC 接口发送任意 `nodeId`
2. **传播**: stub → `SetLayerTopForHWC(nodeId, ...)` → 连接层（未传 remotePid_）→ agent 层（无 ExtractPid 检查）→ `GetRenderNode<RSSurfaceRenderNode>(nodeId)` 查找目标进程节点
3. **利用**: 对目标进程的 Surface 节点执行 `SetLayerTop` 和 `SetTopLayerZOrder`，修改其 HWC 图层 Z-Order
4. **影响**: 跨进程图层属性篡改，导致视觉层叠异常（可隐藏/遮挡其他应用内容）

**问题代码**

```cpp
// rs_client_to_render_connection_stub.cpp:1253-1262 — 无守卫
case SET_LAYER_TOP_FOR_HARDWARE_COMPOSER: {
    NodeId nodeId = {};
    bool isTop{false};
    uint32_t topLayerZOrder = 0;
    if (!data.ReadUint64(nodeId) || ...) {  // ← 攻击者可控
        break;
    }
    SetLayerTopForHWC(nodeId, isTop, topLayerZOrder);  // ← 无守卫！
    break;
}

// rs_render_pipeline_agent.cpp:918-937 — 无 ExtractPid 检查
ErrCode RSRenderPipelineAgent::SetLayerTopForHWC(NodeId nodeId, bool isTop, uint32_t zOrder) {
    auto task = [...]() -> void {
        auto surfaceNode = context.GetNodeMap()
            .GetRenderNode<RSSurfaceRenderNode>(nodeId);  // ← 跨进程查找节点
        surfaceNode->SetLayerTop(isTop, false);           // ← 篡改属性
        surfaceNode->SetTopLayerZOrder(zOrder);           // ← 篡改属性
    };
}
```

**上下文代码**

```cpp
// rs_client_to_render_connection_stub.cpp:1265-1279 — 有守卫的兄弟 case（对比）
case SET_WINDOW_CONTAINER: {
    NodeId nodeId = {};
    if (!data.ReadUint64(nodeId) || !data.ReadBool(isEnabled)) { break; }
    if (!IsValidCallingPid(ExtractPid(nodeId), callingPid)) {  // ← 正确：守卫
        break;
    }
    SetWindowContainer(nodeId, isEnabled);
}

// rs_render_pipeline_agent.cpp:2636 — deferred guard（对比）
void RSRenderPipelineAgent::CreateCanvasDrawingNodeSurface(NodeId nodeId, pid_t remotePid) {
    if (ExtractPid(nodeId) != remotePid) {  // ← 正确：deferred guard
        return;
    }
    ...
}
```

**影响**: StylusService 可修改任意进程 Surface 节点的 HWC 图层 Z-Order 和 top 标志，导致视觉层叠异常。

**修复建议**: 在 stub case 或 `RSClientToRenderConnection::SetLayerTopForHWC` 中添加 `IsValidCallingPid(ExtractPid(nodeId), callingPid)` 校验；或参照 `ReleaseCanvasDrawingNodeSurface` 传递 `remotePid_` 并在 agent 层检查 `ExtractPid(nodeId) != remotePid`。

---

## 扫描方法

| 维度 | 工具 | 查询/模式 | 结果 |
|------|------|----------|------|
| **Sink** | CodeQL | `SinkEnum.ql`: cache/get/release verb + uint64 param | 25 命中（含 test/typeface/RSImageCache）；grep 补充 RSImageCache 20+ 方法、RSUifirstManager、SetLayerTopForHWC |
| **Source** | CodeQL | `SourceEnum.ql`: `UnmarshallingPidPlusId` 调用全集 | 27 命中（none-build DB 部分覆盖）；grep 补充 rs_image_base.cpp:411 |
| **Guard** | grep | 逐 case 守卫审计（`IsValidCallingPid` / `ExtractPid` 对比） | render connection stub: 48 ReadUint64, 12 guarded, CLEAR_UIFIRST_CACHE + SET_LAYER_TOP_FOR_HARDWARE_COMPOSER unguarded；service connection stub: 80 ReadUint64, 8 guarded (typeface) |
| **Path** | grep + codegraph | 5 路径类型检查（write/release, read/callback, command, destructor, getter） | RSImageCache 全部 5 路径无守卫；CLEAR_UIFIRST_CACHE write 路径无守卫；SET_LAYER_TOP write 路径无守卫 |
| **Boundary** | grep | 所有 IPC stub 文件枚举 + uint64 读取 | 8 个主要 stub 审计完成 |

## 交叉验证

| 发现来源 | 验证工具 | 验证内容 | 结果 |
|---------|---------|---------|------|
| CodeQL sink | grep guard | RSImageCache 是否从 IPC 可达 | ✓ COMMIT_TRANSACTION (default accessible) → RSImage::Unmarshalling → RSImageCache |
| grep unguarded (CLEAR_UIFIRST_CACHE) | codegraph + 源码阅读 | nodeId 是否直达 RSUifirstManager | ✓ stub → connection(未传 remotePid_) → agent(无 ExtractPid 检查) → RSUifirstManager::AddMarkedClearCacheNode |
| grep unguarded (SET_LAYER_TOP_FOR_HARDWARE_COMPOSER) | 源码阅读 | nodeId 是否直达 Surface 节点操作 | ✓ stub → connection(未传 remotePid_) → agent(无 ExtractPid 检查) → GetRenderNode → SetLayerTop |
| "已防护"判断 (RELEASE_CANVAS_DRAWING_NODE_SURFACE) | 源码阅读 deferred guard | 是否有 deferred ExtractPid 检查 | ✓ rs_render_pipeline_agent.cpp:2698 `ExtractPid(nodeId) != remotePid` |
| "已防护"判断 (typeface cases) | 源码阅读 guard | 是否有 IsValidCallingPid | ✓ rs_client_to_service_connection_stub.cpp:2132,2160,2190,2210 |

## 盲区扫描

| 盲区类型 | 执行情况 | 发现 |
|---------|---------|------|
| **同文件兄弟** | render connection stub 全部 case 扫描 | 发现 CLEAR_UIFIRST_CACHE 和 SET_LAYER_TOP_FOR_HARDWARE_COMPOSER 在 SET_WINDOW_CONTAINER(守卫) 附近；RSImageCache 20+ 方法全部为同文件兄弟 sink |
| **Sink family** | RSImageCache, RSTypefaceCache, RSUifirstManager, RSSurfaceBufferCallbackManager, MemoryTrack, RSFilterCacheMemoryController 6 个 family 搜索 | RSImageCache(种子), RSUifirstManager(变体), RSTypefaceCache(已守卫), 其余非 uint64-key 缓存模式 |
| **误报验证** | RELEASE_CANVAS_DRAWING_NODE_SURFACE, CREATE_CANVAS_DRAWING_NODE_SURFACE, SubmitCanvasPreAllocatedBuffer 验证 | 3 个均有 deferred guard (ExtractPid != remotePid)，正确排除 |
| **放大因子** | 3 类搜索（基类 no-op guard, 源头无校验, log-only guard） | IsValidCallingPid 基类实现非 no-op（return callingPid==getpid() \|\| callingPid==pid）；UnmarshallingPidPlusId 源头无校验（1 处修复覆盖所有调用点） |

## Safe Contrasts（已处置的安全对比）

| Case | 文件:行 | 守卫 | 状态 |
|------|---------|------|------|
| NEED_REGISTER_TYPEFACE | rs_client_to_service_connection_stub.cpp:2132 | `IsValidCallingPid(ExtractPid(uniqueId), callingPid)` | provided |
| REGISTER_TYPEFACE | rs_client_to_service_connection_stub.cpp:2160 | `IsValidCallingPid(ExtractPid(uniqueId), callingPid)` | provided |
| UNREGISTER_TYPEFACE | rs_client_to_service_connection_stub.cpp:2190 | `IsValidCallingPid(ExtractPid(uniqueId), callingPid)` | provided |
| REGISTER_SHARED_TYPEFACE | rs_client_to_service_connection_stub.cpp:2210 | `IsValidCallingPid(ExtractPid(sharedTypeface.id_), callingPid)` | provided |
| SET_WINDOW_CONTAINER | rs_client_to_render_connection_stub.cpp:1273 | `IsValidCallingPid(ExtractPid(nodeId), callingPid)` | provided |
| CREATE_NODE | rs_client_to_render_connection_stub.cpp:466 | `IsValidCallingPid(ExtractPid(nodeId), callingPid)` | provided |
| GET_BITMAP | rs_client_to_render_connection_stub.cpp:664 | `IsValidCallingPid(ExtractPid(id), callingPid)` | provided |
| GET_PIXELMAP | rs_client_to_render_connection_stub.cpp:702 | `IsValidCallingPid(ExtractPid(id), callingPid)` | provided |
| RELEASE_CANVAS_DRAWING_NODE_SURFACE | rs_render_pipeline_agent.cpp:2698 | `ExtractPid(nodeId) != remotePid` (deferred) | provided |
| CREATE_CANVAS_DRAWING_NODE_SURFACE | rs_render_pipeline_agent.cpp:2636 | `ExtractPid(nodeId) != remotePid` (deferred) | provided |
| SYNC_FRAME_RATE_RANGE | rs_client_to_service_connection_stub.cpp:958 | `ExtractPid(id) != callingPid` | provided |
| UNREGISTER_FRAME_RATE_LINKER | rs_client_to_service_connection_stub.cpp:988 | `ExtractPid(id) != callingPid` | provided |
