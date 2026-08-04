# Budget Rules

## 查询预算

1. `codeql query compile --check-only` 先行——API 错误不得到达 DB 执行
2. 数据流查询：先在测试 DB 上通过，再在真实 DB 上跑
3. 真实 DB：先 scope 到文件/函数，再开 flow
4. 同查询超时 → **不要原样重试**，改 scope 或方法
5. 降级阶段记 `fallback_reason` 和 `limitations` in candidate YAML
6. 开 flow 前先看 `capabilities.yaml` 的 resolved_call_rate

## result_count 规则

- 超时/失败 → `result_count: "unknown"`（NEVER `0`）
- 0 混淆"无结果"与"未完成"
- validate.py 对 `"unknown"` 的 result_count 会拒绝候选晋级

## 资源限制

- 默认 `--ram=32768`（32G）——小 DB 无害，大 DB 留余量
- 32G 不是银弹——full-OH build DB (~110M LoC) 的 DataFlow 仍会超时
- AST 级查询在大 DB 上可完成（~1min），DataFlow 不行

## 停止条件

- 假设被证伪（falsified_if 命中）→ 标记 `falsified`，停止该假设
- 能力不可用且无 fallback → 标记 `blocked`
- 证据不足且超时 → 标记 `degraded`，记录 `fallback_reason`
- 候选到达 `confirmed` 或所有假设 `falsified`/`blocked` → hunt 完成
