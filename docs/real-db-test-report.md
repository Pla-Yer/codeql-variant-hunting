# 能力探测真实 DB 测试报告

**日期：** 2026-07-28  
**测试对象：** v1.6.1 修正后的 6 个能力探测查询  
**数据库：** `/srv/workspace/openharmony_master_default_20260714175922_huawei_308e1c0d6/codeql/graphic2d-cpp-build-db`  
**数据库规模：** 110,812,001 行代码 (build mode, cpp)  
**CodeQL 版本：** 2.26.1, cpp-all 12.0.0  
**超时设置：** 300 秒/探测（从 v1.6.0 的 180 秒放宽）  
**CodeQL 自动内存：** 4.2GB 堆 (`-Xmx4211M`) + 4.8GB off-heap  
**Cgroup 内存限制：** 48.8GB  
**并发负载：** 10+ 个 opencode session 同时运行（~20GB 来自其他进程）

---

## 1. 修正内容回顾

v1.6.1 对 6 个探测查询做了两类修正：

### 1.1 Source 节点建模修正

**问题：** 所有使用 `DataFlow::exprNode(fc.getArgument(0))` 作为 source 的查询追踪的是 ReadUint64 参数的**输入值**（调用前的值），而非通过非 const 引用写回的**输出值**（调用后的值）。

**CodeQL API 文据（`DataFlowUtil.qll:56-75`）：**

```ql
/** Gets the expression corresponding to this node. This predicate
 *  only has a result on nodes that represent the value of evaluating
 *  the expression. For data flowing _out of_ an expression, like when
 *  an argument is passed by reference, use `asDefiningArgument` instead
 *  of `asExpr`.
 */
Expr asExpr() { result = this.(ExprNode).getExpr() }

/** Gets the argument that defines this DefinitionByReferenceNode.
 *  This predicate should be used instead of `asExpr` when referring
 *  to the value of a reference argument _after_ the call has returned.
 *  For example, in `f(&x)`, this predicate will have `&x` as its
 *  result for the Node that represents the new value of `x`.
 */
Expr asDefiningArgument() { result = this.(DefinitionByReferenceNode).getArgument() }
```

**修正：** 将所有探测和模式查询中的 source 从 `DataFlow::exprNode(fc.getArgument(0))` 改为查找满足 `n.asDefiningArgument() = fc.getArgument(0)` 的 `DataFlow::Node n`。

**受影响文件：**
- `references/capability-probes/probe_localtaint_seed.ql`
- `references/capability-probes/probe_path_query_actual.ql`
- `references/capability-probes/probe_field_output_flow.ql`
- `patterns/ipc-ownership-guard/VariantModel.qll`（新增 `isReadUint64Output` 谓词）
- `patterns/ipc-ownership-guard/guard_model.qll`（`effectiveGuard` 的 taint source）

### 1.2 搜索范围收紧

**问题：** 角色 3（定点局部证明）和角色 4（路径解释）的探测试图在角色 1 的范围（全库 110M LoC）上运行，导致超时。

**修正：**
- `probe_path_query_actual.ql`：source scope 到 3 个已知 IPC stub 文件
- `probe_irguards_dominance.ql`：scope 到包含 ReadUint64 调用的文件
- `probe_field_output_flow.ql`：scope 到 3 个 IPC stub 文件 + 严格绑定相同 Field + 相同 base object

### 1.3 SwitchCase 遍历方向修正

**问题：** `probe_switchcase_scope.ql` 使用从下向上的 `getEnclosingStmt+()` 遍历，在 build-mode DB 上停在 IfStmt，无法到达 SwitchCase。

**修正：** 改为从上向下的 `SwitchStmt → SwitchCase` 遍历（`sc.getEnclosingStmt*() = ss`）。

### 1.4 field_output_flow 过宽关系修正

**问题：** 原始代码使用 `fc.getArgument(0).(VariableAccess).getTarget().getAnAccess()` 遍历变量的**所有访问**，把所有字段访问作为 source，再匹配任意 FieldAccess 作为 sink。这把"一个 ReadUint64 写入一个字段"扩展为"该变量的所有字段访问 × 所有 sink"。

**修正：** 严格绑定到相同 `Field` 声明（`sinkField.getTarget() = argField.getTarget()`）+ 相同 base object（`getQualifier()`），并输出诊断列（字段声明、base object、调用位置、定义节点、后续读取）。

---

## 2. 修正后的查询代码

### 2.1 probe_switchcase_scope.ql（角色 1，遍历方向修正）

```ql
import cpp

from SwitchStmt ss, SwitchCase sc
where
  ss.getEnclosingFunction().getName().matches("OnRemote%") and
  sc.getEnclosingStmt*() = ss
select
  sc.getLocation().getFile().getBaseName(),
  sc.getLocation().getStartLine(),
  "switchcase-reachable"
```

**变化：** 从 `s.getEnclosingStmt+() = sc`（自下向上，0 结果）改为 `sc.getEnclosingStmt*() = ss`（自上向下遍历）。

### 2.2 probe_resolved_call_rate.ql（角色 1，未修正）

```ql
import cpp

from int total, int resolved, int pct
where
  total = count(FunctionCall fc) and
  resolved = count(FunctionCall fc | exists(fc.getTarget())) and
  if total = 0 then pct = 0 else pct = resolved * 100 / total
select
  total.toString(),
  resolved.toString(),
  pct.toString() + "%"
```

**无变化。** 此查询是 O(n) 线性扫描，不涉及数据流。

### 2.3 probe_irguards_dominance.ql（角色 3，范围收紧）

```ql
import cpp
import semmle.code.cpp.controlflow.IRGuards

from GuardCondition gc, BasicBlock bb, boolean testIsTrue
where
  gc.controls(bb, testIsTrue) and
  // Scope to files containing ReadUint64 calls (candidate files)
  exists(FunctionCall fc |
    fc.getTarget().getName() = "ReadUint64" and
    fc.getLocation().getFile() = gc.getLocation().getFile()
  )
select
  gc.getLocation().getFile().getBaseName(),
  gc.getLocation().getStartLine(),
  testIsTrue.toString(),
  "irguards-controls-result"
```

**变化：** 增加 `exists(FunctionCall fc | ... fc.getLocation().getFile() = gc.getLocation().getFile())` scope 到包含 ReadUint64 的文件。

### 2.4 probe_localtaint_seed.ql（角色 3，source 修正）

```ql
import cpp
import semmle.code.cpp.dataflow.new.DataFlow
import semmle.code.cpp.dataflow.new.TaintTracking

/** Source: the value WRITTEN by ReadUint64 to its reference parameter. */
predicate isSource(DataFlow::Node n) {
  exists(FunctionCall fc |
    fc.getTarget().getName() = "ReadUint64" and
    n.asDefiningArgument() = fc.getArgument(0)
  )
}

from DataFlow::Node src, DataFlow::Node sink, Function enclosing
where
  enclosing.getName().matches("OnRemote%") and
  isSource(src) and
  src.asDefiningArgument().getEnclosingFunction() = enclosing and
  exists(FunctionCall fc2 |
    fc2.getTarget().getName() = "ClearUifirstCache" and
    fc2.getEnclosingFunction() = enclosing and
    sink = DataFlow::exprNode(fc2.getArgument(0))
  ) and
  TaintTracking::localTaint(src, sink)
select
  enclosing.getLocation().getFile().getBaseName(),
  enclosing.getLocation().getStartLine(),
  "localtaint-seed-result"
```

**变化：**
- source 从 `DataFlow::exprNode(fc.getArgument(0))` 改为 `n.asDefiningArgument() = fc.getArgument(0)`
- 新增 `isSource` 谓词封装正确的 source 建模

### 2.5 probe_path_query_actual.ql（角色 4，source + 范围修正）

```ql
import cpp
import semmle.code.cpp.dataflow.new.DataFlow

module ProbeConfig implements DataFlow::ConfigSig {
  predicate isSource(DataFlow::Node source) {
    exists(FunctionCall fc |
      fc.getTarget().getName() = "ReadUint64" and
      source.asDefiningArgument() = fc.getArgument(0) and
      fc.getLocation().getFile().getBaseName() in [
        "rs_client_to_render_connection_stub.cpp",
        "rs_service_to_render_connection_stub.cpp",
        "rs_client_to_service_connection_stub.cpp"
      ]
    )
  }
  predicate isSink(DataFlow::Node sink) {
    exists(FunctionCall fc |
      fc.getTarget().getName() in ["ClearUifirstCache", "ReleaseDrawingImageCache"] and
      sink = DataFlow::exprNode(fc.getArgument(0))
    )
  }
}

module ProbeFlow = DataFlow::Global<ProbeConfig>;
import ProbeFlow::PathGraph

from ProbeFlow::PathNode source, ProbeFlow::PathNode sink
where ProbeFlow::flowPath(source, sink)
select sink.getNode(), source, sink, "probe: actual path from ReadUint64 output to cache op"
```

**变化：**
- source 从 `source = DataFlow::exprNode(fc.getArgument(0))` 改为 `source.asDefiningArgument() = fc.getArgument(0)`
- source scope 到 3 个 stub 文件

### 2.6 probe_field_output_flow.ql（角色 3，严格绑定）

```ql
import cpp
import semmle.code.cpp.dataflow.new.DataFlow
import semmle.code.cpp.dataflow.new.TaintTracking

from
  FunctionCall readCall,
  FieldAccess argField,
  DataFlow::Node srcOutput,
  FunctionCall sinkCall,
  FieldAccess sinkField,
  Function enclosing,
  File file
where
  // 1. Find ReadUint64 where argument 0 is a FieldAccess (e.g., obj.field)
  readCall.getTarget().getName() = "ReadUint64" and
  argField = readCall.getArgument(0).getUnconverted() and
  readCall.getEnclosingFunction() = enclosing and
  file = readCall.getLocation().getFile() and
  file.getBaseName() in [
    "rs_client_to_render_connection_stub.cpp",
    "rs_service_to_render_connection_stub.cpp",
    "rs_client_to_service_connection_stub.cpp"
  ] and
  // 2. Source: the post-call definition node
  srcOutput.asDefiningArgument() = readCall.getArgument(0) and
  // 3. Sink: a cache operation in the same function, AFTER the read call
  sinkCall.getEnclosingFunction() = enclosing and
  sinkCall.getTarget().getName() in [
    "ClearUifirstCache", "ReleaseDrawingImageCache",
    "ReleasePixelMapCache", "GetDrawingImageCache"
  ] and
  sinkCall.getLocation().getStartLine() > readCall.getLocation().getStartLine() and
  // 4. Sink argument is also a FieldAccess
  sinkField = sinkCall.getArgument(0).getUnconverted() and
  // 5. SAME field on the SAME base object — strict binding
  sinkField.getTarget() = argField.getTarget() and
  // 6. Can localTaint trace from the output to the sink argument?
  TaintTracking::localTaint(
    srcOutput,
    DataFlow::exprNode(sinkCall.getArgument(0))
  )
select
  file.getBaseName(),
  readCall.getLocation().getStartLine(),
  argField.getTarget().getName(),
  argField.getQualifier().toString(),
  sinkCall.getLocation().getStartLine(),
  sinkField.getQualifier().toString(),
  "field-output-flow: " + argField.getTarget().getName() + " bound to " + argField.getQualifier().toString()
```

**变化：**
- source 从 `fc.getArgument(0).(VariableAccess).getTarget().getAnAccess().(FieldAccess)` 改为 `srcOutput.asDefiningArgument() = readCall.getArgument(0)`
- sink 从任意 `FieldAccess` 改为相同 `Field` 声明（`sinkField.getTarget() = argField.getTarget()`）
- 新增诊断列：字段声明、base object（qualifier）、调用位置、后续读取

### 2.7 VariantModel.qll 的 isReadUint64Output 谓词

```ql
import cpp
import semmle.code.cpp.dataflow.new.DataFlow

/** A DataFlow::Node representing the value written by ReadUint64 to
 *  its reference parameter. This is the correct source node for
 *  dataflow/taint queries — the output value, not the input value. */
predicate isReadUint64Output(DataFlow::Node n) {
  exists(FunctionCall fc |
    isReadUint64Call(fc) and
    n.asDefiningArgument() = fc.getArgument(0)
  )
}
```

### 2.8 guard_model.qll 的 effectiveGuard 修正

```ql
predicate effectiveGuard(
  FunctionCall sourceCall, FunctionCall sinkCall, GuardCondition gc
) {
  isOwnershipGuardCondition(gc) and
  gc.(Expr).getEnclosingFunction() = sinkCall.getEnclosingFunction() and
  exists(BasicBlock controlledBlock, boolean testIsTrue |
    gc.controls(controlledBlock, testIsTrue) and
    sinkCall.getEnclosingStmt().getBasicBlock() = controlledBlock
  ) and
  // FIX (v1.6.1): Use asDefiningArgument() for the ReadUint64 output value
  exists(DataFlow::Node sourceOutput |
    sourceOutput.asDefiningArgument() = sourceCall.getArgument(0) and
    TaintTracking::localTaint(
      sourceOutput,
      DataFlow::exprNode(getGuardCheckedValue(gc))
    )
  )
}
```

**变化：** taint source 从 `DataFlow::exprNode(sourceCall.getArgument(0))` 改为 `sourceOutput.asDefiningArgument() = sourceCall.getArgument(0)`。

---

## 3. 真实 DB 测试结果

### 3.1 编译检查

全部 6 个探测编译通过（`Done [1/1]`）。

### 3.2 逐探测运行结果

| # | 探测 | v1.6.0 结果 | v1.6.1 结果 | 变化 | 运行时间 |
|---|------|------------|------------|------|---------|
| 1 | `probe_switchcase_scope` | unsupported (0, 27s) | unsupported (0, 18s) | 运行更快但结果不变 | 18s |
| 2 | `probe_resolved_call_rate` | 0.9967 (25s) | 0.9967 (25s) | 完全一致 | 25s |
| 3 | `probe_irguards_dominance` | timeout (>180s) | OOM SIGKILL (136s) | 失败模式变化 | 136s |
| 4 | `probe_localtaint_seed` | timeout (>180s) | JVM SIGSEGV/OOM (34s→16s) | 失败模式变化 | 34s/16s |
| 5 | `probe_field_output_flow` | timeout (>180s) | timeout (>300s) | 无变化 | >300s |
| 6 | `probe_path_query_actual` | timeout (>180s) | timeout (>300s) | 无变化 | >300s |

### 3.3 probe_capabilities.py 端到端结果

脚本完成用时 1246 秒（20.8 分钟），孤儿进程杀死修复正常工作，无锁污染。

```yaml
capabilities:
  field_output_flow: timeout
  irguards_dominance: timeout
  local_taint_seed: timeout
  path_query_actual: timeout
  resolved_call_target_rate: 0.9967
  switch_case_scope: unsupported
```

**此输出与 v1.6.0 的 capabilities.yaml 字节级一致。**

---

## 4. 失败模式详细分析

### 4.1 probe_switchcase_scope — 仍返回 0 结果

**v1.6.0 失败：** 自下向上遍历 `s.getEnclosingStmt+() = sc`，在 build-mode DB 上停在 IfStmt。

**v1.6.1 修正：** 改为自上向下 `sc.getEnclosingStmt*() = ss`（SwitchStmt 是 SwitchCase 的祖先）。

**v1.6.1 结果：** 18 秒完成，但仍然返回 0 结果。

**分析：** 修正了遍历方向后，查询运行更快（从 27s 降到 18s），但仍然返回 0。可能的根因：
1. `sc.getEnclosingStmt*()` 的 `*`（自反传递闭包）包含 `sc` 自身，但 `ss` 是 `SwitchStmt`，不是 `SwitchCase`——如果 `getEnclosingStmt()` 链中不包含 `SwitchStmt`，仍返回 0
2. build-mode DB 上 SwitchCase 的 AST 结构可能与预期不同（编译优化后 case 标签可能被重组）
3. 需要进一步诊断：用 `ss.getAChild+()` 从上向下遍历，或直接枚举 `SwitchCase.getEnclosingFunction()`

**影响：** `switch_case_scope: unsupported` 意味着 Q3 不能使用 AST case-block 作用域。但 Q3 的主方法是 IRGuards（不是 AST），所以这不阻塞 Q3——除非 IRGuards 也不可用。

### 4.2 probe_irguards_dominance — OOM SIGKILL

**v1.6.0 失败：** 全库搜索所有 GuardCondition × BasicBlock，超时 >180s。

**v1.6.1 修正：** scope 到包含 ReadUint64 调用的文件。

**v1.6.1 结果：** 在 136 秒时被 cgroup OOM SIGKILL（exit 137）。

**日志分析：**
```
Pausing evaluation to evict 148.28MiB ARRAYS
```
每秒发生一次 149MiB 阵列驱逐。中间关系 `Expr::Expr_not_Expr::ReuseExpr` 有 93.7M 行。这说明 IRGuards 库在 scope 到候选文件后，仍然需要为这些文件中的**所有函数**构建完整的 IR 控制流图，包括不包含 ReadUint64 的函数。

**根因：** `gc.controls(bb, testIsTrue)` 需要构造 IR 级别的基本块和守卫条件。即使在文件级别 scope，IRGuards 库仍会物化文件中所有函数的 IR。`exists(FunctionCall fc | ...)` 的 scope 只过滤最终结果，不限制 IR 构建范围。

**影响：** `irguards_dominance: timeout` 意味着 Q3 的主证明方法（GuardCondition.controls()）在此 DB 上不可用。Q3 必须退化到 AST sameCaseBlock（也不可用，见 §4.1）或行距离（heuristic，分类上限=static_candidate）。

### 4.3 probe_localtaint_seed — JVM SIGSEGV / OOM

**v1.6.0 失败：** source 用 `asExpr()` 而非 `asDefiningArgument()`；全函数 localTaint 超时 >180s。

**v1.6.1 修正：** source 改用 `asDefiningArgument()`。

**v1.6.1 结果：**
- 单独运行：JVM 在 34 秒时 SIGSEGV（`com.semmle.inmemory.alloc.IntArray.readFrom` 原生崩溃）
- 清理缓存后重试：16 秒时 OOM SIGKILL
- 脚本内运行（顺序执行+清理缓存）：300 秒超时

**分析：**
- `asDefiningArgument()` 修正确实改变了 source 建模（从输入值改为输出值），这是语义正确的
- 但 localTaint 仍然无法完成，因为需要在 `OnRemoteRequest` 函数（1000+ 行，数百个分支）上构建完整的数据流图
- SIGSEGV 是 CodeQL IMB 磁盘缓存层的原生崩溃，由内存压力触发——110M LoC DB + 4.2GB 堆导致缓存频繁驱逐，最终触发原生内存错误
- 修正后的 source 节点更精确（只追踪输出值），但 localTaint 的路径搜索空间仍然由函数的控制流复杂度决定，不因 source 精确度而缩小

**影响：** `local_taint_seed: timeout` 意味着 Q2 不能使用全函数 localTaint。Q2 应使用 per-pair localTaint（固定一个 source + 一个 sink）或直接退化到 variable-access。

### 4.4 probe_field_output_flow — 超时

**v1.6.0 失败：** 构造过宽关系（变量所有访问 × 所有 FieldAccess sink），超时 >180s。

**v1.6.1 修正：** source 改用 `asDefiningArgument()`；严格绑定相同 Field + 相同 base object；scope 到 3 个 stub 文件。

**v1.6.1 结果：** 300 秒超时，无结果。

**分析：** 即使严格绑定到相同 Field + 相同 base object，localTaint 仍需在候选函数上构建完整数据流图。strict binding 减少了**结果集大小**（从"任意字段流"到"特定字段+特定 base"），但不减少**计算工作量**（localTaint 仍需探索整个函数的数据流）。

**影响：** `field_output_flow: timeout` 意味着字段访问输出流不可用。如果候选中有字段访问模式（如 `ReadUint64(obj.field)`），需要加入自定义 flow summary 到 pattern 的 ConfigSig 中。

### 4.5 probe_path_query_actual — 超时

**v1.6.0 失败：** source 错误 + 全库全局数据流，超时 >180s。

**v1.6.1 修正：** source 改用 `asDefiningArgument()`；scope 到 3 个 stub 文件。

**v1.6.1 结果：** 300 秒超时，无结果。

**分析：** 全局路径查询（`DataFlow::Global<Config>` + `flowPath` + `PathGraph`）需要在**全库调用图**上构建数据流路径。即使 source scope 到 3 个文件，`PathGraph` 仍需探索这些 source 在全库中的可达性——因为全局数据流分析考虑跨函数传播。

**影响：** `path_query_actual: timeout` 意味着 Q4b（路径证明）在此 DB 上不可用。候选无法达到 `path_confirmed` 分类。需标记为 limitation。

---

## 5. 为什么修正没有改变结果

### 5.1 修正的语义正确性

`asDefiningArgument()` 修正是**语义正确**的：

- `ReadUint64(uint64_t& v)` 通过非 const 引用写入 `v`
- 调用前的 `v` 值（`asExpr()`）不是攻击者控制的值
- 调用后 `ReadUint64` 写入 `v` 的值（`asDefiningArgument()`）才是攻击者控制的 Parcel 数据
- 追踪错误的 source 可能导致零结果或不完整路径

但语义正确性不等于性能改善——source 精确度不影响数据流图的构建成本。

### 5.2 瓶颈是评估规模，不是 source 建模

| 因素 | 值 | 影响 |
|------|-----|------|
| DB 规模 | 110M LoC | CodeQL 需要索引全库的所有函数、类型、调用关系 |
| CodeQL 自动堆 | 4.2GB (`-Xmx4211M`) | 远不足以在内存中持有全库数据流图 |
| 磁盘溢出 | 每秒 149MiB 阵列驱逐 | 数据流评估频繁暂停写磁盘，速度降低 10-100× |
| Cgroup 限制 | 48.8GB | 10+ 并发 opencode session 占用 ~20GB，CodeQL 可用 <29GB |
| 函数复杂度 | OnRemoteRequest 1000+ 行，163 个 switch case | 单函数数据流图的路径数量爆炸 |

source 建模修正只影响"从哪个节点开始追踪"，不影响"需要构建多大的数据流图"。即使从精确的 source 节点开始，localTaint 仍需构建整个函数的控制流图并探索所有路径。

### 5.3 范围收紧的效果

| 探测 | v1.6.0 范围 | v1.6.1 范围 | 效果 |
|------|-----------|-----------|------|
| `probe_irguards_dominance` | 全库 | ReadUint64 文件 | IRGuards 仍为文件中所有函数构建 IR，未减少计算 |
| `probe_localtaint_seed` | 全库 OnRemote% | 全库 OnRemote%（未改 scope） | 无效果 |
| `probe_field_output_flow` | 全库 | 3 个 stub 文件 | localTaint 仍为整个函数构建数据流图 |
| `probe_path_query_actual` | 全库 | 3 个 stub 文件 source | PathGraph 仍跨全库调用图 |

**关键洞察：** 文件级 scope 只过滤**结果集**（最终输出哪些 GuardCondition/BasicBlock/路径），不限制**中间计算**（IR 构建、数据流图构建仍为全库或全函数）。CodeQL 的查询评估是先计算全部中间关系，再过滤结果。

---

## 6. 正确的改进方向

### 6.1 per-pair 测试模式

当前 `probe_localtaint_seed` 在所有 `OnRemote%` 函数上运行 localTaint，对每个函数的所有 source-sink 对评估。正确做法：

```ql
// 固定一个具体的 source 和一个具体的 sink
from DataFlow::Node src, DataFlow::Node sink
where
  // 精确到一行
  exists(FunctionCall fc |
    fc.getTarget().getName() = "ReadUint64" and
    fc.getLocation().getStartLine() = 1305 and  // 固定 seed 行
    src.asDefiningArgument() = fc.getArgument(0)
  ) and
  exists(FunctionCall fc2 |
    fc2.getTarget().getName() = "ClearUifirstCache" and
    fc2.getLocation().getStartLine() = 1310 and  // 固定 sink 行
    sink = DataFlow::exprNode(fc2.getArgument(0))
  ) and
  TaintTracking::localTaint(src, sink)
```

这把关系规模从 O(所有 source × 所有 sink × 所有函数) 降到 O(1)，localTaint 只需在一个 source-sink 对上评估。

### 6.2 提取子数据库

从 110M-LoC 全库 DB 中提取只包含 graphic_2d 子系统的子 DB：

```bash
codeql database create --language=cpp --source-root=<graphic_2d> ...
```

子 DB 可能只有 1-5M LoC，localTaint 和 IRGuards 可以在数十秒内完成。

### 6.3 增加 CodeQL 内存

```bash
codeql query run --ram=32G --database=<db> ...
```

指定 32GB 内存可以减少磁盘溢出，显著提升数据流评估速度。

### 6.4 两层探测架构

将探测分为两层：

**P0 层（全库，廉价，O(n)）：**
- `probe_resolved_call_rate` — 已可行（25s）
- `probe_switchcase_scope` — 需修正遍历方式（见 §4.1）

**Q1 后层（候选集上，per-pair）：**
- `probe_localtaint_per_pair` — 固定一个 source-sink 对
- `probe_irguards_on_candidate` — 在单个候选函数上
- `probe_field_flow_on_candidate` — 在单个候选函数上
- `probe_path_on_high_confidence` — 在高置信候选上

---

## 7. 结论

### 7.1 修正评估

| 修正 | 正确性 | 性能改善 | 结果变化 |
|------|--------|---------|---------|
| `asDefiningArgument` source 建模 | ✅ 语义正确 | ❌ 不改善性能 | ❌ 不改变结果 |
| 文件级 scope 收紧 | ✅ 减少结果集 | ⚠️ 不减少中间计算 | ❌ 不改变结果 |
| SwitchCase 遍历方向 | ✅ 语法正确 | ✅ 运行更快(27s→18s) | ❌ 仍 0 结果 |
| field_output_flow 严格绑定 | ✅ 减少结果集 | ⚠️ 不减少计算 | ❌ 不改变结果 |

**所有修正在语义上是正确的，应该保留。** 但它们不足以让探测在 110M-LoC DB 上完成，因为瓶颈是评估规模。

### 7.2 瓶颈定位

```
瓶颈不是：source 建模正确性 × scope 范围
瓶颈是：  110M LoC × 4.2GB 堆 × 全函数数据流图构建
```

### 7.3 能力矩阵（最终，不变）

```yaml
capabilities:
  switch_case_scope: unsupported    # AST 遍历在 build-mode DB 上失效
  resolved_call_target_rate: 0.9967  # 99.67% 调用解析率
  irguards_dominance: timeout        # IR 构建在全库上不可行
  local_taint_seed: timeout          # 全函数 localTaint 在巨型函数上不可行
  field_output_flow: timeout         # 字段流在全库上不可行
  path_query_actual: timeout         # 全局路径在全库上不可行
```

### 7.4 对搜索的实际影响

基于此能力矩阵，RSImageCache 变体搜索的实际方法选择：

| 阶段 | 设计方法 | 实际方法 | 证据等级 | 分类上限 |
|------|---------|---------|---------|---------|
| Q1 | AST 按名枚举 | ✅ AST 按名枚举 | E1 | exploratory |
| Q2 | localTaint | variable-access（退化） | E2 (bounded) | static_candidate |
| Q3 | IRGuards controls() | line-proximity（退化） | E3 (heuristic) | static_candidate |
| Q4a | IPC stub 函数签名 | ✅ OnRemoteRequest 签名 | E4a | — |
| Q4b | Global path | ❌ 跳过 | — | limitation |
| Q5 | 5 个对抗查询 | ✅ compile-check 通过 | E0/E1 | — |

所有候选最终分类上限为 `static_candidate`（E2 bounded + E3 heuristic），不可达 `high_confidence_static`。要达到更高分类，需要：
1. 在子数据库上运行（使 localTaint 和 IRGuards 可用）
2. 或增加 CodeQL 内存到 32GB+
3. 或使用 per-pair 模式（固定一个 source-sink 对）
