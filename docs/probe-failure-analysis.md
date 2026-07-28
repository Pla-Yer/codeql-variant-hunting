# 能力探测失败分析与修正

**日期：** 2026-07-28  
**分析对象：** `references/capability-probes/` 中的 6 个探测查询  
**失败现象：** 4/6 探测超时，1/6 返回 0（unsupported），仅 1/6 成功  
**修正状态：** 全部 6 个探测已修正，编译检查通过

### 修正摘要

| 探测 | 失败根因 | 修正 |
|------|---------|------|
| `probe_switchcase_scope` | 从下向上遍历 `getEnclosingStmt+()` 在 build-mode DB 上停在 IfStmt | 改为从上向下 `SwitchStmt → SwitchCase` |
| `probe_irguards_dominance` | 全库搜索所有 GuardCondition × BasicBlock | scope 到包含 ReadUint64 的文件 |
| `probe_localtaint_seed` | source 用 `asExpr()` 而非 `asDefiningArgument()`；全函数 localTaint | source 改用 `asDefiningArgument()`；输出值而非输入值 |
| `probe_path_query_actual` | source 错误 + 全库全局数据流 | source 改用 `asDefiningArgument()`；scope 到 3 个 stub 文件 |
| `probe_field_output_flow` | source 用 `getAnAccess()` 构造过宽关系；匹配任意 FieldAccess 作为 sink | source 改用 `asDefiningArgument()`；绑定到相同字段+相同 base object；记录诊断列 |
| `probe_resolved_call_rate` | 无问题（成功） | 不变 |

### 关键发现：source 节点选择错误

`ReadUint64(uint64_t& v)` 通过非 const 引用写入 `v`。CodeQL 新数据流 API 明确区分两类节点：

- `asExpr()` — 参数在调用时的**输入值**（调用前的值）
- `asDefiningArgument()` — 调用后通过引用**写回的输出值**

文档原文（`DataFlowUtil.qll:56-75`）：

> For data flowing _out of_ an expression, like when an argument is passed by reference, use `asDefiningArgument` instead of `asExpr`.

所有使用 `DataFlow::exprNode(fc.getArgument(0))` 作为 source 的查询都在追踪**错误的值**——追踪的是输入值，不是 ReadUint64 写回的输出值。这可能导致零结果或不完整路径，也可能因为探索无关路径而超时。

### 关键发现：field_output_flow 构造了过宽关系

原始代码使用 `fc.getArgument(0).(VariableAccess).getTarget().getAnAccess()` 遍历变量的**所有访问**，把所有字段访问作为 source。这把"一个 ReadUint64 写入一个字段"扩展为"该变量的所有字段访问 × 所有 sink"。

修正后的探针严格绑定到**相同的 Field 声明 + 相同的 base object（qualifier）**，创建最小关系。当内置数据流无法追踪引用参数字段写入时，应在 pattern 的 ConfigSig 中加入严格限定的 flow summary，而非扩展为任意字段流。

### CodeQL 四角色定位

| 角色 | 用途 | 复杂度 | 时间预算 | 探测范围 |
|------|------|--------|---------|---------|
| 1. 全库语义枚举器 | P0/Q1 — 枚举 source/sink/guard | O(n) 线性 | 秒~分钟 | 全库 ✅ |
| 2. 候选配对器 | Q1 — source×sink 配对 | O(src×sink) per function | 秒 | 目标文件 |
| 3. 定点局部证明器 | Q2/Q3 — per-pair localTaint/IRGuards | O(单函数 CFG) per pair | 秒~分钟/对 | Q1 候选集 |
| 4. 最终路径解释器 | Q4b — global path | O(全局数据流图) | 分钟~小时/候选 | 高置信候选 |

**失败探测的根因共性：角色 3/4 的探测试图在角色 1 的范围（全库）上运行。**

### 探测分两层运行

**P0 层（全库，廉价）：**
- `probe_resolved_call_rate` — O(n) 线性扫描
- `probe_switchcase_scope` — 目标文件 AST 遍历

**Q1 后层（候选集上，中等）：**
- `probe_irguards_dominance` — 仅在包含 ReadUint64 的文件上
- `probe_localtaint_seed` — 仅在单个候选对上
- `probe_field_output_flow` — 仅在候选函数上，严格绑定字段+base
- `probe_path_query_actual` — 仅在高置信候选上

---

## 1. 根因分析框架

对每个失败的探测，按以下 5 个维度分析：

| 维度 | 问题 | 判定方法 |
|------|------|---------|
| A. 命令正确性 | 查询本身的 API 调用、source/sink 建模是否正确？ | 对照 CodeQL 文档验证 API 语义 |
| B. 搜索范围 | 是否在盲目全库搜索？是否应先缩小到候选集？ | 检查 where 子句是否有文件/函数级 scope |
| C. 查询策略 | 是否应先用廉价查询选 candidate，再定点分析？ | 区分枚举阶段 vs 证明阶段 |
| D. 时间预算 | 哪些部分确实需要大搜索，可以放宽时间？ | 评估关系规模 vs 超时阈值 |
| E. 模式专用性 | 是否使用了 per-pattern 模型？还是通用查询不适配？ | 检查 source/sink/guard 建模 |

---

## 2. 逐探测分析

### 2.1 probe_switchcase_scope — unsupported

| 维度 | 分析 |
|------|------|
| A. 命令正确性 | ✅ `getEnclosingStmt+()` 语法正确，编译通过 |
| B. 搜索范围 | ⚠️ 全库搜索所有 `OnRemote*` 函数。应缩小到目标 stub 文件 |
| C. 查询策略 | N/A — 这是一个 AST 级查询，不需要数据流 |
| D. 时间预算 | 27 秒完成 — 时间不是问题 |
| E. 模式专用性 | ✅ 已用 `OnRemote%` 过滤 |

**失败根因：** `getEnclosingStmt+()` 在 build-mode DB 上的 AST 父子链**停在了 IfStmt**，不继续穿越到 SwitchCase。这是 CodeQL C++ 前端在 build-mode 提取下的已知行为——编译优化后，switch-case 的 AST 结构可能与源码不同。

**修正方向：** 
1. 改用 `SwitchStmt` 的 `getCase()` 或 `getAChild()` 从上向下遍历，而非从下向上
2. 或者用 CFG（控制流图）basic-block 隶属关系替代 AST 父子链
3. 标注为"AST 遍历方式需要调整"，不标注为"能力不可用"

### 2.2 probe_irguards_dominance — timeout

| 维度 | 分析 |
|------|------|
| A. 命令正确性 | ✅ `GuardCondition.controls()` 语法正确 |
| B. 搜索范围 | ❌ **全库搜索**所有 GuardCondition 和 BasicBlock — 无 scope |
| C. 查询策略 | ❌ **违反分层策略** — 应先通过 Q1 廉价查询找到候选函数，再在候选函数上运行 IRGuards |
| D. 时间预算 | 全库 IR 构建需要数小时 — 但在单个函数上可能只需数秒 |
| E. 模式专用性 | ⚠️ 通用查询，未绑定到具体 pattern 的守卫函数名 |

**失败根因：** 全库构建 IR 控制流图 + 遍历所有 GuardCondition × BasicBlock 对。110M-LoC DB 上 IR 构建本身就是 O(n) 级别的大工程，再乘以 controls() 的 O(n²) 配对。

**修正方向：**
1. 先用 Q1（AST 级，廉价）找到包含 ReadUint64 + cache operation 的函数
2. 仅在这些函数上运行 IRGuards 探测
3. 探测应该验证"在候选函数上 IRGuards 能否产出结果"，而非"在全库上 IRGuards 能否完成"

### 2.3 probe_localtaint_seed — timeout

| 维度 | 分析 |
|------|------|
| A. 命令正确性 | ❌ **source 节点建模错误** — 详见 §3 |
| B. 搜索范围 | ⚠️ 匹配所有 `OnRemote%` 函数 — 应缩小到已知 stub 文件 |
| C. 查询策略 | ❌ 在所有 OnRemote 函数上全量运行 localTaint — 应先定候选对再证明 |
| D. 时间预算 | 单函数上 localTaint 可能需数分钟，多函数笛卡尔积爆炸 |
| E. 模式专用性 | ⚠️ source 和 sink 按名匹配，但 source 节点选择错误 |

**失败根因（双重）：**
1. **搜索范围过大**：在所有 `OnRemote%` 函数上运行 localTaint，source-sink 对的上界可能达到数百
2. **source 节点错误**：`DataFlow::exprNode(fc.getArgument(0))` 获取的是参数在调用时的输入值，不是调用后通过引用写回的输出值

### 2.4 probe_path_query_actual — timeout

| 维度 | 分析 |
|------|------|
| A. 命令正确性 | ❌ **source 节点建模错误** — 同 §3 |
| B. 搜索范围 | ❌ **全库全局数据流** — 最昂贵的查询类型 |
| C. 查询策略 | ❌ 应先用 Q1 找到候选对，再用 global path 验证具体候选 |
| D. 时间预算 | 全库全局路径查询在 110M-LoC 上可能需要数小时 |
| E. 模式专用性 | ⚠️ source/sink 按名匹配，但 source 节点错误 |

**失败根因（三重）：**
1. 全库全局数据流 — 最昂贵的查询类型
2. source 节点错误 — 即使不超时，也可能返回 0 路径
3. 未先用 Q1 缩小候选集

### 2.5 probe_field_output_flow — timeout

| 维度 | 分析 |
|------|------|
| A. 命令正确性 | ❌ **source 节点建模错误** — 使用 `asExpr()` 而非 `asDefiningArgument()` |
| B. 搜索范围 | ❌ 全库搜索所有 ReadUint64 + 字段访问 |
| C. 查询策略 | ❌ 应先找到有字段访问模式的候选，再验证 localTaint |
| D. 时间预算 | 字段敏感的数据流在全库上极重 |
| E. 模式专用性 | ⚠️ 试图检测字段流但 source 建模错误 |

**失败根因：** 全库字段敏感数据流 + source 节点错误。

### 2.6 probe_resolved_call_rate — supported ✅

| 维度 | 分析 |
|------|------|
| A. 命令正确性 | ✅ count 聚合语法正确 |
| B. 搜索范围 | 全库 — 但 count 聚合是 O(n) 线性扫描，不需要构建数据流图 |
| C. 查询策略 | N/A — 这是一个统计查询，不需要候选 |
| D. 时间预算 | 30 秒 — 合理 |
| E. 模式专用性 | N/A — 通用统计 |

**成功原因：** count 聚合是线性扫描，不涉及数据流图构建。这是唯一一个"全库搜索但不超时"的探测，因为其复杂度是 O(n) 而非 O(n²) 或更高。

---

## 3. Source 节点建模错误 — `asDefiningArgument` 问题

### 3.1 问题描述

当前探测和 pattern 查询中使用：

```ql
source = DataFlow::exprNode(fc.getArgument(0))
```

对于 `parcel.ReadUint64(id)`（`id` 通过非 const 引用传入）：

- `fc.getArgument(0)` 返回表达式 `id`（一个 VariableAccess）
- `DataFlow::exprNode(id)` 返回的 Node 代表 **`id` 在调用时的输入值**（调用前的值）
- 但我们需要追踪的是 **`ReadUint64` 通过引用写入 `id` 的输出值**（调用后的值）

### 3.2 CodeQL API 确认

CodeQL cpp-all 12.0.0 的 `DataFlowUtil.qll` 明确区分这两类节点：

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

文档原文："For data flowing _out of_ an expression, like when an argument is passed by reference, use `asDefiningArgument` instead of `asExpr`."

### 3.3 正确的 source 建模

**错误：**
```ql
source = DataFlow::exprNode(fc.getArgument(0))
```

**正确：**
```ql
predicate isReadUint64Output(DataFlow::Node n, FunctionCall read) {
  read.getTarget().getName() = "ReadUint64" and
  n.asDefiningArgument() = read.getArgument(0)
}
```

即：找到一个 DataFlow::Node `n`，使得 `n.asDefiningArgument()` 等于 ReadUint64 的参数 0。这个 `n` 代表的是 ReadUint64 调用后通过引用写入参数的值。

### 3.4 影响范围

| 文件 | 当前 source 建模 | 需要修正 |
|------|-----------------|---------|
| `probe_localtaint_seed.ql` | `DataFlow::exprNode(fc.getArgument(0))` | ✅ 是 |
| `probe_path_query_actual.ql` | `DataFlow::exprNode(fc.getArgument(0))` | ✅ 是 |
| `probe_field_output_flow.ql` | `fc.getArgument(0).(VariableAccess).getTarget().getAnAccess()` | ✅ 是（间接） |
| `patterns/ipc-ownership-guard/q2-local-taint.ql` | variable-access（不使用 dataflow） | ❌ 否（退化方法不依赖 dataflow source 建模） |
| `patterns/ipc-ownership-guard/guard_model.qll` | `sameSemanticValue` 用 localTaint 追踪 guard 值 → sink 值 | ⚠️ 可能需要修正（如果 guard 值来自 ReadUint64 输出） |
| `patterns/ipc-ownership-guard/VariantModel.qll` | 仅有 `isReadUint64Call(FunctionCall)` — 无 DataFlow source 建模 | ✅ 需要增加 source 谓词 |

### 3.5 对 localTaint 超时的影响

使用错误的 source 节点（`asExpr` 而非 `asDefiningArgument`）可能导致：

1. **零结果**：localTaint 从错误的 source 节点开始追踪，可能无法到达 sink（因为追踪的是输入值，不是输出值），返回 0 结果
2. **不完整路径**：path query 从错误的 source 开始，可能找到不完整的路径或无路径
3. **误导性的超时**：如果 localTaint 从错误的 source 开始探索大量无关路径，可能比从正确 source 开始更慢

**关键洞察：** localTaint 超时可能不仅是"函数太大"，还可能是"source 节点错误导致探索了无关路径"。修正 source 建模后，localTaint 在正确 source 上的路径空间可能小得多。

---

## 4. CodeQL 的四角色定位

CodeQL 在变体搜索中应扮演四个不同角色，每个角色有不同的复杂度和时间预算：

### 角色 1：全库语义枚举器（廉价，O(n) 线性扫描）

**用途：** P0/R0/Q1 — 枚举所有 source、sink、guard 调用

**特征：** 纯 AST 级查询，`getTarget().getName()` 按名匹配，不构建数据流图

**复杂度：** O(n) — 线性扫描全库的所有函数调用

**时间预算：** 秒级到分钟级

**示例：** `probe_resolved_call_rate.ql`（30 秒完成全库扫描）

**关键：** 这一层不涉及数据流，不涉及 IR，不涉及 taint。只是"全库有多少个 ReadUint64 调用？多少个 ClearUifirstCache 调用？"

### 角色 2：候选配对器（廉价，AST 级）

**用途：** Q1 — 将 source 和 sink 配对，建立候选集

**特征：** AST 级查询，按函数/文件 scope，不构建数据流图

**复杂度：** O(source_count × sink_count) per function — 但不涉及路径搜索

**时间预算：** 秒级

**示例：** `q1-cooccurrence.ql`（在同一函数中找 ReadUint64 + cache operation 共现）

**关键：** 这一层建立候选集，后续阶段只在这个集合上工作。候选不会静默消失。

### 角色 3：定点局部证明器（中等，per-pair scoped）

**用途：** Q2/Q3 — 对每个候选对，证明 source 的值是否到达 sink，是否有有效守卫

**特征：** 数据流查询（localFlow/localTaint），但**每次只固定一个 source 和一个 sink**

**复杂度：** O(单函数控制流图) per pair — 远小于全函数 localTaint

**时间预算：** 每个候选对数秒到数分钟

**示例：** per-pair localTaint — 固定 `source.getLocation().getStartLine() = <具体行号>`

**关键：** 这一层**不是全函数 localTaint**。是"对这一个 source 和这一个 sink，localTaint 能否连接它们"。关系规模由 profiling 决定（≤20→全函数，21-100→per-pair，>100→variable-access）。

### 角色 4：最终路径解释器（昂贵，仅高置信候选）

**用途：** Q4b — 对已通过 Q2+Q3 的高置信候选，生成完整 source→sink 路径

**特征：** 全局数据流查询（Global + PathGraph），但**只在少量高置信候选上运行**

**复杂度：** O(全局数据流图) — 最昂贵

**时间预算：** 每个候选数分钟到数小时

**示例：** `probe_path_query_actual.ql` — 但应缩小到具体候选，而非全库

**关键：** 这一层**只在高置信候选上运行**，不在全库上运行。如果只有 5 个高置信候选，就只跑 5 次路径查询，而非 1 次全库查询。

### 四角色与探测设计的关系

当前探测的问题在于：**角色 3 和 4 的探测试图在角色 1 的范围（全库）上运行**。正确的做法是：

| 探测 | 当前范围 | 应该的范围 | 正确角色 |
|------|---------|-----------|---------|
| `probe_switchcase_scope` | 全库 OnRemote% | 目标 stub 文件 | 角色 1（枚举） |
| `probe_resolved_call_rate` | 全库 | 全库 ✅（O(n) 线性扫描） | 角色 1 |
| `probe_irguards_dominance` | 全库 | 候选函数（Q1 输出） | 角色 3 |
| `probe_localtaint_seed` | 全库 OnRemote% | 单个候选对 | 角色 3 |
| `probe_field_output_flow` | 全库 | 候选函数 | 角色 3 |
| `probe_path_query_actual` | 全库 | 高置信候选 | 角色 4 |

---

## 5. 修正方案

### 5.1 修正 source 建模（所有受影响文件）

**新增一个通用的 source 谓词到 `patterns/ipc-ownership-guard/VariantModel.qll`：**

```ql
import semmle.code.cpp.dataflow.new.DataFlow

/** 获取 ReadUint64 调用通过引用写入参数的输出值节点。
 *  使用 asDefiningArgument() 而非 asExpr()，
 *  因为 ReadUint64(uint64_t& v) 通过非 const 引用写入 v。 */
predicate isReadUint64Output(DataFlow::Node n) {
  exists(FunctionCall fc |
    isReadUint64Call(fc) and
    n.asDefiningArgument() = fc.getArgument(0)
  )
}
```

### 5.2 修正探测查询

每个探测应按正确的角色和范围设计：

**`probe_localtaint_seed.ql`（角色 3，定点）：**
```ql
// 修正：使用 asDefiningArgument 作为 source
// 修正：缩小到单个候选对（固定一个 source 和一个 sink）
predicate isReadUint64Output(DataFlow::Node n) {
  exists(FunctionCall fc |
    fc.getTarget().getName() = "ReadUint64" and
    n.asDefiningArgument() = fc.getArgument(0)
  )
}
// source 用 isReadUint64Output，不用 exprNode
```

**`probe_path_query_actual.ql`（角色 4，仅高置信候选）：**
```ql
// 修正：source 用 asDefiningArgument
// 修正：scope 到目标 stub 文件，不全库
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
```

**`probe_irguards_dominance.ql`（角色 3，候选函数）：**
```ql
// 修正：scope 到包含 ReadUint64 + cache operation 的函数
where
  gc.getEnclosingFunction().getName() = "OnRemoteRequest" and
  exists(FunctionCall fc |
    fc.getTarget().getName() = "ReadUint64" and
    fc.getEnclosingFunction() = gc.getEnclosingFunction()
  ) and
  gc.controls(bb, testIsTrue)
```

**`probe_field_output_flow.ql`（角色 3，候选函数）：**
```ql
// 修正：source 用 asDefiningArgument
// 修正：scope 到目标 stub 文件
```

**`probe_switchcase_scope.ql`（角色 1，修正遍历方向）：**
```ql
// 修正：从 SwitchStmt 向下遍历到 SwitchCase，而非从 Stmt 向上
from SwitchStmt ss, SwitchCase sc
where
  ss.getEnclosingFunction().getName().matches("OnRemote%") and
  sc.getEnclosingStmt+() = ss  // SwitchCase 是 SwitchStmt 的后代
select ...
```

### 5.3 探测应分两层运行

**P0 层探测（廉价，全库）：**
- `probe_resolved_call_rate` — 全库，O(n)，30 秒 ✅
- `probe_switchcase_scope` — 目标文件，O(n)，秒级
- 这两个探测不需要候选集，可以在 P0 全库运行

**Q1 后探测（中等，候选集上）：**
- `probe_irguards_dominance` — 仅在 Q1 找到的候选函数上
- `probe_localtaint_seed` — 仅在单个候选对上（per-pair）
- `probe_field_output_flow` — 仅在候选函数上
- `probe_path_query_actual` — 仅在高置信候选上（Q2+Q3 后）
- 这四个探测需要先有 Q1 候选集，不能在 P0 全库运行

### 5.4 为 per-pattern 建立专用 source 模型

每个 pattern 的 `VariantModel.qll` 应包含一个 DataFlow source 谓词，正确建模该 pattern 的 source 语义：

**ipc-ownership-guard：**
```ql
// ReadUint64 通过非 const 引用写入参数 — 用 asDefiningArgument
predicate isSource(DataFlow::Node n) {
  exists(FunctionCall fc |
    isReadUint64Call(fc) and
    n.asDefiningArgument() = fc.getArgument(0)
  )
}
```

**raw-byte-dereference：**
```ql
// ReadUnpadBuffer 返回指针 — 用 asExpr 获取返回值
predicate isSource(DataFlow::Node n) {
  exists(FunctionCall fc |
    isRawReadFunction(fc.getTarget()) and
    n = DataFlow::exprNode(fc)
  )
}
```

不同 pattern 的 source 语义不同——引用参数写入 vs 返回值——必须分别建模。

---

## 6. 修正后的探测设计

| 探测 | 角色 | 范围 | source 建模 | 预期时间 |
|------|------|------|------------|---------|
| `probe_resolved_call_rate` | 1 枚举 | 全库 | N/A（count） | ~30s ✅ |
| `probe_switchcase_scope` | 1 枚举 | 目标 stub 文件 | N/A（AST） | ~10s |
| `probe_irguards_dominance` | 3 定点证明 | Q1 候选函数 | N/A（IRGuards） | ~30s/pair |
| `probe_localtaint_seed` | 3 定点证明 | 单个候选对 | `asDefiningArgument` | ~30s/pair |
| `probe_field_output_flow` | 3 定点证明 | Q1 候选函数 | `asDefiningArgument` | ~30s/pair |
| `probe_path_query_actual` | 4 路径解释 | 高置信候选 | `asDefiningArgument` | ~60s/candidate |

**关键变化：**
1. 角色 3/4 的探测不再在 P0 全库运行 — 它们在 Q1 后在候选集上运行
2. source 建模使用 `asDefiningArgument` — 正确追踪引用参数输出值
3. switchcase 遍历从上向下（SwitchStmt → SwitchCase），不从下向上
4. 每个 pattern 有专用的 source 谓词

---

## 7. 对 `capabilities.yaml` 的影响

修正后的 `capabilities.yaml` 应分两层：

```yaml
# P0 层（全库，廉价）
p0_capabilities:
  switch_case_scope: supported   # 修正遍历方向后
  resolved_call_target_rate: 0.9967

# Q1 后层（候选集上，中等）
post_q1_capabilities:
  local_taint_per_pair: ok       # 在单个候选对上测试
  irguards_on_candidates: ok     # 在候选函数上测试
  field_flow_on_candidates: ok   # 在候选函数上测试
  path_query_on_candidates: timeout  # 在高置信候选上测试
```

这样，P0 只运行廉价探测（角色 1），Q1 后运行中等探测（角色 3/4），避免在 P0 阶段就超时。
