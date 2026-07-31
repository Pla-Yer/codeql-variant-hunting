# FAILURE-ANALYSIS — codeql-variant-hunting v1

> v1 冻结。本文件是 v2 的需求输入。详细证据见 `hunts/rsimagecache-ownership-hunt/RUN_RECORD.md`（437 行，含精确命令与结果）。

## 冻结原因：核心设计闭环断裂

v1 的设计意图（SKILL.md §1）是：种子（语义锚）→ R0 召回 → **S1 根据种子做变体搜索** → **Q0 在 DB 召回种子 + 交叉验证 S1 变体** → Q1+ 用 S1 物化结果。

实测证明该闭环**不存在**：

| 环节 | 设计意图 | 实际（证据） |
|---|---|---|
| 种子→S1 | 种子语义驱动 S1 召回 | init 只填种子文件/行号进 `isSeedReadCall` 占位符；S1a `grep isSeed/seed`=空，**种子无关**，按 `SiblingShapes.qll` 预定义结构 shape 召回 |
| S1 方法 | 从种子 source/sink/guard 语义泛化 | 用结构 shape（`writable_first_lvalue_ref`/`uint64_key_no_calling_pid`），**无法编码种子的 pid-embedded uniqueId 语义** → 召回含 ExtractPid（守卫）+ ScreenId 操作（非 pid）= 112 假阳性、0 新增真 variant、漏向量源 |
| Q0↔S1 | Q0 召回种子 + 交叉验证 S1 | Q0 只 `isSeedReadCall`+`isCacheOperationCall` 查种子存在（1 结果）；`q0 grep Sibling`=空，**不读 S1 输出**，无从交叉验证 |
| S1→Q1 | Q1 import SiblingModel | Q1/Q2/Q3 全 `import VariantModel` 用手写名名单；SiblingModel 1228 个 callsite-exact 子句**零引用**（死代码） |
| 真发现靠什么 | S1 自动召回 | `VariantModel` **手写 22-sink 名名单**（且与 profile.yaml 的 10 名漂移 12 个，无同步） |

## 失败清单（v2 须根治，非打补丁）

1. **设计闭环必须重建**：种子驱动 S1（从种子的 source/sink/guard 语义泛化，非结构 shape）+ Q0 交叉验证 S1（验证变体与种子同语义）+ S1 物化喂 Q1。
2. **结构 shape 无法替代语义**：`uint64_key_no_calling_pid` 区分不了 pid-embedded uniqueId（NodeId）vs 非 pid uint64（ScreenId/ExtractPid 入参）。v2 须有语义层（不是把名名单塞回 shape，而是从种子派生"这个 uint64 是不是 pid-embedded"的判定）。
3. **probe 假阴性**：`probe_localtaint_seed.ql` 结构差（`matches("OnRemote%")`+嵌套 exists）→ 误判 localTaint 不可用 → Q2/Q3 过早降级。真实 `q2-local-taint.ql` 14s 跑通。P0 探针必须与真实 stage 查询同构。
4. **验证器在真实 DB 永不 exit 0**：canary 用 `api_qualified_name` 精确匹配，真实 DB 解析到基类 `OHOS::Parcel`（非 `OHOS::MessageParcel`）+ sink qname 含声明类 → 6 个不可修复错误。canary 须改 `base_name` 或标 `fixture_only`。
5. **orchestrator/validator schema 漂移**：orchestrator 写 `ram_mb`，validator schema `additionalProperties:false` 不含 → 每个 orchestrator 生成的 stage 都违例。
6. **SiblingScope 路径前缀写死**：`foundation/graphic/graphic_2d/` 前缀，graphic_2d 根 none-DB 静默 0 结果。
7. **profile.yaml↔VariantModel.qll 漂移**：声明 10 个 sink 名 vs 实现 22 个，无生成器同步。
8. **q5c 跨 case 假阳性**：无 case 作用域+变量绑定，把相邻 case 的 guard 误配对本 sink。
9. **E3 方法词表缺口**：`guard_absence`（确定性无 guard）无词表条目，被迫降标 `line_proximity`。
10. **I3 永远 unchecked**：Q1 不发 `q1-sibling.csv` provenance。

## v1 的有效部分（v2 可保留/复用）

- 模式 profile 框架（source/sink/guard 三元组 + seed 抽象）方向正确
- localTaint + IRGuards `effectiveGuard`（GuardCondition.controls + 同值绑定）在真实 DB 上可用（q2 14s、q3 38s）
- `VariantModel` 22-sink 名名单**实际有效**（找到 5 真 variant + 2 向量源，0 假阳性）——但它是手写硬编码，v2 须让它从种子**派生**或经 S1/Q0 **交叉验证**
- q5c 守卫不对称思路有效（须加 case 作用域）
- stage/evidence/canonical-model schema 框架可用（须修 ram_mb/canary 漂移）

## v2 的核心命题

**让"种子驱动 + 语义泛化 + 交叉验证"真正闭环**，而不是结构 shape 召回 + 手写名名单兜底。v2 须回答：如何从种子（ReadUint64(NodeId)→ClearUifirstCache(NodeId)，缺 ExtractPid 守卫）**自动派生**"uint64 是 pid-embedded uniqueId"这层语义，并据此召回同语义变体、经 Q0 交叉验证？
