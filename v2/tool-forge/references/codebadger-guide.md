# codebadger (Joern/CPG) Guide

本文件只定义 codebadger 的当前 CPG 契约、查询工作流、有效 CPGQL 模式和已知 workaround。是否选择 codebadger 由 `routing-principles.md` 决定。

## 目录

- [当前覆盖契约](#当前覆盖契约)
- [Step 0 实况 probe](#step-0-实况-probe)
- [跨模块 CPG 编排](#跨模块-cpg-编排)
- [核心工作流](#核心工作流)
- [结果遍历契约](#结果遍历契约)
- [MCP 工具组](#mcp-工具组)
- [有效 CPGQL 模式](#有效-cpgql-模式)
- [已知限制与回退](#已知限制与回退)
- [缓存与配置变更](#缓存与配置变更)
- [配置验证实验](#配置验证实验)

## 当前覆盖契约

每个模块 CPG 必须使用以下配置：

1. `src/defaults.py`: `EXCLUSION_PATTERNS = []`；
2. `src/tools/core_tools.py`: 不自动把 `_autodetect_c_includes()` 的结果作为 c2cpg `--include`，只传调用者显式提供的 `include_paths`。

原因：只传模块源码根与 `include/` 两个自动发现目录，会把 c2cpg 的头文件搜索限制在这两个路径；引用其他目录头的文件解析失败并被静默丢弃。不传自动 `--include` 时，c2cpg 默认搜索该 source path 下的目录，恢复模块内覆盖。

当前配置的实测全项目覆盖实验基线：**3,390 文件 / 58,156 方法**；`src/render/`、IPC stub 与跨模块文件均在实验 CPG，`IsValidCallingPid` 跨模块调用可查询。该基线只证明配置能够恢复覆盖，不改变实际狩猎按相关源码模块分别生成 CPG 的规则。

即使达到该基线，每次狩猎仍要验证目标文件：

```scala
cpg.file.name(".*target.*").name.l
```

验证耗时约 0.05 秒。0 行时停止依赖该 CPG 的负向结论，先检查 CPG hash、配置和构建日志。

## Step 0 实况 probe

本 guide 必须在 capability plan 之前读取，即使最终决定不使用 codebadger。制定计划前执行真实探测：

1. 核对本次 session 的工具清单是否实际暴露 `get_backend_status`、`generate_cpg`、`get_cpg_status` 和 `run_cpgql_query`；文档中的工具名不证明当前可调用。
2. 调用 `get_backend_status`，保存完整响应，记录 backend 健康、`recommended_max_concurrent_builds`、`memory.utilization_pct` 与 `in_flight`。
3. 对已知可复用 CPG 调用 `get_cpg_status`；缓存存在只证明可加载，不证明当前 target 文件被覆盖。
4. 根据真实响应登记 `available`、`limited` 或 `unavailable`、实际可用能力和限制，并保存 hashed probe artifact。
5. routing 决定 `use` 后，立即按相关模块并行 `generate_cpg`；每个 CPG ready 后再运行 target-file probe。把逐模块覆盖结果更新到 search/coverage artifact，不能沿用 backend probe 代替。

backend 成功、CPG ready 或 canary 命中都不关闭 Path/Boundary capability；它们只证明后续 CPGQL 工作具备执行条件。若触发 codebadger 但 probe 失败，decision 必须是 `unavailable`，并记录结构关系 fallback 与限制，不能改写为 `not_applicable`。

## 跨模块 CPG 编排

相关文件跨越多个源码模块时，必须为每个模块分别生成 CPG；需要多个 CPG 不是跳过 codebadger 的理由。

1. 先调用 `get_backend_status`，读取 `recommended_max_concurrent_builds`、`memory.utilization_pct` 与 `in_flight`。
2. 为每个相关模块建立独立 `source_path`、CPG hash 与目标文件清单。
3. 在后端建议并发上限内并行调用 `generate_cpg`；超过上限的模块排队，不以串行等待阻塞 `rg`/Read 或 CodeQL 工作。
4. 每个 CPG ready 后分别验证其目标文件，再分别运行查询。查询结果、覆盖和 0 行结论都只对该 CPG 有效。
5. 在 review ledger 中按模块保存结果，再在源码位置层合并审计。跨模块 caller/callee 边通过各模块查询结果交接，并用 `rg`/Read 或 CodeQL 闭合；不得声称任一模块 CPG 单独证明了跨模块完整路径。

并行生成只适用于彼此独立的模块 CPG 构建；单个 CPG 内的查询仍遵守后端状态与工具约束。

## 核心工作流

```text
1. get_backend_status
   → 检查 recommended_max_concurrent_builds、memory.utilization_pct、in_flight
2. 为每个相关模块调用 generate_cpg(source_path=..., include_paths=...)
   → 在后端建议容量内并行；同 source hash 的磁盘 CPG 可复用
3. 对每个模块调用 get_cpg_status
   → 分别轮询到 ready，不等待其他模块完成才开始已就绪模块的工作
4. 对每个 CPG 调用 run_cpgql_query("cpg.file.name(...).name.l")
   → 分别验证本次目标文件
5. 对每个 CPG 调用 run_cpgql_query(...)
   → 交互式枚举、反查、源码回看，保存模块归属
6. 合并模块结果，用 `rg`/Read 或 CodeQL 验证跨模块关系与边界
```

不要在 CPG 未 ready 或目标文件未验证时，把 0 行当成负向证据。

## 结果遍历契约

codebadger 的首个结构命中不是停止条件。对每个参与发现或覆盖判断的查询：

1. 保存完整返回集合；若工具截断或限制行数，按文件、方法或类型分区查询，确保分区并集覆盖原 scope。
2. 逐项处置全部结果，并查看每个命中方法的完整代码及命中文件中的相关兄弟单元。
3. 把新发现的参数名、类型、callee/caller、wrapper 和 family 回灌 CPGQL、CodeQL 与 `rg`。
4. 重复到完整一轮无新增项；只有 review ledger 计数闭合、`pending_count == 0`、没有 `blocked` 项，且语义复核确认没有遗漏相关 CPG 结果或源码单元时才能结束。

不能完成遍历时记录 `blocked`、CPG 覆盖和未审范围，不得把已查看的部分当成完整 CPG 结论。

## MCP 工具组

codebadger 服务按以下功能组暴露工具；确切清单以当前连接器的 `tools/list` 为准。按问题选择，不要机械运行全部检测器：

| 组 | 工具 | 使用边界 |
|---|---|---|
| CPG 生命周期 | `get_backend_status`, `generate_cpg`, `get_cpg_status`, `remove_cpg` | 构建、复用和资源管理 |
| 通用漏洞检测 | `find_stack_overflow`, `find_heap_overflow`, `find_use_after_free`, `find_double_free`, `find_null_pointer_deref`, `find_integer_overflow`, `find_format_string_vulns`, `find_command_injection_sinks`, `find_toctou`, `find_uninitialized_reads` | 仅当种子语义与内置 detector 一致；`find_stack_overflow` 与 `find_use_after_free` 已做功能实测，其余已验证 schema |
| 内置 taint | `find_taint_sources`, `find_taint_sinks`, `find_taint_flows` | 默认 source/sink 不适合 C++ IPC Parcel 模式，见限制表 |
| 导航/关系 | `get_call_graph`, `get_cfg`, `get_program_slice`, `get_variable_flow`, `get_type_definition`, `list_methods`, `list_calls`, `list_parameters` | 优先用于交互式探索；`get_call_graph` 对 c2cpg 有已知 REF 边问题 |
| 原始查询 | `run_cpgql_query`, `get_cpgql_syntax_help` | FORGE 变体狩猎的主要 codebadger 入口 |

全项目构建实测约 5 分钟；复用约 30–60 秒。内置 `find_taint_flows` auto 模式可能需要 5–10 分钟，但 C++ IPC 模式下应先判断 source/sink 是否适配，避免无效等待。

## 有效 CPGQL 模式

| 目的 | 查询 | 说明 |
|---|---|---|
| 验证目标文件 | `cpg.file.name(".*target.*").name.l` | 每个目标必做 |
| 规模体检 | `cpg.file.size` / `cpg.method.size` / `cpg.typeDecl.size` | 返回 `val res = "N"` |
| 枚举同模式类型 | `cpg.typeDecl.name(".*Cache.*").name.l` | 发现未知 family |
| 参数名反查方法 | `cpg.method.parameter.name("uniqueId").method.fullName.l` | 跨别名/格式的高价值入口 |
| 已知 guard 的全 CPG 调用 | `cpg.call.name(".*CallingPid.*").code.l` | 在覆盖已验证时，0 行可作“该 CPG 未观察到调用”的有界负向信号 |
| 按 callee 反查 caller | `cpg.call.name("CacheMethod").method.fullName.l` | `get_call_graph` 的替代 |
| 取方法体 | `cpg.method.name("MethodName").l` | `.code` 含源码与行号 |
| 取参数 | `cpg.method.name(".*Cache.*").parameter.name.l` | 用于 S1b 分类 |
| 类方法 fallback | `cpg.method.fullName.startsWith("X.").l` | typeDecl 未挂载方法时使用 |
| identifier 所在方法 | `cpg.identifier.name("X").method.fullName.l` | `Identifier` 没有 `inMethod` |

codebadger 的强项是交互式结构探索：参数名反查、同模式类枚举、callee→caller 反查和即时源码回看。全库可复现收割交给 CodeQL；完整 guard 审计交给 `rg-guide.md`。

## 已知限制与回退

| 限制 | 原因 | 回退 |
|---|---|---|
| `get_call_graph` 抛 `SchemaViolationException` | c2cpg 的 `METHOD_REF` 缺 `REF` 边 | `cpg.call.name("X").method.fullName.l` 逐层反查 caller |
| 内置 `find_taint_flows(mode="auto")` 对 C++ IPC 返回 0 sink | 内置 source/sink 偏 C 模式（getenv/scanf→system/strcpy） | 不用于 Parcel→container；用 build CodeQL 或 `rg`/Read trace |
| `cpg.typeDecl.name("X").method.name.l` 为空 | 类方法可能挂到 `<global>` | `cpg.method.fullName.startsWith("X.").l` 或按 method name |
| `Identifier.inMethod` 语法错误 | 节点无该成员 | 使用 `.method.fullName.l` |
| `get_call_graph(direction="in")` 参数错误 | 只接受完整枚举值 | 使用 `incoming` / `outgoing`；若仍触发 REF 问题，改 CPGQL |
| 旧式 `find_taint_flows(source_pattern, sink_pattern)` | 接口已废弃 | 先取 node id；C++ IPC 仍优先其他工具 |

codebadger 的 0 行只描述当前 CPG 和当前查询。负向信号必须带目标文件验证、CPG 规模/hash 与查询文本，不能升级成仓库全局否定。

## 缓存与配置变更

`generate_cpg` 按 source path 内容 hash 复用磁盘 CPG，但该 hash 不区分 codebadger 配置。首次构建后，后续 session 通常只需 30–60 秒从磁盘加载。24 小时空闲释放 Joern 进程内存，不删除 CPG 文件（`CPG_GC_DELETE_COLD=False`）。

修改 include/exclusion 配置后必须显式重建：

```python
remove_cpg(codebase_hash, delete_files=True)
generate_cpg(source_path=...)
```

不要为了释放进程内存删除仍需复用的磁盘 CPG。

## 配置验证实验

以下数据原样保留为当前配置的覆盖实验依据，不是允许实际狩猎改用单一跨模块 CPG 的行为选项：

| 指标 | 受限自动 `--include` 配置 | 当前配置 | 结果 |
|---|---:|---:|---|
| 全项目文件 | 503 | **3,390** | 6.7× |
| 全项目方法 | 4,733 | **58,156** | 12.3× |
| `rs_image_cache.cpp` | 缺失 | **存在** | 可查询 |
| IPC stub（跨模块） | 0 | **7+7** | 覆盖恢复 |
| `IsValidCallingPid` 调用者 | 0 | **18** | 跨模块查询有效 |
| `uniqueId` 方法 | 0 | **90** | 参数反查有效 |
| 构建时间 | 约 90 秒 | **约 332 秒** | build once, query many |
| 7 组查询延迟 | 0.03–0.10 秒 | **0.03–0.10 秒** | CPG 规模增大未增加延迟 |

查询延迟主要由 HTTP 往返决定，而不是图规模。覆盖不足时的关键失败不是“查询慢”，而是目标文件缺失导致关键查询错误返回 0；当前配置修复了该问题。
