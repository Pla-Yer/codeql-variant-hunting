---
name: forge
description: >
  FORGE (Agent 工具铸剑框架) — 控制结论的证据等级，不控制工具调用。
  用于从已知漏洞种子出发的变体分析。每条结论需要什么证据、哪种工具能产生
  这种证据、工具结果怎样验收、失败后如何降级。框架固定证据合同与验收门槛，
  Agent 决定假设、工具与查询。
---

# FORGE — Agent 工具铸剑框架

## 什么时候用

你有一个**已确认的漏洞、bug 或补丁**（CVE、内部 bug、fix commit），想找同语义的变体。

**不用**：没有已知种子（用通用安全审查）、非漏洞模式（用代码审查）、想自动化跑固定查询流水线。

## 核心原则

> FORGE 规定如何提出主张、需要什么证据以及何时可以接受；适配器负责让 Agent 驾驭具体工具；任何单一工具都不能替代语义判断。

框架**固定**的（agent 不能改）：
- 证据等级合同 L0–L5
- 假设必须有可证伪条件
- 候选状态不得超过机械证据上限
- 安全对照必须显式处置

框架**不固定**的（agent 决定）：
- 种子的根安全语义
- 本案例有哪些搜索方向、形成几条假设
- 是否需要 CodeQL；使用 AST、调用图还是数据流
- 具体查询如何编写
- 工具失败后的替代方案

## 工作流

```
种子
→ 1. 写 case.yaml（语义合同）
→ 2. 写 hypothesis-*.yaml（可证伪假设，每条声明最低证据集合）
→ 3. 按假设选工具跑实验（rg / codeql / runtime）
→ 4. 写 raw-evidence/*.jsonl（证据记录）
→ 5. 跑 python validate.py <hunt-dir>（强检查）
→ 6. 不通过 → 回去补证据或降级状态
→ 7. 写 candidate-*.yaml（候选，引用证据记录）
→ 8. 再跑 validate.py
→ 9. 通过 → 交付候选（Key B 独立复核仍需做）
```

## 四个堵截点

这些是 **schema 强制**的——agent 无法绕过，pydantic 在验证时就拒绝。

### 堵截点 1：假设必须有可证伪条件

`hypothesis-*.yaml` 的 `falsified_if` 不能为空，不能填 `TBD`/`N/A`/`TODO`/`unknown` 等占位符。

```yaml
falsified_if:
  - 所有相关入口在调用链上均存在有效 PID 绑定  # ✅ 可观察的条件
  # - TBD                                                   # ❌ 被拒绝
  # - N/A                                                   # ❌ 被拒绝
```

**但"它是否真的能证伪假设"仍由 Key B 语义复核**——schema 只检查形式。

### 堵截点 2：证据是引用集合，不是声明分数

候选的 `evidence_refs` 引用真实 EvidenceRecord ID。`evidence_profile` 是 validate.py 从引用派生的，agent 不能手写。

```yaml
# candidate-*.yaml — 正确
evidence_refs: [EV-H1-R3-001, EV-H1-RUNTIME-001]

# ❌ 被拒绝 — extra="forbid"
evidence_profile: [L5]
highest_level: L5
confidence_score: 0.95
```

EvidenceRecord 有 `supports` 字段，声明这条证据支持什么（`missing_enforcement`/`attacker_influence`/`security_consequence`/`runtime_effect`）。`runtime_effect` 要求 `evidence_class=L5`——这是唯一的 class→supports 机械检查，其余由 Key B 判断。

EvidenceRecord 可有 `artifact`（path + sha256），validate.py 检查文件存在性和 hash。

### 堵截点 3：候选状态不得超过机械证据上限

validate.py 检查候选**当前状态**是否自洽，**不检查**是否按顺序经历了每个历史状态。

| 状态 | 机械条件（全部必须满足） |
|------|----------------------|
| `exploratory` | ≥1 有效 evidence ref |
| `static_candidate` | 上述 + evidence supports 含 `missing_enforcement` + `semantic_bridge` ∈ {proven, not_required} + 如果 not_required 则 relation_to_seed=direct |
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

### 堵截点 4：安全对照必须显式处置

`case.yaml` 的 `safe_contrasts` 是判别联合——必须显式选择 `provided` 或 `unavailable`：

```yaml
# 有安全对照
safe_contrasts:
  status: provided
  items:
    - id: SAFE-01
      function: SafeHandler
      why_safe: has IsValidCallingPid guard
      evidence_refs: [EV-SAFE-01]

# 没有安全对照（必须解释 + 给搜索证据）
safe_contrasts:
  status: unavailable
  reason: 未发现修复版本或语义等价安全路径
  search_evidence_refs: [EV-SEARCH-01]
```

不能用空数组 `[]` 静默跳过。

## validate.py 检查什么、不检查什么

| 检查（机械） | 不检查（留给 Key B） |
|-------------|-------------------|
| 字段、枚举、非空约束 | 假设是否真正可证伪 |
| evidence 引用是否存在 | EvidenceRecord 是否被错误分类 |
| artifact 是否存在、hash 是否匹配 | 查询是否实现了文字主张 |
| 状态是否超过机械上限 | 守卫是否真正有效 |
| safe contrast 是否显式处置 | 是否共享安全不变量 |
| not_required 是否仅用于 direct | 运行时现象是否构成安全后果 |
| runtime_effect → L5 一致性 | supports 值是否正确（除 runtime_effect） |

> validate.py 证明 Agent 尚未提交一个结构上不可能成立的状态，不证明候选成立。

## 证据等级 L0–L5

| 等级 | 可以支持的主张 | 常用工具 |
|------|--------------|---------|
| L0 文本 | 名称、位置、词汇、召回 | rg、源码阅读 |
| L1 结构 | AST 类型、字段身份 | CodeQL、clang AST |
| L2 局部关系 | 同函数控制、局部值流 | CodeQL local flow |
| L3 跨函数 | 调用链、全局流 | CodeQL |
| L4 语义桥接 | 同一安全不变量、信任边界 | 源码审计、独立查询 |
| L5 运行时 | 可达、越权、状态变化 | harness、fuzz、sanitizer |

**L0–L5 不是置信度阶梯**——错误的 source/sink 上的 L3 全局流不如准确的 L1 结构事实。

## supports 字段

EvidenceRecord 的 `supports` 声明这条证据支持什么：

| supports 值 | 含义 | 机械限制 |
|------------|------|---------|
| `missing_enforcement` | 证明缺少有效约束 | 无（L0 文本也能看到缺守卫） |
| `attacker_influence` | 证明攻击者可控 | 无（Key B 判断） |
| `security_consequence` | 证明有安全后果 | 无（Key B 判断） |
| `runtime_effect` | 证明运行时真实效果 | **必须 L5** |

## semantic_bridge 字段

候选的 `semantic_bridge` 声明是否与种子建立了语义桥接：

| status | 含义 | 机械限制 |
|--------|------|---------|
| `proven` | 有 L4 语义桥接证据 | static_candidate 以上需要此或 not_required |
| `partial` | 部分桥接 | 不满足 static_candidate |
| `absent` | 无桥接 | 不满足 static_candidate |
| `not_required` | 不需要（仅 direct 假设） | **必须 relation_to_seed=direct** |

## 参考文档

| 文档 | 内容 |
|------|------|
| `references/codeql-guide.md` | CodeQL 怎么用、能力探针、0 结果诊断、none-build 边界 |
| `references/rg-guide.md` | rg 怎么用、L0 证据怎么写 |
| `references/runtime-guide.md` | IPC harness/fuzz 怎么用、L5 证据怎么写 |
| `references/evidence-levels.md` | L0–L5 详细定义 |
| `references/acceptance-checklist.md` | Key A + Key B 检查清单 |
| `references/state-rules.md` | 状态机规则和晋级条件 |
| `references/routing-principles.md` | 工具路由原则 |
| `references/budget-rules.md` | 查询预算和停止条件 |

## 文件结构

```
hunts/<case-id>/
├── case.yaml              # 语义合同
├── hypotheses/
│   ├── hypothesis-H1.yaml
│   └── hypothesis-H2.yaml
├── queries/               # CodeQL 查询（属于案例，不属于适配器）
│   ├── qlpack.yml
│   └── *.ql
├── runs/
│   ├── run-H1-R3-contract.yaml   # 实验前声明
│   └── run-H1-R3-results.bqrs    # 原始结果
├── raw-evidence/
│   ├── H1-R3.jsonl        # EvidenceRecord JSONL
│   └── H1-RUNTIME.jsonl
├── candidates/
│   └── candidate-C001.yaml
└── handoff.md             # 交付说明
```

## normalize_bqrs.py 用法

```bash
python normalize_bqrs.py \
    --bqrs runs/H1-R3/results.bqrs \
    --contract runs/H1-R3-contract.yaml \
    --output raw-evidence/H1-R3.jsonl \
    [--result-set "#select"]
```

run contract 格式：
```yaml
hypothesis_id: H1
run_id: H1-R3
tool: codeql
evidence_class: L3           # 这条证据的等级（agent 声明，不是脚本猜测）
supports: [missing_enforcement, attacker_influence]
query_file: queries/q1-cooccurrence.ql
```

脚本只做：调官方 CLI → 附 provenance → 输出 JSONL。
脚本不做：猜 controller/sink/guard、自动分配 L1/L2/L3、自动晋升候选。

## 禁止

- 不要跳过 validate.py 就宣布发现
- 不要在 evidence_profile 里手写 `[L5]`——用 evidence_refs 引用真实证据
- 不要用 `falsified_if: [TBD]` 占位
- 不要用空数组跳过 safe_contrasts
- 不要把 static candidate 叫 vulnerability
- 不要把 CodeQL 命中叫 confirmed（需要 L5 运行时证据）
