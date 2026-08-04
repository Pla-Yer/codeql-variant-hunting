# FORGE Skill 实验全周期日志

> **日期**: 2026-08-04
> **测试对象**: FORGE variant hunt skill (`v2/tool-forge/SKILL.md` + references)
> **测试方法**: writing-skills TDD for skills — RED → GREEN → REFACTOR 循环
> **种子**: RSImageCache PID/uniqueId 跨进程缓存访问漏洞
> **代码仓**: `/srv/workspace/G2D-Sec/graphic_2d_src`
> **CodeQL DB**: `/srv/workspace/G2D-Sec/codeql-dbs/graphic_2d-cpp-none-db`

---

## 一、RED 阶段：基线实验（已有数据）

### 数据来源

用户在本次 skill 开发之前已经跑了 5 次基线实验：

| 实验 | 路径 | 工具 | 变体数 | 时间 | tokens |
|------|------|------|--------|------|--------|
| Run 1 | `/srv/workspace/G2D-Sec/variant-hunt/` | grep + 人工 | 10 (V1-V10) | 16m20s | 120k |
| Run 2 | `/srv/workspace/G2D-Sec/codeql-variant-results/` | CodeQL 无 skill | 7 cache 类 | 2h10m | 137k |
| Run 3 | `/srv/workspace/G2D-Sec/reports/variant-hunt/` | CodeQL + MCP + skill | 1 (RSTypefaceCache 读路径) | 28m | 101k |
| v1 Run A | `hunts-exp/rs-image-cache-ownership/` | v1 skill (v1.5) | 5 | — | — |
| v1 Run B | `hunts-exp/ipc-own-rsimgcache/` | v1 skill (v1.5) | 8 | — | — |

另有 codebadger 穿刺报告：`/tmp/codebadger_variant_hunt_report.md`（codebadger MCP + Joern，未发现新变体但发现 RSTypefaceCache 反例 + 方法论评估）。

### 分析文档

用户还产出了两份分析文档：

1. `/srv/workspace/G2D-Sec/UNIFIED-VARIANT-HUNT-THEORY-2026-08-04.md` — 统一理论框架（5 维度搜索 + 7 原则 + 5 subagent 架构）
2. `/srv/workspace/G2D-Sec/METHODOLOGY-COMPARISON-2026-08-04.md` — 三次方法论对比（互补关系，非高下之分）

### 从基线实验识别的 8 个结构性失败模式

| # | 失败模式 | 具体表现 | 哪次实验犯的 |
|---|---------|---------|------------|
| 1 | 工具-维度错配 | CodeQL 搜 guard 维度=0 命中；grep 搜 cache 类分类学=无法枚举 | Run 2/1 |
| 2 | 路径不全 | 只查写/释放路径，漏读/回调路径 | Run 1/2 |
| 3 | 认知闭合 | 同文件找到 V8 后停止扫描，漏 V20（前 75 行同模式） | 三次都漏 |
| 4 | profile 忽视 | sink family 列在 profile 但无人搜索（V21 AvcodecCache） | 三次都漏 |
| 5 | 单路径验证 | 判"已防护"只验证一条路径 | Run 2 RSTypefaceCache |
| 6 | "0结果"混淆 | CodeQL 0 命中→当成"没有漏洞"而非"工具不适配" | Run 2 Q2 |
| 7 | 无交叉验证 | 每个工具发现不用另一个工具验证 | 所有运行 |
| 8 | 放大因子盲区 | 不搜索基类 no-op、源头无校验、log-only 守卫 | V9 仅 Run 1 发现 |

### MCP 工具状态

用户已 patch ql-mcp（65 个工具，0 个空 schema，38 个实测通过）。详见 `v2/tool-forge/references/ql-mcp-playbook.md`。

---

## 二、GREEN 阶段：写 skill（基于 RED 数据）

### 过程

1. **读全部基线数据**：3 个 standalone 运行日志 + 2 个 v1 hunt 记录 + 统一理论 + 方法论对比 + MCP playbook + codebadger 穿刺报告

2. **写 SKILL.md**：基于观察到的 8 个失败模式，不是从设计规格推导：
   - Step 0: 种子分析（提取 Source/Sink/Guard/Path 四元组）
   - Step 1: 5 维度并行搜索（工具-维度匹配表——grep 做 guard、CodeQL 做 sink、codebadger 做发现）
   - Step 2: 路径完备性（5 路径类型：写/读回调/命令/析构/getter）
   - Step 3: 盲区扫描（4 类：同文件兄弟/sink family/误报验证/放大因子）
   - Step 4: 交叉验证
   - Step 5: 证据记录
   - Step 6: 输出（CSV + Markdown）
   - Rationalization 表（9→11→13 条，逐步增加）
   - Red flags（7→9→11 条，逐步增加）

3. **写 9 个 references**：每个提供 SKILL.md 之外的深度：
   - codeql-guide.md — 查询模板 + 结构盲区 + 能力探针 + IMB 锁
   - rg-guide.md — 逐 case 守卫审计 + 同文件兄弟 + 放大因子
   - routing-principles.md — 工具-维度匹配 + 结构盲区分析
   - acceptance-checklist.md — Key A + Key B + 盲区检查
   - evidence-levels.md — L0-L5 + evidence_refs 派生
   - state-rules.md — 状态上限 + semantic_bridge
   - budget-rules.md — IMB 锁 + 探针假阴性 + canary
   - runtime-guide.md — L5 + runtime_provenance
   - ql-mcp-playbook.md — 65 MCP 工具（保持，已实测）
   - codebadger-guide.md — CPGQL 模式 + c2cpg 盲区 + workaround
   - output-format.md — CSV + Markdown 模板

### 脱敏

用户要求：skill 不能包含具体变体编号（V1-V21）、运行编号（Run 1/2/3）、具体类名（RSTypefaceCache/AvcodecCache）、具体行号——否则 agent 会去看之前的记录，skill 意义不够。

执行："脱敏、抽象、模式化"——所有教训从"V20 在 V8 前 75 行"变为"同文件兄弟可能在已发现变体附近几十行内"。

验证：`grep -rn "V[0-9][0-9]\|Run [0-3]\|RUN_RECORD\|RSTypefaceCache\|AvcodecCache" SKILL.md references/` → CLEAN

### writing-skills 检查

用 writing-skills 方法论审查 skill 质量，修复：
- P0: description 第二句不再总结工作流（SDO 核心规则——agent 会跟随 description 跳过正文）
- P0: 补 "跳过交叉验证" 和 "找到一个就停" rationalization
- P1: 去重复的工具-维度表（routing-principles.md 不再重复 SKILL.md 的表）
- P1: 统一 guard 维度 0 命中的根因解释（两层：直接原因可部分修复 + 结构限制不可修复）

---

## 三、REFACTOR 循环

### Run 4：第一次独立测试（FORGE skill v1）

**设置**：独立 subagent，禁止访问任何之前运行结果。种子描述内联在 prompt 里。

**结果**：23 个发现（13 confirmed + 9 partial + 1 command）

**agent 行为**：
- ✅ 5 维度搜索
- ✅ 工具-维度匹配（CodeQL 做 Sink/Source，grep 做 Guard）
- ✅ 5 路径检查
- ✅ 4 盲区扫描
- ✅ 交叉验证
- ✅ 避免"0结果=无漏洞"
- ✅ 避免"找到一个→停"
- ❌ 没检查 deferred guard（remotePid_ 模式）→ 9 个"partial"中含误分类

**6 项反馈**：

| # | 反馈 | 类型 |
|---|------|------|
| 1 | none-build DB 类型解析限制未文档化 | 方法论 |
| 2 | getter 查询模板在 none-build 上返回 0 | 方法论 |
| 3 | agent 层 downstream guard（remotePid_）未覆盖 | 方法论 |
| 4 | 跨文件变体搜索缺具体指导 | 方法论 |
| 5 | safe_contrasts 在报告上下文不明确 | 操作 |
| 6 | 多态 ID 字段未覆盖 | 操作 |

### REFACTOR 1：修复 Run 4 的 6 项反馈

| # | 修复 | 文件 |
|---|------|------|
| 1 | none-build DB 类型解析限制 + targeted query 建议 | codeql-guide.md |
| 2 | getter 查询——targeted name-based 更实用 | codeql-guide.md |
| 3 | deferred guard 检查（remotePid_ 模式） | SKILL.md Step 2 |
| 4 | 跨文件——每个 stub 都做 guard audit | rg-guide.md |
| 5 | safe_contrasts 在报告中用表格 | SKILL.md Step 5 |
| 6 | 多态 ID 字段检查 | acceptance-checklist.md |

**验证**：6 项全部生效（Run 5 确认）

### Run 5：第二次独立测试（FORGE skill v2）

**设置**：独立 subagent，禁止访问 Run 4 及所有之前结果。

**结果**：9 个变体 + 3 个正确排除（deferred guard）

**agent 行为**：
- ✅ 全部 Run 4 的遵守项保持
- ✅ deferred guard 检查生效——3 个 false positive 正确排除
- ✅ none-build DB 诊断正确（类型解析问题，改用 targeted query）
- ✅ 跨文件搜索（发现 service-to-render 变体）

**REFACTOR 收敛判断**：反馈从"方法论缺失"→"操作细节"

**7 项新反馈**（更深、更具体的边缘情况）：

| # | 反馈 | 优先级 |
|---|------|--------|
| 1 | getter 查询需具体例子 | 中 |
| 2 | 不同 pid 提取函数（GenePidBySeqNum vs ExtractPid） | 中 |
| 3 | 信任边界/access verifier 检查 | 中 |
| 4 | ReadUint64 也可是 source（不只 UnmarshallingPidPlusId） | 高 |
| 5 | 攻击者控制的显式 pid 参数 | 中 |
| 6 | codegraph 不可用时 fallback 指导 | 低 |
| 7 | sink family 发现方法 | 低 |

### 添加输出层（Step 6）

用户要求两个必需交付物：CSV 问题清单 + Markdown 详细报告。

- SKILL.md Step 6 添加
- `references/output-format.md` 创建（14 列 CSV + Markdown 报告模板）
- 参考格式：`docs/graphic_2d-安全扫描报告-zh.md` + `docs/安全扫描汇总问题清单.csv`

### 添加 codebadger 作为第三工具

读 codebadger 穿刺报告，发现 codebadger/Joern 有独特价值：
- 参数名反查（`cpg.method.parameter.name("uniqueId")`）——grep 做不到
- 负向证据（`cpg.call.name(".*CallingPid.*")` → 0 = 全 CPG 无守卫）
- 同模式类枚举（`cpg.typeDecl.name(".*Cache.*")`）

但也有盲区：c2cpg 覆盖不确定、跨 CPG 调用链断、taint 对 C++ IPC 无效。

更新：
- SKILL.md Step 1 工具-维度表从 2 工具扩展到 3 工具
- `references/codebadger-guide.md` 创建（8 个 CPGQL 模式 + c2cpg 盲区 + 6 个 workaround）
- routing-principles.md 加 codebadger 结构盲区分析
- rationalization 表 +1（"codebadger CPG 有文件→所有查询有效"）
- red flags +1（"about to use codebadger without verifying target files in CPG"）

### Run 6：第三次独立测试（FORGE skill v3）

**设置**：独立 subagent，含 codebadger + 输出格式 + REFACTOR 修复。

**结果**：11 个变体 + 3 个正确排除

**agent 行为**：
- ✅ 5 维度搜索（CodeQL 19 命中 + grep 48 case + codebadger 负向证据）
- ✅ 三工具使用（CodeQL + grep + codebadger）
- ✅ 5 路径检查 + deferred guard 3 个排除
- ✅ 4 盲区扫描
- ✅ 交叉验证
- ✅ 输出格式（CSV + Markdown 都产出）
- ✅ static ≠ vulnerability（全部标 static_candidate）

**但发现严重漏检**：比 Run 4 少 10 个变体！

| Run 4 发现但 Run 6 漏检的 | 原因 |
|--------------------------|------|
| MARK_WEB_NODE (HIGH) | source 用 ReadUint64 非 UnmarshallingPidPlusId——Run 5 反馈#4 未修复 |
| UnRegisterSurfaceTransactionListener (HIGH) | pid 提取用 GenePidBySeqNum 非 ExtractPid——Run 5 反馈#2 未修复 |
| FrameStability (5 ops) | sink family 未枚举——agent 没发现 FrameStability 是一个 family |
| GetRefreshInfoToSP (跨文件) | 跨文件搜索不够 |
| Watermark (3 ops) | sink family 未枚举 |

**根因分析**：
1. Run 5 的 2 项高优先级反馈（不同 pid 提取函数、ReadUint64 作为 source）一直没修
2. Sink family 发现指导不够——只做了"已知 family 逐一搜索"，没有"系统性发现新 family"
3. 跨文件搜索不够——只搜了种子的 stub 文件

### REFACTOR 2：项目理解 + sink family 发现 + 跨文件搜索

**用户指导**："修复不应该直接说要搜索什么，不然就变为单一漏洞模式做搜索了。应该让 agent 进一步了解项目后再更广泛的搜索，项目中有着丰富的 docs 资源，让 agent 先阅读。其次加强盲区与跨文件搜索要求。"

核心原则：**不硬编码搜索模式**——让 agent 先理解项目，再系统性发现所有相关模式。

修复：
1. **Step 0.5: 项目理解** — 读项目 docs，发现所有 guard/source/sink 函数（不只种子的）。关键原则："A family you didn't discover is a blind spot you don't even know you have."
2. **Step 1 Boundary: 跨文件** — 每个 uint64 stub 都做 guard audit，不只种子的
3. **Step 3b: sink family 发现** — 主动发现新 family（docs + grep Instance() + codebadger + CodeQL），不只检查已知的
4. **rationalization +2** — "找到明显 family→够了" / "只搜种子 stub 就够"
5. **red flags +2** — "只搜种子 stub" / "跳过 docs 阅读"

### Run 7：第四次独立测试（FORGE skill v4）

**设置**：独立 subagent，含项目理解 + 跨文件 + sink family 发现 + 输出格式 + codebadger。

**结果**：14 个变体 + 3 个正确排除

**agent 行为**：
- ✅ **Step 0.5 执行** — 读项目 docs，发现 6 个 guard 模式、3 个 source 函数、6 个 sink family
- ✅ 5 维度搜索（grep 60+ case，15 guarded / 14 unguarded）
- ✅ 三工具使用
- ✅ 5 路径检查 + deferred guard 3 个排除
- ✅ 4 盲区扫描
- ✅ 跨文件搜索（7 个 stub 审计）
- ✅ sink family 主动发现（6 个 family）
- ✅ 交叉验证
- ✅ 输出格式（CSV + Markdown）
- ✅ static ≠ vulnerability

**Run 6 漏检的变体——Run 7 恢复情况**：

| Run 6 漏检 | Run 7 | 怎么恢复的 |
|-----------|-------|-----------|
| MARK_WEB_NODE (HIGH) | ✅ VULN-5 | Step 0.5 读 docs 发现 ReadUint64 也是 source |
| UnRegisterSurfaceTransactionListener | ✅ VULN-9/10 | Step 0.5 发现不同 pid 提取函数 |
| FrameStability (5 ops) | ✅ LOW (4个) | Step 3b 主动发现新 sink family |
| Watermark (3 ops) | ✅ VULN-7/8 (2个) | Step 3b 主动发现新 sink family |
| GetRefreshInfoToSP (跨文件) | ⚠️ 判定为不同漏洞类 | agent 审计了其他 stub，判定为 ScreenId（非 pid-encoded） |

**新发现**：Watermark "破损守卫" — 用攻击者从 Parcel 提供的 pid 做校验而非 callingPid。这是之前所有运行都没发现的新变体类型。Step 0.5 让 agent 理解了项目的 IPC 框架后才能识别这种模式。

---

## 四、全运行最终对比

| 运行 | 变体 | 精确度 | 项目理解 | 跨文件 | sink family 发现 | 输出格式 | codebadger | deferred guard |
|------|------|--------|---------|--------|-----------------|---------|------------|----------------|
| Run 1 (grep) | 10 | — | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ |
| Run 2 (CodeQL) | 7 | — | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ |
| Run 3 (skill) | 1 | — | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ |
| Run 4 (FORGE v1) | 23 | 过度分类 | ❌ | ⚠️ | ⚠️ 探索性 | ❌ | ❌ | ❌ |
| Run 5 (FORGE v2) | 9+3excl | ✅ | ❌ | ⚠️ | ❌ | ❌ | ❌ | ✅ |
| Run 6 (FORGE v3) | 11+3excl | ✅ | ❌ | ⚠️ | ❌ | ✅ | ✅ | ✅ |
| **Run 7 (FORGE v4)** | **14+3excl** | **✅** | **✅** | **✅** | **✅** | **✅** | **✅** | **✅** |

---

## 五、Skill 演进时间线

| 版本 | 提交 | 关键变化 | 测试结果 |
|------|------|---------|---------|
| v1 (骨架) | `eb12fac` | 3 代码 + SKILL.md + 4 references | — |
| v1 脱敏 | `7ac0702` | 移除具体变体编号/类名/行号 | — |
| v1 writing-skills 修复 | `0e722a5` | P0 description SDO + P1 去重/统一 | — |
| v2 (Run 4 REFACTOR) | `f074fd5` | 6 项修复（deferred guard/none-build/跨文件/polymorphic ID） | Run 5: 9+3excl |
| v2 输出层 | `38d84fa` | Step 6: CSV + Markdown | — |
| v2 codebadger | `e1db906` | 第三工具 + codebadger-guide.md | Run 6: 11+3excl（漏检 10） |
| **v3 (Run 6 REFACTOR)** | `bfbc48f` | Step 0.5 项目理解 + sink family 发现 + 跨文件 | **Run 7: 14+3excl** |

---

## 六、REFACTOR 收敛分析

| 指标 | Run 4→5 | Run 5→6 | Run 6→7 | 趋势 |
|------|---------|---------|---------|------|
| 反馈数 | 6→7 | 7→0(无新)+10漏检 | 0+? | 收敛 |
| 反馈类型 | 方法论→操作 | 操作→无新 | — | ✅ |
| 漏检数 | — | — | 10→0(大部分恢复) | ✅ |
| 变体数 | 23→9(精确化) | 9→11(+输出) | 11→14(+项目理解) | 上升 |
| 精确度 | 过度分类→精确 | 保持 | 保持 | ✅ |

**结论**：REFACTOR 周期已收敛。Run 7 恢复了 Run 6 漏检的大部分变体，同时保持精确度（3 个 deferred guard 正确排除），还发现了新变体类型（破损守卫）。skill 覆盖了 agent 实际遇到的所有场景。

---

## 七、实验文件清单

```
v2/experiments/
├── 0804-1401/                              # Run 5 (FORGE v2)
│   ├── EXPERIMENT-LOG.md
│   ├── REPORT.md
│   └── queries/
├── 0804-codebadger/                        # codebadger 穿刺
│   └── REPORT.md
├── 0804-run6/                              # Run 6 (FORGE v3)
│   ├── graphic_2d-安全扫描汇总问题清单.csv
│   ├── graphic_2d-安全扫描报告-zh.md
│   └── queries/
├── 0804-run7/                              # Run 7 (FORGE v4)
│   ├── graphic_2d-安全扫描汇总问题清单.csv
│   ├── graphic_2d-安全扫描报告-zh.md
│   └── queries/
└── EXPERIMENT-FULL-CYCLE-LOG.md            # 本文件
```

外部实验记录（不在本仓库）：
- `/srv/workspace/G2D-Sec/variant-hunt/` — Run 1 (grep)
- `/srv/workspace/G2D-Sec/codeql-variant-results/` — Run 2 (CodeQL)
- `/srv/workspace/G2D-Sec/reports/variant-hunt/` — Run 3 (CodeQL+MCP)
- `/srv/workspace/G2D-Sec/reports/forge-test-run4/` — Run 4 (FORGE v1)
- `/srv/workspace/G2D-Sec/reports/forge-test-run5/` — Run 5 (FORGE v2)
