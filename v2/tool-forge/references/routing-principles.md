# Routing Principles — 工具-维度匹配与结构盲区

> 用便宜工具形成地图，用结构工具验证关系，用运行时工具证明效果。

## 核心原则

不是"用什么工具搜索"，而是"每个维度用什么工具"。先确定维度，再选工具。

## 工具-维度匹配

匹配表见 `SKILL.md` Step 1。核心原则：不是"用什么工具搜索"，而是"每个维度用什么工具"。先确定维度，再选工具。

## 结构盲区分析

每种工具有**结构性盲区**——不是偶然遗漏，而是该工具的认知架构无法表达的维度。

### CodeQL 的结构盲区：Guard 维度

CodeQL 难以表达"这个 IPC case block 读了 uint64 但没有调用守卫函数"这种**结构性缺失**查询。

**两个层面：**
1. **直接原因（可修复）**：当前查询假设 cache mutator 调用在 stub 函数体内——但实际调用在命令处理路径，不在 stub 内。改查询位置可以部分缓解。
2. **结构限制（不可修复）**：即使改查询位置，`not exists` 在 case-block 级语义模糊——"没有调用守卫函数"不等于"应该有但没有"。判断"应该有"需要领域知识，CodeQL 无法自动推断。

**结论：** Guard 维度必须用 grep 逐 case 穷举，不能依赖 CodeQL。

### grep 的结构盲区：Sink 维度

grep 难以系统性枚举所有"uint64 key + 无 pid 校验 + Instance() 单例"的 cache 类。

**根因：** grep 是文本匹配，不理解类继承和方法语义。只能搜已知类名，不能按方法名语义模式（mutator 动词）+ 参数类型（uint64）+ 类结构（有 Instance()）三维交叉匹配。

**实验证据：**
- grep 搜索只能覆盖已知类名，实验中只检查了已知的若干个单例
- CodeQL 的三维交叉匹配发现了 grep 未列出的额外类（虽然可能含误报）
- codebadger `cpg.typeDecl.name(".*Cache.*")` 一次返回全部候选，比 grep 更系统
- **结论：** Sink 维度用 CodeQL 或 codebadger 系统枚举

### codebadger/Joern 的结构盲区：跨 CPG 调用链与覆盖率

codebadger 的 CPGQL 擅长按 AST 结构反查（参数名、类型声明），但有两个结构性盲区：

**1. c2cpg 覆盖不确定**：c2cpg 不是确定性全量解析器——目录级入选有随机性。实测中全模块 CPG（185 文件）可能整段缺失 `src/render/` 目录（0 文件）。**必须生成 CPG 后验证目标文件在其中**，否则后续所有查询都是空集。

**2. 跨 CPG 调用链断**：单 CPG scope 有限，IPC stub/proxy/pipeline agent 可能在 CPG 之外。跨进程可达性判定（"调用链是否经 IPC 入口"）无法在单一 CPG 内闭合，**必须 grep 源码补齐外部 caller**。

**codebadger 的独特强项**（grep 和 CodeQL 都做不到）：
- `cpg.method.parameter.name("uniqueId").method.fullName.l` — 按参数名反查所有方法，跨别名/格式有效
- `cpg.call.name(".*Guard.*").code.l` → 0 行 = 全 CPG 无守卫（负向证据）
- `.code` 字段即时回看方法体源码

**结论**：codebadger 适合发现阶段（枚举、负向证据、参数检索），grep/CodeQL 适合判定阶段（跨进程可达性、IPC 校验）。详见 `references/codebadger-guide.md`。

### 盲区的传播性

最危险的盲区不是单维度的，而是跨维度的"同文件兄弟"：

**实验证据：** 某变体被发现后，同文件、同模式、仅相距几十行的兄弟变体被多次实验全部漏掉。根因：搜索者在找到第一个命中后认知上"关闭"了对同文件其他 case 的检查。

**理论表述：** 搜索空间的维度不是独立的——同一文件内的 case 之间存在**认知相关性**，搜索者倾向于在找到第一个命中后停止扫描同文件。这是**维度内盲区**，需要显式扫描来消除。

## "0 结果"诊断流程

```
CodeQL 返回 0 命中
│
├─ 提取失败？ (seed 不在 DB)
│  → codeql bqrs info 检查 DB 中是否有 seed 文件
│  → 修 DB 或换 DB
│
├─ 建模失败？ (source/sink 节点选错)
│  → 检查 source node 语义 (asDefiningArgument vs asExpr)
│  → 改 source node
│
├─ 调用解析不全？ (resolved_call_rate partial)
│  → 标 coverage_bounded
│  → 不可作为全局否定
│
└─ 真无结果？
   → 记录"在当前 DB 覆盖范围内未观察到"
   → 进入有边界的否定结论
```

**0 命中 ≠ 没有漏洞。** 如果是 Guard 维度的 0 命中，换 grep。如果是 Sink 维度的 0 命中，检查查询模式是否覆盖 getter（不只 mutator）。

## 交叉验证要求

每个发现必须由**不同维度的第二个工具**验证：

| 维度 A 发现 | 维度 B 验证 | 验证内容 |
|-----------|-----------|---------|
| CodeQL sink | grep guard | 这个 sink 是否在 unguarded IPC case 中被调用？ |
| grep unguarded case | codegraph path | 这个 unguarded case 的 uint64 是否真的到达某个 sink？ |
| CodeQL source | codegraph path | 这个 source 点的数据是否流向某个 sink？ |
| 人工判定"已防护" | 全路径验证 | 是否只检查了一个路径？其他路径是否有 guard？ |
