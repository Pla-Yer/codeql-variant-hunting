# State Rules

## 候选状态机

```
exploratory
    ↓ 证明共享不变量或调用桥 (L4 语义桥接)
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
| `static_candidate` | 上述 + evidence supports 含 `missing_enforcement` + `semantic_bridge` ∈ {proven, not_required} + not_required → relation_to_seed=direct |
| `security_relevant` | 上述 + evidence 分别 supports `attacker_influence` 和 `security_consequence` |
| `confirmed` | 上述 + L5 evidence supports `runtime_effect` + `runtime_provenance`（source_revision + environment + replay_artifact_ref） |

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
| `proven` | 有 L4 语义桥接证据 | static_candidate 以上（非 direct 假设必需） |
| `partial` | 部分桥接 | 不满足 static_candidate |
| `absent` | 无桥接 | 不满足 static_candidate |
| `not_required` | 不需要（仅 direct 假设） | relation_to_seed=direct 时 |

## 假设状态机

```
forming
    ↓ 证据集齐 + Key A/B 通过
supported
    ↓ 证伪条件命中
falsified
    ↓ 证据不足且超时
blocked
```

假设可以**失败**——这是 FORGE 与 v1 的根本区别。v1 的阶段只能前进。

## 有边界的否定结论

none-build DB / resolved_call_rate=partial 的否定结论必须带 scope：

```yaml
negative_conclusion:
  scope: "在 DB <fingerprint> 的抽取覆盖与 resolved_call_rate=partial 范围内"
  finding: "未观察到 H1 所述的未绑定 PID 操作"
  coverage_bounded: true
  # 禁止声明: "代码中不存在该漏洞"
```
