# codeql-variant-hunting v2 — 设计规格

> 状态：设计定稿，待用户 review
> 日期：2026-07-31
> 前置：v1 已冻结于 `v1-frozen` tag；失败分析见 `FAILURE-ANALYSIS.md` + `hunts/rsimagecache-ownership-hunt/RUN_RECORD.md`
> 本 spec 回应 v1 的核心失败：种子驱动 S1 + Q0 交叉验证闭环不存在；结构 shape 无法编码 pid-embedded 语义；SiblingModel 死代码。

---

## 0. 目标与非目标

**目标**：把"种子→语义泛化→变体搜索"重建为**三锚语义派生 + agent 主张/固定机器裁决**的闭环，对齐 CodeQL 原生数据流（source/sink/barrier），但承认授权检查是 sink-relative 关系而非节点级 barrier。

**非目标**：
- 不追求"agent 直接生成 CodeQL"（CodeQL 语法复杂，agent 极可能失败）。
- 不把所有语义塞进官方 sourceModel/sinkModel YAML（C/C++ 自定义模型仍 beta，标准字段面向 callable 级，不能表达位运算/字段往返/资源效果/控制依赖）。
- 不宣称 Q2/Q3 被 CodeQL 原生 barrier 完全替代——值流证明与有效 guard 验证仍存在，只是内化。

---

## 1. 架构与信任分层

每次 hunt 产 6 产物、3 层信任。**信任枢纽是先验审查算子库**：agent 只能在 IR 里引用已审查算子 + 供参，无法注入任意 CodeQL。

| 产物 | 生产者 | 信任 | 内容 |
|---|---|---|---|
| `semantic-evidence.jsonl` | 固定 CodeQL 证据查询 | 可重放机器观察 | 调用点、字段读写、值流、控制流等结构事实 |
| `grep-evidence.jsonl` | 固定 ripgrep | 可重放文本命中 | 匹配位置/文本/文件 hash |
| `context-evidence.jsonl` | 固定脚本 | 可重放源码快照 | 函数/类/近邻代码片段 |
| `semantic-model.yaml` | Agent | **不受信任主张** | 三锚语义主张，每条绑定兼容 evidence ID |
| `generated/SemanticModel.qll` | 固定编译器 | 可复现派生物 | 算子模板展开 + 证据绑定；禁止手改 |
| `generated/SemanticModel.model.yml`（可选） | 固定编译器 | 可复现派生物 | 对应 CodeQL 官方 source/sink/barrier YAML data extension（仅当语义可降维到 callable 级时） |
| `q0-validation.json` | 固定验证器 | 验收结论 | 三锚回放/正负反事实结果 |

**核心边界**：源码文本是证据；Agent 对源码文本的理解是主张。grep 只证"此文本存在"，不证数据流/控制/资源修改——后者须 CodeQL 结构事实或受审查算子解释。

**算子准入门**：算子库覆盖不了时，agent 提新算子候选 → **subagent 独立分析**（证据支撑/能力/性能）→ 入库后才能被 IR 引用。新算子不直接进 SemanticModel.qll。

---

## 2. 三锚语义模型

### 2.1 指导原则与形式定义

**指导原则**：漏洞核心是"敏感操作缺少约束"。操作是危害锚（做了什么有害的事），值语义限定 key 性质（这个 key 是不是跨进程 identity），授权是缺失的控制（有没有 caller 权限校验）。故**搜索序为 B→A→C**：先用资源操作效果召回少量敏感操作（搜索入口），再判其 key 是否 pid-embedded identity，最后判授权。

三锚语义定义（按搜索序）：

```
锚B：Resource Effect    — 该操作对共享资源执行状态修改（invalidate/delete/...），
                          按 effect 召回同类兄弟操作。  ← 搜索入口/危害锚
锚A：Identifier Semantic — 该操作的 key 是 pid-embedded uniqueId（跨进程 identity）。  ← key 限定
锚C：Authority Check    — 同一 key 的 PID 成分与 caller principal 建立授权关系，
                          且授权成功条件有效控制该操作。  ← 缺失的控制
```

变体条件（逻辑 AND 对称，但搜索驱动序为 B→A→C）：
```
B(operation) ∧ A(key, operation) ∧ IPCReachable(key) ∧ ¬EffectiveC(key, operation)
```

### 2.2 三锚各自从种子提取 + 向仓库扩展（按搜索序）

- **锚B（搜索入口）**：从种子 sink 提取"资源操作效果"（effect=invalidate_or_delete / kind=cache_entry / key_pos / mutates_shared_state）→ 按效果召回兄弟资源操作（同容器 erase/remove/clear、同底层删除原语、同资源管理器字段、同 dispatcher 其他资源命令、同类 key 查找修改）。**这是变体搜索的第一步**——先圈定少量敏感操作集，而非从海量 uint64 值出发。
- **锚A（key 限定）**：从种子提取"值是什么语义"（pid-embedded：bitshift encoding / extractor call / compose call / field roundtrip / param-return summary / getter-setter chain / parcel field）→ 对每个 B 操作的 key 反向判定是否 pid-embedded identity。
- **锚C（缺失控制）**：**独立第三锚**。从**种子的对等安全案例 / 守卫族定义**提取"调用者授权检查形式"（extractor + validator + principal + failure-action + control structure）→ 扩展仓库里哪些检查属同族授权检查、控制哪些资源操作、检查 subject 是否与 sink 用的 key 相同。

**关键术语修正**：锚C 只扩展"有效 guard 实例和 guard 形式"，**不能独立扩展"缺失点"**。"缺失"不是可直接召回的代码事实，而是集合差：
```
MissingGuardCandidates = (A→B 候选) − (被 EffectiveC 覆盖的 A→B 候选)
```

### 2.3 锚C 是 sink-relative 关系，非节点级 barrier

CodeQL 标准 barrier guard 模型描述"某函数检查某输入、返回何值时安全"。但授权检查须同时证明：checked-ID == 流入 sink 的 ID ∧ ExtractPid(checked)==CallingPid ∧ 成功分支控制当前 sink。这不是 `isBarrier(DataFlow::Node)` 能完整表达的——naive 全局 barrier 会误排：
- `if (IsValidCallingPid(id1)) { ClearCache(id2); }`（检查 id1，操作 id2）
- `bool valid=IsValidCallingPid(id); Log(valid); ClearCache(id);`（valid 未控制操作）

故锚C 编译为**关系谓词** `effectiveAuthorityCheck(DataFlow::Node sourceValue, DataFlow::Node sinkValue, Expr sinkOperation)`，在 §4 的 6c 做候选级减法。简单 validator 模式可编译为 barrier guard；复杂模式必须在 6c 做关系验证。

---

## 3. 算子库（先验审查的 CodeQL 模板）

agent 在 IR 里只能**引用算子名 + 供参**。算子按三锚分类（搜索序 B→A→C）：

### 锚B 算子（搜索入口：产出 isResourceMutation + sibling 召回）
| 算子 | IR 参数 | 模板要义 |
|---|---|---|
| `resource_effect_classifier` | `effect, kind, key_pos, mutates_shared_state` | 从种子 sink 归纳效果 |
| `same_container_mutation_witness` | `container_expr` | 同 cache/map 的 erase/remove/clear |
| `same_delete_primitive_witness` | `primitive` | 同底层删除原语 |
| `same_resource_manager_field_witness` | `field` | 修改同资源管理器字段 |
| `same_dispatcher_witness` | `dispatcher` | 同 dispatcher 其他资源命令 |
| `same_key_lookup_mutation_witness` | `key_kind` | 同类 key 查找+修改共享资源 |

### 锚A 算子（key 限定：产出 isPidEmbeddedId 的 disjunct）
| 算子 | IR 参数 | CodeQL 模板要义 |
|---|---|---|
| `bitshift_encoding_witness` | `shift_bits` | `id >> 32` / `(pid<<32)\|local` 构造 |
| `extractor_call_witness` | `func, arg_pos` | ExtractPid 调用点第 N 参 |
| `validator_call_witness` | `func, arg_pos` | IsValidCallingPid 的 checked 参 |
| `authority_source_witness` | `func` | GetCallingPid 源 |
| `compose_call_witness` | `func, out_pos` | ComposeUniqueId 输出 |
| `field_roundtrip_witness` | `field` | 值流入/出同字段 |
| `param_return_summary_witness` | — | 经函数参数/返回值摘要传递 |
| `getter_setter_chain_witness` | `object_id_field` | 同对象 ID getter/setter/constructor 链 |
| `parcel_field_witness` | `field` | 同一协议/IPC parcel 字段 |

### 锚C 算子（产出 effectiveAuthorityCheck 关系）
| 算子 | IR 参数 | 模板要义 |
|---|---|---|
| `authority_check_witness` | `extractor, validator, principal` | `ExtractPid(id)==CallingPid` 或等价 |
| `subject_identity_witness` | — | checked-ID 与 sink-ID 同值 |
| `control_dependency_barrier` | — | IRGuards `GuardCondition.controls(sinkBlock)` |

### 算子注册表（约束编译器校验）

每个算子在注册表固定 `accepted_evidence_kinds` + `required_bindings`。编译器不只校验 evidence ID 存在，须校验 `operator 类型 × evidence fact_kind × 参数绑定` 三者相容：
```yaml
operator: extractor_call_witness
accepted_evidence_kinds: [resolved_callable, resolved_call_site]
required_bindings: [callable_ref, argument_position]
# 校验：EV-102.fact_kind ∈ accepted_kinds ∧ EV-102.callable==ExtractPid ∧ EV-102.argument_count>0 ∧ 类型相容
```
否则 agent 可引用无关 evidence 满足形式要求。

### IR 引用机制（semantic-model.yaml 示例）
```yaml
identifier_semantics:
  label: pid_embedded_unique_id
  witnesses:                                  # OR-disjunct
    - {operator: extractor_call_witness, evidence_ref: EV-102, params: {func: ExtractPid, arg_pos: 0}}
    - {operator: bitshift_encoding_witness, evidence_ref: EV-077, params: {shift_bits: 32}}
resource_effect:
  effect: invalidate_or_delete
  kind: cache_entry
  key_pos: 0
  recall:
    - {operator: same_container_mutation_witness, evidence_ref: EV-210, params: {container_expr: "RSImageCache::Instance()"}}
authority_check:
  form: {operator: authority_check_witness, evidence_ref: EV-301, params: {extractor: ExtractPid, validator: IsValidCallingPid, principal: GetCallingPid}}
  subject_identity: {operator: subject_identity_witness}
  control: {operator: control_dependency_barrier}
```

---

## 4. 证据层（多模态，受信任）

```
evidence/
├── semantic-evidence.jsonl   # CodeQL 结构事实
├── grep-evidence.jsonl       # 文本命中（pattern/file/line/matched_text/source_hash）
├── context-evidence.jsonl    # 固定源码快照（函数/类/近邻）
├── evidence-manifest.json    # DB/source/query/hash
└── capabilities.yaml         # 能力探针结果
```

### 4.1 信任边界
- **semantic-evidence**：CodeQL 抽取的调用/字段/值流/控制流——可重放机器观察。
- **grep-evidence**：ripgrep 命中——可重放文本命中。只证"此文本存在"。
- **context-evidence**：固定脚本截取的函数/类/近邻——可重放源码快照。
- **semantic-model.yaml**：Agent 对上述证据的语义解释——**不受信任主张**。

grep 能支撑：命名约定/注释/宏定义/dispatcher 表/同类函数/CodeQL 未解析的间接调用/资源管理器字段/测试用例。但不能证数据流/guard 控制/函数确实改共享资源——这些须 CodeQL 结构事实或受审查算子。

### 4.2 not_observed ≠ absent
证据受 DB 构建覆盖/调用解析率/宏模板/指针间接/capability probe/查询覆盖限制。`没找到 guard evidence` 首先表 `guard_status=not_observed`；只有完成候选级检查后才升级为 `absent`。C/C++ 数据流对指针值与指针指向内容用不同节点，选错节点或缺 additional flow step 会致结果不完整。

### 4.3 原则
> Agent 的每项语义主张必须绑定与相应算子类型兼容的机器证据或源码证据；证据证明代码事实存在，算子负责解释该事实是否支持某种 sibling 语义。Agent 对上下文的自然语言理解仍属于不受信任主张。

---

## 5. 阶段协议（替换 v1 的 P0..V7）

```
1. seed-intake
   Agent 读漏洞种子 + 锚C 对等安全案例，产 anchor-claims 草稿（不受信任）。

2. evidence-extract
   固定 CodeQL 查询 + ripgrep + 上下文提取并行，产结构事实/文本命中/源码快照 + capabilities.yaml。

3. agent-induce
   Agent 产 semantic-model.yaml：A/B/C 三锚主张均绑定兼容 evidence ID（编译器校验 operator×fact_kind×binding）。

4. compile
   固定编译器展开已注册算子 + 绑定证据 → generated/SemanticModel.qll（禁手改）。

5. q0-validate  ★强制 promotion gate（非可选）
   A 回放漏洞种子（pid-embedded 正例）；
   B 回放漏洞种子资源操作；
   C 回放对等安全案例（有效守卫）；
   验证 C 不误判无控制关系的 validator 调用为有效检查；
   A/B/C 负例不被误命中；
   生成查询在预算内运行。
   对无守卫种子：A/B 回放漏洞种子，C 回放对等安全案例；最终查询报告种子、不报告对等安全案例。

6. semantic-variant-search  （协议层塌缩，内部 3 子步，B 驱动）
   6a B-expand        — 按资源效果召回敏感操作（搜索入口/危害锚，先圈定少量敏感操作集）
   6b A-qualify        — 对每个 B 操作，反向追溯其 key：是否 pid-embedded identity（A）且来自攻击者可控源（IPC 可达）
   6c C-subtract       — 对每个 B+A 候选做 EffectiveC(key, operation) 减法（sink-relative 关系验证，非节点 barrier）

7. candidate-proof  （能力驱动，非硬绑 localTaint+IRGuards）
   E2 值流证明：preferred global path；fallback localFlow/localExprFlow/registered summary/AST def-use；unavailable→unknown
   E3 控制证明：preferred Guards/IRGuards controls；fallback AST early-return/branch dominance；unavailable→unknown
   补 IPC 可达性 + 资源共享属性；结论 checked/unchecked/unknown。

8. assemble-validate
   物化候选、证明路径、锚命中理由、能力限制、最终分类。
```

### v1 阶段处置
| v1 阶段 | v2 处理 |
|---|---|
| S1 结构 shape 召回 | **删除**，由三锚语义扩展替代 |
| Q1 source/sink 共现 | **删除**，由 A→B 数据流替代 |
| Q2 localTaint | 不再独立主流程阶段，保留为候选路径证明/fallback（内化） |
| Q3 effectiveGuard | 不再独立人工分类阶段，**必须保留为 6c sink-relative 固定验证**（内化） |

真正被淘汰的是结构 shape 召回与共现配对；值流证明与有效 guard 验证仍存在，只是被内化，**非**被原生 barrier 完全替代。

---

## 6. 复用 v1 / sunset

**保留/复用**：
- profile 框架（source/sink/guard 三元组 + seed 抽象）方向正确。
- localTaint + IRGuards `effectiveGuard`（GuardCondition.controls + 同值绑定）在真实 DB 可用（v1 实测 q2 14s、q3 38s）——作为 6c/7 的能力驱动 fallback。
- canonical-model / evidence-levels / confidence-taxonomy schema 框架（须修 ram_mb/canary 漂移、加 guard_absence 方法词）。
- q5c 守卫不对称思路（须加 case 作用域 + 变量绑定 + subject-identity）——其实质即锚C。

**sunset**：
- S1a/S1b 结构 shape 召回（`SiblingShapes.qll` 的 `uint64_key_no_calling_pid`/`writable_first_lvalue_ref`）。
- `SiblingModel.qll` callsite-exact 物化（死代码）。
- `VariantModel.qll` 手写 22-sink 名名单（由三锚派生替代）。
- `probe_localtaint_seed.ql`（假阴性，须重写为与真实 stage 查询同构）。
- canary 的 `api_qualified_name` 精确匹配（改 `base_name` 或 fixture_only）。

---

## 7. v1 失败 → v2 修复映射

| v1 失败（RUN_RECORD §） | v2 修复 |
|---|---|
| 设计闭环断裂：S1 种子无关、Q0 不验证 S1（§16） | 三锚从种子提取+扩展；Q0 强制回放三锚正负反事实 |
| 结构 shape 无法编码 pid-embedded 语义（§16，112 假阳性） | 锚A 多证据派生 `isPidEmbeddedId` refinement type |
| VariantModel 手写名名单+与 profile.yaml 漂移（前次发现） | 锚B 按资源效果召回，非名名单；算子从种子派生 |
| probe 假阴性致 Q2/Q3 过早降级（§2.5） | 阶段7 能力驱动（preferred/fallback/unavailable），不硬绑某 API |
| canary 真实 DB 永不 exit 0（§11.3） | Q0 用 base-level 回放（非 qname 精确匹配） |
| orchestrator/validator schema 漂移 ram_mb（§11.2） | v2 schema 重定 |
| q5c 跨 case 假阳性（§10.1） | 锚C 加 subject_identity + control_dependency，sink-relative 关系 |

---

## 8. 待决问题（实现期细化）

1. 算子库初版覆盖度：锚A 9 类证据、锚B 6 类召回、锚C 3 类——哪些先实现？
2. IR schema 的 JSON Schema 约束 + 编译器错误信息。
3. Q0 反事实构造：对等安全案例如何自动选取（种子的同函数有守卫 case 块）？
4. 6b A-qualify 用 backward（B key→A 源）还是 forward（A→B）数据流，global 还是 local（按 capabilities.yaml 选）。
5. agent-induce 的 prompt 工程：如何让 agent 产受约束 IR 而非自由文本。
