# FORGE — Variant Hunt

> 变体漏洞狩猎框架:已知 C/C++ 漏洞作语义种子,正交五维搜索 + 证据等级验收,产出可追溯的候选清单。

**核心原则:** 用便宜工具形成地图,用结构工具验证关系,用运行时工具证明效果。

---

## 这是什么

FORGE 是 `forge-variant-hunting` skill 的实现。它不是"用 CodeQL 跑一遍查询",而是一套**证据驱动的变体狩猎方法论**:每个结论可追溯到原始证据,每个候选必须集齐所需证据集合并通过两把钥匙验收才能晋级。

框架严格固定的是**证据等级与验收门槛**,不是工具调用顺序。Agent 动态决定假设、工具与查询;框架固定证据合同、运行记录与候选状态机。

- 设计规格: [`docs/2026-08-03-forge-design.md`](docs/2026-08-03-forge-design.md)(§0–§13)
- 流程主文档: [`tool-forge/SKILL.md`](tool-forge/SKILL.md)(Step 0 → Step 6 + Rationalization + Red Flags)

---

## 何时用 / 何时不用

**用:**

- 有一个**已确认漏洞**(CVE / 内部 bug / 修复 commit)作语义种子
- 有一个 C/C++ 代码库要搜同语义变体
- 需要系统性覆盖,而不是"grep 碰运气"

**不用:**

- 没有已知种子(改用常规安全评审)
- 风格问题或非漏洞模式
- 单文件审计、无跨文件变体需求

详见 [`tool-forge/SKILL.md`](tool-forge/SKILL.md) "When to Use"。

---

## 快速开始

### 依赖

- Python ≥ 3.10
- `pydantic` ≥ 2.0、`pyyaml` ≥ 6.0(见 `tool-forge/pyproject.toml`)
- 外部工具(按维度选用,非全部必需): `codeql` CLI + CodeQL MCP、`codebadger`、`rg`、`codegraph`
  → `codeql` 与 `codebadger` 的安装见下方[工具安装](#工具安装)

### 安装

```bash
cd v2/tool-forge
pip install -e ".[dev]"   # 含 pytest
```

### 工具安装

`v2/tools/` 下提供两个工具的一键安装套件(自包含,可独立于主仓库使用):

| 工具 | 安装指南 | 一键脚本 | 说明 |
|------|---------|---------|------|
| **CodeQL CLI + ql-mcp** | [`tools/codeql/INSTALL.md`](tools/codeql/INSTALL.md) | `./setup-ql-mcp.sh` | CodeQL CLI 2.26.1 + codeql-development-mcp-server 2.26.2,含 schema patch(修复 24 个 CLI 工具的空 schema,否则 `codeql_query_compile` 等不可用) |
| **codebadger(Joern + MCP)** | [`tools/codebadger/INSTALL.md`](tools/codebadger/INSTALL.md) | `./install-codebadger.sh` | Joern CLI v4.0.581 + codebadger MCP,**native 模式无 Docker**(Postgres/Redis 走 apt 服务,Joern 走 host 子进程) |

> 两者安装后重启 opencode,对应 MCP 工具(`codeql_query_*`、`generate_cpg`/`find_*`/`run_cpgql_query` 等)即可被 agent 直接调用。
> `rg` 走系统包(`apt install ripgrep`),`codegraph` 另行安装。

### 数据库准备(重要)

> **大型仓库必须构建 no-build(none-mode)CodeQL DB,作用域到子系统级。** 不要用全量构建 DB 跑变体狩猎。

**为什么:** 全量构建 DB(如 OpenHarmony 全量 ~110M LoC)是 **DataFlow 死区**——`localTaint` / `IRGuards` / `DataFlow::Global` 全部超时(30 min 0 结果)。AST 级查询仍可完成(~1 min),但无法支撑 Path / 数据流维度。

**怎么做:**

- 用 `--build-mode=none` 构建子系统级 DB(~1–5M LoC,如 `graphic_2d` 子模块),`--ram=32768`(32G;小库无害,给 DataFlow 留余量)。32G **不是**银弹——它不会让全量构建 DB 的 taint 查询变可行。
- none-mode 依赖**推断**编译单元 / 编译参数 / include path;自定义宏或外部依赖较多时精度会下降。
- none-build DB 的结论**必须有边界**(`coverage_bounded: true`):0 结果只能形成"在当前 DB 抽取覆盖与调用解析范围内未观察到 X",**不是**"代码中不存在 X";`resolved_call_rate=partial` 时调用图结论不可作全局否定。超时记 `result_count: "unknown"`,**不可**记 `0`。

→ 详见 [`tool-forge/references/codeql-guide.md`](tool-forge/references/codeql-guide.md)(none-build 边界、IMB lock、canary)与设计规格 §6.2。

### 最小跑通

1. **分析种子** — 提取四元组 `V_seed = (Source, Sink, Guard, Path)`,见 [`tool-forge/SKILL.md`](tool-forge/SKILL.md) Step 0。
2. **建 hunt 目录** — 参照 [`tool-forge/hunts/rsimage-cache-pid/case.yaml`](tool-forge/hunts/rsimage-cache-pid/case.yaml) 写 `case.yaml`(种子四元组 + `safe_contrasts`)。
3. **执行五维搜索** — 按 [`tool-forge/SKILL.md`](tool-forge/SKILL.md) Step 1–4:五维并行搜索 → 路径完备(每 sink 查 5 路径类型)→ 盲区扫描 → 交叉验证。产出 `hypotheses/hypothesis-*.yaml`、`raw-evidence/*.jsonl`、`candidates/candidate-*.yaml`。
4. **校验**(Key A):

   ```bash
   cd v2/tool-forge
   python validate.py <hunt-dir>
   ```

   通过 = Agent 没有提交结构上不可能成立的状态(**不证明候选成立**)。
5. **产出两个交付物**(格式见 [`tool-forge/references/output-format.md`](tool-forge/references/output-format.md)):问题清单 CSV + 详细安全扫描报告 Markdown。

### 跑测试

```bash
cd v2/tool-forge
pytest   # test_schemas.py + test_validate.py
```

---

## 核心心智模型

### 五维搜索 × 一工具一维度

每个工具有**结构性盲区**(非偶然遗漏,而是认知架构无法表达的维度)。按维度选工具,不按"先用哪个工具":

| 维度 | 对的工具 | 错的工具 + 失败 |
|------|---------|----------------|
| **Sink** | CodeQL / codebadger | grep(只能搜已知类名) |
| **Source** | CodeQL / codebadger | grep(误报过多) |
| **Guard** | **grep** / codebadger 负向证据 | CodeQL(`not exists` 在 case-block 级不可解,返回 0) |
| **Path** | codegraph + CodeQL DataFlow | grep / codebadger(跨 CPG 链断) |
| **Boundary** | grep(逐 stub 文件) | codebadger(CPG scope 有限) |

→ 详见 [`tool-forge/references/routing-principles.md`](tool-forge/references/routing-principles.md)。

### 证据等级 L0–L5(类别,不是置信度阶梯)

| 等级 | 证据性质 | 常用工具 |
|------|---------|---------|
| L0 文本 | 名称/位置/词汇/初步召回 | rg |
| L1 结构 | AST 类型/字段身份/解析目标 | CodeQL、codebadger |
| L2 局部关系 | 同函数控制/局部值流/别名 | CodeQL localFlow |
| L3 跨函数 | 调用链/全局流/建模可达性 | CodeQL、codebadger |
| L4 语义桥接 | 同一安全不变量/信任边界/真实效果 | 源码审计/独立查询/补丁对照 |
| L5 运行时 | 可达/越权/状态变化/ASan crash | harness、IPC 测试、fuzz、sanitizer |

`evidence_profile` **不是** Agent 声明的字段——由 `validate.py` 从 `evidence_refs` 派生。错误的 source/sink 上的 L3 全局流,不如准确的 L1 结构事实。

→ 详见 [`tool-forge/references/evidence-levels.md`](tool-forge/references/evidence-levels.md)。

### 候选状态机(不可跳级)

```
exploratory → static_candidate → security_relevant → confirmed
```

- `static_candidate`:需证据支持 `missing_enforcement` + 语义桥接(`proven` 或 `relation_to_seed=direct`)。
- `security_relevant`:需 `attacker_influence` + `security_consequence`。
- `confirmed`:**必须 L5 运行时证明** + `runtime_provenance`(source revision + environment + replay artifact)。**静态发现 ≠ 漏洞。**

→ 详见 [`tool-forge/references/state-rules.md`](tool-forge/references/state-rules.md)。

### 两把钥匙验收

| 钥匙 | 检查内容 | 执行者 |
|------|---------|--------|
| **A 实验有效性** | 版本/输入/命令/可复现/正例命中/安全对照不误命中/覆盖边界 | `validate.py`(机械) |
| **B 语义有效性** | 查询实现文字主张/守卫真正有效/共享安全不变量/语义桥接/可信可达性 | **独立复核**(非工具执行者本人) |

- Key A 不过 → 实验无效,结果不进证据账本。
- Key A 过但 Key B 不过 → 结果进账本,候选不晋级。
- 两把都过 → 候选可按状态机晋级。

→ 详见 [`tool-forge/references/acceptance-checklist.md`](tool-forge/references/acceptance-checklist.md)。

---

## 目录结构

```
v2/
├── README.md                          # 本文件
├── docs/
│   ├── 2026-08-03-forge-design.md     # 设计规格 §0–§13
│   └── plans/
├── experiments/                       # 实验记录与方法对比
├── tools/                             # 外部工具一键安装套件(自包含)
│   ├── codeql/                        # CodeQL CLI + ql-mcp(含 schema patch)
│   │   ├── INSTALL.md                 # 全流程安装指南
│   │   ├── setup-ql-mcp.sh            # 一键:检测→确认→patch→验证
│   │   ├── patch-ql-mcp-schema.sh     # patch 应用器(--check/--revert)
│   │   └── ql-mcp-playbook.md         # 65 工具参考手册
│   └── codebadger/                    # Joern + codebadger MCP(native,无 Docker)
│       ├── INSTALL.md                 # 全流程安装指南
│       ├── install-codebadger.sh      # 一键全量安装
│       ├── install-joern.sh           # Joern CLI 安装(aria2c)
│       └── fetch-wheels.py            # 限速网络下的 wheel 解析器
└── tool-forge/                        # forge-variant-hunting skill 实现
    ├── SKILL.md                       # 流程主文档(Step 0–6 + Rationalization + Red Flags)
    ├── schemas.py                     # Pydantic 模型 — 4 个结构 checkpoint
    ├── validate.py                    # Key A 校验器(引用完整性 / artifact hash / 状态上限 / safe_contrasts)
    ├── normalize_bqrs.py              # codeql bqrs → normative EvidenceRecord JSONL
    ├── pyproject.toml                 # forge 0.2.0,Python ≥3.10
    ├── test_schemas.py                # schema 单测
    ├── test_validate.py               # validator 单测
    ├── references/                    # 11 篇工具与方法参考(见下)
    └── hunts/                         # 案例目录(框架外,每个 hunt 独立)
        └── rsimage-cache-pid/
```

### 四个结构 checkpoint(`tool-forge/schemas.py` 强制)

1. **假设必须有可证伪条件** — `falsified_if` 拒绝 `TBD`/`N/A`/`TODO`/`unknown` 等占位符。
2. **证据是引用不是声明** — Agent 写 `evidence_refs`;`evidence_profile` 由 validator 派生(`extra="forbid"` 拒绝 `highest_level`/`confidence_score`)。
3. **候选状态不超过机械证据上限** — 声明状态不能超过所引证据能支持的等级。
4. **`safe_contrasts` 必须显式处置** — `provided`(带 items + 证据)或 `unavailable`(带 reason + 搜索证据),空数组被 schema 拒绝。

---

## 参考文档地图

> 使用任何工具**前必须先读对应参考文档**。凭记忆写查询 = 语法错误(类型名/方法名写错) + 遗漏盲点。文档短且聚焦,读 2 分钟,修语法错误要 10 分钟以上。

| 文档 | 读什么 |
|------|--------|
| [`tool-forge/references/codeql-guide.md`](tool-forge/references/codeql-guide.md) | 查询模板(可复制)、正确类型名(`ReinterpretCast` 非 `ReinterpretExpr`、`getExpr()` 非 `getOperand()`)、IMB lock、none-build 边界、0 结果诊断 |
| [`tool-forge/references/ql-mcp-playbook.md`](tool-forge/references/ql-mcp-playbook.md) | 65 个 MCP 工具、`compile→run→decode` 工作流、决策树、7 个高价值场景 |
| [`tool-forge/references/codebadger-guide.md`](tool-forge/references/codebadger-guide.md) | CPGQL 有效模式、c2cpg 覆盖限制、必做工作流(先验证目标文件在 CPG 再查询) |
| [`tool-forge/references/rg-guide.md`](tool-forge/references/rg-guide.md) | 逐 case guard 审计、同文件兄弟扫描、sink family 枚举、3 类放大因子(base-class no-op / source-level / log-only)grep |
| [`tool-forge/references/routing-principles.md`](tool-forge/references/routing-principles.md) | 工具-维度匹配、结构盲区分析、0 结果诊断流程图、交叉验证要求 |
| [`tool-forge/references/evidence-levels.md`](tool-forge/references/evidence-levels.md) | L0–L5 定义、`supports` 字段、`evidence_profile` 派生规则 |
| [`tool-forge/references/state-rules.md`](tool-forge/references/state-rules.md) | 状态上限表、`semantic_bridge`、有边界的否定结论 |
| [`tool-forge/references/acceptance-checklist.md`](tool-forge/references/acceptance-checklist.md) | Key A + Key B 检查清单、4 项盲区扫描、交叉验证清单 |
| [`tool-forge/references/budget-rules.md`](tool-forge/references/budget-rules.md) | IMB lock、probe 假阴性、canary base_name、查询预算、timeout→`unknown` |
| [`tool-forge/references/runtime-guide.md`](tool-forge/references/runtime-guide.md) | L5 证据(IPC harness / fuzz / sanitizer)、`runtime_provenance`、`confirmed` 要求 |
| [`tool-forge/references/output-format.md`](tool-forge/references/output-format.md) | CSV 问题清单 + Markdown 详细报告模板 |
| `tool-forge/schemas.py` | Pydantic 模型(4 个 checkpoint 的代码实现) |
| `tool-forge/validate.py` | Key A 校验器(命令行) |
| `tool-forge/normalize_bqrs.py` | BQRS → EvidenceRecord JSONL normalizer |

---

## 示例 hunt

[`tool-forge/hunts/rsimage-cache-pid/`](tool-forge/hunts/rsimage-cache-pid/) — OpenHarmony `graphic_2d` 的 RSImageCache PID 绑定漏洞变体狩猎。

**种子:** `RSMarshallingHelper::UnmarshallingPidPlusId` 读 uint64 `uniqueId`(高 32 位为 pid)后,`RSImageCache` 各操作以 `uniqueId` 为键但**不校验** `ExtractPid(uniqueId) == callingPid`,恶意应用可跨进程访问/释放其他进程缓存。

**产出物:**

- `case.yaml` — 种子四元组 + 7 条 `safe_contrasts`(含守卫的兄弟 case)+ 3 个变体(VULN-1 CRITICAL / VULN-2 / VULN-3 MEDIUM)
- `graphic_2d-安全扫描报告-zh.md` — 详细 Markdown 报告(基本信息表 + 数据流分析 + 攻击路径 + 问题代码 + 上下文代码)
- `graphic_2d-安全扫描汇总问题清单.csv` — 机器可读问题清单

---

## 与 v1 的关系

v1 [`codeql-variant-hunt`](../SKILL.md)(上级 `../SKILL.md`)已冻结。FORGE 取代 v1 的固定算子流水线(Q0–Q5 / B→A→C 强制搜索序 / E0–E5 兼载置信度与分类),改为:

```
种子 → 根安全语义 → 多条独立可证伪假设 → 每条声明最低证据 → 再选工具和查询
```

假设可以失败、被证伪、被降级——这是 FORGE 与 v1 的根本区别。废止记录见设计规格 §12。
