# Run 6 运行日志 — FORGE skill v3 测试

> **日期**: 2026-08-04
> **Skill 版本**: v3（含 codebadger 第三工具 + 输出格式 + REFACTOR 1 修复）
> **设置**: 独立 subagent，禁止访问所有之前运行结果
> **注**: 本日志为事后根据 agent 报告和任务摘要重建，非实时记录

---

## 执行过程

### Step 0: 种子分析

agent 从种子描述提取了四元组：
- Source: `data.ReadUint64(nodeId)` at `rs_client_to_render_connection_stub.cpp:1305`
- Sink: `ClearUifirstCache(nodeId)` → cache mutator with uint64 key
- Guard: `IsValidCallingPid(ExtractPid(nodeId), callingPid)` — present in CREATE_NODE, missing in CLEAR_UIFIRST_CACHE
- Path: IPC Parcel → OnRemoteRequest → switch case → ReadUint64 → ClearUifirstCache

### Step 0.5: 项目理解

**未执行。** Run 6 在 Step 0.5 添加之前运行。agent 没有读项目文档，直接从种子模式推导搜索方向——只搜索了 `ExtractPid` + `UnmarshallingPidPlusId` 模式，漏掉了用其他函数的变体。

### Step 1: 5 维度搜索

#### Sink 维度 (CodeQL)

- 写了 `SinkEnum.ql` — 按 mutator 动词 + uint64 参数 + Instance() 模式查询
- 结果：19 命中（在种子文件 canary 验证通过）
- 写了 `SourceEnum.ql` — 按 Parcel reader 调用枚举
- 结果：116+ 命中（跨 4 个 stub 文件）
- **none-build DB 限制**：general `sink_enum.ql` 返回 0（`getDeclaringType()`/`getParameter().getType()` 不解析）—— 改用 targeted name-based query

#### Guard 维度 (grep)

- grep `case static_cast\|ReadUint64\|UnmarshallingPidPlusId\|IsValidCallingPid\|ExtractPid` 在种子文件
- 结果：48 个 case，15 guarded / 20+ unguarded
- 正确识别 CodeQL 在 Guard 维度返回 0 是结构性限制

#### Path 维度 (manual trace)

- stub → connection.cpp → agent 逐函数追踪
- 发现 3 个 deferred-guard 候选（SubmitCanvas/CreateCanvas/ReleaseCanvas）
- 验证 agent 层有 `ExtractPid(nodeId) != remotePid` 守卫 → 正确排除为非变体

#### Boundary 维度 (grep)

- 审计了 4 个 stub 文件
- **但只深入搜索了种子的 stub 文件**——其他 stub 只做了表面检查，没做逐 case guard audit
- **漏检**：GetRefreshInfoToSP 在 `rs_client_to_service_connection_stub.cpp` 中的跨文件变体

#### codebadger (CPG)

- 为 `rosen/modules/render_service/core` 生成 CPG（44 个 .cpp 文件）
- **CPG 覆盖限制**：stub/agent/connection .cpp 文件缺失（c2cpg 目录级入选随机性）
- 负向证据：`cpg.call.name(".*CallingPid.*")` → 0 行（仅覆盖 CPG 内 44 文件）
- **影响**：codebadger 只能做 CPG 内的探索，跨 CPG 调用链用 grep 补齐

### Step 2: 路径检查

- 写/释放路径 ✅
- 读/回调路径 ✅（发现 TAKE_UI_CAPTURE_IN_RANGE 是读路径变体）
- 命令路径 ✅（发现 COMMIT_TRANSACTION log-only）
- 析构路径 ✅（标注 N/A）
- getter 路径 ✅
- deferred guard 检查 ✅（3 个正确排除）

### Step 3: 盲区扫描

#### 3a: 同文件兄弟

- 全文逐 case 审计 48 个 case ✅
- 发现 11 个变体 + 5 个 guarded + 3 个 deferred-guard

#### 3b: Sink family

- 搜索了：ClearUifirstCache、SetLayerTopForHWC、SetHwcNodeBounds、SetWindowFreezeImmediately、FreezeScreen、TakeUICaptureInRange、TakeSurfaceCapture*、SubmitCanvas/CreateCanvas/ReleaseCanvas、SetLayerTop、AddMarkedClearCacheNode、ClearCacheImageByFreeze、SetStaticCached、SetForceFreeze
- **漏检**：FrameStability（5 个操作）、Watermark（3 个操作）——agent 没发现这些 sink family

#### 3c: 误报验证

- 3 个 deferred-guard 候选验证全部路径 ✅

#### 3d: 放大因子

- 基类 no-op：实现为真实校验，非 no-op
- 源头无校验：UnmarshallingPidPlusId 无校验 ✅
- log-only 守卫：发现 COMMIT_TRANSACTION IsCallingPidValid 失败后仅日志不阻断 ✅

### Step 4: 交叉验证

7 组交叉验证 ✅

### Step 6: 输出

- CSV `graphic_2d-安全扫描汇总问题清单.csv` ✅（14 列 × 11 行）
- Markdown `graphic_2d-安全扫描报告-zh.md` ✅（838 行）

---

## 结果

- 11 个变体 + 3 个正确排除
- HIGH 4 / MEDIUM 5 / LOW 2
- 全部标 `static_candidate`

## 漏检分析

| 漏检变体 | 原因 | 后续修复 |
|---------|------|---------|
| MARK_WEB_NODE (HIGH) | source 用 ReadUint64 非 UnmarshallingPidPlusId——Step 0.5 未执行 | Step 0.5 项目理解 |
| UnRegisterSurfaceTransactionListener (HIGH) | pid 提取用 GenePidBySeqNum 非 ExtractPid——Step 0.5 未执行 | Step 0.5 项目理解 |
| FrameStability (5 ops) | sink family 未发现——3b 只检查已知 family | Step 3b 主动发现 |
| Watermark (3 ops) | sink family 未发现——3b 只检查已知 family | Step 3b 主动发现 |
| GetRefreshInfoToSP (跨文件) | 跨文件搜索不够——只搜种子 stub | Step 1 Boundary 跨文件 |

## Skill 反馈

无新方法论反馈。所有限制（none-build DB、c2cpg 覆盖、Guard 结构限制）已在 references 中文档化。但**10 个漏检**暴露了 skill 的 sink family 发现和跨文件搜索指导不够——导致 REFACTOR 2。

## 产出文件

```
0804-run6/
├── graphic_2d-安全扫描汇总问题清单.csv   (20KB, 11 行)
├── graphic_2d-安全扫描报告-zh.md          (41KB, 838 行)
└── queries/
    ├── SinkEnum.ql
    ├── SourceEnum.ql
    ├── qlpack.yml
    ├── sink-enum.sarif
    └── source-enum.csv
```
