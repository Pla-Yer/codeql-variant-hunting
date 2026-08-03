# FORGE — Agent 工具铸剑框架设计规格

> 状态：设计定稿，待用户 review
> 日期：2026-08-03
> 前置：v1 已冻结（见 `FAILURE-ANALYSIS.md` + `hunts/rsimagecache-ownership-hunt/RUN_RECORD.md`）；2026-07-31 三锚点 v2 spec 被 §12 规范性废止。
> 一句话：FORGE 规定如何提出主张、需要什么证据以及何时可以接受；适配器负责让 Agent 驾驭具体工具；任何单一工具都不能替代语义判断。

---

## §0. Goals & non-goals

**目标**

- 每个结论可追溯到原始证据（工具版本、输入、命令、原始结果）。
- 每次实验可复现：版本、数据库指纹、查询/模式、资源预算、结果均落盘。
- 未通过正例与安全对照的工具实验不得晋升候选。
- 工具失效（超时、0 结果、提取缺失）触发显式降级路线，不静默吞没。
- 缺少语义桥接的结果只能保持 `exploratory`，不被当成确认结论。
- 固定算子不再吞没 Agent 的语义归纳能力——框架控制"证据等级与验收门槛"，不规定"何时调用哪个 CodeQL 查询"。

**非目标**

- 不保证所有漏洞都被发现。
- 不保证 CodeQL 数据库绝对完整、调用解析全覆盖。
- 不保证 Agent 一定能提出正确的根假设。
- 不保证静态分析能代替运行时确认。
- 不强制使用 CodeQL——CodeQL 只是第一版的三条适配器之一。

> 更准确的目标：不保证 Agent 每次都能找到答案，但保证它不会因为不会使用工具、错误理解工具结果或缺少证据而轻易给出错误答案。

CodeQL 官方将变体分析定义为"已知种子 → 开发并迭代自定义查询 → 寻找逻辑变体"，这与 FORGE 的动态假设设计一致，而不是固定算子流水线。参见 [CodeQL Variant Analysis](https://codeql.github.com/docs/codeql-overview/about-codeql/)。

---

## §1. Architecture overview

```mermaid
flowchart TD
    A["种子 / 任务"] --> B["语义合同<br/>(§3 Case contract)"]
    B --> C["可证伪假设<br/>每条声明最低证据"]
    C --> D["证据需求 → 工具路由<br/>(§5 routing)"]
    D --> E["工具适配器 + 现场学习<br/>(§6 CodeQL 等)"]
    E --> F["实验执行 + 证据账本<br/>(§9 records)"]
    F --> G["独立验收门<br/>(§7 two keys)"]
    G -->|"证据不足"| C
    G -->|"通过"| H["候选分级与报告<br/>(§8 state)"]
    H --> I["跨案例经验沉淀"]
```

FORGE 分为四个平面：

| 平面 | 负责什么 |
|------|----------|
| 研究控制面 | 理解问题、形成可证伪假设、声明最低证据需求（§3） |
| 工具执行面 | 按主张路由工具、现场学习、运行实验、处理失败（§5、§6） |
| 证据面 | 保存原始结果、版本、覆盖范围、语义桥接（§4、§9） |
| 验收学习面 | 两把钥匙独立验收、候选状态机晋级、跨案例沉淀（§7、§8） |

**核心反转**：被框架严格固定的不是"工具调用"，而是"结论的证据等级与验收门槛"。Agent 动态决定假设、工具、查询与语义模型；框架固定证据合同、运行记录、验收门与候选状态机。

---

## §2. Fixed controls vs. dynamic decisions

| 严格固定（框架控制） | 动态决定（Agent 控制） |
|----------------------|------------------------|
| 证据等级合同 L0–L5（§4） | 种子的根安全语义 |
| 假设模板与证伪条件（§3） | 本案例有哪些搜索方向、形成几条假设 |
| 工具适配器协议（§5） | 是否需要 CodeQL；使用 AST、调用图还是数据流 |
| 运行记录与资源预算（§9） | 具体查询如何编写 |
| 正例、反例和安全对照门（§3、§7） | 工具失败后的替代方案 |
| 候选状态机与晋级规则（§8） | 哪些知识值得沉淀 |
| 独立验收规则（§7） | |

这解决了 v1 的根本矛盾：不再强制 `种子 → 算子 → Q0–Q5`；不再让 Agent 为了使用 CodeQL 而使用 CodeQL；但 Agent 也不能仅凭自然语言判断就宣布发现漏洞。

---

## §3. Case contract & falsifiable hypotheses

> **这是 FORGE 唯一真正不可或缺的核心层。没有它，FORGE 会再次退化为 `种子 → 选择工具 → 执行查询`。正确流程是：种子 → 根安全语义 → 多条相互独立、可证伪的假设 → 每条假设声明最低证据 → 再选择工具和查询实现。**

### 3.1 语义合同（case contract）

每个案例（hunt）开始时必须产出一个 `case.yaml`，它声明案例的根安全语义，而不是查询。最小字段：

```yaml
case_id: rsimagecache-pid-binding-2026
seed:
  location: {db_relative_path, function, line_from_db}
  root_safety_semantic: |
    IPC 调用者传入的 uniqueId 内嵌 PID，资源效果前未与真实调用者绑定。
  relation_to_seed: direct          # direct | derived | exploratory
shared_invariant: |
  凡是跨进程身份驱动的资源效果，必须先校验 PID == 调用者。
safe_contrasts:                     # 必须有 ≥1 条对等安全案例
  - {function, why_safe, evidence_anchor}
positive_anchors:                   # 必须命中种子本身
  - {function, line_from_db, why_anchor}
bridge_required: true               # 是否需要语义桥接才能晋级
```

`relation_to_seed` 取值：
- `direct` —— 候选与种子同函数同模式。
- `derived` —— 候选与种子共享安全不变量但不同函数。
- `exploratory` —— 仅有结构/命名相似，未证明共享不变量。

**效果层（effect layers）**：语义合同横跨 §4 的多个证据层（L0 召回 → L1 结构 → L2 局部关系 → L3 跨函数 → L4 语义桥接 → L5 运行时）。`root_safety_semantic` 是跨层不变量；每条假设的 `minimum_evidence`（§3.2）声明它需要哪几层证据，而不是"到哪一层就够"。效果层不是线性阶梯——一个结论可能同时需要 L1（字段身份）+ L3（调用链）+ L4（语义桥接），缺任一层即不满足。

### 3.2 可证伪假设（hypothesis）

每条假设是一个可被证据反驳的主张，必须声明：

```yaml
id: H1
claim: |
  PID-embedded ID 在资源效果前未与真实调用者绑定。
relation_to_seed: direct
shared_invariant: 与 case.yaml 一致
positive_anchors: [seed]
safe_contrasts: [三个含 IsValidCallingPid 的对等案例]
minimum_evidence: [L1, L3]          # 所需证据集合，不是 level >= Lx
falsified_if:
  - 所有相关入口在调用链上均存在有效绑定
bridge_required: true               # 是否需要 L4 语义桥接才能晋级
tool_escalation:                    # 证据不足时升级路径
  - {stage: recall,    tools: [rg]}
  - {stage: structure,  tools: [codeql.ast]}
  - {stage: relation,   tools: [codeql.callgraph], only_if: probe.resolved_call_rate != none}
  - {stage: runtime,    tools: [ipc.harness]}
```

**强制规则**：
1. 每条假设必须有 `minimum_evidence`（证据集合），且至少包含一个 `falsified_if` 条件——没有证伪条件的假设不予受理。
2. `safe_contrasts` 为空时，假设不得越过 `exploratory`。
3. `bridge_required: true` 的假设，在语义桥接（L4）未达成前，候选最多到 `static_candidate`。
4. 假设之间应相互独立：H1 不应只是 H2 的子集，否则合并。

### 3.3 与"固定算子流水线"的根本区别

v1 / 旧三锚点 v2 的问题在于：Agent 在选择查询之前就被强制绑定到某种算子序（Q0→Q5 或 B→A→C）。FORGE 把假设形成放在工具路由之前：

```text
种子 → 根安全语义 → 多条独立可证伪假设 → 每条声明最低证据 → 再选工具和查询
```

假设可以失败、被证伪、被降级；工具只是产生假设所需证据的手段。

---

## §4. Unified evidence classes L0–L5 — not a confidence ladder

> 标题强调"不是置信度阶梯"：错误的 source/sink 上的 L3 全局流，不如准确的 L1 结构事实；L5 crash 不能自动证明外部可达性或与种子共享根因；一个结论往往需要证据组合，而不是"最高等级"。

### 4.1 证据等级

| 等级 | 可以支持的主张 | 常用工具 |
|------|----------------|----------|
| L0 文本证据 | 名称、位置、项目词汇、初步召回 | `rg`、源码阅读 |
| L1 结构证据 | AST 类型、字段身份、解析目标 | CodeQL、clang AST、Joern |
| L2 局部关系 | 同函数控制、局部值流、别名 | CodeQL local flow、Semgrep taint |
| L3 跨函数模型 | 调用链、全局流、建模可达性 | CodeQL、Joern |
| L4 语义桥接 | 同一安全不变量、信任边界和真实效果 | 源码审计、独立查询、补丁对照 |
| L5 运行时证明 | 可达、越权、状态变化、ASan crash | harness、IPC 测试、fuzz、sanitizer |

### 4.2 关键限制

- CodeQL 匹配最多直接提供 L1–L3；它不能单独证明"这是漏洞"。
- fuzz crash 能提供 L5 行为证据，但不自动解释根因，也不证明与种子同源。
- 字段变异查询如果没有授权语义桥接，只能是探索性 L1 证据。
- L3 全局流如果 source/sink 建模错误，证据价值低于 L1——等级不等于可信度。

### 4.3 证据记录方式：profile，不是 highest_level

证据以**集合**形式记录，不取最大值：

```yaml
# 正确
evidence_profile: [L0, L1, L3]

# 错误 —— 隐喻"置信度分数"
highest_level: L3
```

候选晋级依据"是否集齐**所需证据集合**"，禁止使用 `level >= Lx` 阈值比较。例如某假设 `minimum_evidence: [L1, L3]`，则候选必须同时持有 L1 与 L3 证据，且 L3 证据的 source/sink 经独立验证正确，方可晋级——只有 L3 而无 L1 校验不够，只有 L1 而无 L3 也不够。

### 4.4 E0–E5 对应关系

**不在本节定义**。v1 的 `E0–E5` 与 FORGE `L0–L5` 不是完全等价的语义（v1 的 E 级兼载置信度上限与分类下限，FORGE 的 L 级只描述证据性质）。两者的迁移对应见 §12 "legacy correspondence"。

---

## §5. Tool routing & adapter protocol

> 先按主张选择工具，再定义适配器接口。本节定义所有工具共有的"剑柄接口"；具体工具的差异在各自适配器（§6 等）实现。

### 5.1 路由原则

> 用便宜工具形成地图，用结构工具验证关系，用运行时工具证明效果。

路由不是"先 CodeQL 再 fallback"，而是"这条假设需要哪种证据、哪种工具最经济地产生它"：

| 证据需求 | 首选工具 | 升级到 |
|----------|----------|--------|
| 名称/位置/词汇召回 | `rg` | — |
| AST 类型/字段身份 | CodeQL AST / clangd | Joern（构建不全时） |
| 局部值流 | CodeQL localFlow / Semgrep taint | — |
| 跨函数调用链 | CodeQL callgraph（仅当 probe 通过） | Joern CPG / 手工源码桥接 |
| 全局路径 | CodeQL global flow | 手工 path + 源码桥接 |
| 授权/语义不变量 | 源码审计 + 独立查询 | — |
| 可达/越权/状态变化 | IPC harness / fuzz + sanitizer | — |

### 5.2 统一适配器协议（剑柄接口）

每个工具适配器实现以下方法，不需要一套漏洞算子：

```text
discover()   -> 当前版本、帮助、资源、可用功能
probe()      -> 在当前代码库/数据库上实测能力
plan()       -> 判断能否满足本假设的证据要求
execute()    -> 在预算内运行单一实验
normalize()  -> 转换成统一 EvidenceRecord
verify()     -> 检查正例、安全对照和结果完整性（钥匙 A）
fallback()   -> 超时、0 结果、提取缺失时选择替代路线
```

### 5.3 tool-card.yaml

每个适配器维护一张能力卡，描述其证据范围、前置条件、资源限制、已知盲区与降级路线：

```yaml
tool: codeql
version_source: live
evidence_classes: [L1, L2, L3]      # 注意用 class 而非 level

preconditions:
  - valid_database
  - compatible_cli_and_query_packs

live_discovery:
  - cli_version
  - resolved_qlpacks
  - database_metadata
  - installed_library_source

resource_limits:
  timeout:
  max_ram:
  max_threads:

known_gaps:
  - unresolved_indirect_calls
  - generated_code
  - none_build_macros
  - missing_external_headers

fallbacks:
  - rg
  - manual_source_bridge
  - joern
  - runtime_harness
```

添加 Joern、Semgrep 或 fuzz 时，只增加适配器，不改变研究流程。

---

## §6. CodeQL adapter

> CodeQL 是第一版的三条适配器之一（rg + CodeQL + runtime）。本节定义 CodeQL 适配器的现场学习、查询开发、0 结果诊断与降级。

### 6.1 现场学习，而不是背 API

每个数据库生成独立能力清单。DB 指纹：

```text
DB 指纹
= 源码 revision
+ DB scope / build mode
+ CodeQL CLI
+ cpp-all 版本
+ extractor metadata
```

然后运行能力探针，生成 `capabilities.yaml`：

```yaml
ast_identity: pass
resolved_call_rate: partial
local_flow: pass
local_taint: fail
global_path: expensive
ir_guards: impractical
generated_code_coverage: unknown
```

v1 的六个 capability probes 移到这里，成为"当前 DB 的实测能力"，而不是整个 Skill 的固定前置流程。一次失败只说明该 DB 不支持，不解释成 CodeQL 永久不支持。

### 6.2 none-build DB 的结论边界（强制声明）

C/C++ `none` 模式依赖推断编译单元、编译参数和 include path；在自定义宏、外部依赖或生成代码较多时，官方明确提示精度可能下降。参见 [C/C++ CodeQL build modes](https://docs.github.com/en/code-security/reference/code-scanning/codeql/build-options-for-compiled-languages)。

因此 CodeQL 适配器必须遵守：

1. **capability profile 属于具体 DB**——`capabilities.yaml` 必须绑定 DB 指纹，不可跨 DB 复用。
2. **0 结果只能形成有范围的否定结论**——"在此 DB 的抽取覆盖与调用解析范围内，未观察到 X"，不是"代码中不存在 X"。
3. none-build DB 上，`resolved_call_rate: partial/none` 时，调用图结论必须标注 `coverage_bounded: true`，不得作为全局否定。
4. 宏密集/外部头缺失的 DB，AST 结论可信但值流/控制结论必须降级或标 `unknown`。

### 6.3 MCP 只是剑柄，不是大脑

CodeQL Development MCP 负责 AST/CFG/调用图探索、本机 QL 源码搜索、LSP 补全与诊断、查询编译/执行/BQRS 解码、测试与性能信息。该项目面向 AI 辅助 CodeQL 开发，但仍处于持续开发中，并要求独立安装 CodeQL CLI，因此只能作为**可选适配器**，不能成为框架前置条件。参见 [CodeQL Development MCP Server](https://github.com/advanced-security/codeql-development-mcp-server)。

MCP 把能力分成 `Resources`（API、数据库信息、教程）、`Tools`（编译、查询、解码）、`Prompts`（开发与调试工作流）。这种分层适合"教 Agent 拿剑"，但判断主张和验收结果仍由 FORGE 控制面负责。参见 [MCP 架构](https://modelcontextprotocol.io/docs/2026-07-28/learn/architecture)。

### 6.4 查询必须从实验开始

每条查询对应一个假设（§3.2 的 `id`）。查询开发顺序：

```text
controller inventory
effect inventory
guard inventory
safe contrast inventory
→ 最弱充分关系
→ 更强的局部或全局流
```

官方文档支持用 `query run` 做迭代式查询开发；成熟查询再进入正式分析。参见 [Custom CodeQL queries](https://docs.github.com/en/code-security/concepts/code-scanning/codeql/custom-queries)。

### 6.5 0 结果诊断

CodeQL 0 结果不等于"没有漏洞"。0 结果首先触发 `fallback()`，按以下顺序诊断：

1. 提取失败（seed 不在 DB）→ 修 DB 或换 DB。
2. 建模失败（source/sink 节点选错）→ 改 source node 语义。
3. 调用解析不全（resolved_call_rate partial）→ 标 coverage_bounded，不可作为全局否定。
4. 真无结果 → 记录为"在当前 DB 覆盖范围内未观察到"，进入 §8 有边界的否定结论。

`result_count` 在超时/失败时记 `unknown`（不是 `0`）——0 与"未完成"不可混同。

### 6.6 测试与降级

稳定查询必须有正负测试。CodeQL 官方测试框架比较 `.expected` 与 `.actual`；参见 [Testing custom CodeQL queries](https://docs.github.com/en/code-security/how-tos/find-and-fix-code-vulnerabilities/scan-from-the-command-line/test-custom-queries)。

但官方测试只能验证"期望结果 == 实际结果"，属于 §7 钥匙 A（实验有效性）；"查询是否表达了正确的安全语义"是 §7 钥匙 B，必须由独立验证者承担。额外禁止"空结果或只有 warning 的伪通过"。

---

## §7. Two-key acceptance mechanism

> 工具执行者不能直接晋升自己的结果。验收必须两把钥匙各自通过。

### 7.1 钥匙 A：实验有效性（machine-checkable）

| 验收内容 | 说明 |
|----------|------|
| 版本 | CLI 版本、qlpack 版本、DB 指纹 |
| 输入 | 查询文件、参数、scope |
| 命令 | 完整可重放命令行 |
| 可复现结果 | 同输入同环境产出同结果 |
| 正例 | 命中 `positive_anchors`（种子本身） |
| 安全对照 | 不误命中 `safe_contrasts` |
| 覆盖边界 | `capabilities.yaml` + `coverage_bounded` 标注 |
| 结果 delta | 与上一轮结果差，标注新增/消失/不变 |

钥匙 A 可由确定性脚本检查（CodeQL 官方测试框架支持）。

### 7.2 钥匙 B：语义有效性（requires independent judgment）

| 验收内容 | 说明 |
|----------|------|
| 查询实现文字主张 | 查询的逻辑是否对应 `claim` 文字 |
| 守卫真正有效 | guard 是否控制 sink、checked-ID == sink-ID |
| 共享安全不变量 | 候选与种子是否共享 `shared_invariant` |
| 语义桥接 | 是否存在 L4 桥接（源码审计/独立查询/补丁对照） |
| 可信可达性 | 攻击者是否真能到达 source（不只是数据流连通） |

钥匙 B 必须由独立验证者承担——可以是另一个 Agent，也可以是"确定性脚本检查 + 人工/Agent 语义复核"，但不能只接受查询作者自己的总结。CodeQL 官方测试只支持钥匙 A；钥匙 B 是 FORGE 必须增加的层。

### 7.3 两钥匙关系

- 钥匙 A 不通过 → 实验无效，结果不进证据账本。
- 钥匙 A 通过但钥匙 B 不通过 → 结果进账本，但候选不晋级（停留在当前状态）。
- 两钥匙都通过 → 候选可按 §8 状态机晋级。
- 钥匙 B 的"语义桥接"项不通过 → 候选最多到 `static_candidate`，不可到 `security_relevant` 或 `confirmed`。

---

## §8. Research state machines & bounded negatives

> 必须分开定义三种状态空间：假设状态、候选状态、拒绝/阻塞/降级。三者不可混用。v1 的 E0–E5 兼载置信度与分类是混淆的根源。

### 8.1 假设状态机

```text
hypothesis_forming
    ↓ 证据集齐 + 钥匙 A/B 通过
hypothesis_supported
    ↓ 证伪条件命中
hypothesis_falsified
    ↓ 证据不足且超时
hypothesis_blocked
```

假设可以被证伪——这是 FORGE 与 v1 的根本区别：v1 的阶段只能前进，不能回退；FORGE 的假设可以失败。

### 8.2 候选状态机

```text
exploratory
    ↓ 证明共享不变量或调用桥 (L4)
static_candidate
    ↓ 证明攻击者影响与安全后果 (L4 + L5 可达性)
security_relevant
    ↓ 运行时复现或等价强证据 (L5)
confirmed
```

**禁止跳级**：
- CodeQL 命中很多结果，不等于 `confirmed`。
- fuzz 出现 crash，但源码 revision 和稳定指纹不清楚，也不能完成确认。
- Joern/CodeQL 结果冲突时，进入数据质量诊断，而不是挑选符合预期的结果。
- 缺 `bridge_required` 的语义桥接，最多到 `static_candidate`。

### 8.3 拒绝 / 阻塞 / 降级

| 状态 | 触发 | 记录要求 |
|------|------|----------|
| `rejected` | 假设被证伪（`falsified_if` 命中） | 证伪证据 ID + 证伪条件 |
| `blocked` | 能力不可用且无 fallback | `capabilities.yaml` 引用 + 缺失能力 |
| `degraded` | 降级完成但未达 `minimum_evidence` | `fallback_reason` + `limitations` + 已达证据集 |

降级完成是允许的，但必须标 `analysis_maturity: degraded`；超时/失败阶段记 `result_count: unknown`（不是 `0`）。

### 8.4 有边界的否定结论

否定结论必须有边界，禁止无范围否定：

```yaml
negative_conclusion:
  scope: "在 DB <fingerprint> 的抽取覆盖与 resolved_call_rate=<partial|none> 范围内"
  finding: "未观察到 H1 所述的未绑定 PID 操作"
  bound: coverage_bounded
  not_a_claim: "代码中不存在该漏洞"   # 禁止
```

none-build DB（§6.2）、resolved_call_rate=partial、宏密集的 DB，否定结论一律 `coverage_bounded: true`。

---

## §9. Records, schemas & directory layout

> 先定义 artifact 所有权和 schema，再展示目录树。

### 9.1 Artifact 所有权

| Artifact | 生产者 | 信任层 | 消费者 |
|----------|--------|--------|--------|
| `case.yaml` | Agent | 不受信任主张 | 路由器、验证者 |
| `hypothesis-*.yaml` | Agent | 不受信任主张 | 路由器、验证者 |
| `tool-card.yaml` | 适配器 | 可重放机器观察 | 路由器 |
| `capabilities.yaml` | CodeQL 适配器 probe | 可重放机器观察 | 路由器、验证者 |
| `EvidenceRecord` | 适配器 normalize | 可重放机器观察 | 候选装配 |
| `run-*.yaml` | 适配器 execute | 可重放机器观察 | 钥匙 A |
| `candidate-*.yaml` | 装配阶段 | 混合 | 验证者 |
| `validation-*.json` | 独立验证者 | 验收结论 | 报告 |

**核心边界**：源码文本是证据；Agent 对源码文本的理解是主张。grep 只证"此文本存在"，不证数据流/控制/资源修改——后者须 CodeQL 结构事实或受审查算子解释。

### 9.2 not_observed ≠ absent

证据受 DB 构建覆盖/调用解析率/宏模板/指针间接/capability probe/查询覆盖限制。`没找到 guard evidence` 首先表 `guard_status=not_observed`；只有完成候选级检查后才升级为 `absent`。C/C++ 数据流对指针值与指针指向内容用不同节点，选错节点或缺 additional flow step 会致结果不完整。

### 9.3 框架目录

```text
tool-forge/
├── SKILL.md
├── schemas/
│   ├── case.schema.yaml
│   ├── hypothesis.schema.yaml
│   ├── tool-card.schema.yaml
│   ├── evidence.schema.yaml
│   └── candidate.schema.yaml
├── policies/
│   ├── evidence-levels.md
│   ├── routing.md
│   ├── acceptance-gates.md
│   └── resource-budgets.md
├── adapters/
│   ├── rg/
│   ├── codeql/
│   │   ├── TOOL.md
│   │   ├── discovery/
│   │   ├── probes/
│   │   ├── runner/
│   │   └── normalizer/
│   ├── semgrep/
│   ├── joern/
│   └── runtime/
├── scripts/
│   ├── init_case.py
│   ├── run_experiment.py
│   ├── validate_evidence.py
│   ├── compare_runs.py
│   └── validate_handoff.py
└── evals/
    ├── known-seeds/
    ├── safe-contrasts/
    ├── extraction-failures/
    └── hidden-variants/
```

### 9.4 案例目录（框架外）

```text
hunts/<case-id>/
├── case.yaml
├── hypotheses/
├── queries/
├── runs/
├── raw-evidence/
├── candidates/
└── handoff.md
```

动态 `.ql` 属于案例，不属于 CodeQL 适配器。

---

## §10. Worked example: PID/uniqueId

> 以 `ReadUint64(NodeId) → ClearUifirstCache(NodeId)` 缺 `ExtractPid` 守卫的种子为例，演示 H1/H2/H3 从形成、路由、执行、验收到不同状态的完整演练。本节用 FORGE 术语重构，不复用三锚点 B/A/C 术语。

### 10.1 形成假设

| ID | claim | relation_to_seed | minimum_evidence | falsified_if | bridge_required |
|----|-------|------------------|-------------------|--------------|-----------------|
| H1 | PID-embedded ID 在资源效果前未与真实调用者绑定 | direct | [L1, L3] | 所有相关入口在调用链上均存在有效绑定 | true |
| H2 | 上游调用者已完成授权，无需在 sink 处再校验 | derived | [L1, L3] | 存在入口链上无任何授权检查的路径 | true |
| H3 | 同族字段变异（`std::swap`/`operator[]`）绕过 key 校验 | exploratory | [L1] | —（探索性，无证伪条件意味着不可晋级） | true |

H1/H2 相互独立（一个证 sink 缺绑定，一个证上游已补）；H3 是 `exploratory`——只有结构相似，未证明共享不变量。

### 10.2 路由与执行

1. **H1 recall（L0）**：`rg` 枚举 `uniqueId`、`ExtractPid`、资源效果与安全兄弟。
2. **H1 structure（L1）**：CodeQL AST 查询确认 controller、guard、effect 的真实结构。
3. **H1 relation（L3）**：仅当 `capabilities.yaml` 的 `resolved_call_rate != none` 时，运行 CodeQL 调用图分析；否则标 `coverage_bounded` 并降级到源码桥接。
4. **H2 structure+relation（L1, L3）**：单独验证上游调用者是否完成授权。
5. **H3 structure（L1）**：枚举 `RSImageCache` 字段变异，但保持 `exploratory`。

### 10.3 验收与最终状态

| 假设 | 钥匙 A | 钥匙 B | 最终状态 | 理由 |
|------|--------|--------|----------|------|
| H1 | 通过（命中种子正例，不命中安全对照） | 通过（查询实现文字主张，L4 语义桥接：源码审计确认 PID 未绑定） | `static_candidate`（H1 主张被支持，但缺 L5 运行时） | 证据集 [L1, L3] 齐备 + L4 桥接，但无 L5 |
| H2 | 通过 | 不通过（无法证明"上游已授权"在所有入口成立） | `hypothesis_blocked` | 钥匙 B 语义桥接缺失 |
| H3 | 部分通过（命中真实字段变异） | 不通过 | `exploratory` | **即使命中真实字段变异，也缺乏调用路径或共享授权不变量，无法证明与种子同语义——只能停留 exploratory** |

**关键说明**：H3 即使 CodeQL 命中了真实的 `std::swap`/`operator[]` 字段变异（钥匙 A 部分通过），由于：
- `relation_to_seed: exploratory`（未证明共享不变量），
- 缺 L3 调用路径证明变异可达 sink，
- 缺 L4 语义桥接证明字段变异与 PID 绑定同语义，

候选最多停留在 `exploratory`。这保证字段变异查询漏掉 `std::swap` 或 `operator[]` 不会阻塞主搜索方向（H1），同时命中了也不会越级。

### 10.4 运行时确认（L5）

H1 晋升 `static_candidate` 后，使用 IPC/harness 验证伪造身份是否产生真实跨 PID 效果：
- 成功复现 → H1 `confirmed`，补 L5 证据。
- 无法复现但静态证据强 → 保持 `security_relevant`（需 L4 强证据）。
- 无法复现且静态证据弱 → 保持 `static_candidate`。

---

## §11. v1 failures → FORGE controls

> 四列表：v1 失败 → 根因 → FORGE 控制 → 机器可检查验收产物。

| v1 失败（RUN_RECORD §） | 根因 | FORGE 控制 | 验收产物 |
|--------------------------|------|-----------|----------|
| 设计闭环断裂：S1 种子无关、Q0 不验证 S1（§16） | 假设形成与工具路由耦合，无独立语义合同层 | §3 案例合同 + 可证伪假设在路由之前 | `case.yaml` + `hypothesis-*.yaml`（钥匙 B 检查 `relation_to_seed` 非空） |
| 结构 shape 无法编码 pid-embedded 语义（§16，112 假阳性） | 用结构 shape 替代语义，无法区分 NodeId vs ScreenId vs ExtractPid 入参 | §3 假设声明 `shared_invariant` + §4 证据集合（非最高等级） | `hypothesis-*.yaml.minimum_evidence` 为集合非阈值 |
| VariantModel 手写名名单 + profile.yaml 漂移（前次发现） | 固定算子硬编码 sink 名单，无从种子派生 | §5 路由按主张选工具 + §6 查询从实验开始 | `tool-card.yaml` + `run-*.yaml` 可重放 |
| probe 假阴性致 Q2/Q3 过早降级（§2.5） | 探针结构与真实 stage 查询不同构 | §6.1 capability 属于具体 DB + §8.3 降级需记 `fallback_reason` | `capabilities.yaml` 绑定 DB 指纹 |
| 验证器真实 DB 永不 exit 0（§11.3） | canary 用 `api_qualified_name` 精确匹配 | §7 钥匙 A 用 base-level 回放 + 钥匙 B 独立语义复核 | `validation-*.json` 两钥匙分离 |
| orchestrator/validator schema 漂移 ram_mb（§11.2） | schema 无单一所有权 | §9.1 artifact 所有权表 + schema 单一来源 | `schemas/*.schema.yaml` |
| SiblingScope 路径前缀写死（§6） | 配置硬编码 | §6.1 DB 指纹含 scope/build mode | `capabilities.yaml` |
| profile.yaml↔VariantModel.qll 漂移（§7） | 声明与实现无同步 | §9.4 动态 `.ql` 属于案例不属于适配器 | `hunts/<case-id>/queries/` |
| q5c 跨 case 假阳性（§10.1） | 无 case 作用域 + 变量绑定 | §3 `safe_contrasts` + §7 钥匙 B "守卫真正有效"项 | `validation-*.json` 钥匙 B |
| E3 方法词表缺口 guard_absence（§9） | 置信度与分类混用 | §8 三状态机分离 + §4 证据集合非置信度 | `candidate-*.yaml.evidence_profile` |
| I3 永远 unchecked（§10） | 无 provenance 落盘 | §9.1 EvidenceRecord 由适配器 normalize | `raw-evidence/` |

---

## §12. Supersession & legacy migration

> 本节是规范性废止记录。2026-07-31 三锚点 v2 spec（`docs/superpowers/specs/2026-07-31-codeql-variant-hunting-v2-design.md`）被 FORGE 取代。

### 12.1 废止的内容

- **B/A/C 三锚点术语**与强制搜索序 B→A→C——FORGE 用可证伪假设（§3）替代，假设序由 Agent 按 `minimum_evidence` 与 `tool_escalation` 动态决定。
- **先验审查算子库 + 约束 IR**——FORGE 不规定 Agent 引用哪些算子；Agent 动态决定查询，框架只验收证据等级。
- **Q0–Q5 / S1 固定阶段协议**——FORGE 用假设状态机（§8.1）替代，假设可失败、可证伪、可降级。
- **`E0–E5` 作为置信度上限/分类下矿的兼载语义**——FORGE 的 L0–L5 只描述证据性质（§4），置信度与分类由 §8 状态机独立管理。

### 12.2 保留的思想（FORGE 核心继承）

废止的是术语和强制顺序，**不是**以下仍然有效的思想：

- **safe contrast（对等安全案例）** —— 进入 §3 `safe_contrasts` 字段。
- **semantic bridge（语义桥接）** —— 进入 §4 L4 + §7 钥匙 B。
- **evidence levels / candidate state machine** —— 从 v1 上移到 FORGE 核心（§4、§8），但与置信度解耦。
- **capability probe（能力探针）** —— 从 v1 的固定前置流程下沉为 CodeQL 适配器的 per-DB 实测（§6.1）。
- **query budget / degradation ladder** —— 进入 §5 资源预算 + §8.3 降级。
- **three-anchor 模型作为未来案例应用** —— B/A/C 可作为某具体 hunt 的假设组织方式，但不再是框架强制结构。

### 12.3 Legacy correspondence（E → L）

> 这是迁移参考，**不是等价定义**。v1 的 E 级兼载置信度与分类，FORGE 的 L 级只描述证据性质，因此对应是近似而非精确。

| v1 E 级 | v1 兼载语义 | FORGE 对应 | 备注 |
|---------|-------------|------------|------|
| E0 文本匹配 | 置信度上限 inventory_only | L0 文本证据 | 仅证据性质，分类由 §8 决定 |
| E1 AST 确认 | 置信度上限 exploratory | L1 结构证据 | |
| E2 局部流证明 | 置信度上限 static_candidate/supported | L2 局部关系 | v1 的 proof/bounded 区分移到 §8 假设状态 |
| E3 无有效守卫 | 置信度上限 static_candidate/high_confidence | L1+L2+L3 组合 | guard 证明是证据组合，非单一等级 |
| E4a 信任边界 | 分类下矿加项 | L4 语义桥接（部分） | |
| E4b CodeQL 路径 | 置信度上限 path_confirmed | L3 跨函数模型 | |
| E5 运行时 PoC | 置信度上限 confirmed | L5 运行时证明 | |

**关键不等价**：v1 的 `E2(proof) + E3(proof) → supported_static` 是阈值逻辑；FORGE 的候选晋级是"集齐 `minimum_evidence` 集合 + 两钥匙通过 + 状态机不跳级"，不可用 `level >= Lx` 表达。

---

## §13. Open questions, defaults & owners

> 每个问题附默认行为、是否阻塞、责任人和决策条件。未决策前按"默认行为"执行。

| # | 问题 | 默认行为 | 阻塞实现？ | 责任人 | 决策条件 |
|---|------|----------|------------|--------|----------|
| 1 | 第一版适配器覆盖度（rg + CodeQL + runtime） | 先实现三条；Joern/Semgrep/clangd 后续 | 否（不阻塞 v1） | 适配器 owner | 三条覆盖 L0–L5 全链 |
| 2 | `hypothesis.schema.yaml` 的 JSON Schema 约束 + 编译器错误信息 | 用 YAML + pydantic 校验，错误信息中文 | 是（阻塞 §3 落地） | schema owner | 第一个案例跑通 |
| 3 | Q0 反事实构造：对等安全案例如何自动选取 | 默认手工指定 `safe_contrasts`；自动选取后续 | 否 | case author | 种子同函数有守卫 case 块时可自动 |
| 4 | H1 路由用 backward（sink→source）还是 forward | 按 `capabilities.yaml` 选；global 不可用降 local | 否 | 路由器 | resolved_call_rate + DB 规模 |
| 5 | Agent 产受约束 IR 的 prompt 工程 | 默认用 `hypothesis.schema.yaml` 模板填空，非自由文本 | 是（阻塞 Agent 集成） | prompt owner | 第一个案例 Agent 产出合规假设 |
| 6 | none-build DB 的 `coverage_bounded` 如何机器检查 | 默认 `capabilities.yaml.resolved_call_rate` 映射 | 否 | CodeQL 适配器 owner | probe 输出该字段 |
| 7 | 钥匙 B 的"独立验证者"是 Agent 还是脚本+人 | 默认脚本检查钥匙 A + Agent 复核钥匙 B | 否 | 验收 owner | 第一个案例验收跑通 |
| 8 | `evidence_profile` 集合相等性如何定义（顺序无关？） | 默认集合相等，顺序无关 | 否 | schema owner | pydantic 验证 |
| 9 | 跨案例经验沉淀的存储格式 | 默认 `evals/` 下 YAML，无数据库 | 否 | 学习 owner | 第二个案例复用时定 |
| 10 | FORGE SKILL.md 与 v1 `codeql-variant-hunt` SKILL.md 的关系 | FORGE SKILL 取代 v1；v1 标 frozen | 是（阻塞 skill 切换） | skill owner | FORGE 第一个案例端到端跑通 |

---

## 附录 A. 引用

- [CodeQL Variant Analysis](https://codeql.github.com/docs/codeql-overview/about-codeql/) — 官方变体分析定义为"已知种子 → 开发并迭代自定义查询"，与 FORGE 动态假设设计一致。
- [C/C++ CodeQL build modes](https://docs.github.com/en/code-security/reference/code-scanning/codeql/build-options-for-compiled-languages) — none 模式依赖推断编译单元/参数/include path，自定义宏及外部依赖较多时精度下降。
- [Custom CodeQL queries](https://docs.github.com/en/code-security/concepts/code-scanning/codeql/custom-queries) — `query run` 迭代式查询开发。
- [Testing custom CodeQL queries](https://docs.github.com/en/code-security/how-tos/find-and-fix-code-vulnerabilities/scan-from-the-command-line/test-custom-queries) — 官方测试比较 `.expected` 与 `.actual`，只支持钥匙 A。
- [CodeQL Development MCP Server](https://github.com/advanced-security/codeql-development-mcp-server) — 可选适配器，非框架前置条件。
- [MCP 架构](https://modelcontextprotocol.io/docs/2026-07-28/learn/architecture) — Resources/Tools/Prompts 分层。
- [LLVM libFuzzer](https://llvm.org/docs/LibFuzzer.html) — 覆盖率引导的输入实验工具。
- [Joern 文档](https://docs.joern.io/) — 构建不全时的 CPG 探索。
