# CodeQL Guide — 通用查询契约

本文件定义 build 与 no-build DB 共用的 QL API 规则、查询开发流程、结果解释和降噪要求。DB 特有行为分别见 `codeql-build-guide.md` 与 `codeql-nobuild-guide.md`；MCP 调用细节见 `ql-mcp-playbook.md`；资源预算见 `budget-rules.md`。

## 目录

- [阅读与执行顺序](#阅读与执行顺序)
- [Step 0 实况 probe](#step-0-实况-probe)
- [API 硬规则](#api-硬规则)
- [查询开发流程](#查询开发流程)
- [查询设计要求](#查询设计要求)
- [查询族履约](#查询族履约)
- [结果穷尽门](#结果穷尽门)
- [零结果诊断](#零结果诊断)
- [结果解释与证据记录](#结果解释与证据记录)
- [实测依据](#实测依据)

## 阅读与执行顺序

本文件是所有 CodeQL 操作的强制前置：无论使用 ql-mcp 还是直接 CLI，都必须先完整阅读本文件。随后读取所选 DB 的 build/no-build guide；需要昂贵查询时再读取 `budget-rules.md`。

ql-mcp 可用且支持目标操作时，优先使用 ql-mcp 完成查询开发、编译、运行、结果解码和源码导航，并在首次调用前完整阅读 `ql-mcp-playbook.md`。直接 CLI 只用于 ql-mcp 不可用、不支持目标操作，或 playbook 明确列出的降级场景；必须记录 `fallback_reason`。

## Step 0 实况 probe

在 capability plan 之前验证当前 CodeQL 能力，而不是只检查安装或读取旧 DB 记录：

1. 枚举本次 session 实际暴露的 ql-mcp/CLI 接口；ql-mcp 暴露时先读 `ql-mcp-playbook.md`，再优先用它探测。
2. 枚举实际可访问 DB，记录 DB 类型、路径/标识、revision/fingerprint 和健康状态；不能先选 no-build 再寻找理由。
3. 对每个候选 DB 运行最小 coverage canary，分别验证 resolved source、sink、guard、boundary 文件与关键符号，而不是只验证 seed source。
4. 用最小关系 probe 观察类型和调用解析是否足以支持计划中的 local/global flow；文件存在不等于关系健康。
5. 保存完整 probe 输出和 SHA-256，在 `tool_dispositions` 中记录 `available`、`limited` 或 `unavailable`、实际能力与限制。

probe 只建立当前 CodeQL 能力面，不关闭 Source/Sink/Path/Guard capability。任一关键端点缺失、调用解析不健康或只能使用 no-build 时，把相应 `codeql_coverage_gap`/`unresolved_calls` 反馈给 routing，并触发 codebadger 处置。

## API 硬规则

不要凭记忆猜 C++ QL 类型或谓词。先读已安装 `cpp-all` pack 中对应 `.qll` 文件，或使用能解析真实查询文件的 LSP completion/definition。

| 规则 | 唯一正确行为 |
|---|---|
| `regexpMatch` | Java `String.matches()` 语义，必须匹配整个字符串。单词子串写 `regexpMatch("(?i).*attach.*")`，多分支写法见 DB guide；也可使用 `matches("%attach%")` |
| `instanceof` / `exists` | 两者是 formula，不可直接作为 `select` 表达式。输出布尔事实时使用 `count(... \| formula)` 或将值映射为可选表达式 |
| `operator->` | `p->method()` 建模为指向 `operator->` 的 `FunctionCall`，base 通过 `getQualifier()` 获取 |
| `operator*` | `OverloadedPointerDereferenceExpr` 建模 `operator*`；不要用它表示 `operator->` |
| 成员调用 | C++ pack 没有通用 `MemberCall` 类；使用 `FunctionCall` + `getTarget()`/`getQualifier()` |
| 智能指针类型 | `PointerWrapper` 模型覆盖不足时回退到 `getType().getName().matches("%shared_ptr%")` 加函数/目录 scope；0 命中不能直接解释为无 shared_ptr sink |
| 模板实参 | `Parameter.getType().getName()` 通常只给外层名；需要模板实参时查对应 type API，但先用 name-based canary 验证覆盖 |
| canary 名称 | 优先 `base_name`/简单名称，不用过严 `api_qualified_name`；DB 可能解析到基类名 |

库签名检查示例：

```bash
rg -n '^class|predicate|getExpr|getQualifier|getTemplateArgument|getBase' \
  /opt/codeql/<version>/codeql/qlpacks/codeql/cpp-all/<pack-version>/semmle/code/cpp
```

## 查询开发流程

1. **确认 DB 与目标覆盖。** 按 `routing-principles.md` 选择 DB，按 `budget-rules.md` 做健康检查，并确认种子文件/符号可被最小查询召回。
2. **建立 qlpack。** 查询目录必须有依赖 `codeql/cpp-all` 的 `qlpack.yml`，先安装依赖。
3. **验证 API。** 阅读 `.qll` 或用 completion/definition 确认类型和谓词。
4. **先编译。** 优先使用 ql-mcp 的 `codeql_query_compile`；具体参数和直接 CLI 降级方式遵守 `ql-mcp-playbook.md`。
5. **先跑最小 canary。** 只验证目标类、函数、文件或 AST 形状存在，再加入 source/sink/guard 约束。
6. **从有界到完整。** 先 scope 到文件/函数和 `exists` 短路，再扩到全库 inventory 或 dataflow。
7. **同 DB 串行运行。** 遵守 IMB 锁；冷/长查询按 MCP playbook 后台运行并轮询结果。
8. **先看 BQRS 元数据，再解码。** 大结果写盘/分页，不依赖被截断的内联输出。
9. **归一化证据。** 用 `normalize_bqrs.py` 将 BQRS 转为 EvidenceRecord JSONL；不从列名猜证据等级或语义。
10. **记录查询边界。** 保存 DB 指纹、query、result set、result count、timeout、fallback 与 coverage limitation。

## 查询设计要求

### Inventory 与关系查询分开

- S1a inventory 只说明 AST/函数全集，不是告警。
- S1b 使用调用上下文、参数形状、qualifier 类型、目录 scope 与路径可达性压缩候选。
- 如果查询只做 inventory，在 claim 和报告中明确其局限；不要把结果标成漏洞。

### Mutator 与 getter 分开

破坏型操作（release/erase/clear/remove）与读取型操作（get/has/find/lookup）必须独立枚举。读/回调路径可能绕过写路径上的守卫，并成为最强变体路径。

### Source 与 sink 使用真实值节点

区分参数表达式、定义参数、访问表达式和调用返回值。`asDefiningArgument` 与 `asExpr` 选错会连接不同的值。先在种子上验证 source/sink node，再扩到 family。

### 缺失守卫不由宽泛 `not exists` 单独裁决

“单元中没调用某 guard 名”不等于“该单元应该有且没有有效 guard”。CodeQL 可辅助结构/控制流验证，但 Guard 维度的完整审计单元、failure-stop 和安全对照由 `rg-guide.md` 定义。

### 去重与 scope

- 模板/头文件可能按 TU 产生重复实体；先用 BQRS entity，再按 `(function, file, parameter/location)` 聚合。
- 第三方与测试噪声按 `sourceLocationPrefix`/路径范围过滤，但在报告中记录排除范围。
- 不把去重后的数量写回原始 `result_count`；同时保存原始与语义分类后的数量。

## 查询族履约

CodeQL 被能力计划选中后，按登记的问题完成对应查询族；一次 AST inventory 只关闭 inventory，不关闭关系能力。

1. 用 coverage canary 证明目标文件、符号和 AST 形状在 DB 中。
2. 对计划中的 Source 与 Sink 分别建立 inventory；种子列出的每个 effect family 都要单独处置，不能只枚举最容易匹配的调用形式。
3. 用 S1b 调用上下文、值形状、类型和 scope 压缩各 inventory，并完整处置结果。
4. 对 Path、Guard 或 AMP 覆盖问题运行与文字主张同构的关系查询：按需要使用 local flow、global dataflow/call graph、控制关系或 key-fix-point 关系。
5. 将关系结果交给源码和独立结构方法复核，并把新 caller、wrapper、family 与边界回灌前序查询。

如果 source 与 sink 都位于同一健康 build DB，且能力计划要求 source→sink 关系，就必须运行相应 local/global flow 查询；召回已经“足够多”不是跳过理由。如果端点跨 DB、DB 不覆盖或模型无法闭合，保存已证明的局部段和断点，将缺边交给 codebadger 与 `rg`/Read，并把能力标成 `fallback_answered` 或 `blocked`，不能用 inventory 冒充 L2/L3 路径证据。

Guard 控制和 AMP 关键修复点同理：出现 guard 名称、共同 callee 或相似调用形状不证明 guard 阻断 effect，也不证明所有成员必经修复点。关系查询不可行时，必须逐路径源码闭合并明确证据边界。

## 结果穷尽门

CodeQL 返回首个 sink、guard 或候选后不得停止。对每个用于发现、覆盖或安全判断的 result set：

1. 用 BQRS metadata 取得原始行数，保存完整 BQRS；内联输出截断时写盘并分页解码全部行。
2. 去重只能合并重复实体，不能丢弃尚未审计的语义位置；保留原始行数、去重后实体数和映射。
3. 为每个去重实体记录 disposition 与理由，并打开其完整相关文件/审计单元，扫描同文件兄弟路径。
4. 将新发现的类型、callee、wrapper、source/sink/guard family 和目录回灌查询，重复到完整一轮无新增项。
5. 仅当 `reviewed_count == enumerated_count`、disposition 合计闭合、`pending_count == 0`、没有 `blocked` 项，且语义复核确认达到固定点时关闭 result set。

结果过大时缩小为互斥且并集完整的目录/family 分区；不得抽样后宣称穷尽。超时、结果文件未完成或分页未读完时保持 `result_count: "unknown"` 或搜索未完成。

## 零结果诊断

CodeQL 返回 0 时按顺序诊断：

```text
0 rows
├─ 1. DB 覆盖：种子文件和最小符号是否在 DB？
│    ├─ 否 → 换 DB/工具，标 coverage_bounded
│    └─ 是 → 2
├─ 2. API/AST 建模：最小隔离查询能否命中？
│    ├─ regex 是否误用全匹配？
│    ├─ operator-> 是否误建模为 OverloadedPointerDereferenceExpr？
│    ├─ PointerWrapper/模板模型是否覆盖不足？
│    ├─ formula 是否被当成 select expression？
│    └─ API 修正后命中 → 3
└─ 3. 模式：调用点 vs 定义侧、类型是否过严、source/sink node 是否正确？
     ├─ 修正并重跑
     └─ 仍为 0 → 仅形成当前 DB/查询范围内的有界否定
```

要求：

- 使用 `SeedCoverageCheck.ql` 或等价最小查询验证覆盖。
- 使用 `DebugBare.ql` 或等价最小类/函数查询隔离 API 与 scope。
- 超时、MCP 失败、进程仍在运行或结果文件未完成时写 `result_count: "unknown"`，绝不写 0。
- 0 结果不能证明 Guard 维度不存在缺失，也不能证明仓库中无漏洞。

## 结果解释与证据记录

- CodeQL AST/类型事实通常是 L1；方法内关系通常是 L2；跨函数模型通常是 L3。等级由实际查询能力决定，不由工具名自动决定。
- no-build、缺 include、partial resolved-call 或不完整 source scope 必须标 `coverage_bounded: true`。
- 查询的文字 claim 必须与实际 where-clause 一致。
- 一个 sink 命中不能单独支持攻击者可达、缺失有效守卫或运行时效果。
- 大结果保留原始 BQRS 与 SHA-256；EvidenceRecord 引用真实 artifact，而不是复制一个手写 profile。

## 实测依据

- build DB 中 71,785 个 shared_ptr 形参仅 3,671 个被 `PointerWrapper` 识别，约 5%；匹配 `RSRenderProperty` 基类型的仅 4 个。
- 将 `property->Attach` 错建模为 `OverloadedPointerDereferenceExpr` 会漏掉种子的 `operator->`，只召回 `*node` 一类 `operator*`。
- 缺少 `.*` 的 `regexpMatch` 使 SinkEnum 只返回 24 个单词名函数，并漏掉全部 16 个 RSImageCache sink。
- no-build DB 中调用点侧 RSImageCache 查询返回 0，定义侧查询返回 25+ 方法。
- S1a 的 148,219 行 inventory 经语义分类压缩到 69 行，约 2,147×。
