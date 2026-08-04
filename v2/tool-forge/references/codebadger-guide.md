# codebadger (Joern/CPG) Guide

codebadger 提供 24 个 MCP 工具用于 C/C++ 的 Code Property Graph 分析。核心价值：**交互式代码探索**，擅长按 AST 结构反查（参数名、类型声明、调用关系），与 CodeQL（批量查询）和 grep（文本匹配）互补。

## 何时用 codebadger

- **Sink/Source 枚举**：按参数名反查所有方法（grep 做不到——只能文本匹配）
- **负向证据**：`cpg.call.name(".*Guard.*")` → 0 行 = 全 CPG 无守卫调用
- **同模式类枚举**：`cpg.typeDecl.name(".*Cache.*")` 一次返回全部候选
- **方法体即时回看**：`.code` 字段返回源码+行号，免 Read

## 何时不用 codebadger

- **跨文件/跨模块调用链**：单 CPG scope 有限，IPC stub 可能在 CPG 外——用 grep 补齐
- **污点分析（C++ IPC）**：内置 source/sink 是 C 模式（getenv/scanf → system/strcpy），不匹配 Parcel::ReadUint64 → unordered_map
- **全量变体收割**：codebadger 是交互式探索工具，不适合"写一条查询全库扫"的批量模式——用 CodeQL

## 核心工作流

```
1. get_backend_status → 检查后端负载
2. generate_cpg → 生成 CPG（snippet/local/github）
3. get_cpg_status → 轮询直到 status=ready（30-90s）
4. ★ cpg.file.name(".*target.*").name.l → 验证目标文件在 CPG（必做！）
5. run_cpgql_query → 查询（主要使用方式）
6. remove_cpg → 释放资源
```

## CPGQL 有效模式

| 目的 | 查询 | 备注 |
|------|------|------|
| **验证目标文件在 CPG** | `cpg.file.name(".*target.*").name.l` | **必做第一步**——c2cpg 可能整目录漏文件 |
| **枚举同模式类** | `cpg.typeDecl.name(".*Cache.*").name.l` | 变体发现入口 |
| **按参数名反查所有方法** | `cpg.method.parameter.name("uniqueId").method.fullName.l` | 最高效单查询——grep 做不到 |
| **负向证据（无守卫）** | `cpg.call.name(".*CallingPid.*").code.l` | 0 行 = 全 CPG 无守卫调用 |
| **按 callee 反查 caller** | `cpg.call.name("CacheMethod").method.fullName.l` | 替代坏掉的 get_call_graph |
| **取方法体源码** | `cpg.method.name("MethodName").l` | `.code` 字段，免 Read |
| **取方法参数** | `cpg.method.name(".*Cache.*").parameter.name.l` | 看键类型 |
| **CPG 规模体检** | `cpg.file.size` / `cpg.method.size` / `cpg.typeDecl.size` | 返回 `val res = "N"` 字符串 |

## c2cpg 覆盖率盲区（最大痛点）

c2cpg 不是确定性全量解析器——目录级入选有随机性。实测：

- 全模块 CPG（185 文件）可能整段缺失 `src/render/` 目录（0 文件）
- 缩 scope 到单目录才能补齐，但缩 scope 又丢了 IPC stub/proxy/pipeline agent
- **对变体狩猎的影响**：跨进程可达性判定无法在单一 CPG 内闭合，必须 grep 补齐外部 caller

**规则**：
1. 生成 CPG 后**必须** `cpg.file.name(".*target.*").name.l` 验证目标文件在 CPG
2. 如果目标文件不在——缩小 scope 重试，或换 grep
3. 跨 CPG 调用链用 grep 源码补齐，不要指望单一 CPG 闭合

## 已知问题与 workaround

| 问题 | 根因 | Workaround |
|------|------|-----------|
| `get_call_graph` 抛 SchemaViolationException | c2cpg 产生的 METHOD_REF 节点缺 REF 边 | 用 `cpg.call.name("X").method.fullName.l` 按 callee 反查 caller |
| `find_taint_flows(mode="auto")` 返回 0 sink | 内置 source/sink 是 C 模式 | 不用于 C++ IPC——用 grep + manual trace |
| `cpg.typeDecl.name("X").method.name.l` 返回空 | c2cpg 把类方法挂到 `<global>` 而非 typeDecl | 用 `cpg.method.fullName.startsWith("X.").l` 或 `cpg.method.name("MethodName").l` |
| `cpg.identifier.name("X").inMethod` 语法错 | `inMethod` 不是 Identifier 节点成员 | 用 `.method`（`.method.fullName.l`） |
| `get_call_graph(direction="in")` 验证错 | 要 `"incoming"/"outgoing"` 不是 `"in"/"out"` | 用完整方向名 |
| `find_taint_flows(source_pattern, sink_pattern)` 已废弃 | 要先 `find_taint_sources` 拿 node_id | 不用于 C++ IPC——跳过 |

## 与 CodeQL 的体感差异

| 维度 | CodeQL | codebadger |
|------|--------|------------|
| 范式 | 写 .ql 文件，全库扫 | 交互式 REPL，单句探索 |
| 跨文件 | ✅ 跨翻译单元闭合 | ❌ 单 CPG scope 有限 |
| 污点分析 | ✅ DataFlow/localTaint | ❌ 内置 C 模式，C++ IPC 不匹配 |
| 生成速度 | 分钟级 | 42s（单目录） |
| LLM 友好度 | 写 .ql 门槛高 | MCP 工具直接调，门槛低 |
| 适合阶段 | 定性后全量扫（收割） | 先探索再定性（侦察） |

**结论**：codebadger 适合变体狩猎的**发现阶段**（枚举同模式类、负向证据、参数签名检索很强），但**不适合独立完成判定阶段**（跨进程可达性、IPC stub 校验需 grep 补齐）。最佳实践：**codebadger 发现 + grep/CodeQL 确认**的混合流程。
