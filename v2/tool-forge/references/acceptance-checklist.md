# Acceptance Checklist

## Preflight Gate：种子与范围

- [ ] 种子位置已在当前 revision 中解析；原始路径失效或移动时，同时记录 supplied location、resolved location、symbol 与 revision
- [ ] authorized roots、in-scope modules/directories、预先排除项及 delivery scope 已在搜索前声明
- [ ] hunt/delivery scope 与 CodeQL DB、各模块 CPG、单个查询的 coverage 分开记录；没有因为工具缺少某模块而事后缩小交付范围
- [ ] 在能力计划之前已完整阅读 routing、CodeQL 与 codebadger guide；没有先决定不用某工具、再借条件读取规则跳过其能力认知
- [ ] `rg`、source-review、CodeQL、codebadger、runtime 都执行了当前环境的真实 probe，原始结果已保存并哈希；没有用“工具名存在”“旧实验可用”或 guide 代替当前验证
- [ ] CodeQL probe 已逐项验证相关 source、sink、guard、boundary 文件/符号和 DB 健康度；codebadger probe 已读取 backend/容量/缓存实况，ready CPG 已逐模块验证目标文件
- [ ] 五类工具均有显式 `use`、`not_applicable` 或 `unavailable` disposition；每个退出都有理由，每个不可用状态都有失败证据、限制和 fallback
- [ ] `structural_coverage` 逐项覆盖全部 in-scope modules 和必要 target 文件，CodeQL/codebadger 状态均来自实际 probe，没有遗留 `planned`
- [ ] `runs/search-registry.yaml` 已登记每个能力问题、工具交接、独立检查、搜索 scope、原始结果和 review ledger

## Capability Gate：能力履约（未通过不得声明 hunt 完成）

- [ ] registry 中所有能力均为 `answered`、`fallback_answered` 或有具体理由的 `not_applicable`，没有 `planned`、`running` 或 `blocked`
- [ ] 每个 capability 的 required mechanisms 都有明确工具绑定和完成证据；没有用两个文本工具替代 structural relation
- [ ] 每个 `use` 工具都有自己的 completed search refs；工具 probe/canary 没有被当作 capability 完成证据
- [ ] 没有用“工具已调用”“已有很多候选”“canary 成功”或 `validate.py` 通过代替能力完成证据
- [ ] CodeQL 的 Source、Sink、S1b 和所需关系查询按计划完成；AST inventory 未被当作 Path、Guard 控制或 AMP 覆盖证明
- [ ] 同一健康 build DB 覆盖 source/sink 且问题要求关系证明时，已运行 local/global flow；否则已保存局部段与断点并执行登记的 codebadger/源码 fallback
- [ ] 出现 CodeQL coverage gap、跨模块/仓库路径、未解析调用、reverse caller、负向调用信号或未知 family 探索时，codebadger 为 `use` 或有真实失败证据的 `unavailable`，没有标成 `not_applicable`
- [ ] codebadger 需要覆盖多个模块时，各模块 CPG 已分别生成、逐个验证目标文件并合并结果；没有因 CPG 数量而跳过
- [ ] 每个 boundary 都已处置 access verifier、permission gate、caller class 与默认授权行为，并反馈到攻击者可达性和严重程度

## Completion Gate 0：结果穷尽（未通过不得结束 hunt）

- [ ] 首个问题、守卫、安全实现或 sink 命中之后仍继续遍历，没有以“已找到一个”为停止理由
- [ ] 每个用于发现、覆盖或安全判断的结果集都保存了完整原始输出；分页全部读取，截断输出已改为写盘/分区，没有抽样代替穷尽
- [ ] 每条结果和每个相关文件/审计单元都有 review-ledger disposition 与理由：`candidate`、`safe`、`not_applicable`、`duplicate`、`out_of_scope` 或 `blocked`
- [ ] 每个 `search_id` 的 `enumerated_count`、ledger 行和 closure 新增单元描述同一个归一化集合；没有拿某个 CodeQL 查询的行数配给更大的混合 ledger
- [ ] `rg`、CodeQL、CPG、代码导航以及闭包中新出现的模块/文件结果均在 registry 中有独立 `search_id` 或可审计的归属，没有只登记一种工具的结果
- [ ] `reviewed_count == enumerated_count`，disposition 合计等于总数，`pending_count == 0`，且没有 `blocked` 项
- [ ] 新发现的 alias/wrapper/source/sink/guard family、边界和共享实现已回灌搜索；最后一轮完整扫描没有新增项（`fixed_point: true`）
- [ ] 若存在截断、未知总数、未读文件、未处置结果或 `blocked` 项，只能报告 hunt 未完成及限制，不能通过完成门

`validate.py` 只检查本门中可量化的自洽性：registry/ledger 的引用、哈希、实际行数、处置计数、pending/blocked 与声明终态。它不能证明归一化集合是否正确、相关文件是否找全、处置理由是否成立或 `fixed_point` 是否真实；结果穷尽仍必须由独立语义复核对照 review ledger、原始 artifact 和实际源码范围，不能把自报计数或 validator 通过当成完成证明。

## Key A：实验有效性（机械检查，validate.py 执行）

validate.py 检查以下——不通过则 agent 必须回去补：

- [ ] 存在且可解析的 `case.yaml`、至少一个 hypothesis、至少一个 EvidenceRecord 和 `runs/search-registry.yaml`
- [ ] hypothesis、EvidenceRecord、candidate、capability 与 search ID 唯一；hypothesis/candidate 文件名与内部 ID 一致
- [ ] 每个 EvidenceRecord 的 `claim_ref` 存在；候选引用的 evidence 属于该候选的 hypothesis
- [ ] `falsified_if` 非空且无占位符（TBD/N/A/TODO/unknown 被拒绝）
- [ ] hypothesis 已进入 `supported` 或 `falsified` 终态；`supported` 具备其声明的全部 `minimum_evidence` 等级
- [ ] 每个 `evidence_refs` ID 在 `raw-evidence/*.jsonl` 中存在
- [ ] 所有 evidence/registry `artifact` 均为 hunt-root-relative 安全路径，文件存在且完整 SHA-256 匹配
- [ ] registry 恰好覆盖五类 tool dispositions；probe、capability、mechanism 与 search 引用自洽，所有 `use` 工具有 search refs
- [ ] structural coverage 与 in-scope modules 一一对应；CodeQL coverage gap 已机械触发 codebadger 处置，最终无 `planned` coverage
- [ ] registry 的 capability/search 引用有效、最终状态可交付；ledger 实际条目、唯一 item ID、处置数与 registry/completion record 一致
- [ ] `safe_contrasts` 显式处置（provided 有 items+evidence_refs；unavailable 有 reason+search_evidence_refs）
- [ ] 候选状态不超过机械证据上限（见 state-rules.md）
- [ ] `semantic_bridge=not_required` → `relation_to_seed=direct`
- [ ] `semantic_bridge=proven` 至少引用一条 L4 EvidenceRecord（L4 内容是否真的完成桥接仍由 Key B 判断）
- [ ] 候选使用 `coverage_bounded` evidence 或声明 fallback 时，同时记录 `limitations`
- [ ] `runtime_effect` in supports → `evidence_class=L5`
- [ ] `confirmed` 状态有完整 `runtime_provenance`；replay ref 被候选引用、解析到支持 `runtime_effect` 的 L5 EvidenceRecord，并绑定已哈希 artifact

validate.py 证明 Agent 尚未提交一个结构上不可能成立的状态，不证明候选成立。

## Key B：语义有效性（独立复核，不由工具执行者自己判定）

### 假设是否真正可证伪

- [ ] `falsified_if` 中的条件是否真的可观察、可检验？
- [ ] 不是"理论上可证伪但实际无法操作"的条件？

### EvidenceRecord 是否被正确分类

- [ ] `evidence_class` 是否对应实际工具能力？（rg=L0，CodeQL AST=L1，localFlow=L2，callgraph=L3，源码审计=L4，harness/fuzz=L5）
- [ ] `supports` 值是否正确？（L0 文本能看到缺守卫→`missing_enforcement` 合理；但 L0 不能 `supports: ["runtime_effect"]`——schema 会拒绝）
- [ ] `coverage_bounded` 是否标注？（none-build DB / resolved_call_rate=partial 时必须标注）

### 查询是否实现了文字主张

- [ ] CodeQL 查询逻辑是否对应 `claim` 文字？
- [ ] source/sink 建模是否正确？（`asDefiningArgument` vs `asExpr` — 选错会连错值）

### 工具实况与路由是否真实

- [ ] 每个 probe artifact 是否来自本次运行、当前 revision 和当前接口，而不是复制旧结论？
- [ ] `observed_capabilities` 与 probe 原始结果是否一致？工具“可调用”是否被错误升级成目标文件/关系“已覆盖”？
- [ ] tool disposition 的退出理由是否真的排除了该工具的独特能力？source-review 是否被错误当成 reverse-caller、结构负向信号或关系穷尽的等价替代？
- [ ] required mechanism 的绑定工具是否真正完成该机制，而不只是产生了 inventory、canary 或启动日志？

### 守卫是否真正有效

- [ ] guard 是否控制 sink？（不只是"有 guard 调用"——要检查 guard 的 return/break 是否阻止 sink 执行）
- [ ] checked-ID == sink-ID？（不只是"有 IsValidCallingPid"——要检查传入的 ID 和 sink 用的 ID 是同一个）
- [ ] **ID 字段是否多态？**（某些 `id` 字段在不同上下文下可以是不同类型——如 screenId 非 pid-encoded vs surfaceNodeId pid-encoded。变体只在 pid-encoded 类型时适用。检查 `id` 的实际语义。）
- [ ] **是否检查了全部 5 路径？**（不只写/释放路径——还有读/回调、命令、析构、getter 路径）
- [ ] **stub 无守卫时检查了 agent 层？**（某些框架在连接创建时存 `remotePid_`，传给 agent——stub 无守卫但 agent 可能有 downstream `ExtractPid(id) != remotePid` guard。检查 `remotePid_` 是否被传递且被用于比较。）

**教训：** 实验中某候选在写/释放路径有守卫→判定"已防护"。但**读/回调路径**无 guard——这是最强的可直接利用变体。**单路径验证是最危险的误判。**

### 是否共享安全不变量

- [ ] 候选与种子是否共享 `shared_invariant`？
- [ ] `semantic_bridge=proven` 时，是否有 L4 桥接证据（源码审计/独立查询/补丁对照）？

### 是否有可信可达性

- [ ] 攻击者是否真能到达 source？（不只是数据流连通——要检查 IPC 可达、权限边界）
- [ ] **检查 access verifier / permission gate** — IPC 框架可能有 access verifier（如 `IsExclusiveVerificationPassed`、`IsSystemCalling`、`CheckPermission`）。如果接口不在 verifier switch 中，default `hasPermission` 可能是 `true`——意味着所有应用可达。检查每个变体接口在 access verifier 中的 default 权限，这直接影响严重程度评估。
- [ ] 每个报告成员都写明其具体入口、权限门、默认分支与可达调用者；严重程度不是从同组成员或共同 AMP 继承
- [ ] 运行时现象是否确实构成安全后果？（crash 不等于安全漏洞——要有人可利用的后果）

## 盲区扫描检查清单

### 同文件兄弟扫描

- [ ] 对每个发现的变体，扫描同文件中是否有同模式的其他 case
- [ ] **教训：** 同文件兄弟可能在已发现变体附近几十行内——多次实验都漏

### Sink family 核对

- [ ] 从种子分析列出的每个 sink family，逐一显式搜索（即使 CodeQL 没命中）
- [ ] 每个 family 已覆盖直接调用、wrapper/helper、虚调用/函数指针、容器或 tuple 取值后调用以及共享实现等适用形态，而不是只搜索一种 `obj->Method()` 文本形式
- [ ] 搜索中新发现的 consumer、字段、协议值或共享状态操作已登记为新 family 并完成下一轮闭包
- [ ] **教训：** sink family 列在 case contract 中但无人搜索——变体仍存在

### 误报排除验证

- [ ] 对每个判定"已防护"或"非变体"的候选，验证是否只检查了一个路径
- [ ] **教训：** 某候选只检查写/释放路径→判定安全→漏读/回调路径

### 放大因子搜索

- [ ] 已完成 `rg-guide.md`“系统性放大因子”的全部分类，而不是只搜三种已知模式
- [ ] 搜索基类 no-op 守卫（`IsCallingPidValid` 基类 `return true`）
- [ ] 搜索源头无校验（source 函数实现是否做校验）
- [ ] 搜索 log-only 守卫（检查失败后是否仅日志不阻断）
- [ ] **教训：** log-only 守卫（检查失败仅记日志不阻断）是最危险的放大因子之一
- [ ] 每个 AMP 都有覆盖全部成员的证明表：`成员 | 到关键修复点的路径 | 是否必经 | 修复是否在 effect 前阻断`
- [ ] 每个成员都证明必经同一关键修复点，且该修复在该成员的 effect 前阻断；不满足者已移出、拆分新 AMP 或获得独立修复
- [ ] 每个 AMP 成员仍有完整的独立发现块，包含数据流、攻击路径、问题代码、上下文代码、影响、证据和修复适用性，未被 AMP 链接代替

## 交叉验证

- [ ] CodeQL sink → grep 验证 IPC 可达性
- [ ] grep unguarded case → 代码导航或完整源码 trace 验证调用路径到达 sink
- [ ] 人工判定"已防护" → 检查全部 5 路径
- [ ] 放大因子 → 使用独立枚举方法量化影响范围（已选 CodeQL 时用 CodeQL；否则用 CPG 或完整 `rg` family 枚举），并逐成员复核到关键修复点的必经路径与 effect 前阻断关系

## 交付完整性与产物质量

- [ ] CSV/Markdown 覆盖 preflight 声明的整个 delivery scope；其中每个需修复坏位置都有一行和一个完整发现块，不能因所在模块不在 DB/CPG 中而省略
- [ ] 报告标明源码 revision/build identifier，所有文件、行号、函数和补丁草图均以该 revision 为准
- [ ] CSV 可直接用于开发分派：每行都有组件/模块、攻击面与成立条件、失效安全不变量、证据支持的影响、首选修复点和验证重点；长调用链没有被塞进单元格
- [ ] Markdown 在工具方法之前给出开发者处置摘要、建议修复顺序、当前证据支持的影响、成立条件/环境依赖和未证实影响，读者不需要先理解搜索过程才能开始处置
- [ ] 每个标题和开发者摘要都具体回答“哪里、发生什么、谁在什么条件下可触发、effect 是什么、优先在哪里修”，没有只写 CWE、规则名或工具命中
- [ ] 每个发现分别给出预期安全不变量、实际行为、现有保护为何不足，以及从非信任调用者到 effect 的决定性调用链；调用链标出进程/信任/模块边界、关键 file:line、guard 和真实先后
- [ ] 数据流问题展示 source/propagation/guard/sink；排序、生命周期或状态问题使用相应事件/控制链，没有为满足模板而伪造 dataflow
- [ ] 每段决定性代码都标注文件、函数、行号和证明目的，并包含理解 guard/effect 控制关系的最小完整上下文；同一大段代码没有在多个小节机械重复
- [ ] 影响明确分成当前证据支持、成立条件/环境依赖、现有缓解、尚未证实/不包含；条件性或理论上限没有被写成已达影响，静态候选没有被表述成 L5 `confirmed`
- [ ] 每个修复方案都写明恢复的不变量、首选修复点及覆盖理由、具体改动、失败语义、兼容性/回归面和证据直接支持的不完整修复风险
- [ ] 未经构建/测试的示意代码明确标为“补丁草图”；声称已构建/已测试的补丁附有对应证据；证据不足时使用精确行为合同而非编造 API
- [ ] 每个发现都有可观察的恶意/越权、合法、适用替代路径及错误/边界验收项，并说明静态回归与完成定义；AMP 还逐成员验证共享修复在各自 effect 前阻断
- [ ] 报告明确列出 hunt scope、delivery scope、各工具 coverage/exclusions 与未回答限制，未把 coverage limitation 写成 out-of-scope
- [ ] 批量生成 YAML/JSON 前先解析一个代表样本；含 `:`、`#` 或 YAML 特殊值的自由文本已安全引用
- [ ] 没有用全局 placeholder/hash 替换修改不同 artifact；每个哈希均从其对应文件独立计算并写入对应 EvidenceRecord
- [ ] 对候选 ID、函数名、字段名、修复点和证据引用做源码对照与拼写复核；`validate.py` 通过后仍完成本项人工质量检查

## 两钥匙关系

- Key A 不通过 → 实验无效，结果不进证据账本
- Key A 通过但 Key B 不通过 → 结果进账本，但候选不晋级
- 两钥匙都通过 → 候选可按状态规则晋级
- Key B 的"语义桥接"不通过 → 候选最多到 `static_candidate`
