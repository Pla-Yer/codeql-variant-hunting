# CodeQL Guide

## 工具-维度适配

CodeQL 的强维度：**Sink**（按 mutator/getter 动词 + uint64 参数 + Instance() 三维交叉枚举）、**Source**（UnmarshallingPidPlusId/ReadUint64 调用全集）、**Path**（DataFlow/localTaint 跨函数路径）。

CodeQL 的盲维度：**Guard**（"case block 缺 guard"是结构性缺失查询，`not exists` 在 case-block 级语义模糊——"没有调用 IsValidCallingPid"不等于"应该有但没有"）。基线实验 Run 2 的 Q2 `FindIpcStubCacheCallMissingPidCheck` 返回 0 命中，根因是 cache mutator 调用不在 stub 内而在命令处理路径。**Guard 维度必须用 grep 逐 case 穷举。**

## 查询模板

### Sink 枚举：mutator（破坏性操作）

```ql
from FunctionCall fc, Function g, Parameter p, Class c
where
  fc.getTarget() = g and
  g.getName().matches("release|erase|clear|remove|discard|unregister|decrease|destroy|end|purge") and
  p = g.getParameter(0) and p.getType().getName() in ["uint64_t", "uint64", "NodeId"] and
  c = g.getDeclaringType() and exists(c.getMember("Instance")) and
  not exists(Function guard | guard.getEnclosingFunction() = fc.getEnclosingFunction() and
    guard.calls(IsValidCallingPid))
select c, g, fc.getLocation().getFile().getAbsolutePath(), fc.getLocation().getStartLine()
```

### Sink 枚举：getter（必须独立查询）

**基线教训：** Run 2 的 Q5 只匹配 mutator（release/erase/clear），不匹配 getter（Get/Has/Find/Lookup）。Run 3 通过 skill 指导检查 getter 路径，发现了 RSTypefaceCache 读路径——三次运行中唯一发现的可直接利用强变体。

```ql
from FunctionCall fc, Function g, Parameter p, Class c
where
  fc.getTarget() = g and
  g.getName().matches("get|has|find|lookup") and
  p = g.getParameter(0) and p.getType().getName() in ["uint64_t", "uint64", "NodeId"] and
  c = g.getDeclaringType() and exists(c.getMember("Instance"))
select c, g, fc.getLocation().getFile().getAbsolutePath(), fc.getLocation().getStartLine()
```

### Source 枚举

```ql
from FunctionCall fc, Function enclosing
where
  fc.getTarget().getName() in ["UnmarshallingPidPlusId", "UnmarshallingPidPlusIdNoChangeIfZero"] and
  enclosing = fc.getEnclosingFunction() and
  not exists(FunctionCall guard | guard.getEnclosingFunction() = enclosing and
    guard.getTarget().getName() in ["IsValidCallingPid", "ExtractPid", "GetCallingPid"])
select enclosing, fc.getLocation().getFile().getAbsolutePath(), fc.getLocation().getStartLine()
```

### 命令级 no-op 放大因子

```ql
// 找 IsCallingPidValid 基类默认实现是否 return true (no-op)
from Function f, Class c
where
  f.getName() = "IsCallingPidValid" and
  c = f.getDeclaringType() and
  exists(ReturnStmt r | r.getEnclosingFunction() = f and r.getExpr().toString().matches("true"))
select c, f, f.getLocation().getFile().getAbsolutePath(), f.getLocation().getStartLine()
```

## 能力探针

**基线教训（v1 RUN_RECORD §2.5）：** `probe_localtaint_seed.ql` 结构差（`matches("OnRemote%")` + 嵌套 exists）→ 误判 localTaint 不可用 → Q2/Q3 过早降级。真实 `q2-local-taint.ql` 14 秒跑通。**探针必须与真实 stage 查询同构。**

6 个能力探针（从 v1 迁移）：

| 探针 | 查什么 | 示例输出 |
|------|--------|---------|
| `probe_ast_identity` | AST 类型/字段身份可用 | pass |
| `probe_resolved_call_rate` | 调用目标解析率 | 0.9979 ok |
| `probe_switchcase_scope` | SwitchCase 范围查询可用 | 378 supported |
| `probe_local_taint_seed` | localTaint 在种子上可用 | timeout（假阴性风险） |
| `probe_local_flow` | localFlow 可用 | pass |
| `probe_irguards_dominance` | IRGuards/Dominance 可用 | timeout |

`capabilities.yaml` 绑定 DB 指纹——不可跨 DB 复用。一次失败只说明该 DB 不支持，不解释成 CodeQL 永久不支持。

## IMB 磁盘缓存互斥锁

**基线教训（v1 RUN_RECORD §2.3）：** 同一 DB 上不能并行运行 `codeql query run`——IMB 磁盘缓存互斥锁会报 fatal error。**所有 `codeql query run` 严格串行。**

## none-build DB 结论边界

C/C++ none 模式依赖推断编译单元、编译参数和 include path。自定义宏、外部依赖或生成代码较多时精度下降。

- `resolved_call_rate: partial` → 调用图结论标 `coverage_bounded: true`
- 0 结果只形成**有范围**否定结论："在此 DB 的抽取覆盖与调用解析范围内，未观察到 X"
- 宏密集/外部头缺失 → AST 可信但值流/控制结论降级或标 `unknown`

## 0 结果诊断

CodeQL 0 结果**不等于"没有漏洞"**。按顺序诊断：

1. **提取失败**（seed 不在 DB）→ `codeql bqrs info` 检查 DB 中是否有 seed 文件
2. **建模失败**（source/sink 节点选错）→ 检查 source node 语义（`asDefiningArgument` vs `asExpr`）
3. **调用解析不全**（resolved_call_rate partial）→ 标 coverage_bounded，不可作为全局否定
4. **真无结果** → 记录为"在当前 DB 覆盖范围内未观察到"

`result_count` 在超时/失败时记 `"unknown"`（不是 `0`）。0 混淆"无结果"与"未完成"。

## 查询开发流程

1. 用 MCP LSP 辅助查询开发（防止 API 错误）：
   - `codeql_lsp_document_symbols` — 查看库文件中有哪些类/谓词
   - `codeql_lsp_completion` — 补全方法名
   - `codeql_lsp_definition` — 跳转定义
2. `codeql_query_compile` 编译检查先行——API 错误不到达 DB 执行
3. `codeql_query_run` 运行查询（严格串行，IMB 锁）
4. `codeql_bqrs_decode` 或 `normalize_bqrs.py` 读结果
5. `sarif_diff_runs` 对比查询迭代

详见 `ql-mcp-playbook.md`。

## qlpack 管理

查询在 `hunts/<case-id>/queries/`，不在适配器里。需要 `qlpack.yml` 声明 `codeql/cpp-all` 依赖。裸 `.ql` 直接运行会 `import cpp` 失败。

## 查询预算

1. `codeql query compile --check-only` 先行
2. 数据流查询：先在测试 DB 上通过
3. 真实 DB：先 scope 到文件/函数，再开 flow
4. 同查询超时 → **不要原样重试**，改 scope 或方法
5. IRGuards 超时 → 按 budget-protocol 回退 line-proximity（但 max `static_candidate`）

## canary 注意

用 `base_name` 匹配，不用 `api_qualified_name`。真实 DB 解析到基类（如 `OHOS::Parcel` 非 `OHOS::MessageParcel`），精确匹配会失败。
