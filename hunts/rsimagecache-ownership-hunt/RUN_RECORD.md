# 运行记录报告 — RSImageCache ownership-guard 变体狩猎（全量版）

> 用途：用于改进 `codeql-variant-hunting` skill。逐阶段给出**精确命令**与**实际运行结果**，并标注问题与改进指令（§14 汇总）。
> 狩猎目录：`/srv/workspace/G2D-Sec/g2d-discovery-run/codeql/hunts/rsimagecache-ownership-hunt/`
> DB：`/srv/workspace/G2D-Sec/g2d-discovery-run/codeql/rosen-cpp-none-db`（**none/nobuild 模式**，baseline 991 442 LoC）
> 模式：`ipc-ownership-guard`；种子：`ClearUifirstCache`（`rs_client_to_render_connection_stub.cpp`，无 ownership guard）
> 最终状态：`analysis_maturity: degraded`；**5 个候选 `high_confidence_static`/`promoted` + 2 个 `static_candidate`/`unresolved`**；验证器 6 个错误（全部为 canary 限定名不匹配，真实 DB 上不可修复）。

---

## 1. 环境

```bash
codeql version    # CodeQL 2.26.1, /opt/codeql/2.26.1/codeql
codeql database print-baseline /srv/workspace/G2D-Sec/g2d-discovery-run/codeql/rosen-cpp-none-db
# → Counted a baseline of 991442 lines of code for cpp.
```
> 注：`codeql database info / print-source-files / print-source-archive` 在 2.26.1 下均报 `Unmatched arguments`（§14 指令 1）。
> 用户给了两个 DB：`graphic2d-cpp-build-db`（build 模式，DataFlow 死区，本 skill §2 明确不用）与 `rosen-cpp-none-db`（none 模式，本 run 全程使用后者）。

种子定位（build-tree 参考行，会漂移）：
```bash
cd <OH_ROOT>/code/foundation/graphic/graphic_2d
grep -rln "OnRemoteRequest" --include="*_stub.cpp" .                # 命中 38 个 stub
grep -n "ReadUint64\|ClearUifirstCache\|ExtractPid\|IsValidCallingPid" \
  rosen/modules/render_service/core/transaction/zidl/rs_client_to_render_connection_stub.cpp
# 1305: if (!data.ReadUint64(nodeId))     ← 源
# 1310: ClearUifirstCache(nodeId);        ← sink，无 guard（对照 466 行有 IsValidCallingPid）
# 263: bool IsValidCallingPid(pid_t, pid_t callingPid)   ← 守卫族定义
```

---

## 2. P0 — Preflight

### 2.1 init hunt workspace
```bash
cd /root/.config/opencode/skills/codeql-variant-hunting
python scripts/init_hunt.py \
  --pattern ipc-ownership-guard \
  --output /srv/workspace/G2D-Sec/g2d-discovery-run/codeql/hunts/rsimagecache-ownership-hunt \
  --seed-id rsimagecache-clearuifirst-unguarded \
  --seed-file rs_client_to_render_connection_stub.cpp \
  --source-function RSClientToRenderConnectionStub::OnRemoteRequest \
  --database /srv/workspace/G2D-Sec/g2d-discovery-run/codeql/rosen-cpp-none-db \
  --database-mode none \
  --repository OpenHarmony/graphic_graphic_2d \
  --auto-locate-seed --sink ClearUifirstCache --source-api ReadUint64
```
**结果**：`Auto-located seed line(s): [1284]`（DB 行 1284；build-tree 1305，漂移 21 行）；初始化 16 个 .ql。

> §14 指令 2：`--seed-file` 内部用 `f.getBaseName()={sf}` 匹配，须传**裸文件名**（含扩展名），但 `--help` 未注明。

### 2.2 spec/API smoke（S1a 前置门）
```bash
python scripts/run_spec_api_smoke.py \
  --db /srv/workspace/G2D-Sec/g2d-discovery-run/codeql/rosen-cpp-none-db \
  --search-path <hunt>/queries
# → SMOKE OK: 385233 positive rows
```

### 2.3 scope-path format probe（S1a 前置门）—— 并行触发 IMB 锁
```bash
# 第一次：与 2.2 并行执行 → 失败
codeql query run --database=.../rosen-cpp-none-db --ram=32768 ./scope_path_format_probe.ql
# → A fatal error occurred: Error initializing the IMB disk cache:
#   the cache directory is already locked by another running process. .../.lock
# 串行重跑 → 通过：getRelativePath() 均无前导 '/'（如 modules/render_service/.../rs_client_to_render_connection_stub.cpp）
```
> §14 指令 3：**CodeQL 同 DB 不可并行**（IMB 磁盘缓存互斥锁）；skill §2 应明确警告所有 `codeql query run` 严格串行。

### 2.4 capability probing（P0 强制）—— 单命令超时，须分批 `--resume`
```bash
python scripts/probe_capabilities.py --db ... --hunt-dir <hunt> --timeout 300   # 超过 bash 120s 默认上限被 kill
# 分批：
python scripts/probe_capabilities.py ... --timeout 300 --probes probe_resolved_call_rate,probe_switchcase_scope --resume
# → [resolved_call_target_rate] 0.9979 ok ; [switch_case_scope] 378 supported
python scripts/probe_capabilities.py ... --timeout 300 --probes probe_localtaint_seed --resume
# → [local_taint_seed] timeout   ← ★ 假阴性，见 §2.5
python scripts/probe_capabilities.py ... --timeout 300 --probes probe_irguards_dominance --resume
# → [irguards_dominance] 6503 supported
python scripts/probe_capabilities.py ... --timeout 300 --probes probe_field_output_flow,probe_path_query_actual --resume
# → [field_output_flow] 0 unsupported ; [path_query_actual] 2 supported
```
**能力矩阵**：`resolved_call_target_rate=0.9979`、`switch_case_scope=supported`、`irguards_dominance=supported`、`path_query_actual=supported`、`field_output_flow=unsupported`、`local_taint_seed=timeout`。

### 2.5 ★ `local_taint_seed` 假阴性 —— 本次最严重的 skill 缺陷

P0 探针 `probe_localtaint_seed.ql` 报 `local_taint_seed=timeout`，初看暗示“localTaint 在该 DB 巨型 OnRemoteRequest 函数上不可用”。**但实测为假**：profile 的真实 `q2-local-taint.ql`/`q3-guard.ql` 在**同一 none-DB** 上 10–38s 跑通（§7、§8）。

根因（`references/capability-probes/probe_localtaint_seed.ql`）：
```ql
from DataFlow::Node src, DataFlow::Node sink, Function enclosing
where enclosing.getName().matches("OnRemote%") and        // ← 匹配所有 38 个 stub 的 OnRemoteRequest
  isSource(src) and src.asDefiningArgument().getEnclosingFunction() = enclosing and
  exists(FunctionCall fc2 | fc2.getTarget().getName()="ClearUifirstCache" and   // ← 嵌套 exists join
    fc2.getEnclosingFunction()=enclosing and sink=DataFlow::exprNode(fc2.getArgument(0))) and
  TaintTracking::localTaint(src, sink)
```
- `enclosing.getName().matches("OnRemote%")` 匹配**所有** OnRemoteRequest 函数，非只种子函数；
- 嵌套 `exists(… ClearUifirstCache …)` 与外层 from 产生 join，放大开销；
- 对每个函数枚举所有 ReadUint64 源 × ClearUifirstCache sink 做 localTaint。

而 `q2-local-taint.ql` 用 clean from-clause（`source.getEnclosingFunction()=enclosing and sink.getEnclosingFunction()=enclosing`，单函数配对），10s 跑完。

> §14 指令 4（最高优先）：修复 `probe_localtaint_seed.ql`——改 clean from-clause 单函数配对（同 q2-local-taint.ql），或按 seed_file/seed_line 只匹配种子函数。否则 P0 能力矩阵误判 localTaint 不可用，触发整个 Q2/Q3 降级链。本次正是因此一度过早降级，后经实测更正（见 §7/§8）。

> §14 指令 5：budget-protocol 的“small none-DB localTaint ~40s”应改为“取决于目标函数 CFG 大小，非 DB 大小”——本 DB 991K LoC 很小，但 OnRemoteRequest 巨型 switch 的 localTaint 仍 10–38s；P0 探针结果须用**真实 stage 查询**复核。

---

## 3. R0 — Text Recall（grep，非 CodeQL）
```bash
grep -rln "OnRemoteRequest" --include="*_stub.cpp" .                 # 38 个 stub
grep -rn "ClearUifirstCache|RegisterTypeface|AvcodecVideoGet|AvcodecVideoStop|UnRegisterTypeface|HasTypeface" \
  --include="*_stub.cpp" .
# → 缓存 sink 集中于 3 个 stub：
#   rs_client_to_render_connection_stub.cpp:1310 ClearUifirstCache
#   rs_client_to_service_connection_stub.cpp:2133/2165/2192/3405/3419 (Typeface+Avcodec)
#   rs_service_to_render_connection_stub.cpp:260/274/638/659 (Avcodec+Typeface)
grep -rn "ReleaseDrawingImageCache|GetDrawingImageCache|ReleasePixelMapCache|GetPixelMapCache" --include="*.cpp" .
# → RSImageCache 操作仅出现在 test/fuzz/unittest，不在 stub 中——非直接 IPC 可达
grep -rn "ExtractPid|IsValidCallingPid" --include="*.h" --include="*.cpp" . | grep -v "/test/\|/tests/\|/fuzz"
# → 守卫族定义于 rs_client_to_render_connection_stub.cpp:263 IsValidCallingPid
```
**结果**：R0 `result_count=3`（源/sink/guard 三类均在）；RSImageCache ops 非 IPC 可达，IPC 可达面为 Uifirst/Typeface/Avcodec。

---

## 4. S1a — Sibling shape inventory（AST 回忆）

### 4.1 第一次运行 —— 静默 0 结果（scope 路径前缀不匹配）
```bash
python scripts/run_hunt.py execute --db ... --query queries/s1a-sibling-shape-inventory.ql \
  --stage S1a --method ast-shape-recall --scope stub-scope --hunt-dir <hunt> --timeout 600 --ram 32768
# → Done in 22s ; 0 results
```
根因：`SiblingScope.qll`（`generate_sibling_scope.py` 从 profile 生成）写死 `foundation/graphic/graphic_2d/%_stub.cpp`，但该 none-DB 的 `getRelativePath()` 返回 graphic_2d **根相对路径**（`modules/render_service/...`，无 `foundation/graphic/graphic_2d/` 前缀）→ 全部不匹配。

> §14 指令 6（高优先）：`generate_sibling_scope.py` 无 `--source-root` 选项；scope 前缀写死于 profile。否则**任何 graphic_2d 根 none-DB 都会静默 0 结果**——若不是先跑 scope_path_format_probe 看了路径格式，会直接误判“无兄弟”。

### 4.2 修复 SiblingScope.qll（裁掉前缀，保留语义）后重跑
```ql
// 改为：
fc.getLocation().getFile().getRelativePath().matches("%_stub.cpp")
or ...matches("%/%_stub.cpp")
```
```bash
python scripts/run_hunt.py execute ... --stage S1a --scope stub-scope-dbroot-adapted ...
# → Done in 39s ; 1083 results (905 source + 178 sink)
```

---

## 5. S1b — Sibling classify + 原子物化
```bash
python scripts/run_hunt.py execute ... --query queries/s1b-sibling-classify.ql --stage S1b --method ast-classify ...
# → Done in 39s ; 1083 results ; keep=613 (451 SOURCE_KEEP + 162 SINK_COOCCURRENCE_CANDIDATE) / drop=470
python scripts/materialize_sibling_model.py <hunt>
# → exit 0；stage-S1b.yaml status=complete, materialization_status=complete
#   SiblingModel.qll 1228 个 matchesCandidate_ 子句；manifest model_hash=18930e63a6db9d1ce069dbe5f4dfbf784f767c0d0c41e0781fcc415a9c4946d4
```

---

## 6. Q0 / Q1
```bash
# Q0 种子回忆
python scripts/run_hunt.py execute ... --query queries/q0-seed-recall.ql --stage Q0 --method ast-seed-anchor ...
# → 1 result：OnRemoteRequest, rs_client_to_render_connection_stub.cpp, src@1284 ReadUint64, sink@1289 ClearUifirstCache

# Q1 共现（候选集，E1）
python scripts/run_hunt.py execute ... --query queries/q1-cooccurrence.ql --stage Q1 --method ast-cooccurrence ...
# → 582 results；sink 分布：RegisterTypeface 188 / AvcodecVideoStop 94 / AvcodecVideoGet 94 / UnRegisterTypeface 94 / HasTypeface 82 / ClearUifirstCache 30
```

---

## 7. Q2 — Local flow（E2）—— localTaint PROOF（§2.5 假阴性更正后）

按 §2.5 更正，localTaint 在该 none-DB **可用**，直接用 profile 的 `q2-local-taint.ql`（clean from-clause 配对）：
```bash
python scripts/run_hunt.py execute ... --query queries/q2-local-taint.ql --stage Q2 --method localTaint ...
# → Done in 14s ; 8 results（E2 PROOF-tier）
```
8 对（ReadUint64 源）：ClearUifirstCache@1289、AvcodecVideoGet@274、RegisterTypeface@638、UnRegisterTypeface@659（rs_service_to_render）；HasTypeface@2132、RegisterTypeface@2164、UnRegisterTypeface@2191、AvcodecVideoGet@3403（rs_client_to_service）。

### 7.1 向量源补查（AvcodecVideoStop 用 ReadUInt64Vector，在 ReadUint64 源模型外）
`AvcodecVideoStop` 用 `ReadUInt64Vector(&uniqueIdList)`，`isReadUint64Call` 不匹配，Q1/Q2 全部漏掉。
```bash
# q2-local-taint-vec.ql（localTaint，向量源）
codeql query run ... ./q2-local-taint-vec.ql   # 6.7s, 0 results  ← localTaint 无法穿透 vector 填充
# q2-vector-access.ql（variable-access 同变量绑定，剥离 & 用 Operation.getAnOperand()）
codeql query run ... ./q2-vector-access.ql    # 2 results：rs_service_to_render 254→260、rs_client_to_service 3383→3389
```
故 C6/C7（AvcodecVideoStop）E2 = `variable_access`（bounded，非 proof）。

> §14 指令 7：源模型 `isReadUint64Call` 仅匹配 `ReadUint64`；`ReadUInt64Vector`（向量源）在 Q1/Q2 全漏，仅 q5c 跨 case 启发式才 flag 到。建议把 `ReadUInt64Vector` 加入源模型。另：`&x` 的 CodeQL 类型在该 CLI 是 `Operation`（`AddressOf`/`UnaryOp` 均不可解析），cpp-query-playbook 应补“address-of 取操作数用 `Operation.getAnOperand()`”。

---

## 8. Q3 — Guard proof（E3）—— IRGuards PROOF（localTaint 配对 + effectiveGuard）

直接用 profile 的 `q3-guard.ql`（localTaint 配对 + `effectiveGuard`[GuardCondition.controls + localTaint 同值绑定]）：
```bash
python scripts/run_hunt.py execute ... --query queries/q3-guard.ql --stage Q3 --method IRGuards-dominance ...
# → Done in 38s ; 5 UNGUARDED results（E3 PROOF-tier）
```
5 无守卫：ClearUifirstCache@1289、AvcodecVideoGet@274、RegisterTypeface@638、UnRegisterTypeface@659、AvcodecVideoGet@3403。

set-difference 另一半（GUARDED 集）：
```bash
python scripts/run_hunt.py execute ... --query queries/q3-verify-guarded.ql --stage Q3guarded ...
# → Done in 38s ; 3 GUARDED results → excluded_with_proof（IRGuards effectiveGuard，非仅源码阅读）
```
3 有守卫（rs_client_to_service/render_server，均 `if (IsValidCallingPid(ExtractPid(uniqueId), callingPid))` 包裹 sink）：HasTypeface@2132、RegisterTypeface@2164、UnRegisterTypeface@2191。

**Q3 result_count = 5 + 3 = 8**（全部 Q2 对均带 E3 proof；set-difference 完整）。

### 8.1 向量源 Q3（AvcodecVideoStop）
`q3-guard.ql` 用 `isReadUint64Call`（不含向量源），C6/C7 用补充的 `q3-guard-minimal-vec.ql`（窗口内 guard-ABSENCE）：
```bash
codeql query run ... ./q3-guard-minimal-vec.ql   # 8.5s, 2 results（rs_service_to_render 260、rs_client_to_service 3389 均无守卫）
```
C6/C7 的 E3 = `line_proximity` tier（guard-absence，非 IRGuards proof）。

### 8.2 失败的降级 Q3 尝试（供 skill 改进参考）
在确认 localTaint 可用前，曾尝试纯 AST 降级 Q3（均因 `getParent+()`/`getEnclosingCase()` join 在巨型 switch 上过贵）：
```bash
# q3-guard-degraded.ql（variable-access + sameCaseBlock + if 条件 join）→ 600s 超时被 kill
# q3-guard-lineprox.ql（去 case 遍历，保留 exists(IfStmt|getParent+) join）→ 300s 超时
# q3-guard-minimal.ql（去掉 if join，纯窗口 guard-absence）→ 8.2s, 5 results（与 q3-guard.ql 一致）
```
> §14 指令 8：budget-protocol 应明确——localTaint 真不可用时，Q3 降级路径是“窗口内 guard-ABSENCE”（确定性无 guard），**勿用** sameCaseBlock 或 if 条件 join（巨型 switch 上 600s/300s 超时）。建议模式随附 `q3-guard-absence-minimal.ql` 作为 fallback 一等公民。

> §14 指令 9（E3 方法词表缺口）：canonical-model 的 confidence_taxonomy 仅 `line_proximity`（启发式）与 IRGuards/Dominance（proof）。“guard-absence”（窗口内确定性无 guard）逻辑上强于 line_proximity，但无词表条目；为过 ceiling 检查不得不降标为 `line_proximity`（低估）。建议新增 `guard_absence` 方法。

---

## 9. Q4a — Boundary（E4a）
手写 `q4a-boundary.ql`（确认源在 OnRemoteRequest override + data 参数）：
```bash
# 第一次：getReceiver()/getAccess() 不可解析 → 改为 enclosing.getParameter(1).getName()="data"
python scripts/run_hunt.py execute ... --query q4a-boundary.ql --stage Q4a --method IPC-Parcel-boundary ...
# → Done in 25s ; 5 results（5 个 ReadUint64 候选确认在 IPC Parcel 信任边界）
```
5 候选（C1-C5）E4a 达成。C6/C7（向量源）未单独跑 Q4a，但其 case 块同在 OnRemoteRequest + data 参数，E4a 结构性成立（S1b entry_contract 已验）。

---

## 10. Q5 — Completeness challenge
```bash
# 6 个 q5 子查询均 AST 级（grep 确认无 localTaint/sameCaseBlock）
for q in q5a q5b q5c q5d q5e q5f; do codeql query run ... $q.ql; done
# q5a-unclassified-sinks: 84 行
# q5b-unknown-composite-id-consumers: 0
# q5c-guard-asymmetry: 7 行  ← 见 §10.1
# q5d-alternative-flow-shapes: 0
# q5e-new-stub-discovery: 0
# q5f-sibling-coverage: 222 行
```

### 10.1 q5c 矛盾解决（重要）
q5c 报：`AvcodecVideoGet — GUARDED in rs_client_to_service@3403 but UNGUARDED in rs_service_to_render@274`。
但 §8 的 `q3-guard.ql`（localTaint + effectiveGuard，proof-tier）判定 rs_client_to_service@3403 为 **UNGUARDED**。读源码（build-tree 3412-3425）确认该 case 块**无任何 ExtractPid/IsValidCallingPid** → UNGUARDED。

根因：**q5c 无 case 作用域、无变量绑定**，把**相邻 case 块**的 guard 误配对本 sink（跨 case 假阳性）。同样 AvcodecVideoStop 的“GUARDED in rs_client_to_service”也是假阳性。

但 q5c 真实命中：RegisterTypeface/UnRegisterTypeface 的守卫不对称（render_server 有守卫、render_process 无）为**真**；并额外 flag 了 AvcodecVideoStop（向量源）在 render_process 无守卫。

> §14 指令 10（高优先）：q5c 被定位为“独立 name-family oracle”，但会产出错误 GUARDED 分类（跨 case 假阳性）。建议给 q5c 加 case 作用域 + 变量绑定；或在 skill 文档明确“q5c 的 GUARDED 标签须与 Q3（localTaint+effectiveGuard）交叉验证，不可单独采信”。

### 10.2 q5a 解读
84 个未分类 sink：多为 ScreenId 基（GetBrightnessInfo(screenId) 等——ScreenId 不嵌入 PID，parcel-model.md 已说明，正确排除）；子集用 id/nodeId 可能 PID-embedded（GetBitmap、SetLayerTopForHWC、SetWindowContainer、UnRegisterSurfaceTransactionListener、SetDelegateMode、GetRealtimeRefreshRate 等）——未来 sink 模型扩展候选，非本次漏判。

---

## 11. A6 / V7

### 11.1 A6 候选物化（7 个 candidates/*.yaml）
生成脚本：`/tmp/opencode/gen_candidates.py` + `/tmp/opencode/upgrade_candidates.py`。

### 11.2 V7 验证器 —— 多轮 schema/产物修复
首轮 26 错误。逐类修复：

| 错误类 | 数量 | 修复 |
|---|---|---|
| candidate schema 拒绝 `notes`/`source_api` | 7×2 | 从候选删除（移入 `missing_invariant` 自由文本） |
| 缺 stage-P0.yaml / stage-R0.yaml | 2 | 手写 |
| stage-Q2 artifact `q2-vector-access.bqrs` 不存在 | 1 | 重跑带 `--output` 生成 bqrs |
| exploratory/high-confidence track 无 .ql | 2 | cp q0/q4a 进去 |
| **`ram_mb` schema 违例** | 11 | **orchestrator 写 `ram_mb:32768`，但 stage-status.schema `additionalProperties:false` 不含 ram_mb** → 全删 |
| stage-Q5 `completeness_verdict` | 1 | 移入 `notes` |
| stage-V7 `analysis_maturity`/`passing_checks` | 2 | V7 移入 notes；analysis_maturity 写入 hunt-ledger |
| stage-Q3guarded 名非法 | 1 | 删（guarded 集已在 stage-Q3 limitations 记录） |
| **check_s1_canaries 限定名不匹配** | 6 | **不可修复**（见 §11.3） |

> §14 指令 11（高优先）：**orchestrator（run_query_with_budget.py）输出与 validator schema 不同步**——orchestrator 写 `ram_mb`，validator 拒绝。每个 orchestrator 生成的 stage 都 schema 违例。两者必须对齐。

### 11.3 canary 限定名不匹配（6 错误，真实 DB 不可修复）
```python
# 验证根因：
s1a 源行 qualified_name = "OHOS::Parcel::ReadUint64"   # 基类解析
canary selector            = "OHOS::MessageParcel::ReadUint64"  # fixture 格式
s1a sink 行 qname = "OHOS::Rosen::RSIClientToRenderConnection::ClearUifirstCache"  # 含声明类
canary selector  = "OHOS::Rosen::ClearUifirstCache"   # 不含声明类
# canary 意图（种子被 keep）已单独核实：seed-source S1b decision=keep/SOURCE_KEEP；seed-sink keep/SINK_COOCCURRENCE_CANDIDATE
```
> §14 指令 12（最高优先）：`check_s1_canaries` 用 `api_qualified_name` 精确匹配，但**任何真实 DB 都会把 Parcel 读解析到基类 `OHOS::Parcel`、sink qname 含声明类**——与 profile 的 fixture 格式 selector 永不匹配。profile 注释自承“Validator does not yet enforce this field”，但 `check_s1_canaries` **确实** enforce api_qualified_name。后果：**验证器在任何真实 DB 上都无法 exit 0**。建议三选一：(a) canary 改 `base_name` 匹配；(b) honor `expected_target_declaring_type`；(c) 标 `fixture_only: true`。

### 11.4 I3（q1-sibling.csv）未发证（warning，非 error）
```bash
# "check_q1_sibling_subset_s1b_keep: results/q1-sibling.csv missing (I3 unchecked)"
```
> §14 指令 13：`check_q1_sibling_subset_s1b_keep` 期望 `results/q1-sibling.csv`（Q1 join 物化 SiblingModel 发证），但 profile 的 `q1-cooccurrence.ql` 不发该 CSV。I3（load-bearing）永远 unchecked。应更新 q1 查询发 q1-sibling provenance。

---

## 12. 最终结果

7 个无 guard 缓存操作（CWE-639）：

| # | sink | stub（侧） | DB src→sink | 源API | E2 | E3 | classification | disposition |
|---|------|------|-------------|------|-----|-----|------|------|
| C1 | ClearUifirstCache | rs_client_to_render | 1284→1289 | ReadUint64 | localTaint | IRGuards | **high_confidence_static** | **promoted** |
| C2 | AvcodecVideoGet | rs_service_to_render（render_process） | 269→274 | ReadUint64 | localTaint | IRGuards | **high_confidence_static** | **promoted** |
| C3 | AvcodecVideoGet | rs_client_to_service（render_server） | 3398→3403 | ReadUint64 | localTaint | IRGuards | **high_confidence_static** | **promoted** |
| C4 | RegisterTypeface | rs_service_to_render | 629→638 | ReadUint64 | localTaint | IRGuards | **high_confidence_static** | **promoted** |
| C5 | UnRegisterTypeface | rs_service_to_render | 653→659 | ReadUint64 | localTaint | IRGuards | **high_confidence_static** | **promoted** |
| C6 | AvcodecVideoStop | rs_service_to_render | 254→260 | ReadUInt64Vector | variable_access | line_proximity | static_candidate | unresolved |
| C7 | AvcodecVideoStop | rs_client_to_service | 3383→3389 | ReadUInt64Vector | variable_access | line_proximity | static_candidate | unresolved |

**已排除（守卫有效，IRGuards proof，`excluded_with_proof`）**：rs_client_to_service（render_server）的 HasTypeface@2132 / RegisterTypeface@2164 / UnRegisterTypeface@2191（均 `if (IsValidCallingPid(ExtractPid(uniqueId), callingPid))` 包裹 sink）。

**变体模式（q5c 守卫不对称，真）**：render_process 侧（`rs_service_to_render`）**漏掉** render_server 侧已有的 Typeface 守卫；AvcodecVideoGet/Stop 两侧均缺。q5c 对 Avcodec 的“GUARDED in render_server”标签为跨 case 假阳性（§10.1）。

验证器最终：`error_count=6`（全 canary）、`warning_count=5`、`candidates_count=7`、`analysis_maturity=degraded`（降级原因收窄为：6 canary qname 不匹配 + C6/C7 向量源 E2/E3 非 proof-tier）。所有实质性检查通过：11 必需 stage 齐全、7 候选 schema 合规、evidence chain 完整、ceiling 不越界、I1/I2/materialized-model hash 通过、cross-counts OK、`promoted` 的 proof-method 检查通过（localTaint + IRGuards_dominance 均在 PROOF_METHODS）。

> CodeQL 发现不得直接判 `confirmed`（需 E5 运行时 PoC，skill §6/§8）。`high_confidence_static` 是 CodeQL 静态发现的最高级。

**修复建议**：在 7 个无守卫 case 块补 `if (!IsValidCallingPid(ExtractPid(uniqueId), callingPid)) { break; }`（或 `if (ExtractPid(uniqueId) != callingPid) { break; }`），镜像 render_server Typeface 已有写法；向量版 AvcodecVideoStop 需逐元素校验 pid。

---

## 13. 阶段 runtime/result_count 一览

| stage | method | runtime | result_count |
|---|---|---|---|
| P0 | preflight | ~1200s（分批） | 6 probes |
| R0 | text-recall-grep | 5s | 3 |
| S1a | ast-shape-recall | 39s | 1083 |
| S1b | ast-classify + materialize | 39s | 1083（keep 613） |
| Q0 | ast-seed-anchor | 22s | 1 |
| Q1 | ast-cooccurrence | 21s | 582 |
| Q2 | localTaint（proof） | 14s | 8 |
| Q3 | IRGuards-dominance（effectiveGuard proof） | 38s+36s | 8（5 unguarded+3 guarded） |
| Q4a | IPC-Parcel-boundary | 25s | 5 |
| Q5 | completeness-challenge | ~60s | 313 |
| A6 | assemble-dedup | 5s | 7 |
| V7 | validate_hunt | 10s | 6 errors |

补充查询：`q2-vector-access`(2,variable_access)、`q2-local-taint-vec`(0)、`q3-guard-minimal`(5,8.2s,降级用)、`q3-guard-minimal-vec`(2,8.5s,向量 guard-absence)。

---

## 14. 改进指令汇总（按优先级）

| # | 优先级 | 指令 | 落点 |
|---|---|---|---|
| **4** | **最高** | **修复 probe_localtaint_seed.ql 假阴性**：改 clean from-clause 单函数配对（同 q2-local-taint.ql），或只匹配种子函数。否则 P0 误判 localTaint 不可用→Q2/Q3 全程误降级（本次最严重缺陷，§2.5） | references/capability-probes/probe_localtaint_seed.ql |
| **12** | **最高** | canary 改 `base_name` 匹配或标 `fixture_only`，否则验证器在真实 DB 永不 exit 0（§11.3） | validate_hunt.py check_s1_canaries + profile known_canaries |
| **14** | **最高** | **SiblingModel 物化是死代码且接入无增量价值**：`SiblingModel.qll` 定义了 `isSiblingSourceCall`/`isSiblingSinkCall`/`siblingDiscoveryRecord`，但 profile 的 Q1/Q2/Q3 全用 `VariantModel` 名名单。§16 重跑实证：接入 SiblingModel 后 Q1→25081/Q2→128/Q3→117 无守卫，但**真 variant 仍是那 5 个（无新增）+ 漏 C6/C7 向量源 + 112 假阳性**（18 ExtractPid 当 sink + 94 ScreenId 操作）——结构 shape `uint64_key_no_calling_pid` 无法编码“pid-embedded uniqueId vs 非 pid 的 ScreenId/ExtractPid 入参”语义，而这恰是 VariantModel 名名单所编码的。正确解法**不是**“把 Q1 改 import SiblingModel”，而是要么给 S1 sink shape 加语义约束（≈把名名单塞回 shape），要么承认 S1 结构召回在本模式无增量价值、砍掉物化（连 canary/I1/I2/I3 检查减负） | patterns/ipc-ownership-guard/q1-cooccurrence.ql + materialize_sibling_model.py + SiblingShapes.qll + SKILL.md §1 |
| 5 | 高 | budget-protocol 改述“localTaint 耗时取决于目标函数 CFG 大小非 DB 大小；P0 探针须用真实 stage 查询复核”（§2.5） | references/budget-protocol.md |
| 6 | 高 | generate_sibling_scope.py 接受 DB 抽取根自动裁剪前缀，否则 graphic_2d 根 none-DB 静默 0 结果（§4.1） | scripts/generate_sibling_scope.py |
| 8 | 高 | budget-protocol 明确 localTaint 真不可用时 Q3 降级为“窗口内 guard-ABSENCE”；模式随附 q3-guard-absence-minimal.ql 作 fallback（§8.2） | references/budget-protocol.md + patterns/ |
| 10 | 高 | q5c 加 case 作用域+变量绑定，或文档标注“GUARDED 标签须与 Q3 effectiveGuard 交叉验证”（§10.1） | patterns/ipc-ownership-guard/q5c-guard-asymmetry.ql |
| 11 | 高 | orchestrator 输出与 validator schema 对齐（ram_mb）（§11.2） | run_query_with_budget.py vs stage-status.schema.json |
| 7 | 中 | 源模型纳入 ReadUInt64Vector；cpp-playbook 补“address-of 取操作数用 Operation.getAnOperand()”（§7.1） | VariantModel.qll + references/cpp-query-playbook.md |
| 9 | 中 | confidence_taxonomy 新增 `guard_absence` 方法词（确定性无 guard，勿降标 line_proximity）（§8.2） | schemas/canonical-model.yaml |
| 13 | 中 | q1 发 q1-sibling.csv provenance，否则 I3 永远 unchecked（§11.4） | q1-cooccurrence.ql + validate_hunt.py |
| 3 | 中 | §2 警告“CodeQL 同 DB 不可并行（IMB 锁），所有 query run 串行”（§2.3） | SKILL.md §2 |
| 1 | 低 | 更新 §2 可用 `codeql database` 子命令（2.26.1 无 info/print-source-files）（§1） | SKILL.md §2 |
| 2 | 低 | init_hunt.py --help 注明 --seed-file 需裸文件名（getBaseName 匹配）（§2.1） | scripts/init_hunt.py |

---

## 15. 关键教训

1. **P0 探针 ≠ stage 查询**：`probe_localtaint_seed` 因结构差报假阴性，差点让整个 Q2/Q3 误降级。能力探针必须与真实 stage 查询**同构**（同 from-clause、同作用域），且 P0 探针超时**必须**用真实 stage 查询复核，不可直接采信降级。本次正是用户质问“你没用了 nobuild 小 db 吗”后实测 `q2-local-taint.ql` 14s 跑通才更正——证明降级是过早的。
2. **真实 DB 的限定名与 fixture 不同**：Parcel 读解析到基类 `OHOS::Parcel`、sink qname 含声明类——任何用 fixture 格式限定名的 canary/选择器都会在真实 DB 上失配。
3. **巨型 switch 上 AST join 的代价**：`getParent+()`、`getEnclosingCase()` 在 ~1989 行 switch 上 600s/300s 超时；纯窗口 guard-absence 8s。降级查询要尽量“扁平”（无 transitive closure join）。

---

## 16. SiblingModel 接入 Q1 的重跑验证（§14 指令 14 实证）

为验证“SiblingModel 物化是死代码”这一发现的后果，写 3 个 SiblingModel 驱动的 Q1/Q2/Q3（`import SiblingModel`，用 `isSiblingSourceCall`/`isSiblingSinkCall` 替换 `isReadUint64Call`/`isCacheOperationCall`），重跑并与 VariantModel（名名单）路径对比。

### 16.1 命令与结果
```bash
# Q1-sibling（SiblingModel 驱动共现）
codeql query run ... ./q1-cooccurrence-sibling.ql   # compile 2m24s, eval 9.8s → 25081 对
# Q2-sibling（SiblingModel 驱动 localTaint 流）
codeql query run ... ./q2-local-taint-sibling.ql     # compile 2m24s, eval 11.6s → 128 对
# Q3-sibling（SiblingModel 驱动 effectiveGuard，无守卫集）
codeql query run ... ./q3-guard-sibling.ql           # compile 2m25s, eval 35s → 117 无守卫
```

### 16.2 两条路径对比

| 指标 | VariantModel（名名单） | SiblingModel（结构 shape） |
|---|---|---|
| Q1 共现对 | 582 | 25081 |
| Q2 流对（localTaint proof） | 8（ReadUint64）+ 2（向量，补充查询）=10 | 128（126 ReadUint64 + 2 ReadUint32） |
| Q3 无守卫 | 5（ReadUint64）+ 2（向量）=7 候选 | 117 |
| compile 耗时 | 秒级 | 2m24s（451/162 路 OR 链编译贵） |
| 真 variant（缓存操作） | 5（C1-C5） | 5（同一批） |
| 向量源 AvcodecVideoStop（C6/C7） | 找到（补充 q2-vector-access） | **漏掉**（ReadUInt64Vector 不在 S1 源 shape） |
| 假阳性 | 0 | **112**（18 ExtractPid 当 sink + 94 screen/display 操作） |

### 16.3 假阳性根因
SiblingModel 的 sink shape `uint64_key_no_calling_pid` 是**纯结构**（任何“首参 uint64、无 callingPid”的调用），不含语义：
- **18 个 ExtractPid 被当 sink**：ExtractPid 是**守卫函数**本身（`ExtractPid(uint64_t)`），shape 恰好匹配（首参 uint64、无 callingPid），被 S1b 标 `SINK_COOCCURRENCE_CANDIDATE` keep → Q3 报“无守卫”是荒谬的（守卫函数自己当 sink）。
- **94 个 screen/display 操作**：`SetScreenColorGamut(ScreenId)`、`GetScreenData(ScreenId)` 等——首参是 **ScreenId**，**不嵌入 PID**（parcel-model.md 已说明 ScreenId 标识物理屏）。shape 匹配但语义上不是 pid-ownership 问题，无需 ExtractPid 守卫。

VariantModel 的 22-sink 名单编码了这层语义（只列真正按 pid-embedded uniqueId 索引的缓存/资源操作），故 0 假阳性。

### 16.4 结论
把 SiblingModel 接入 Q1 **不增加价值、只增加噪声**：
1. 真缓存 variant 完全相同（5 个），无新发现；
2. 漏掉向量源 C6/C7（S1 源 shape 不含 ReadUInt64Vector）；
3. 产生 112 假阳性（ExtractPid 当 sink + ScreenId 操作）；
4. compile 贵 2m24s（callsite-exact OR 链）。

**根因**：sibling shape 是结构级（uint64 首参 + 无 callingPid），无法区分“pid-embedded uniqueId（NodeId）”与“非 pid 的 uint64（ScreenId/ExtractPid 入参）”；这层语义恰是 VariantModel 名名单所编码的。故 §14 指令 14 的正确解法不是“把 Q1 改 import SiblingModel”，而是**要么给 S1 sink shape 加语义约束（排除 ExtractPid、排除 ScreenId 族——但这等于把名名单硬塞回 shape），要么承认 S1 结构召回在本模式无增量价值、砍掉物化减负**。

> §14 指令 14 已更新：补“§16 重跑证明：接入 SiblingModel 产出 112 假阳性、0 新真 variant、漏 C6/C7；结构 shape 无法编码 pid-embedded 语义”。
