# Routing Principles — 工具-维度匹配与结构盲区

> 用便宜工具形成地图，用结构工具验证关系，用运行时工具证明效果。

## 核心原则

不是"用什么工具搜索"，而是"每个维度用什么工具"。先确定维度，再选工具。

## 工具-维度匹配表

| 维度 | 正确工具 | 为什么 | 错误工具 | 失败原因 |
|------|---------|--------|---------|---------|
| **Sink** | CodeQL | 按 mutator/getter 动词 + uint64 参数 + Instance() 三维交叉匹配 | grep | 只能搜已知类名，不能按语义模式枚举 |
| **Source** | CodeQL | 枚举所有 UnmarshallingPidPlusId/ReadUint64 调用点 | grep | 函数名匹配假阳性高 |
| **Guard** | **grep** | 逐 case 文本对比守卫有无——grep 的天然优势 | CodeQL | `not exists` 在 case-block 级语义模糊，返回 0 命中 |
| **Path** | codegraph + CodeQL DataFlow | 跨函数调用链追踪 | grep | 不能跟踪调用图 |
| **Boundary** | grep | IPC stub 文件枚举 + 文本扫描 | — | — |

## 结构盲区分析

每种工具有**结构性盲区**——不是偶然遗漏，而是该工具的认知架构无法表达的维度。

### CodeQL 的结构盲区：Guard 维度

CodeQL 难以表达"这个 IPC case block 读了 uint64 但没有调用 IsValidCallingPid"这种**结构性缺失**查询。

**根因：** CodeQL 的 `not exists` 在 case-block 级别语义模糊——"没有调用 IsValidCallingPid"不等于"应该有但没有"。需要复杂的 `not exists` + `case block` 边界匹配。

**基线证据：**
- Run 2 Q2 (`FindIpcStubCacheCallMissingPidCheck`) 返回 0 命中——cache mutator 调用不在 stub 内而在命令处理路径
- Run 2 Q3 (`IpcParcelPidPlusIdWithoutCheck`) 限制在 zidl 路径，也返回 0——`UnmarshallingPidPlusId` 调用大多在命令反序列化辅助代码中
- **结论：** Guard 维度必须用 grep 逐 case 穷举

### grep 的结构盲区：Sink 维度

grep 难以系统性枚举所有"uint64 key + 无 pid 校验 + Instance() 单例"的 cache 类。

**根因：** grep 是文本匹配，不理解类继承和方法语义。只能搜已知类名，不能按方法名语义模式（mutator 动词）+ 参数类型（uint64）+ 类结构（有 Instance()）三维交叉匹配。

**基线证据：**
- Run 1 step 7 搜了所有单例，但只检查了已知的 12 个
- CodeQL Q5 发现了 Run 1 没列出的 `RSUnmarshalTaskManager::EndTask`（虽然是误报）
- **结论：** Sink 维度必须用 CodeQL 系统枚举

### 盲区的传播性

最危险的盲区不是单维度的，而是跨维度的"同文件兄弟"：

**基线证据：** V8 (`TAKE_SURFACE_CAPTURE_WITH_ALL_WINDOWS`, line 1039) 被发现后，V20 (`TAKE_UI_CAPTURE_IN_RANGE`, line 964) 在同文件、同模式、**V8 前 75 行**，但被三次运行全部漏掉。根因：搜索者在找到 V8 后认知上"关闭"了对同文件其他 case 的检查。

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
