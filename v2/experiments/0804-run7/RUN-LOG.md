# Run 7 运行日志 — FORGE skill v4 测试

> **日期**: 2026-08-04
> **Skill 版本**: v4（含 Step 0.5 项目理解 + sink family 主动发现 + 跨文件搜索）
> **设置**: 独立 subagent，禁止访问所有之前运行结果（含 Run 4/5/6）
> **注**: 本日志为事后根据 agent 报告和任务摘要重建，非实时记录

---

## 执行过程

### Step 0: 种子分析

agent 从种子描述提取四元组：
- Source: `data.ReadUint64(nodeId)` at stub:1305
- Sink: `ClearUifirstCache(nodeId)` → `RSUifirstManager::AddMarkedClearCacheNode(id)`
- Guard: `IsValidCallingPid(ExtractPid(nodeId), callingPid)` — CREATE_NODE 有，CLEAR_UIFIRST_CACHE 无
- Path: IPC Parcel → OnRemoteRequest → switch case → ReadUint64 → ClearUifirstCache → Agent → Manager

agent 注意到种子描述说"RSImageCache"但代码中实际 sink 是 RSUifirstManager——通过代码追踪发现了这一差异。

### Step 0.5: 项目理解（本次新增，关键修复）

agent 执行了项目理解步骤：

1. **读项目文档** — 理解 IPC 框架、安全模型、资源管理
2. **发现 6 个 guard 函数模式** — 不只 `ExtractPid`，还有其他 pid 提取函数
3. **发现 3 个 source 函数** — 不只 `UnmarshallingPidPlusId`，`ReadUint64` 也用于 pid-encoded id
4. **发现 6 个 sink family** — 包括之前未发现的 FrameStability 和 Watermark

**这是 Run 6 漏检 10 个变体的直接修复——agent 不再只搜索种子的具体函数名，而是先理解项目再广泛发现。**

### Step 1: 5 维度搜索

#### Sink 维度

- CodeQL 查询 + 源码审计 agent 层追踪
- 结合 Step 0.5 发现的 6 个 sink family 系统枚举

#### Source 维度

- CodeQL Parcel reader 枚举
- **包含 ReadUint64 作为 source**（Run 5 反馈#4 修复——通过 Step 0.5 发现）

#### Guard 维度 (grep)

- grep 逐 case 审计 60+ case
- 结果：15 guarded / 14 unguarded
- **包含不同 pid 提取函数**（Run 5 反馈#2 修复——通过 Step 0.5 发现）

#### Path 维度

- stub → connection.cpp → agent 三层调用链追踪
- 发现 3 个 deferred-guard 候选（Canvas 操作）
- 验证 agent 层有 `ExtractPid(nodeId) != remotePid` 守卫 → 正确排除

#### Boundary 维度（跨文件搜索，本次加强）

- **审计 7 个 stub 文件**（不只种子的 stub）
- client_to_service 80 个 uint64 读主要为 ScreenId（不同漏洞类——判定为非变体）
- service_to_render 是系统内部边界（不同信任边界）

### Step 2: 路径检查

- 写/释放路径 ✅
- 读/回调路径 ✅
- 命令路径 ✅（发现 COMMIT_TRANSACTION log-only）
- 析构路径 ✅
- getter 路径 ✅
- deferred guard 检查 ✅（3 个正确排除）
- **新发现**：Watermark 操作用攻击者从 Parcel 提供的 pid 做校验而非 callingPid——"破损守卫"新变体类型

### Step 3: 盲区扫描

#### 3a: 同文件兄弟

- 全文逐 case 审计 60+ case ✅

#### 3b: Sink Family 发现（本次加强）

- **主动发现 6 个 family**（不只检查已知的）：
  - ClearUifirstCache / RSUifirstManager
  - SetLayerTopForHWC / RSSurfaceRenderNode
  - SetHwcNodeBounds / RSPointerWindowManager
  - SetWindowFreezeImmediately / FreezeScreen
  - TakeUICaptureInRange / TakeSurfaceCapture*
  - SubmitCanvas/CreateCanvas/ReleaseCanvas（deferred guard，非变体）
- **新发现**：FrameStability（4 个操作，LOW——存在性校验但无所有权校验）
- **新发现**：Watermark（2 个操作，MEDIUM——破损守卫）

#### 3c: 误报验证

- 3 个 deferred-guard 候选验证全部路径 ✅

#### 3d: 放大因子

- 基类 no-op：实现为真实校验，非 no-op
- 源头无校验：发现 ✅
- log-only 守卫：发现 COMMIT_TRANSACTION ✅
- **新发现**：2 处攻击者可控 pid 绕过（watermark 操作）

### Step 4: 交叉验证

每个变体由 agent 层代码审计独立验证 ✅

### Step 6: 输出

- CSV `graphic_2d-安全扫描汇总问题清单.csv` ✅（14 列 × 14 行）
- Markdown `graphic_2d-安全扫描报告-zh.md` ✅（52KB）

---

## 结果

- **14 个变体** + 3 个正确排除
- HIGH 5 / MEDIUM 5 / LOW 4
- 全部标 `static_candidate`
- 1 个新变体类型（破损守卫——attacker-provided pid for validation）

## Run 6 漏检恢复情况

| Run 6 漏检 | Run 7 | 恢复方式 |
|-----------|-------|---------|
| MARK_WEB_NODE (HIGH) | ✅ VULN-5 | Step 0.5 发现 ReadUint64 也是 source |
| UnRegisterSurfaceTransactionListener | ✅ VULN-9/10 | Step 0.5 发现不同 pid 提取函数 |
| FrameStability (5 ops) | ✅ LOW (4个) | Step 3b 主动发现新 sink family |
| Watermark (3 ops) | ✅ VULN-7/8 (2个) | Step 3b 主动发现新 sink family + 识别"破损守卫" |
| GetRefreshInfoToSP (跨文件) | ⚠️ 判定为不同漏洞类 | agent 审计了其他 stub，判定为 ScreenId |

## Skill 反馈

无新方法论反馈。Step 0.5 + 3b + 跨文件搜索三项修复全部生效。

## 产出文件

```
0804-run7/
├── graphic_2d-安全扫描汇总问题清单.csv
├── graphic_2d-安全扫描报告-zh.md
└── queries/
```
