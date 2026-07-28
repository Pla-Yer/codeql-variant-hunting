# 能力探测实际运行记录

**日期：** 2026-07-28  
**数据库：** `/srv/workspace/openharmony_master_default_20260714175922_huawei_308e1c0d6/codeql/graphic2d-cpp-build-db`  
**数据库规模：** 110,812,001 行代码 (build mode, cpp)  
**CodeQL 版本：** 2.26.1, cpp-all 12.0.0  
**探测脚本：** `scripts/probe_capabilities.py`  
**探测查询目录：** `references/capability-probes/`

---

## 1. 设计背景

v1.5 的 smoke query 只验证 CodeQL API 能否编译通过 (`codeql query compile --check-only`)。但在 RSImageCache 变体搜索中发现了两个问题：

1. **`oh_ipc_case_scope.qll` 的 `getEnclosingStmt+()` 在 build-mode DB 上返回 0 结果** — 编译通过但运行时无法识别 SwitchCase 区域，导致 Q1c 共现和 Q3 守卫范围全部失效。
2. **`TaintTracking::localTaint` 在巨型 `OnRemoteRequest` 函数上超时 (>10 分钟)** — 编译通过但运行时无法完成，浪费 20+ 分钟后才退化到 variable-access。

v1.6 的能力探测（D2）解决了这个问题：P0 阶段不仅验证 API 编译，还验证 API 在目标 DB 上能产出预期结果。探测结果写入 `capabilities.yaml`，后续阶段根据能力矩阵选择实现方法，而不是失败后由 Agent 自行决定。

---

## 2. 六个探测查询

### 2.1 probe_switchcase_scope — SwitchCase AST 遍历能力

**文件：** `references/capability-probes/probe_switchcase_scope.ql`

**验证的 API：** `Stmt.getEnclosingStmt+()` → `SwitchCase`

**QL 查询：**
```ql
import cpp

from SwitchCase sc, Stmt s
where
  sc.getEnclosingFunction().getName().matches("OnRemote%") and
  s.getEnclosingStmt+() = sc
select
  sc.getLocation().getFile().getBaseName(),
  sc.getLocation().getStartLine(),
  "switchcase-reachable"
```

**查询逻辑：** 在所有名为 `OnRemote*` 的函数中，找 `SwitchCase` 实例 `sc`，并检查是否存在语句 `s` 使得 `s.getEnclosingStmt+()` （传递闭包，即沿父语句链向上遍历）能到达 `sc`。如果能，说明 AST 父子链可以从 case 块内的语句穿越到 `SwitchCase` 节点。

**回答的问题：** CodeQL 的 AST 父子链遍历能否从 switch case 块内的语句到达 `SwitchCase` 节点？这是 `oh_ipc_case_scope.qll` 的 `sameCaseBlock()` 谓词的基础——如果此能力不可用，Q3 守卫范围分析不能依赖 AST case-block 作用域，必须退化到 IRGuards 或行距离。

**结果 → 能力值映射：**
- 结果数 > 0 → `supported`
- 结果数 = 0 → `unsupported`

**运行结果：**
```
switch_case_scope: supported
结果数: 2,796 (2,796 个 SwitchCase 可通过 getEnclosingStmt+() 到达)
运行时间: 27 秒
```

**解读：** AST `getEnclosingStmt+()` 在此 build-mode DB 上可以遍历到 SwitchCase。但注意：Phase 1 实测中 `oh_ipc_case_scope.qll` 的 `sameCaseBlock(FunctionCall, FunctionCall)` 仍然返回 0——这是因为 `FunctionCall.getEnclosingStmt()` 返回的语句类型与普通 `Stmt` 的遍历路径可能不同。探测验证了 API 在 `Stmt` 级别可用，但 `FunctionCall` 的具体使用路径可能需要额外的类型转换。

---

### 2.2 probe_irguards_dominance — IRGuards 守卫控制能力

**文件：** `references/capability-probes/probe_irguards_dominance.ql`

**验证的 API：** `GuardCondition.controls(BasicBlock, boolean)` 来自 `semmle.code.cpp.controlflow.IRGuards`

**QL 查询：**
```ql
import cpp
import semmle.code.cpp.controlflow.IRGuards

from GuardCondition gc, BasicBlock bb, boolean testIsTrue
where
  gc.controls(bb, testIsTrue)
select
  gc.getLocation().getFile().getBaseName(),
  gc.getLocation().getStartLine(),
  testIsTrue.toString(),
  "irguards-controls-result"
```

**查询逻辑：** `GuardCondition.controls(BasicBlock controlled, boolean testIsTrue)` 的语义是："所有到达 `controlled` 基本块的路径都经过 `testIsTrue` 分支边"。即，该基本块只有在守卫条件为某个值时才可达。查询枚举所有 `GuardCondition` 实例和它们控制的基本块。

**回答的问题：** CodeQL 的 IR 级守卫分析能否在目标 DB 上产出结果？这是 Q3 守卫证明的主方法（`guard_model.qll` 的 `effectiveGuard` 谓词依赖 `gc.controls()`）。如果此能力不可用，Q3 必须退化到 AST sameCaseBlock（诊断级）或行距离（启发式），分类上限降为 `static_candidate`。

**结果 → 能力值映射：**
- 结果数 > 0 → `supported`
- 结果数 = 0 或超时 → `unsupported` / `timeout`

**运行结果：**
```
irguards_dominance: timeout
运行时间: >180 秒（超时终止）
```

**解读：** IRGuards 在全库（110M LoC）上太重，无法在 180 秒内完成。这是预期结果——IR 级分析需要构造整个函数的 IR 控制流图，在巨型 DB 上计算量大。实际使用时应在安全切片（security slice，即仅包含 IPC stub 文件的子集）上运行，而非全库。

---

### 2.3 probe_resolved_call_rate — 函数调用解析率

**文件：** `references/capability-probes/probe_resolved_call_rate.ql`

**验证的 API：** `FunctionCall.getTarget()`

**QL 查询：**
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

**查询逻辑：** 统计全库的 `FunctionCall` 总数和其中 `getTarget()` 能解析到一个 `Function` 的数量。解析率 = resolved / total。

**回答的问题：** 全库中多少比例的函数调用能解析到目标函数？这是按函数名建模 source/sink 的基础（`isReadUint64Call`、`isCacheOperationCall` 都依赖 `fc.getTarget().getName()`）。如果解析率低（<50%），按名建模会漏掉大量调用，需要补充模型（如按参数位置、按调用上下文）。

**结果 → 能力值映射：**
- 脚本从 CSV 提取 resolved/total 比率 → 数值（如 0.9967）

**运行结果：**
```
resolved_call_target_rate: 0.9967
总调用数: 7,791,647
已解析调用数: 7,765,633
解析率: 99.67%
运行时间: 约 30 秒
```

**解读：** 99.67% 的函数调用可以解析到目标函数。这意味着按函数名建模 source/sink 是可靠的——`fc.getTarget().getName() = "ReadUint64"` 和 `fc.getTarget().getName() in ["ClearUifirstCache", ...]` 不会漏掉大量调用。仅 0.33%（约 26,014 个调用）无法解析，这些通常是虚函数调用、模板实例化或外部库调用。

---

### 2.4 probe_path_query_actual — 全局路径查询能力

**文件：** `references/capability-probes/probe_path_query_actual.ql`

**验证的 API：** `DataFlow::ConfigSig` + `DataFlow::Global<Config>` + `flowPath` + `PathGraph` (`@kind path-problem`)

**QL 查询：**
```ql
import cpp
import semmle.code.cpp.dataflow.new.DataFlow

module ProbeConfig implements DataFlow::ConfigSig {
  predicate isSource(DataFlow::Node source) {
    exists(FunctionCall fc |
      fc.getTarget().getName() = "ReadUint64" and
      source = DataFlow::exprNode(fc.getArgument(0))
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
select sink.getNode(), source, sink, "probe: actual path from ReadUint64 to cache op"
```

**查询逻辑：** 配置一个全局数据流查询：source = `ReadUint64` 的参数 0，sink = `ClearUifirstCache` 或 `ReleaseDrawingImageCache` 的参数 0。使用 `flowPath` 枚举所有从 source 到 sink 的路径。

**回答的问题：** 全局路径查询能否在目标 DB 上产出真实的 source→sink 路径（不只是编译通过）？这是 Q4b（路径证明）的基础。如果此能力不可用，Q4b 必须跳过并标记为 limitation，候选无法达到 `path_confirmed` 分类。

**结果 → 能力值映射：**
- 结果数 > 0 → `supported`
- 结果数 = 0 → `unsupported`
- 超时 → `timeout`

**运行结果：**
```
path_query_actual: timeout
运行时间: >180 秒（超时终止）
```

**解读：** 全局路径查询在 110M-LoC DB 上无法在 180 秒内完成。全局数据流分析的计算复杂度远高于局部流，需要构建跨函数的数据流图。实际使用时应在安全切片上运行，或缩小 source/sink 集合后重试。

---

### 2.5 probe_field_output_flow — 引用参数+字段访问流追踪能力

**文件：** `references/capability-probes/probe_field_output_flow.ql`

**验证的 API：** `TaintTracking::localTaint` 穿过引用参数写入 + 字段访问

**QL 查询：**
```ql
import cpp
import semmle.code.cpp.dataflow.new.DataFlow
import semmle.code.cpp.dataflow.new.TaintTracking

from DataFlow::Node src, DataFlow::Node sink
where
  exists(FunctionCall fc |
    fc.getTarget().getName() = "ReadUint64" and
    fc.getArgument(0).(VariableAccess).getTarget().getAnAccess().(FieldAccess) = src.asExpr()
  ) and
  TaintTracking::localTaint(src, sink) and
  sink.asExpr() instanceof FieldAccess
select
  src.getLocation().getFile().getBaseName(),
  src.getLocation().getStartLine(),
  sink.getLocation().getStartLine(),
  "field-flow-result"
```

**查询逻辑：** 找到 `ReadUint64` 调用，其参数 0 是一个 `VariableAccess`（变量引用），然后追踪该变量的所有访问中的 `FieldAccess`（字段访问）作为 source。用 `localTaint` 从这个字段访问追踪到另一个 `FieldAccess` 作为 sink。

这测试的是一种已知的 CodeQL 限制：`localFlow` 不追踪引用参数的写入后值（post-call out-value），`localTaint` 可以追踪，但对结构体字段访问（如 `obj.field`）的支持有限。

**回答的问题：** localTaint 能否追踪 `ReadUint64(obj.field)` → `obj.field` 这种"引用参数写入 + 字段访问"流？如果不可用，Q2 的 variable-access 退化是处理字段访问模式的唯一选择。

**结果 → 能力值映射：**
- 结果数 > 0 → `supported`
- 结果数 = 0 或超时 → `unsupported` / `timeout`

**运行结果：**
```
field_output_flow: timeout
运行时间: >180 秒（超时终止）
```

**解读：** 字段敏感的输出数据流在全库上无法在 180 秒内完成。`localTaint` 需要为全库的所有字段访问构建数据流图，计算量极大。实际使用时应在安全切片上运行。

---

### 2.6 probe_localtaint_seed — 巨型函数上的 localTaint 能力

**文件：** `references/capability-probes/probe_localtaint_seed.ql`

**验证的 API：** `TaintTracking::localTaint(DataFlow::Node, DataFlow::Node)` 在 `OnRemoteRequest` 函数上

**QL 查询：**
```ql
import cpp
import semmle.code.cpp.dataflow.new.DataFlow
import semmle.code.cpp.dataflow.new.TaintTracking

from DataFlow::Node src, DataFlow::Node sink, Function enclosing
where
  enclosing.getName().matches("OnRemote%") and
  exists(FunctionCall fc |
    fc.getTarget().getName() = "ReadUint64" and
    fc.getEnclosingFunction() = enclosing and
    src = DataFlow::exprNode(fc.getArgument(0))
  ) and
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

**查询逻辑：** 在所有名为 `OnRemote*` 的函数中，找 `ReadUint64` 调用的参数 0 作为 source，`ClearUifirstCache` 调用的参数 0 作为 sink，用 `localTaint` 检查是否能从 source 追踪到 sink。

**回答的问题：** localTaint 能否在巨型 IPC stub 函数上完成（不超时）？`OnRemoteRequest` 是单函数包含数百个 case 块的巨型 switch，source-sink 对的上界可能达到数百。这是 Phase 1 中 localTaint 两次超时（>10 分钟）的直接原因。如果此能力超时，Q2 必须直接使用 variable-access 退化，不尝试 localTaint。

**结果 → 能力值映射：**
- 结果数 > 0 且不超时 → `ok`
- 超时 → `timeout`

**运行结果：**
```
local_taint_seed: timeout
运行时间: >180 秒（超时终止）
```

**解读：** localTaint 在 `OnRemoteRequest` 函数上无法在 180 秒内完成。这确认了 Phase 1 的发现：巨型 switch-case 函数上的 localTaint 会因路径爆炸而超时。后续 Q2 应直接使用 variable-access 退化方法，或使用 per-pair localTaint（每次固定一个 source 和一个 sink）。

---

## 3. 执行过程

### 3.1 执行命令

```bash
python3 scripts/probe_capabilities.py \
  --db /srv/workspace/openharmony_master_default_20260714175922_huawei_308e1c0d6/codeql/graphic2d-cpp-build-db \
  --output capabilities.yaml \
  --timeout 180
```

### 3.2 执行流程

`probe_capabilities.py` 对每个探测查询执行以下步骤：

```
对每个 probe_*.ql:
  1. PROBE_KEY_MAP 查找 → 获取规范能力名（如 switchcase_scope → switch_case_scope）
  2. codeql query compile --check-only（编译检查，≤120s）
  3. 清理 stale DB 锁（db-cpp/default/cache/.lock）
  4. codeql query run --database <db> --output <bqrs>（运行查询，≤180s）
     ├─ 超时 → os.killpg(SIGKILL) 杀死整个进程组（包括 Java 引擎）
     │         → 清理 stale 锁
     │         → _kill_java_orphans() 扫描 /proc 杀残留 Java 进程
     │         → 能力值 = timeout
     ├─ 错误 → 能力值 = unsupported
     └─ 成功 → codeql bqrs decode → CSV
               → 统计结果行数
               → 特殊处理：resolved_call_rate 从 CSV 提取比率
               → 能力值 = supported（结果数 > 0）或 unsupported（结果数 = 0）
  5. 清理临时 .bqrs/.csv 文件
```

### 3.3 关键 Bug：超时孤儿进程锁中毒

**问题：** 初次运行时，`subprocess.run(timeout=...)` 超时后只杀死了 `codeql` CLI 启动器（直接子进程），但 CodeQL 的 **Java 查询引擎（孙进程）** 作为孤儿存活，占用 7+ GB 内存并持有 **IMB 磁盘缓存锁**（`db-cpp/default/cache/.lock`）。后续所有探测都因锁冲突而快速失败，被静默映射为 `unsupported`/`0.0`，产生了完全错误的能力矩阵（5 个 unsupported，0 个 timeout）。

**验证：** 逐个隔离运行每个探测（用 `setsid` + 进程组 SIGKILL + 锁清理），结果完全不同：2 个 OK + 4 个真实 timeout。

**修复：**
- `subprocess.Popen(..., start_new_session=True)` — 让命令成为新的会话/进程组领导者
- 超时时 `os.killpg(os.getpgid(pid), signal.SIGKILL)` — 杀死整个进程组（CLI + Java 引擎）
- 每次探测前和超时后清理 stale 锁
- `_kill_java_orphans()` — 扫描 `/proc/*/comm` 查找残留 Java 进程并 SIGKILL

**修复后结果：** 能力矩阵正确——2 个 supported + 4 个真实 timeout。

### 3.4 输出文件

```yaml
# capabilities.yaml
capabilities:
  switch_case_scope: supported
  local_taint_seed: timeout
  resolved_call_target_rate: 0.9967
  irguards_dominance: timeout
  field_output_flow: timeout
  path_query_actual: timeout
probe_results:
  switch_case_scope:
    status: ok
    result_count: 2796
    capability: supported
  local_taint_seed:
    status: timeout
    result_count: 0
    capability: timeout
  resolved_call_target_rate:
    status: ok
    result_count: 1
    capability: ok
  irguards_dominance:
    status: timeout
    result_count: 0
    capability: timeout
  field_output_flow:
    status: timeout
    result_count: 0
    capability: timeout
  path_query_actual:
    status: timeout
    result_count: 0
    capability: timeout
```

---

## 4. 能力矩阵与决策影响

### 4.1 最终能力矩阵

| 能力 | 值 | 运行时间 | 含义 |
|------|-----|---------|------|
| `switch_case_scope` | supported | 27s | AST `getEnclosingStmt+()` 可遍历到 SwitchCase |
| `resolved_call_target_rate` | 0.9967 | ~30s | 99.67% 的函数调用可解析 — 按名建模可靠 |
| `irguards_dominance` | timeout | >180s | IRGuards 在全库上不可用 — 需缩小到安全切片 |
| `local_taint_seed` | timeout | >180s | localTaint 在巨型函数上不可用 — Q2 用 variable-access |
| `field_output_flow` | timeout | >180s | 字段流在全库上不可用 — 字段模式只能用 variable-access |
| `path_query_actual` | timeout | >180s | 全局路径在全库上不可用 — Q4b 跳过 |

### 4.2 对后续阶段的决策影响

| 阶段 | 决策 | 依据 |
|------|------|------|
| Q2 (local flow) | 直接使用 variable-access，不尝试 localTaint | `local_taint_seed: timeout` |
| Q3 (guard proof) | IRGuards 降级为安全切片上运行（非全库）；如切片也超时则用行距离 | `irguards_dominance: timeout` |
| Q3 (guard scope) | AST sameCaseBlock 可用但需注意 FunctionCall 路径差异 | `switch_case_scope: supported` |
| Q1 (source/sink) | 按函数名建模可靠 | `resolved_call_target_rate: 0.9967` |
| Q4b (path proof) | 跳过，标记 limitation | `path_query_actual: timeout` |
| Q5 (field patterns) | 字段访问流不可用，标记 limitation | `field_output_flow: timeout` |

### 4.3 关系规模 profiling 补充

在 Q2 前还运行了 `profile_relation_scale.py`，对 3 个目标函数进行了关系规模分析：

| 函数 (文件) | 语句数 | source 数 | sink 数 | pair 上界 | switch cases | Q2 方法 |
|---|---|---|---|---|---|---|
| OnRemoteRequest (rs_client_to_render_connection_stub.cpp) | — | 32 | 1 | 32 | 53 | per_pair_localTaint |
| OnRemoteRequest (rs_service_to_render_connection_stub.cpp) | — | 12 | 5 | 60 | 64 | per_pair_localTaint |
| OnRemoteRequest (rs_client_to_service_connection_stub.cpp) | — | 82 | 6 | 492 | 163 | variable_access |

决策矩阵正确应用：
- pair ≤ 20 → full_localTaint（无函数符合）
- 20 < pair ≤ 100 → per_pair_localTaint（2 个函数）
- pair > 100 → variable_access（1 个函数，492 对）

结合 `local_taint_seed: timeout` 的能力探测结果，即使 pair ≤ 100 的函数也不应尝试全函数 localTaint，应使用 per-pair 策略或直接 variable-access。

---

## 5. 总结

### 5.1 能力探测的价值

能力探测在 P0 阶段就确定了 4 个 API 在 110M-LoC DB 上不可用（超时），避免了在 Q2/Q3/Q4b 阶段重复发现超时问题。v1.5 中 localTaint 两次超时浪费了 20+ 分钟；v1.6 中 P0 探测在 180 秒内确认了不可用，后续阶段直接选择退化方法。

### 5.2 超时探测的合理性

4 个超时的探测（irguards_dominance、local_taint_seed、field_output_flow、path_query_actual）都是全库级别的重型分析。在 110M-LoC 的 build-mode DB 上超时是预期行为，不是 bug。实际使用时应在安全切片（仅包含 IPC stub 文件的子集）上运行这些探测，而非全库。

### 5.3 孤儿进程 Bug 的教训

`subprocess.run(timeout=...)` 只杀死直接子进程，不杀孙进程。CodeQL 的 Java 查询引擎作为孙进程存活后，会持有 DB 缓存锁，导致后续所有查询静默失败。这个 Bug 在 v1.5 的手动执行中没有暴露（因为手动执行时操作员会注意到超时并手动清理），但在 v1.6 的自动化脚本中立即暴露。修复后的 `start_new_session=True` + `killpg(SIGKILL)` + 锁清理模式应该成为所有 CodeQL CLI 自动化脚本的标准实践。
