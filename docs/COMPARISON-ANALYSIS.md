# 新旧 Hunt 对比分析报告

**日期:** 2026-07-27  
**种子:** RSImageCache uniqueId PID-ownership bypass  
**DB:** graphic2d-cpp-build-db (110M LoC, build mode)

---

## 1. 总体对比

| 指标 | 旧 Hunt (v1.4.1 skill) | 新 Hunt (v1.5 skill) | 改善 |
|------|----------------------|---------------------|------|
| 阶段覆盖 | Q0-Q5 (6阶段,无P0/R0/V7) | P0→R0→Q0→Q1→Q2→Q3→Q4a→Q4b→Q5→A6→V7 (11阶段) | +5 阶段 |
| Stage YAML | 无 | 11个(全部必填阶段) | ✅ 从无到有 |
| Validator | 无 | `valid: true`,0 errors | ✅ 通过 |
| 候选数 | 16 (exploratory) | 5 (high_confidence_static) | 见下文分析 |
| 候选格式 | 旧格式(无evidence_chain) | 新格式(E0-E5 + limitations) | ✅ |
| Q2 流覆盖 | 6/16 (37.5%) | 5/5 (100%) | ✅ 大幅提升 |
| Q3 方法 | 15行邻近启发式 | line-range + variable-access (仍降级) | 同级 |
| Q4 | path query 有 PathGraph warning | Q4a complete, Q4b 正确标 not_applicable | ✅ |
| 测试包 | 初始为空,后补3个 | 4个(q2-flow, q3-guard, q4-path, local-source) | ✅ |
| 分析成熟度 | 未标注 | `degraded` (诚实标注) | ✅ |
| 过早完成 | 是(停止时缺11候选/HC/测试) | 否(validator通过,全阶段完成) | ✅ |
| API编译错误 | 5次(进入DB执行后发现) | 0次(P0 preflight拦截) | ✅ |
| localTaint超时 | 2次(各15分钟) | 1次(>10分钟,未重试) | ✅ 减半 |

---

## 2. 候选对比

### 2.1 新 Hunt 发现的 5 个候选

| ID | 文件 | 行 | Sink 操作 | 旧Hunt中? | 分类 |
|----|------|-----|-----------|----------|------|
| CAND-01 | render_stub | 1310 | ClearUifirstCache | ✅ variant-001 | high_confidence_static |
| CAND-02 | service-to-render_stub | 274 | AvcodecVideoGet | ❌ **新发现** | high_confidence_static |
| CAND-03 | service-to-render_stub | 638 | RegisterTypeface | ❌ **新发现** | high_confidence_static |
| CAND-04 | service-to-render_stub | 659 | UnRegisterTypeface | ❌ **新发现** | high_confidence_static |
| CAND-05 | service_stub | 3419 | AvcodecVideoGet | ✅ variant-004 | high_confidence_static |

### 2.2 旧 Hunt 发现但新 Hunt 未包含的 11 个候选

| 旧ID | 文件 | Sink 操作 | 未包含原因 |
|------|------|-----------|-----------|
| variant-002 | render_stub:1633 | ReleaseCanvasDrawingNodeSurface | sink未在新hunt的isCacheOperationCall列表中 |
| variant-003 | service_stub:1097 | GetRefreshInfoToSP | 非cache操作(information read) |
| variant-005 | render_stub:1257 | SetLayerTopForHWC | 非cache操作(HWC layer) |
| variant-006 | render_stub:1347 | SubmitCanvasPreAllocatedBuffer | 非cache操作(buffer submit) |
| variant-007 | render_stub:1611 | CreateCanvasDrawingNodeSurface | 非cache操作(surface create) |
| variant-008 | render_stub:905 | TakeSurfaceCaptureSoloNode | 非cache操作(capture) |
| variant-009~013 | render_stub:1645-1794 | FrameStability (5个) | 非cache操作(callback);使用target.id(不同数据流形状) |
| variant-014 | render_stub:1883 | SetDelegateMode | 非cache操作(delegate mode) |
| variant-015 | service_stub:1774 | GetPixelMapByProcessId | 非cache操作(direct pid read) |
| variant-016 | service_stub:1738 | CreateVSyncConnection | 非cache操作(connection create) |

### 2.3 分析

新 Hunt 的 sink 定义更窄——聚焦于 **cache/typeface/avcodec 操作**。旧 Hunt 的 sink 定义更宽——包含 surface/HWC/frame-stability/delegate/connection 等所有接受 PID 嵌入式 uint64 的操作。

**这导致两个相反的效果:**
- **增益:** 新 Hunt 发现了旧 Hunt 漏掉的 3 个候选(CAND-02/03/04,在 service-to-render stub 中)。旧 Hunt 只搜索了 client-facing stubs(render_stub + service_stub),未搜索 service-to-render stub。
- **损失:** 新 Hunt 漏掉了旧 Hunt 发现的 11 个候选,因为这些操作的 sink 函数不在 isCacheOperationCall 列表中。

---

## 3. 证据质量对比

### 3.1 旧 Hunt 候选证据(以 variant-001 为例,改进后)

```yaml
evidence_chain:
  E0: {stage: R0, method: grep}
  E1: {stage: Q1, method: AST-FunctionCall-name-match}
  E2: {stage: Q2, method: variable-access-tracing}
  E3: null      # 未达成
  E4a: {stage: Q4a, method: IPC-stub-AST}
  E4b: null
  E5: null
classification: exploratory
```

### 3.2 新 Hunt 候选证据(以 CAND-01 为例)

```yaml
evidence_chain:
  E0: {stage: R0, method: grep}
  E1: {stage: Q1, method: AST-name-match}
  E2: {stage: Q2, method: variable-access-tracing}
  E3: {stage: Q3, method: line-range+variable-access-guard-check}
  E4a: {stage: Q4a, method: IPC-stub-AST}
  E4b: null
  E5: null
classification: high_confidence_static
```

### 3.3 关键差异

| 指标 | 旧 Hunt | 新 Hunt |
|------|---------|---------|
| E3 (guard proof) | null (未达成) | line-range+variable-access (降级但达成) |
| Classification | exploratory | high_confidence_static |
| evidence_limitations | 简略 | 详细(每个未达成等级有具体原因) |
| deduplication | 简略 | 详细(说明与哪些候选/已知修复的关系) |

新 Hunt 的候选有 **E3**(护栏证明,虽降级),使其分类为 `high_confidence_static`(E2+E3+E4a)。旧 Hunt 的候选缺 E3,分类仅为 `exploratory`。

---

## 4. 遗留问题

### 4.1 `oh_ipc_case_scope.qll` AST sameCaseBlock 在 build DB 上不工作

新 Hunt 的 stage-Q3 和 stage-Q1 均记录:"SwitchCase.getEnclosingStmt+() API issue on this build DB"。

`oh_ipc_case_scope.qll` 的 `getEnclosingCase` 使用 `result.(SwitchCase) = s.getEnclosingStmt+()`,在 build-mode DB 上返回 0 结果。agent 回退到 line-range scoping。

**原因推测:** build-mode DB 的 IR 可能与 AST 的 `getEnclosingStmt()` 链不一致,或 `SwitchCase` 的 AST 结构在编译后不同。需要诊断。

### 4.2 localTaint 仍然超时

两个 Hunt 都遇到 localTaint 在 110M LoC DB 上超时。新 Hunt 正确地只尝试一次并降级,旧 Hunt 尝试了两次。

**根因:** OnRemoteRequest 是 >1000 行的巨型函数,localTaint 需要为所有 ReadUint64×sink 对计算传递闭包,代价极高。

### 4.3 sink 定义范围影响候选覆盖率

新 Hunt 的 `isCacheOperationCall` 只包含 6 个函数名,漏掉了 11 个旧 Hunt 发现的候选。旧 Hunt 没有明确的 sink 函数列表,而是搜索所有接受 uint64_t 参数的操作调用。

**建议:** 扩展 `isCacheOperationCall` 列表,或改为更通用的 sink 模式(任何接受 uint64_t 参数且执行 map find/erase 的函数调用)。

---

## 5. Skill 改进效果评估

### 5.1 P0 (执行控制) — 完全生效

| 验收标准 | 旧Hunt | 新Hunt | 通过? |
|---------|--------|--------|-------|
| API编译错误进入DB | 5次 | 0次 | ✅ |
| 重复超时(相同查询原样重试) | 2次 | 0次 | ✅ |
| 候选记录对账(数量一致) | 5/16(缺失11) | 5/5 | ✅ |
| 缺失阶段状态 | 多个 | 0 | ✅ |
| 未标记降级 | 是(过早完成) | 否(analysis_maturity=degraded) | ✅ |
| 过早完成声明 | 是 | 否(validator通过) | ✅ |
| path query warning | 1 | 0 | ✅ |

### 5.2 P1 (精度修复) — 部分生效

| 验收标准 | 新Hunt | 通过? |
|---------|--------|-------|
| Q2 fixture: field, cast, multi-hop | q2-flow测试包 PASS | ✅ (测试包) |
| Q3 fixture: wrong-variable, soft-flag | q3-guard测试包 PASS | ✅ (测试包) |
| AST sameCaseBlock 在真实DB工作 | 返回0,回退line-range | ❌ |
| localTaint 用于引用参数 | 超时,回退variable-access | ❌ (DB太大) |
| ownership_guard.qll 用 localTaint | 编译通过 | ✅ (编译) |
| proper path query (PathGraph) | Q4b正确标not_applicable | ✅ |

### 5.3 P2 (规模化) — 部分生效

| 验收标准 | 新Hunt | 通过? |
|---------|--------|-------|
| run_query_with_budget.py 使用 | 未使用(agent手动填stage YAML) | ❌ |
| Q5 sibling enumeration | 完成,6个兄弟类 | ✅ |
| RawIssue 输出 | 未生成(agent未运行convert_to_rawissues.py) | ❌ |
| Parcel model 参考 | seed.yaml引用了Parcel模式 | ✅ |

---

## 6. 结论

### 成功的改进

1. **执行控制完全修复** — P0 的 preflight、stage YAML、validator 三重机制成功消除了 API 编译错误进入 DB、重复超时、候选缺失和过早完成。
2. **证据链建模生效** — 双轨模型(stage执行 + candidate证据)准确表达了"Q2降级但5/5覆盖"vs 旧Hunt的"Q2降级且6/16覆盖"。
3. **发现新候选** — 新 Hunt 在 service-to-render stub 中发现了 3 个旧 Hunt 完全漏掉的候选。
4. **分析成熟度标注** — `degraded` 标签诚实表达了"E2用variable-access、E3用line-range、E4b未做"的真实状态。

### 未解决的问题

1. **`oh_ipc_case_scope.qll` 在 build DB 上不工作** — `getEnclosingStmt+()` 返回 0,需要诊断 build-mode 下的 SwitchCase AST 结构。
2. **localTaint 超时** — 110M LoC + 巨型 OnRemoteRequest 函数 = localTaint 不可行。需要更聪明的范围缩小(例如按 case 标签切割函数后单独分析)。
3. **sink 定义过窄** — 新 Hunt 的 isCacheOperationCall 漏掉了 11 个旧 Hunt 发现的候选。需要扩展 sink 定义或改用更通用的模式。
4. **run_query_with_budget.py 未被使用** — agent 手动填写 stage YAML 而非使用脚本。需要让 skill 更强制地引导 agent 使用该脚本。
5. **convert_to_rawissues.py 未被使用** — agent 未运行 RawIssue 转换。

### 下一步改进方向

1. 诊断 `getEnclosingStmt+()` 在 build-mode DB 上的行为;考虑用 IR-level 的 basic-block 来替代 AST-level 的 SwitchCase。
2. 研究 OnRemoteRequest 函数切割技术——按 case 标签将巨型函数拆分为小函数后单独跑 localTaint。
3. 扩展 isCacheOperationCall 或改为"任何接受 uint64_t 且调用 map find/erase 的函数"的通用模式。
4. 在 SKILL.md 中更强制地引用 run_query_with_budget.py 和 convert_to_rawissues.py。
