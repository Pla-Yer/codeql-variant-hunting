# Routing Principles — 能力路由与多工具协同

本文件定义能力选择面：先验证当前环境中每把“剑”的真实状态，再把待回答的安全问题分解为能力需求，为每项能力组合主执行工具、补充工具与独立交叉检查，并安排工具之间的输入输出。它不选择一个“胜出工具”，也不复制各工具的命令、API、证据或输出规范。

> 先明确需要什么事实，再组合能发现、验证和解释该事实的工具。用文本工具闭合边界，用结构工具扩展与验证关系，用运行时工具证明效果。

## 目录

- [路由产物](#路由产物)
- [铸剑阶段：工具实况验证](#铸剑阶段工具实况验证)
- [能力选择面](#能力选择面)
- [各工具的使用位置、时机与方式](#各工具的使用位置时机与方式)
- [能力履约门](#能力履约门)
- [CodeQL 能力配置](#codeql-能力配置)
- [多工具协同工作流](#多工具协同工作流)
- [交接与交叉检查](#交接与交叉检查)
- [能力降级](#能力降级)
- [实测依据](#实测依据)

## 路由产物

先解析种子位置并声明 hunt/delivery scope，再完成全部工具实况 probe 与逐模块结构 coverage 记录；只有此后才用项目文档、种子源码和 `rg` 明确 Source、Sink、Guard、Path、Boundary 的真实形状并制定 capability plan。把工具处置、能力计划和实际搜索统一登记在 `runs/search-registry.yaml`。`schemas.py` 与 `validate.py` 检查其形状、完整工具集合、唯一 ID、引用、artifact 哈希、ledger 行数/处置计数以及声明的终态；probe 与 coverage 是否真实、工具是否回答了登记问题、独立检查是否有效、`fixed_point` 是否真的成立，仍由 Key B 语义复核。

```yaml
scope:
  authorized_roots: [graphic_2d, graphic_surface]
  in_scope_modules: [graphic_2d, graphic_surface]
  exclusions: [<predeclared exclusion + reason>]
  delivery_scope: [graphic_2d, graphic_surface]
tool_dispositions:
  - tool: rg
    availability: available
    probe_summary: rg 可读取 declared roots，seed canary 命中 resolved location
    probe_artifact: {path: runs/preflight/rg.txt, sha256: 0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef}
    observed_capabilities: [bounded text recall]
    decision: use
    activation_triggers: [baseline_recall]
    capability_refs: [PATH-01]
    search_refs: []
  - tool: source-review
    availability: available
    probe_summary: seed 及所需 caller/callee 源码可完整读取
    probe_artifact: {path: runs/preflight/source-review.txt, sha256: 1123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef}
    observed_capabilities: [semantic review, complete audit-unit reading]
    decision: use
    activation_triggers: [seed_semantic_review]
    capability_refs: [PATH-01]
    search_refs: []
  - tool: codeql
    availability: limited
    probe_summary: ql-mcp 可用；build DB 覆盖 source 模块但不覆盖 sink 模块
    probe_artifact: {path: runs/preflight/codeql.txt, sha256: 2123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef}
    observed_capabilities: [source AST inventory, covered-module local flow]
    limitations: [sink module absent from selected DB]
    decision: use
    activation_triggers: [reproducible_structure]
    capability_refs: [PATH-01]
    search_refs: [H1-PATH-CODEQL]
  - tool: codebadger
    availability: available
    probe_summary: MCP 与 backend 可用，容量已读取；相关模块 CPG 尚待并行生成
    probe_artifact: {path: runs/preflight/codebadger.txt, sha256: 3123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef}
    observed_capabilities: [reverse caller lookup, CPG structural exploration]
    decision: use
    activation_triggers: [codeql_coverage_gap, cross_module_path]
    capability_refs: [PATH-01]
    search_refs: []
  - tool: runtime
    availability: available
    probe_summary: build environment 可用，但本次交付只要求静态候选
    probe_artifact: {path: runs/preflight/runtime.txt, sha256: 4123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef}
    observed_capabilities: [replay harness]
    decision: not_applicable
    reason: 本次交付状态上限为 static_candidate
structural_coverage:
  - module: graphic_2d
    targets: [ipc/seed_stub.cpp]
    codeql_status: covered
    codeql_probe_artifact: {path: runs/preflight/codeql.txt, sha256: 2123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef}
    codeql_limitations: []
    codebadger_status: planned
    codebadger_probe_artifact: {path: runs/preflight/codebadger.txt, sha256: 3123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef}
    codebadger_limitations: []
  - module: graphic_surface
    targets: [sync_fence/src/sync_fence.cpp]
    codeql_status: absent
    codeql_probe_artifact: {path: runs/preflight/codeql.txt, sha256: 2123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef}
    codeql_limitations: [target file absent from selected DB]
    codebadger_status: planned
    codebadger_probe_artifact: {path: runs/preflight/codebadger.txt, sha256: 3123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef}
    codebadger_limitations: []
capabilities:
  - capability_id: PATH-01
    question: <需要回答的具体关系问题>
    relation_scope: cross_module
    primary_tool: codeql
    supporting_tools: [codebadger, source-review, rg]
    required_mechanisms: [text_recall, semantic_review, structural_inventory, structural_relation]
    mechanism_bindings:
      text_recall: rg
      semantic_review: source-review
      structural_inventory: codeql
      structural_relation: codebadger
    handoff_artifacts: [<query/result/trace>]
    independent_check: <不同机制如何复核>
    status: planned
    completion_evidence: []
    limitation: null
searches:
  - search_id: H1-PATH-CODEQL
    capability_ref: PATH-01
    tool: codeql
    scope: <exact roots/globs/exclusions>
    raw_artifact:
      path: runs/H1-PATH-CODEQL/results.bqrs
      sha256: 0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef
    review_ledger:
      path: runs/H1-PATH-CODEQL/review-ledger.jsonl
      sha256: fedcba9876543210fedcba9876543210fedcba9876543210fedcba9876543210
    enumerated_count: 1
    reviewed_count: 1
    dispositions: {candidate: 1, safe: 0, not_applicable: 0, duplicate: 0, out_of_scope: 0, blocked: 0}
    pending_count: 0
    fixed_point: true
```

上例展示探测完成、部分搜索完成后的计划形态；最终提交前，所有 `use` 工具都必须补齐自己的 `search_refs`，capability 必须进入可交付终态。运行期间可以保留 `planned`、`running`、`fixed_point: false` 和待处置项，但不能用该中间态通过最终验证或声明 hunt 完成。review-ledger 的逐行格式和 EvidenceRecord 绑定见 `artifact-contracts.md`。

遵守以下约束：

- 五个维度都必须被处置；单个工具不必覆盖全部维度。
- 能回答同一问题的工具不互相替代：一个负责发现，另一个负责验证、解释或补齐覆盖。
- 只有当某工具的独特能力与当前问题无关，或由覆盖同一 scope、回答同一关系的等价独立方法承接时，才可省略该工具；“已经找到候选”或“另一个工具结果够多”不是省略理由。
- 工具名称不自动决定证据等级；按实际查询、覆盖和关系能力定级。
- 已经用 `rg`/Read 找到目标，不是排除结构工具的理由；仍按后续所需能力选择 CodeQL 或 codebadger。
- 把每次工具输出变成下一工具的有界输入，避免宽泛结果直接进入人工审计或最终结论。
- 首个问题、守卫或安全实现只触发闭包扩展，不触发停止。每个上游结果集必须被完整遍历并逐项处置，才能交给下一工具或形成结论。

## 铸剑阶段：工具实况验证

guide 定义工具在正确环境中**可能**提供的能力；Step 0 probe 决定本次运行中**实际**可调用、可覆盖和受限的能力。不得根据工具名称、安装痕迹、旧实验或文档存在推断当前可用。

| 工具族 | 制定能力计划前的最小真实 probe | 必须记录的实况 |
|---|---|---|
| `rg` | 验证可执行接口，并在 declared root 内对 resolved seed 做有界 canary | 版本/接口、实际根、命中位置、权限或编码限制 |
| `source-review` | 实际打开 resolved seed 的完整审计单元，并验证必要 caller/callee 所在 roots 可读 | 可读模块、缺失仓库、权限与导航限制 |
| `codeql` | 枚举实际接口和 DB；在候选 DB 中验证 source、sink、guard、boundary 文件/符号及关系健康度 | MCP/CLI 状态、DB 类型/指纹、逐端点 coverage、类型/调用解析限制 |
| `codebadger` | 验证 MCP 工具可调用，读取 backend 状态、建议并发和可复用 CPG；CPG ready 后再逐目标文件验证 | backend/容量、CPG hash/status、逐模块目标文件 coverage、已知查询限制 |
| `runtime` | 验证构建、harness/fuzz/sanitizer、执行权限和目标环境是否实际可用 | 可执行能力、环境差异、权限和无法复现的边界 |

每个 probe 都保存完整原始输出和 SHA-256。canary、backend health 或工具启动只证明工具状态，不完成任何 Source/Sink/Path/Guard/Boundary capability。

`structural_coverage` 必须逐个覆盖 `in_scope_modules`，列出本次关系判断所需的 target 文件以及 CodeQL/codebadger 实测状态。`planned` 只允许作为运行中状态，最终验证前必须更新为实测结果。CodeQL 为 `partial`、`absent` 或 `unavailable` 时，registry 必须为 codebadger 写入 `codeql_coverage_gap` trigger，并把它置为 `use` 或 `unavailable`；validator 检查这组声明的一致性，Key B 对照原始 probe 判断声明是否真实。

所有工具都必须进入 `tool_dispositions`：

- `use`：当前可用或有限可用，列出实际观察到的能力、激活原因、绑定 capabilities；最终必须有该工具自己的 completed `search_refs`。
- `not_applicable`：工具可用，但其独特能力与本次安全问题无关；必须写明理由，不能绑定 capability 或 search。
- `unavailable`：真实 probe 失败或环境缺失；保存失败证据、限制和 fallback。不可把 `unavailable` 写成 `not_applicable`。

以下任一事实激活 codebadger：CodeQL 未覆盖任一相关端点、路径跨模块或仓库、调用未解析、需要 reverse caller、需要 CPG 内负向调用信号、需要按参数/类型/wrapper 探索未知 family。激活后只能选择 `use` 或 `unavailable`。source review 能解释已知代码，但不等价于调用关系穷尽或结构负向信号。

## 能力选择面

| 能力/待回答问题 | 主执行工具 | 补充与独立检查 | 交接产物 |
|---|---|---|---|
| Boundary：入口、文件、handler、parser、callback 全集 | `rg` + Read | CodeQL/codebadger 枚举数据库中的文件和方法，核对覆盖差异 | 带范围与缺口的审计单元清单 |
| Source：同类 reader、字段、反序列化入口 | CodeQL + codebadger | `rg` 扩展别名并回看源码 | 归一化 source family 与定位 |
| Sink：同语义 effect family | CodeQL 做可复现 AST/类型枚举；codebadger 做交互式 CPG 探索 | `rg`/Read 核实真实效果和调用上下文 | S1a inventory 与 S1b 语义分类结果 |
| Guard：完整审计单元内是否存在且有效阻断 | `rg` + Read 做完整单元对照 | CodeQL 验证复杂控制/数据关系；codebadger 提供 CPG 内负向调用信号 | guard 位置、failure-stop、safe contrast 与缺失假设 |
| Path：方法内调用、值流和控制关系 | CodeQL local flow/结构查询 + Read | codebadger 快速探索局部 CPG | 带起止节点和限制的局部路径 |
| Path：跨函数 source→sink | 健康 build DB 的 CodeQL DataFlow | codebadger 反查 caller，`rg`/Read 闭合未建模边 | 可复现路径、断点与人工闭合记录 |
| Boundary access：入口是否对攻击者开放、默认权限如何 | `rg` + Read 追踪 verifier/permission switch 与默认分支 | CodeQL/codebadger 反查入口和校验调用，项目权限文档作对照 | 每个入口的 caller class、gate、default 与 severity 影响 |
| Semantic bridge：是否保持种子的安全不变量 | Read、补丁与安全对照 | CodeQL/codebadger 提供结构事实 | 对攻击者影响、缺失强制与后果的解释 |
| Runtime：可达、越权、状态变化、crash | harness/fuzz/sanitizer | 静态工具限定入口、参数和预期效果 | 可重放 L5 证据或明确运行限制 |

## 各工具的使用位置、时机与方式

| 工具 | 在哪使用 | 什么时候使用 | 怎么使用以发挥能力 |
|---|---|---|---|
| `rg` | Boundary、Guard、名称/别名召回、同文件兄弟和放大因子 | 种子建模时最先使用；结构命中后再次使用 | 按完整审计单元枚举和对照，不以首个命中停止；细节见 `rg-guide.md` |
| Read/代码导航 | 真实语义、完整控制流、补丁/安全对照、路径缺口 | 每次文本或结构候选需要解释时 | 阅读完整函数和必要 caller/callee，不以固定行距推断路径 |
| CodeQL | Source/Sink 结构枚举、局部关系、跨函数数据流、可复现批量收割 | 种子 AST 形状明确后即纳入相关能力；在发现、压缩和路径验证阶段持续使用 | 运行 canary→S1a inventory→S1b 语义分类→关系查询；结果交给源码与另一结构方法复核 |
| codebadger | 参数/类型/调用反查、未知 family 的交互探索、CPG 内负向调用信号 | 需要快速探索或补足 CodeQL DB 覆盖/调用解析时；跨模块需要多个 CPG 也必须继续使用 | 每个相关源码模块分别生成 CPG，在后端建议容量内并行构建并逐 CPG 验证覆盖；用模块结果交接跨模块边，再生成 CodeQL/`rg` 的精确输入，细节见 `codebadger-guide.md` |
| runtime | 行为效果与可重放证明 | 静态候选已给出入口、输入、路径和预期后果后 | 用最小 harness/fuzz/sanitizer 证明效果；细节见 `runtime-guide.md` |

不要把“低成本工具先用”解释成“低成本工具命中后停止”。顺序用于形成更好的结构查询输入，多工具组合用于扩大召回、压缩噪声和建立独立证据。

## 能力履约门

能力按证明机制履约，不按工具数量履约：

| mechanism | 回答什么 | 常见绑定 |
|---|---|---|
| `text_recall` | 名称、边界、文件和审计单元召回 | `rg` |
| `semantic_review` | 完整代码、控制语义、补丁、安全不变量和权限默认分支 | `source-review` |
| `structural_inventory` | 可复现 AST/类型/方法/调用形状枚举 | CodeQL 或 codebadger |
| `structural_relation` | local/global flow、caller/callee、控制或 CPG 关系 | CodeQL 或 codebadger |
| `runtime_effect` | 可重放行为与效果 | runtime |

每个 capability 用 `relation_scope` 声明 `local`、`cross_function`、`cross_module` 或 `cross_repository`，在 `required_mechanisms` 中声明所需机制，并在 `mechanism_bindings` 中逐项绑定已分配工具。两个文本工具不能冒充文本 + 结构组合；同一查询的改写不能冒充独立机制。`cross_module`/`cross_repository` 且需要 `structural_relation` 的 capability 会机械触发 codebadger 处置与 capability 绑定。跨模块、跨仓库或跨 CodeQL DB coverage 的 PATH 至少需要 `semantic_review` 与 `structural_relation`。如果没有任何结构工具实际覆盖缺边，只能 `fallback_answered` 并暴露未验证关系，不能用人工 Read 关闭为 `answered`。

能力状态只按“问题是否被回答”更新，不按工具是否运行更新：

- `answered`：completion evidence 直接回答登记的问题，并完成独立检查。
- `fallback_answered`：主能力不可用，但 fallback 在明确 scope 内给出有边界回答；必须记录原因和限制。
- `not_applicable`：该能力与种子的安全不变量无关，且有具体理由。
- `blocked`：没有任何安全 fallback 能回答；hunt 可以保留部分证据，但不能声明完成。

以下产物不能关闭关系能力：工具启动成功、CodeQL/CPG canary、AST inventory、一个源码命中、`validate.py` 通过。它们只完成各自的覆盖或召回子任务，并产生下游义务。

每次搜索必须在 registry 中绑定完整原始结果和自己的 review ledger。`enumerated_count` 与 `reviewed_count` 描述同一个集合：原始结果归一化后的实体，加上本搜索闭包新引入的文件/审计单元。其他工具或其他 scope 的结果另建 `search_id`；不能把一个查询的行数与多个搜索合并后的 ledger 行数混用。

正式确定当前候选状态前，registry 中不得有 `planned` 或 `running`；所有 `use` 工具必须有自己的 completed `search_refs`，所有已完成搜索必须 `fixed_point: true`。`blocked` 能力涉及的候选只能停留在现有证据支持的状态并暴露限制。声明 hunt 完成前不得有 `blocked`；否则只能把交付物标为未完成并列出未答问题。`validate.py` 会拒绝这些未完成声明，并核对 tool/capability/search 引用与 ledger 计数一致性；它不能证明 probe 结论、completion evidence 或搜索范围在语义上正确。

## CodeQL 能力配置

CodeQL 是能力选择面中的结构工具之一。需要可复现结构枚举、局部关系、跨函数数据流或批量收割时，把它纳入工具组合；不要再设置“CodeQL 是否值得”的淘汰门。

### DB 决定可用能力

先枚举现有 DB，把 DB 选择视为能力配置，而不是是否使用 CodeQL 的判断。

| 维度 | build DB | no-build DB |
|---|---|---|
| 抽取 | 追踪真实编译，需要构建环境 | 无需完整构建环境 |
| 代码面 | 实际编译 TU，与产物一致 | 可能过度索引测试和第三方头 |
| 类型/调用图 | 高保真、调用点通常可用 | 依赖头缺失时类型和调用者可能不解析 |
| 跨函数数据流 | 调用图闭合，可用于全局关系 | 路径可能断裂，不用于全局否定 |
| 适用能力 | 结构枚举、局部关系、跨函数路径 | 查询草稿、定义侧枚举、覆盖健康子范围的 local flow |
| 结论边界 | 仍需健康检查 | 默认 `coverage_bounded: true`，并记录缺失范围 |

使用规则：

1. 变体狩猎和安全审计优先健康的 build DB。
2. 只有 no-build DB 时，继续发挥定义侧枚举、类型和健康子范围 local flow 的能力；不要用它形成跨函数全局否定。
3. no-build 的调用点召回异常时切到定义侧，并把 caller/path 交给 codebadger 或源码闭合。
4. DB 健康差时按 `budget-rules.md` 缩小范围、换子系统 DB 或限制能力，不把 0 命中写成无边界否定。

### 查询与接口最大化

1. 任何 CodeQL 操作前完整阅读 `codeql-guide.md`，再读取所选 DB guide；昂贵查询再读 `budget-rules.md`。
2. DB 选定后尽早启动 `warm_db.sh`，并行完成种子阅读和文本边界建模；同一 DB 的查询保持串行。
3. 先用 canary 验证种子文件、符号和 AST 形状，再做 S1a 全库召回；必须增加 S1b 调用上下文、参数形状、类型、目录和可达性约束。
4. 把 S1b 候选继续送入 capability plan 要求的 local/global flow、控制关系或调用关系查询，而不是把宽泛 inventory 直接交付人工或当成漏洞；端点不在同一健康 DB 时，登记断点并执行 codebadger/源码 fallback。
5. ql-mcp 可用且支持目标操作时优先使用 ql-mcp；调用前读取 `ql-mcp-playbook.md`。直接 CLI 只用于 playbook 规定的不可用、不支持或冷/长查询等降级场景，并记录 `fallback_reason`。

具体 QL API、MCP 参数、兼容状态和执行降级只由对应 guide 定义，本文件只负责能力编排。

## 多工具协同工作流

1. **使用已铸造的工具面建立语义输入。** Step 0 已完成工具实况探测和路由；用 `rg` + Read 提取种子的 Source、Sink、Guard、Path、Boundary 和安全不变量，为已选择的结构工具提供 canary、scope 和 safe contrast。
2. **提前准备结构能力。** 在继续阅读源码时检查 CodeQL DB、无条件启动缓存 warm-up；需要 CPG 能力时，为每个相关源码模块分别启动 codebadger CPG 构建，在后端建议容量内并行生成、逐 CPG 验证覆盖。多个模块 CPG 不是跳过 codebadger 的理由。只并行独立任务，不在同一 DB 上并发查询。
3. **并行扩展搜索面。** 用 CodeQL 生成可复现的 source/sink inventory 与关系结果，用 codebadger 探索参数、类型和调用 family，用 `rg` 保证边界与同文件闭包；同时为每个 boundary 追踪 access verifier 与默认授权行为。
4. **穷尽、压缩并解释。** 完整遍历每个结果集及其命中文件，在各自 review ledger 中逐项处置；用 S1b 语义分类压缩结构 inventory，逐项回读完整源码。把 codebadger 新发现的 family 回灌 CodeQL，把 CodeQL 定位回灌 `rg`/Read，直到完整一轮不再产生新项。
5. **闭合 Guard、Path 与 Access。** `rg`/Read 完成审计单元、failure-stop 和权限边界；CodeQL 验证局部/跨函数关系；codebadger 和人工导航补齐覆盖或建模断点。逐项更新 capability status，不能用 inventory 关闭关系问题。
6. **独立交叉检查。** 对影响候选状态的事实使用不同机制复核，不以同一查询的改写版本充当独立证据。
7. **运行时确认。** 静态组合给出有界入口、输入和预期效果后，再用 runtime 工具证明行为。

## 交接与交叉检查

| 上游输出 | 交给 | 下游任务 |
|---|---|---|
| `rg`/Read 的种子 AST、别名、scope、safe contrast | CodeQL/codebadger | 构造 canary、family 枚举和排噪条件 |
| codebadger 的未知方法、参数、类型或 caller family | CodeQL | 形成可复现的全库枚举或关系查询 |
| CodeQL 的 source/sink/path 定位 | `rg`/Read | 回看完整审计单元、guard 语义与真实效果 |
| CodeQL DB 的覆盖缺口或未解析调用 | codebadger + `rg`/Read | 反查 caller 并人工闭合缺边 |
| 静态闭合的入口、输入、sink 与后果 | runtime | 构造最小可重放验证 |

只有 review ledger 中 `reviewed_count == enumerated_count`、处置数之和等于总数、`pending_count == 0`、没有 `blocked` 项，并由语义复核确认达到闭包固定点时，上游结果才允许关闭。结构命中必须由源码语义解释；负向结论必须说明覆盖范围；运行时结论必须保留 replay provenance。

## 能力降级

工具不可用时，降级的是该工具提供的能力，不是相关维度本身：

- 无 CodeQL DB：用 codebadger + `rg`/Read 覆盖探索与人工路径，明确缺少可复现 CodeQL 结构/数据流能力。
- 只有 no-build DB：保留定义侧枚举和健康子范围 local flow；跨函数路径交给 codebadger、build DB 或人工闭合。
- 无 codebadger：用 CodeQL 枚举未知 family，并扩大 `rg` 的别名、family 与边界闭包。
- 无代码导航：用 `rg` 枚举 caller/callee 名称并逐层阅读完整函数，不能声称调用图穷尽。
- 无 runtime 环境：候选不得到 `confirmed`；保留静态状态与限制。

任何降级都必须记录 `fallback_reason`、`limitations` 和未回答的能力。工具失败不是将未知写成 0 的理由。

## 实测依据

以下数据是选择规则的验证依据，不是需要复现的固定阈值：

- 一个描述清楚的种子用 `rg` + Read 约 15 分钟完成定位、两层路径和守卫审计；直接从 CodeQL 起步约 2 小时消耗在 API 错误、超时和 0 结果诊断。
- 宽泛 CodeQL sink inventory 的 235 条结果中，约 10 条具有相关攻击者可达性，说明 inventory 必须经过语义分类和路径验证。
- 同一实测代码库中，build DB 冷缓存约 5.7 分钟，no-build DB 约 11 分钟，热缓存约 20 秒/条；build DB 同时提供更高类型/调用图保真度。
- no-build 中调用点侧 RSImageCache 枚举返回 0，改为定义侧返回 25+ 方法，证明调用点缺失不能解释为 sink 不存在。
- 同一项目的 no-build CodeQL 实测覆盖约 503 个 `.cpp`（约 35%）/ 4,733 个方法，而当前 codebadger CPG 为 3,390 个文件 / 58,156 个方法；IPC stub caller 在 no-build DB 缺失、在 CPG 可查。因此 no-build 场景的跨模块发现优先 codebadger，CodeQL 用于定义侧、类型与覆盖良好范围内的 local flow。
- `regexpMatch` 全匹配误用使实验中的 SinkEnum 只返回 24 个单词名函数，漏掉全部 16 个 RSImageCache sink；具体 API 规则见 `codeql-guide.md`。
- S1a 的 148,219 行 `reinterpret_cast` inventory 经 S1b 语义约束压缩到 69 行，约 2,147×；不可跳过语义分类层。
