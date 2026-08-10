# Budget Rules — CodeQL 健康、资源与停止条件

本文件只定义查询是否值得继续、何时缩小范围、如何记录未完成，以及资源互斥。API 与查询语义见 `codeql-guide.md`；DB 差异见对应 DB guide。

## DB 健康前置

任何真实查询前先运行健康检查：

```bash
DB=<your-db>
TELEMETRY=/opt/codeql/2.26.1/codeql/qlpacks/codeql/cpp-queries/1.7.0/Telemetry
codeql query run --database "$DB" "$TELEMETRY/DatabaseQuality.ql"
codeql query run --database "$DB" "$TELEMETRY/MissingIncludes.ql"
codeql query run --database "$DB" "$TELEMETRY/ExtractionMetrics.ql"
```

判读阈值来自 `graphic_2d-cpp-none-db` 的实测基线：

| 指标 | 健康 | 警告 | 危险 |
|---|---:|---:|---:|
| `compilations_without_errors` | >80% | 50–80% | <50%（实测 21.2%） |
| `source_files_without_errors` | >80% | 60–80% | <60%（实测 40.9%） |
| `resolved_includes` | >95% | 90–95% | <90%（实测 88.6%） |

处理规则：

- 任一指标危险：CodeQL 限制为定义层枚举和覆盖良好范围内的方法内 local flow；跨函数结论标 `coverage_bounded: true`。
- seed 依赖头出现在 `MissingIncludes`：所有相关结论标有界。
- DB 健康差且任务需要跨函数路径：切换健康 build DB、为相关模块分别生成 codebadger CPG 并交接跨模块边，或进行有界人工 trace。
- 阈值是风险门，不是不同仓库都能达到的保证；报告实际值。

## 互斥与缓存

- 同一 DB 上所有 `codeql query run` 严格串行。IMB 磁盘缓存锁会使并行运行 fatal。
- warm-up 未完成时，不在同一 DB 发起真实查询。
- 不在查询中途 `SIGKILL`；未完整落盘的缓存会让后续查询重做 setup。
- 不同 DB 的缓存不共享。换 DB 后重新评估 warm-up 成本。

## 查询预算阶梯

1. 健康检查与 seed coverage canary。
2. 编译检查；API 错误不得进入真实 DB 执行。
3. 文件/函数级 AST canary。
4. 有界 inventory，使用 `exists` 或有限 scope。
5. S1b 语义约束和去重。
6. 能力计划要求关系证明且端点 canary 有召回时，必须进入 local/global flow 或对应关系查询；预算只能促使缩 scope、分区或登记 fallback，不能静默省略该能力。
7. 冷/长查询按 `ql-mcp-playbook.md` 后台执行并轮询完整 BQRS。

数据流查询先在测试/小 DB 通过，再进入真实 DB。相同查询超时后禁止原样重试；必须缩 scope、减少全量 `count`、修改 source/sink 模型或更换工具。

能力探针必须与真实 stage 同构。实测中，`matches("OnRemote%")` 加嵌套 `exists` 的结构差异会造成探针假阴性并触发过早降级。`capabilities.yaml` 必须绑定 DB 指纹。

## result_count 与失败记录

- 完整执行且确有 0 行：`result_count: 0`，但仍须通过 `codeql-guide.md` 的覆盖→API→模式诊断才能形成有界否定。
- 超时、MCP 请求失败、后台子进程未完成、BQRS 不完整：`result_count: "unknown"`。
- `unknown` 不能作为负向证据或候选晋级依据。
- 降级时在 Candidate 写 `fallback_reason` 与 `limitations`；EvidenceRecord 写 `coverage_bounded: true`。

## 资源限制

- 默认内存预算 `--ram=32768`（32 GiB），并为系统和其他工具留余量。
- 32 GiB 不能保证 full-OH build DB（约 110M LoC）的 DataFlow 完成。
- 大 DB 上 AST 查询通常可完成（实测约 1 分钟），全局 DataFlow 可能仍超时。
- MCP 同步窗口、后台运行和 BQRS 轮询规则以 `ql-mcp-playbook.md` 为准。

## 停止条件

- `falsified_if` 命中：将对应 Hypothesis 标 `falsified`，停止该方向。
- 能力不可用且所有安全 fallback 已耗尽：将 Hypothesis 标 `blocked`，保留原因与已完成证据。
- 证据不足或查询超时但仍有静态候选：保持 Candidate 在其机械证据允许的状态，填写 `fallback_reason`/`limitations`；不存在 `degraded` Candidate 状态。
- Candidate 到达 `confirmed`，或所有 Hypothesis 均为 `falsified`/`blocked`：可以结束证据获取，但仍须完成验收与输出。
