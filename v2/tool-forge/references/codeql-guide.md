# CodeQL Guide

## 现场学习，不背 API

每个数据库生成独立能力清单。DB 指纹：

```
源码 revision + DB scope/build mode + CodeQL CLI + cpp-all 版本 + extractor metadata
```

运行能力探针，生成 `capabilities.yaml`：

```yaml
ast_identity: pass
resolved_call_rate: partial
local_flow: pass
local_taint: fail
global_path: expensive
ir_guards: impractical
```

**能力属于具体 DB**——不可跨 DB 复用。一次失败只说明该 DB 不支持，不解释成 CodeQL 永久不支持。

## none-build DB 结论边界

C/C++ none 模式依赖推断编译单元、编译参数和 include path。自定义宏、外部依赖或生成代码较多时精度下降。

- capability profile 必须绑定 DB 指纹
- 0 结果只形成**有范围**否定结论："在此 DB 的抽取覆盖与调用解析范围内，未观察到 X"
- resolved_call_rate=partial 时，调用图结论必须标 `coverage_bounded: true`
- 宏密集/外部头缺失的 DB，AST 结论可信但值流/控制结论降级或标 `unknown`

## 查询必须从实验开始

每条查询对应一个假设。查询开发顺序：

```
controller inventory → effect inventory → guard inventory → safe contrast inventory
→ 最弱充分关系 → 更强的局部或全局流
```

用 `codeql query run` 做迭代式查询开发；成熟查询再进正式分析。

## 查询运行 + BQRS 归一化

1. 写 run contract（实验前声明 `evidence_class` 和 `supports`）：

```yaml
# runs/run-H1-R3-contract.yaml
hypothesis_id: H1
run_id: H1-R3
tool: codeql
evidence_class: L3
supports: [missing_enforcement, attacker_influence]
query_file: queries/q1-cooccurrence.ql
```

2. 运行查询：`codeql query run --database=<db> queries/q1.ql`

3. 归一化 BQRS：

```bash
python normalize_bqrs.py \
    --bqrs runs/H1-R3/results.bqrs \
    --contract runs/H1-R3-contract.yaml \
    --output raw-evidence/H1-R3.jsonl
```

脚本只调官方 CLI + 附 provenance + 输出 JSONL。
不做：猜 controller/sink/guard、自动分配 L1/L2/L3、自动晋升候选。

## 0 结果诊断

CodeQL 0 结果不等于"没有漏洞"。按顺序诊断：

1. 提取失败（seed 不在 DB）→ 修 DB 或换 DB
2. 建模失败（source/sink 节点选错）→ 改 source node 语义
3. 调用解析不全（resolved_call_rate partial）→ 标 coverage_bounded
4. 真无结果 → 记录为"在当前 DB 覆盖范围内未观察到"，进入有边界的否定

`result_count` 在超时/失败时记 `"unknown"`（不是 `0`）。

## 查询预算

1. `codeql query compile --check-only` 先行
2. 数据流查询：先在测试 DB 上通过，再在真实 DB 上跑
3. 真实 DB：先 scope 到文件/函数，再开 flow
4. 同查询超时 → **不要原样重试**，改 scope 或方法
5. 降级阶段记 `fallback_reason` 和 `limitations`
6. 开 flow 前先看 `capabilities.yaml` 的 resolved_call_rate
