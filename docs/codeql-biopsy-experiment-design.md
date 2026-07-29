# CodeQL 穿刺实验设计

**日期：** 2026-07-29
**状态：** 已批准，待转入实现计划
**作用域 skill：** `/srv/workspace/G2D-Sec/codeql-variant-hunting`（dev 版）；`/root/.config/opencode/skills/codeql-variant-hunting`（旧版）只在改进完成后才同步写入
**依据：** `docs/codeql-better-utilization-plan.md` + `docs/probe-failure-analysis.md` + `docs/real-db-test-report.md` + `docs/ipc-ownership-guard-hunt-stress-test.md` + `docs/ipc-ownership-guard-hunt-run-record.md` + CodeQL 2.26.1/cpp-all 12.0.0 库源码精读

---

## 0. 目标与交付物

**一句话目标：** 让 CodeQL 的数据流方法（localTaint / IRGuards / 全局流）在某个配置下真正跑通种子→发现，产出一份"正确用法配方"写入 skill。

**主交付物：** 能跑通的方法配方（DB 选型 + `--ram` + per-pair + asDefiningArgument + 守卫法选择 + testIsTrue 验证 + 何时 flow/flowPath + 生产 Q3 集合差策略）+ 决策矩阵 + 阴性对照证据。

**不在本轮范围：** 改写 skill 文档本身（留待实验完成后单独的 skill 重写轮次）。

---

## 1. 实验背景（docs 已记录的反例）

| 反例 | 现象 | 文档证据 |
|---|---|---|
| A1 | 110M-LoC 全 OH build 库上 localTaint/IRGuards/全局流 30–45min 全超时、零产出；单对 IRGuards 也 30min 跑不完 | stress-test §0/§5 |
| A2 | 文件级 scope 只过滤结果集，不限制中间 IR/DataFlow 构建 | real-db-test-report §5.3 |
| A3 | IRGuards 隐式拉 DataFlow/SSA，Q3 主方法物化双重全局关系 | better-utilization-plan §1.2 |
| A4 | 默认堆 4.2GB，磁盘溢出 149MiB/s | real-db-test-report §5.2 |
| B4 | per-pair 被当"回退"，实为巨型 switch 的默认 | better-utilization-plan §2C |
| C1 | source 用 `asExpr()` 追输入值，非 `asDefiningArgument()` 的输出值 | probe-failure-analysis §3 |
| C2 | `getEnclosingStmt+()` 在 build 库不达 SwitchCase | run-record §4.2 |

---

## 2. 源码已坐实的事实（M2 源码先行结论）

### 2.1 `effectiveGuard` 成本拆解（`patterns/ipc-ownership-guard/guard_model.qll:70-94`）
`effectiveGuard(source, sink, gc)` join 三件事：
1. `isOwnershipGuardCondition(gc)` — 守卫枚举（AST 级，相对廉价）
2. `exists(BasicBlock b, boolean t | gc.controls(b, t) and sink.getEnclosingStmt().getBasicBlock() = b)` — IRGuards
3. `exists(DataFlow::Node s | s.asDefiningArgument()=source.getArgument(0) and localTaint(s, exprNode(getGuardCheckedValue(gc))))` — localTaint

### 2.2 `controls()` 隐式依赖（`/opt/codeql/2.26.1/.../cpp-all/12.0.0/semmle/code/cpp/controlflow/IRGuards.qll`）
- `:7 import semmle.code.cpp.ir.IR`（拉 IR）
- `:295 private import semmle.code.cpp.dataflow.new.DataFlow::DataFlow`（隐式拉 DataFlow）
- `:296 private import ...DataFlowPrivate`、`:376 ...Ssa`（再拉 SSA）
- `:521 controls(b, testIsTrue)` 是 final，委托 `:493 valueControls` → `:790 controlsBlock(ir,...)` 走 IR

→ 任何 `gc.controls()` 强制物化 IR+DataFlow+SSA。A3 根因从源码层坐实。

### 2.3 否定求值的代价
Q3 用 `not exists(GuardCondition gc | effectiveGuard(source, sink, gc))`。种子本无守卫，CodeQL 须穷举并排除所有 gc 才能返回"无守卫"（全称量词）。远比 `exists`（找一 witness 即短路，存在量词）贵。

---

## 3. 方法论原则（M1–M6）

| # | 原则 | 内容 |
|---|---|---|
| M1 | skill 路径 | 实验以 dev skill 为准；config 旧版改进完成才写入 |
| M2 | 源码先行 | 每方法先读 pattern `.ql/.qll` + 库 `.qll` 拆成本再跑（§2 已对 effectiveGuard/IRGuards 完成） |
| M3 | 正例先行 | 守卫/污点方法先 `exists` 正例（有守卫对照），再 `not exists` 负例（种子） |
| M4 | 分解 | 正例也超时则逐段消融定位成本源（IRGuards-only / localTaint-only / 枚举） |
| M5 | "未知"非"0" | 超时/失败记 `result_count: unknown`、`status: timeout/error` |
| M6 | 进程回收 | 每跑经 `scripts/run_query_with_budget.py`（`start_new_session`+`killpg`+清锁+`_kill_java_orphans`），杜绝孤儿锁污染 |

---

## 4. 环境就绪（已探查）

| 资源 | 状态 | 用途 |
|---|---|---|
| rosen none 库（991,442 LoC / 9.8G，buildMode=none）| ✓ 含全部 IPC stub（含种子 `rs_client_to_render_connection_stub.cpp`）| 主实验库 |
| graphic2d build 库（110,812,001 LoC）| ✓ 在 | 阴性对照（已知死区） |
| cpp-all 12.0.0 | ✓ qlpack 内依赖解析正常 | 查询须在声明 `codeql/cpp-all` 依赖的 qlpack 内跑（非裸 .ql） |
| localTaint 引擎 | ✓ rosen 上 smoke 81s 跑通（无约束查询 46M 行）| 数据流方法在小库可用 |
| 内存 ~39G 可用 / 48 核 / cgroup 48.8G | ✓ | 可上 `--ram=32G`（需减并发 session） |
| 旧 hunt 查询包（q2-local-taint/q3-ownership-guard/guard_model/VariantModel）| ✓ 可复用 | 现成 qlpack+queries |

**已知安全对照（有守卫正例）：** `HasTypeface@2133`（guard `IsValidCallingPid(ExtractPid(...))`@2132，source ReadUint64@2126，client_to_service）
**无守卫种子（负例）：** `ClearUifirstCache@1310`（source ReadUint64@1305，client_to_render）

---

## 5. 实验设计

### E0 — 抽取门（前置，每库必跑，门所有流实验）
逐库确认：① source call 存在 ② sink call 存在 ③ guard call/condition 存在 ④ `getTarget()` 解析正确 ⑤ `asDefiningArgument` 节点存在 ⑥ source/sink 在预期函数。
**不通过则该库所有 localTaint "0 结果"记为不可解释，不得进入流实验。**
> 反例对应：避免把"source 节点根本不存在"误判为"流不成立"。

### P1 受控扫描（rosen none 库为主）

| # | 实验 | 依赖 | 反例 | 预期 |
|---|---|---|---|---|
| E1 | per-pair localTaint(seed 1305→1310)：rosen none vs graphic2d build | E0 | A1/A2 | none 完成、build 超时 |
| E2 | 两库各：默认 RAM vs `--ram=32G` | E1 | A4 | 小库差异小；大库仍死 |
| E3 | rosen：全函数 localTaint vs per-pair(钉死行) | E0 | A2/B4 | per-pair 快几个量级 |
| E4 | per-pair localTaint：`asExpr()` vs `asDefiningArgument()` source | E0 | C1 | asDefiningArgument 是正解（连上且语义对）；asExpr 追输入值非输出值，语义错误不可用——可能连上但追踪错误值或为空 |
| E5a | ReadUint64(id);Sink(id) — localFlow vs localTaint | E0,E4 | C1 | **两者都应命中** |
| E5b | ReadUint64(id);Sink(id+1) | E0 | — | localTaint 更可能命中 |
| E5c | ReadUint64(id);**id=trusted**;Sink(id) | E0 | — | **两者都不应从旧定义命中**（值被覆盖） |
| E5d | cast/字段/中间变量形状 | E0 | — | 实测决定 |

**E5 预期修正依据：** localFlow=值保持传播；localTaint=localFlow+非值保持步骤（算术/变换）。引用输出只是 source 节点表示特殊，不意味后续必需 taint。
> E5a localFlow 失败时，先怀疑 source/sink 建模或抽取（回 E0），而非定义成预期行为。

### E6 — 守卫性能消融（逐级钉死已知 guard，有序）
全部基于正例对照（`HasTypeface@2133`/guard@2132/source@2126，client_to_service），在 rosen none + `--ram=32G` 上。

| 步 | 实验 | 目的 |
|---|---|---|
| E6-0 | guard 枚举计数 | 量搜索空间 |
| E6-1 | 精确 guard@2132 `controls` 精确 sink@2133（**并验证 testIsTrue**） | IRGuards 单点成本 |
| E6-2 | 精确 source@2126 localTaint 精确 guardCheckedValue@2132 | localTaint 单点成本 |
| E6-3 | 精确 guard：controls + localTaint 组合 | join 成本 |
| E6-4 | 放开 guard 行号，`exists effectiveGuard` | guard 搜索空间影响 |
| E6-5 | 三个语义回归：有守卫正例 / 错误变量 / 错误分支(testIsTrue 反) | 语义正确性 |
| E6-6 | 无守卫种子 `not exists effectiveGuard`（**仅 E6-1..5 全完成才跑**） | 负向证明成本上限 |

**testIsTrue 验证：** `controls(block, testIsTrue)` 的布尔决定哪条分支控制 sink——仅存在 controls() 结果≠安全分支正确，必验 testIsTrue（官方 Guards 说明）。

**E6c 性能边界可保留**，但**生产 Q3 策略**用：`全候选 − 已证 guarded 候选 = guard unresolved`，**避免**逐候选跑 `not exists effectiveGuard(...)`。

### E7 — 全局流：flow vs flowPath（有序）
| 步 | 实验 | 条件 |
|---|---|---|
| E7a | `Global::flow`，精确 source/sink | — |
| E7b | 同配置启用 `flowPath`(+PathGraph) | **仅 E7a 完成且返回预期流才跑** |
| E7c | 放宽到 source/sink family | E7a/b 通过 |

> 全局流本就比局部流贵；路径解释额外增本，故先 flow 后 flowPath（官方 C/C++ global data flow 指南）。

### E8 — sameCaseBlock（AST 结构守卫，独立于 E6）
| 步 | 实验 |
|---|---|
| E8a | toy switch 正/负样本（最小用例） |
| E8b | rosen none DB |
| E8c | 精确 target build DB |

> "none 保留 AST"非充分理由——build DB 同样含成功抽取 TU 的 AST；差异更可能在抽取覆盖/宏展开/switch-case 表示。E8 与 effectiveGuard 性能消融无关，独立成线。

### P2 — 端到端黄金路径
E1–E8 胜出配置 → rosen none 跑完整 P0→Q1→Q2→Q3→Q4b，确认：
- 种子被发现（localTaint 连 source→sink）
- 守卫证明成立（正例 `exists` witness + 负例种子无守卫；生产 Q3 用集合差而非逐候选 not exists）

### P3 — 阴性对照
胜出配置回放 graphic2d 110M build → 确认仍超时，坐实根因=库规模（而非方法/查询写法）。

---

## 6. 依赖与执行顺序

```
E0(每库) ─┬─> E1 ─> E2
          ├─> E3
          ├─> E4 ─> E5a/b/c/d
          ├─> E6(E6-0..6 有序; E6-6 须 E6-1..5 全过)
          ├─> E7(E7a ─> E7b ─> E7c 有序)
          └─> E8(E8a ─> E8b ─> E8c 有序)
E1..E8 胜出配置 ─> P2 黄金路径 ─> P3 阴性对照
```

- E0 门所有流实验；不通过则该库流实验全部挂起。
- E6、E7、E8 各自内部严格有序；E1–E8 之间除依赖列外可并行。
- P2 须等 P1 全部有结论；P3 须等 P2 给出胜出配置。

---

## 7. 记录规约（每跑一条）
- compile(s) / eval(s) / `result_count`（或 `unknown`）/ `completion`(yes/no) / 确切 query 文件 + 配置（DB/RAM/scope/method/source-modeling）
- 超时/失败记 `status: timeout|error`、`result_count: unknown`
- 全部经 `run_query_with_budget.py`，回收 Java 孤儿 + 清 `.lock` + 清 `cache/relations`、`cache/predicates`
- 结果写 hunt 工作区 `results/biopsy/`，附 CSV + 日志

---

## 8. 成功判据
1. **配方跑通**：在 rosen none 上，per-pair localTaint(asDefiningArgument) 连上种子 source→sink；IRGuards 在正例对照上 `exists effectiveGuard` 完成且返回 true、testIsTrue 正确；种子 `not exists` 完成且返回 true（无守卫）。
2. **决策矩阵**：每轴（DB/RAM/scope/method/source/guard/flow）记录 pass/fail/unknown + 时间，足以推出"何时用何法"规则。
3. **阴性对照**：胜出配置在 110M build 库上仍超时，坐实根因。
4. **可写入 skill**：配方 + 矩阵 + 生产 Q3 集合差策略表述清晰，能直接驱动后续 skill 重写。

---

## 9. 风险与回退
- **若 rosen none 上 IRGuards 仍超时**：走 M4 分解（E6-1..3）定位是 controls() 还是 localTaint 还是 join 慢；若 controls() 本身不可行，生产 Q3 退到 AST sameCaseBlock（E8 验证）+ 集合差策略，配方记为"IRGuards 在该规模不可用、用 AST 兜底"。
- **若全局流 E7a 仍超时**：配方记 Q4b 在该规模不可用，深模式（RSImageCache 间接流）留待更小库/更大 RAM。
- **任何"0 结果"先回 E0**：排除抽取缺失再下结论。
