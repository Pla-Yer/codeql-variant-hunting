# Acceptance Checklist

## Key A：实验有效性（机械检查，validate.py 执行）

validate.py 检查以下——不通过则 agent 必须回去补：

- [ ] `falsified_if` 非空且无占位符（TBD/N/A/TODO/unknown 被拒绝）
- [ ] 每个 `evidence_refs` ID 在 `raw-evidence/*.jsonl` 中存在
- [ ] `artifact` 文件存在且 SHA-256 匹配
- [ ] `safe_contrasts` 显式处置（provided 有 items+evidence_refs；unavailable 有 reason+search_evidence_refs）
- [ ] 候选状态不超过机械证据上限（见 state-rules.md）
- [ ] `semantic_bridge=not_required` → `relation_to_seed=direct`
- [ ] `runtime_effect` in supports → `evidence_class=L5`
- [ ] `confirmed` 状态有 `runtime_provenance`（source_revision + environment + replay_artifact_ref）

validate.py 证明 Agent 尚未提交一个结构上不可能成立的状态，不证明候选成立。

## Key B：语义有效性（独立复核，不由工具执行者自己判定）

### 假设是否真正可证伪

- [ ] `falsified_if` 中的条件是否真的可观察、可检验？
- [ ] 不是"理论上可证伪但实际无法操作"的条件？

### EvidenceRecord 是否被正确分类

- [ ] `evidence_class` 是否对应实际工具能力？（rg=L0，CodeQL AST=L1，localFlow=L2，callgraph=L3，源码审计=L4，harness/fuzz=L5）
- [ ] `supports` 值是否正确？（L0 文本能看到缺守卫→`missing_enforcement` 合理；但 L0 不能 `supports: ["runtime_effect"]`——schema 会拒绝）
- [ ] `coverage_bounded` 是否标注？（none-build DB / resolved_call_rate=partial 时必须标注）

### 查询是否实现了文字主张

- [ ] CodeQL 查询逻辑是否对应 `claim` 文字？
- [ ] source/sink 建模是否正确？（`asDefiningArgument` vs `asExpr` — 选错会连错值）

### 守卫是否真正有效

- [ ] guard 是否控制 sink？（不只是"有 guard 调用"——要检查 guard 的 return/break 是否阻止 sink 执行）
- [ ] checked-ID == sink-ID？（不只是"有 IsValidCallingPid"——要检查传入的 ID 和 sink 用的 ID 是同一个）
- [ ] **ID 字段是否多态？**（某些 `id` 字段在不同上下文下可以是不同类型——如 screenId 非 pid-encoded vs surfaceNodeId pid-encoded。变体只在 pid-encoded 类型时适用。检查 `id` 的实际语义。）
- [ ] **是否检查了全部 5 路径？**（不只写/释放路径——还有读/回调、命令、析构、getter 路径）
- [ ] **stub 无守卫时检查了 agent 层？**（某些框架在连接创建时存 `remotePid_`，传给 agent——stub 无守卫但 agent 可能有 downstream `ExtractPid(id) != remotePid` guard。检查 `remotePid_` 是否被传递且被用于比较。）

**教训：** 实验中某候选在写/释放路径有守卫→判定"已防护"。但**读/回调路径**无 guard——这是最强的可直接利用变体。**单路径验证是最危险的误判。**

### 是否共享安全不变量

- [ ] 候选与种子是否共享 `shared_invariant`？
- [ ] `semantic_bridge=proven` 时，是否有 L4 桥接证据（源码审计/独立查询/补丁对照）？

### 是否有可信可达性

- [ ] 攻击者是否真能到达 source？（不只是数据流连通——要检查 IPC 可达、权限边界）
- [ ] **检查 access verifier / permission gate** — IPC 框架可能有 access verifier（如 `IsExclusiveVerificationPassed`、`IsSystemCalling`、`CheckPermission`）。如果接口不在 verifier switch 中，default `hasPermission` 可能是 `true`——意味着所有应用可达。检查每个变体接口在 access verifier 中的 default 权限，这直接影响严重程度评估。
- [ ] 运行时现象是否确实构成安全后果？（crash 不等于安全漏洞——要有人可利用的后果）

## 盲区扫描检查清单

### 3a: 同文件兄弟扫描

- [ ] 对每个发现的变体，扫描同文件中是否有同模式的其他 case
- [ ] **教训：** 同文件兄弟可能在已发现变体附近几十行内——多次实验都漏

### 3b: Sink family 核对

- [ ] 从种子分析列出的每个 sink family，逐一显式搜索（即使 CodeQL 没命中）
- [ ] **教训：** sink family 列在 case contract 中但无人搜索——变体仍存在

### 3c: 误报排除验证

- [ ] 对每个判定"已防护"或"非变体"的候选，验证是否只检查了一个路径
- [ ] **教训：** 某候选只检查写/释放路径→判定安全→漏读/回调路径

### 3d: 放大因子搜索

- [ ] 搜索基类 no-op 守卫（`IsCallingPidValid` 基类 `return true`）
- [ ] 搜索源头无校验（source 函数实现是否做校验）

- [ ] 搜索 log-only 守卫（检查失败后是否仅日志不阻断）
- [ ] **教训：** log-only 守卫（检查失败仅记日志不阻断）是最危险的放大因子之一

## 交叉验证

- [ ] CodeQL sink → grep 验证 IPC 可达性
- [ ] grep unguarded case → codegraph 验证调用路径到达 sink
- [ ] 人工判定"已防护" → 检查全部 5 路径
- [ ] 放大因子 → CodeQL 量化影响范围

## 两钥匙关系

- Key A 不通过 → 实验无效，结果不进证据账本
- Key A 通过但 Key B 不通过 → 结果进账本，但候选不晋级
- 两钥匙都通过 → 候选可按状态规则晋级
- Key B 的"语义桥接"不通过 → 候选最多到 `static_candidate`
