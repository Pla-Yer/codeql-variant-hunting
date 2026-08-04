# FORGE Skill 测试日志 — Run 5

> **日期**: 2026-08-04
> **测试类型**: REFACTOR 后重新验证
> **测试对象**: FORGE variant hunt skill（修复 Run 4 的 6 项反馈后）
> **测试方法**: 独立 subagent，禁止访问任何之前运行结果（含 Run 4）
> **种子**: 同 Run 4 — RSImageCache PID/uniqueId
> **代码仓**: `/srv/workspace/G2D-Sec/graphic_2d_src`
> **CodeQL DB**: `/srv/workspace/G2D-Sec/codeql-dbs/graphic_2d-cpp-none-db`

---

## 一、REFACTOR 修复验证

Run 4 的 6 项反馈是否在 Run 5 中生效？

| # | Run 4 反馈 | Run 5 是否生效 | 证据 |
|---|-----------|--------------|------|
| 1 | none-build DB 类型解析限制未文档化 | ✅ | agent 正确诊断 `MutatorUint64Sink` 返回 0 是类型解析问题，改用 targeted query |
| 2 | getter 查询模板在 none-build 上返回 0 | ✅ | agent 用 targeted name-based query（`StubUint64ToMutator` 23 hits）而非 pattern query |
| 3 | agent 层 downstream guard（remotePid_）未覆盖 | ✅ **关键** | agent 说"deferred guard check explicitly called out in Step 2 — this prevented me from misclassifying SUBMIT_CANVAS_PRE_ALLOCATED_BUFFER etc. as variants" |
| 4 | 跨文件变体搜索缺少具体指导 | ✅ | agent 对多个 stub 文件应用了同样的 per-case guard audit，发现 V9（service-to-render） |
| 5 | safe_contrasts 在报告上下文不明确 | ✅ | agent 在 seed analysis 中用表格记录 safe contrasts |
| 6 | 多态 ID 字段未覆盖 | ⚠️ 部分 | agent 注意到 FrameStabilityTarget.id 语义不明确，标注"needs further investigation"——处理正确但 skill 仍缺决策流程 |

**结论：6 项中 5 项完全生效，1 项部分生效（agent 正确处理但 skill 仍缺指导）。**

---

## 二、Agent 行为评估

### Skill 指导遵守

| 检查项 | 遵守？ | 证据 |
|--------|--------|------|
| 5 维度搜索 | ✅ | Sink(CodeQL targeted)、Source(grep+read)、Guard(grep逐case)、Path(manual trace)、Boundary(grep 37 stubs) |
| 工具-维度匹配 | ✅ | CodeQL 用于 Sink/Source，grep 用于 Guard/Boundary |
| 5 路径类型 | ✅ | 写✅、读/回调✅（发现V2 TakeUICaptureInRange是读路径）、命令✅、析构✅(N/A)、getter✅ |
| 盲区 3a 同文件兄弟 | ✅ | 扫描全部 case，发现 8 个 siblings |
| 盲区 3b sink family | ✅ | 多个 family 显式搜索 |
| 盲区 3c 误报验证 | ✅ | 3 个 deferred guard 正确排除 |
| 盲区 3d 放大因子 | ✅ | 发现 source no-validation + base-class no-op |
| 交叉验证 | ✅ | CodeQL→grep、grep→manual trace |
| "0结果≠无漏洞" | ✅ | 正确诊断类型解析问题 |
| "找到一个→停" | ✅ 避免 | 继续全扫描 |
| **deferred guard 检查** | ✅ **新** | 检查 remotePid_ 是否传给 agent + agent 是否 enforce |

### Rationalization 表遵守

| Rationalization | 遵守？ |
|-----------------|--------|
| "CodeQL 0 hits → no vulnerability" | ✅ 避免（诊断为类型解析问题） |
| "文件已检查 → 跳过" | ✅ 避免（扫描全部 case） |
| "写路径有 guard → safe" | ✅ 避免（检查了 deferred guard 和读路径） |
| "sink family 没命中 → skip" | ✅ 避免 |
| "static → vulnerability" | ✅ 避免 |
| "只用 CodeQL" | ✅ 避免 |
| "跳过交叉验证" | ✅ 避免 |
| "找到一个 → done" | ✅ 避免 |
| **"CodeQL 已确认 → 不需要 grep"** | ✅ 避免 |

---

## 三、结果对比

### 变体发现

| 运行 | 变体数 | 独家发现 | 精确度 |
|------|--------|---------|--------|
| Run 1 (grep) | 10 | V2-V8 IPC + V9 log-only + V10 | — |
| Run 2 (CodeQL) | 7 cache 类 | 7 cache 类 + no-op 放大 | — |
| Run 3 (CodeQL+skill) | 1 | RSTypefaceCache 读路径 | — |
| Run 4 (FORGE skill v1) | 13 confirmed + 9 partial + 1 command = 23 | FrameStability 5 ops + GetRefreshInfoToSP | 有过度分类（9 partial 中部分实为 deferred guard） |
| **Run 5 (FORGE skill v2)** | **9 variants + 3 correctly excluded + 2 amplification** | **V3-V5 HIGH severity (ANY caller 可达)** | **更精确——3 个 deferred guard 正确排除** |

### Run 5 独家发现

1. **V3 MARK_WEB_NODE (HIGH)** — SetDelegateMode + 存储攻击者控制的 pid，ANY caller 可达（不在 exclusive-verification switch 中 → default `hasPermission = true`）
2. **V4 UNREGISTER_SURFACE_TRANSACTION_LISTENER (HIGH)** — 注销其他进程的 listener
3. **V5 REGISTER_SURFACE_TRANSACTION_LISTENER (HIGH)** — 覆盖其他进程的 listener（callback hijack）

**关键洞察**：Run 5 发现的最严重变体（V3-V5）比种子本身更危险——种子是 `IsTaskManagerCalling`（窄信任边界），而 V3-V5 是 ANY caller 可达。

### Run 5 vs Run 4 精确度对比

| | Run 4 | Run 5 |
|---|---|---|
| 总变体 | 23 (含 9 partial) | 9 (精确) + 3 正确排除 |
| Deferred guard 处理 | ❌ 未检查（9 个"partial"中含误分类） | ✅ 正确排除 3 个 deferred-guarded |
| HIGH severity 变体 | 未区分 | 3 个（ANY caller 可达） |
| 放大因子 | 1 (source no-validation) | 2 (source no-validation + base-class no-op) |

Run 5 发现的变体更少但**更精确**——正确排除了 deferred guard 保护的 case，并发现了更高严重度的变体。

---

## 四、新反馈（7 项）

Run 5 的反馈比 Run 4 更深、更具体——不再是方法论层面的缺失，而是操作层面的细节：

| # | 反馈 | 类型 | 严重度 |
|---|------|------|--------|
| 1 | getter 查询独立需要具体例子（agent 几乎漏了 V2 读路径变体） | 操作指导 | 中 |
| 2 | 不同 id 类型用不同 pid 提取函数（GenePidBySeqNum vs ExtractPid） | 模式覆盖 | 中 |
| 3 | 信任边界/access verifier 检查（IsExclusiveVerificationPassed）影响严重度评估 | 模式覆盖 | 中 |
| 4 | ReadUint64 也可是 pid-encoded id 的 source（不只 UnmarshallingPidPlusId） | 模式覆盖 | 高 |
| 5 | 攻击者控制的显式 pid 参数（ReadInt32）也需要守卫检查 | 模式覆盖 | 中 |
| 6 | codegraph 不可用时的 fallback 指导 | 操作指导 | 低 |
| 7 | sink family 发现方法（如何系统性发现新 family） | 操作指导 | 低 |

**趋势**：反馈从"方法论缺失"（Run 4: 5维度没覆盖/deferred guard 没覆盖）→ "操作细节"（Run 5: 不同 pid 提取函数/access verifier/codegraph fallback）。REFACTOR 周期在收敛。

---

## 五、总体评估

### Skill 有效性

**Skill 有效且在改进中。** Run 5 相比 Run 4：
- 6 项 REFACTOR 修复全部生效（5 完全 + 1 部分）
- Agent 精确度提升（正确排除 deferred guard，不再过度分类）
- 发现了更高严重度的变体（V3-V5 ANY caller 可达）
- 反馈从方法论层面收敛到操作细节层面

### REFACTOR 收敛判断

| 指标 | Run 4 | Run 5 | 趋势 |
|------|-------|-------|------|
| 反馈数 | 6 | 7 | 持平（但性质从方法论→操作） |
| 方法论缺失 | 3（none-build/deferred guard/跨文件） | 0 | ✅ 收敛 |
| 操作细节缺失 | 3 | 7 | 新层级（更深的边缘情况） |
| 误分类 | 9 partial（含误分类） | 0（3 正确排除） | ✅ 改善 |

**判断**：REFACTOR 周期正在收敛。Run 5 的 7 项反馈都是操作层面的边缘情况，不再是方法论缺失。可以考虑：
1. 修复高优先级反馈（#4 ReadUint64 作为 source、#2 不同 pid 提取函数）
2. 然后将 skill 标记为"可用"，后续反馈作为持续改进

---

## 六、文件清单

| 文件 | 路径 | 说明 |
|------|------|------|
| Agent 报告 | `/srv/workspace/G2D-Sec/reports/forge-test-run5/REPORT.md` | 611 行 |
| 本日志 | `/srv/workspace/G2D-Sec/reports/forge-test-run5/EXPERIMENT-LOG.md` | 本文件 |
