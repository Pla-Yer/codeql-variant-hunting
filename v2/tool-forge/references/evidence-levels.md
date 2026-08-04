# Evidence Levels L0–L5

> L0–L5 是证据**类别**（证据怎样产生），不是置信度阶梯。

## 六个等级

| 等级 | 可以支持的主张 | 常用工具 | supports 值 |
|------|--------------|---------|------------|
| L0 文本 | 名称、位置、项目词汇、初步召回 | rg、源码阅读 | missing_enforcement（文本可看到缺守卫） |
| L1 结构 | AST 类型、字段身份、解析目标 | CodeQL AST、clang AST、Joern | missing_enforcement、attacker_influence |
| L2 局部关系 | 同函数控制、局部值流、别名 | CodeQL local flow、Semgrep taint | missing_enforcement、attacker_influence |
| L3 跨函数模型 | 调用链、全局流、建模可达性 | CodeQL、Joern | missing_enforcement、attacker_influence、security_consequence |
| L4 语义桥接 | 同一安全不变量、信任边界和真实效果 | 源码审计、独立查询、补丁对照 | 全部 |
| L5 运行时证明 | 可达、越权、状态变化、ASan crash | harness、IPC 测试、fuzz、sanitizer | **runtime_effect**（机械要求 L5） |

## 关键限制

- CodeQL 匹配最多直接提供 L1–L3；不能单独证明"这是漏洞"。
- fuzz crash 能提供 L5 行为证据，但不自动解释根因，不证明与种子同源。
- L3 全局流如果 source/sink 建模错误，证据价值低于 L1——等级不等于可信度。
- 字段变异查询如果没有授权语义桥接，只能是探索性 L1 证据。

## 不是置信度阶梯

错误的 source/sink 上的 L3 全局流，不如准确的 L1 结构事实。
一个结论往往需要证据**组合**（如 [L1, L3, L4]），而不是"最高等级"。

记录方式：
```yaml
# 正确 — evidence_refs 引用真实记录，validate.py 派生 profile
evidence_refs: [EV-H1-001, EV-H1-002, EV-H1-003]

# ❌ 错误 — agent 手写分数
evidence_profile: [L1, L3, L4]
highest_level: L4
```

## EvidenceRecord 的 supports 字段

`supports` 声明这条证据支持什么：

| supports 值 | 机械限制 |
|------------|---------|
| `missing_enforcement` | 无（L0 文本也能看到缺守卫） |
| `attacker_influence` | 无（Key B 判断） |
| `security_consequence` | 无（Key B 判断） |
| `runtime_effect` | **必须 evidence_class=L5** |
