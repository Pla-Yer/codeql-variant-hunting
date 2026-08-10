# FORGE — Variant Hunt

FORGE 是一个从已确认 C/C++ 漏洞出发，系统搜索同语义变体并生成可追溯证据与报告的 Codex skill。

核心原则：用便宜工具形成地图，用结构工具验证关系，用运行时工具证明效果。

## 权威入口

- [`tool-forge/SKILL.md`](tool-forge/SKILL.md)：触发条件、按需文档路由、solo 主工作流与完成条件。
- [`tool-forge/schemas.py`](tool-forge/schemas.py)：hunt artifact 字段与机械不变量的唯一代码定义。
- [`tool-forge/validate.py`](tool-forge/validate.py)：引用完整性、artifact hash、safe contrast、语义桥状态与候选状态上限校验。
- [`tool-forge/references/`](tool-forge/references/)：按阶段或工具加载的专用参考；具体选择表见 `SKILL.md` 的 “Load references on demand”。

README 只介绍安装和入口，不复制 skill 的行为规范。流程或工具规则发生变化时，只修改上述权威文件。

## 适用范围

使用 FORGE：

- 已有一个或多个确认漏洞（CVE、内部 bug、修复 commit）作为语义种子；
- 需要在同一 C/C++ 代码库中寻找同安全不变量的变体；
- 需要证据可追溯、状态受约束的候选清单与报告。

不要用于无种子的常规安全评审、代码风格检查，或不需要跨文件搜索的单文件审计。

一个种子使用 solo 模式；同一代码库中至少两个独立种子可使用 batch 模式。模式和完整工作流以 `SKILL.md` 为准。

## 安装

Python 依赖：

```bash
cd tool-forge
pip install -e ".[dev]"
```

外部工具按搜索维度选用，并非全部必需：

| 工具 | 安装指南 | 入口 | 职责文档 |
|---|---|---|---|
| ql-mcp（首选）+ CodeQL CLI（降级） | [`tools/codeql/INSTALL.md`](tools/codeql/INSTALL.md) | `tools/codeql/setup-ql-mcp.sh` | 先读 [`codeql-guide.md`](tool-forge/references/codeql-guide.md)，再读 [`ql-mcp-playbook.md`](tool-forge/references/ql-mcp-playbook.md) |
| codebadger + Joern | [`tools/codebadger/INSTALL.md`](tools/codebadger/INSTALL.md) | `tools/codebadger/install-codebadger.sh` | [`codebadger-guide.md`](tool-forge/references/codebadger-guide.md) |
| ripgrep | 系统包管理器 | `rg` | [`rg-guide.md`](tool-forge/references/rg-guide.md) |

ql-mcp 当前依赖本地 schema 兼容 patch。安装或升级后运行：

```bash
tools/codeql/patch-ql-mcp-schema.sh --check
```

## CodeQL DB 选择

先执行 [`routing-principles.md`](tool-forge/references/routing-principles.md) 的选择门：

- 变体狩猎和安全审计优先健康的 build DB；
- no-build DB 用于无构建环境或定义侧侦察，并将结论标记为有界；
- 约 110M LoC 的全量 build DB 在实测中是 DataFlow 死区，即使 32 GiB 也会出现 30 分钟超时；优先使用与目标产物对齐的子系统级健康 DB；
- 超时或未完成查询的 `result_count` 为 `"unknown"`，不是 0。

完整健康阈值、缓存互斥和预算见 [`budget-rules.md`](tool-forge/references/budget-rules.md)。build/no-build 的具体查询行为分别见对应 guide。

## 最小使用流程

1. 完整读取 [`tool-forge/SKILL.md`](tool-forge/SKILL.md)。
2. 确认种子、仓库、授权范围和 solo/batch 模式。
3. 按 `SKILL.md` 的按需路由读取工具参考，并执行 Step 0–6。
4. 在 hunt 目录写入 `case.yaml`、`hypotheses/`、`raw-evidence/` 与 `candidates/`。
5. 运行校验：

   ```bash
   cd tool-forge
   python validate.py <hunt-dir>
   ```

6. 按 [`output-format.md`](tool-forge/references/output-format.md) 生成问题清单 CSV 与详细 Markdown 报告。

校验通过只证明 artifact 在机械上自洽，不证明候选成立；最终仍需完成 [`acceptance-checklist.md`](tool-forge/references/acceptance-checklist.md) 的语义复核。

## 测试

```bash
cd tool-forge
pytest
```

## 目录结构

```text
v2/
├── README.md
├── tool-forge/
│   ├── SKILL.md
│   ├── schemas.py
│   ├── validate.py
│   ├── normalize_bqrs.py
│   ├── references/
│   └── scripts/
├── tools/
│   ├── codeql/
│   └── codebadger/
├── eval/
└── docs/
```

实验、评测与设计过程分别保留在 `eval/` 和 `docs/`，不作为当前运行行为的权威来源。
