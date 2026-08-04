# Acceptance Checklist

## Key A：实验有效性（机械检查，validate.py 执行）

- [ ] evidence_refs 中的每个 ID 在 `raw-evidence/*.jsonl` 中存在
- [ ] artifact 文件存在且 SHA-256 匹配
- [ ] falsified_if 非空且无占位符（TBD/N/A/TODO/unknown）
- [ ] safe_contrasts 显式处置（provided 有 items + evidence_refs；unavailable 有 reason + search_evidence_refs）
- [ ] 候选状态不超过机械证据上限
- [ ] semantic_bridge=not_required → relation_to_seed=direct
- [ ] runtime_effect → evidence_class=L5
- [ ] confirmed 状态有 runtime_provenance（source_revision + environment + replay_artifact_ref）

Key A 不通过 → agent 必须回去补证据或降级状态，再跑 validate.py。

## Key B：语义有效性（独立复核，不由工具执行者自己判定）

- [ ] 查询是否真的实现文字主张（查询逻辑对应 claim 文字）
- [ ] 守卫是否真正有效（guard 控制 sink、checked-ID == sink-ID）
- [ ] 候选与种子是否共享 shared_invariant
- [ ] 是否存在语义桥接（L4：源码审计/独立查询/补丁对照）
- [ ] 攻击者是否真能到达 source（不只是数据流连通）
- [ ] 运行时现象是否确实构成安全后果
- [ ] supports 值是否正确分类（除 runtime_effect 外的机械检查无法覆盖）

Key B 必须由独立验证者承担——可以是另一个 Agent，也可以是"确定性脚本检查 + 人工/Agent 语义复核"，但不能只接受查询作者自己的总结。

## 两钥匙关系

- Key A 不通过 → 实验无效，结果不进证据账本。
- Key A 通过但 Key B 不通过 → 结果进账本，但候选不晋级。
- 两钥匙都通过 → 候选可按状态规则晋级。
- Key B 的"语义桥接"不通过 → 候选最多到 static_candidate。
