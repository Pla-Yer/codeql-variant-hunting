# State Rules

## 候选状态机

```
exploratory
    ↓ missing_enforcement + 直接关系(not_required)或已证明语义桥
static_candidate
    ↓ 证明攻击者影响与安全后果
security_relevant
    ↓ 运行时复现或等价强证据 (L5)
confirmed
```

**禁止跳级。** validate.py 检查声明性上限——当前状态是否自洽，不检查历史过程。

## 各状态机械条件（validate.py 声明性上限检查）

validate.py 检查候选**当前状态**是否自洽——不检查是否按顺序经历了每个历史状态。

| 状态 | 机械条件（全部必须满足，累积） |
|------|----------------------|
| `exploratory` | ≥1 有效 evidence ref |
| `static_candidate` | 上述 + evidence supports 含 `missing_enforcement` + `semantic_bridge` ∈ {proven, not_required} + not_required → relation_to_seed=direct + case-level `safe_contrasts` 已显式处置 |
| `security_relevant` | 上述 + evidence 分别 supports `attacker_influence` 和 `security_consequence` |
| `confirmed` | 上述 + L5 evidence supports `runtime_effect` + `runtime_provenance`（source_revision + environment + replay_artifact_ref）；replay ref 在候选 `evidence_refs` 中，指向该 L5 record 的已哈希 artifact |

验证器报错示例：
```
C-001 声明为 confirmed，但缺少：
- L5 evidence in profile (derived: [L3])
- evidence supporting 'runtime_effect'
- runtime_provenance
请补充证据或将状态降级。
```

## semantic_bridge

| status | 含义 | 何时用 |
|--------|------|--------|
| `proven` | 有 L4 语义桥接证据 | static_candidate 以上（非 direct 假设必需）；`validate.py` 检查候选至少引用一条 L4，L4 是否真的证明同一安全不变量由 Key B 复核 |
| `partial` | 部分桥接 | 不满足 static_candidate |
| `absent` | 无桥接 | 不满足 static_candidate |
| `not_required` | 不需要（仅 direct 假设） | relation_to_seed=direct 时 |

## 假设状态机

```
forming
├─ 证据集齐 + Key A/B 通过 → supported
├─ 证伪条件命中           → falsified
└─ 能力不可用且无 fallback → blocked
```

`supported`、`falsified`、`blocked` 是对当前假设的互斥处置，不是必须依次经历的历史阶段。查询超时但仍可换工具时保持 `forming`；只有所有安全 fallback 均耗尽时才标 `blocked`。

最终运行 `validate.py` 时，`forming` 与 `blocked` 都表示 hunt 未完成；`supported` 还必须具备 hypothesis 所声明的全部 `minimum_evidence` 等级。该检查只验证等级集合，不判断证据分类或内容是否正确。

## 有边界的否定结论

none-build DB / resolved_call_rate=partial 的否定结论必须带 scope：

```yaml
negative_conclusion:
  scope: "在 DB <fingerprint> 的抽取覆盖与 resolved_call_rate=partial 范围内"
  finding: "未观察到 H1 所述的未绑定 PID 操作"
  coverage_bounded: true
  # 禁止声明: "代码中不存在该漏洞"
```

候选一旦引用 `coverage_bounded: true` 的 EvidenceRecord，或记录 `fallback_reason`，必须同时写明 `limitations`。validator 只检查限制是否存在；限制是否准确覆盖真实缺口由 Key B 复核。
