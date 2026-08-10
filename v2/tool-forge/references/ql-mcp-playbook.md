# ql-mcp 工具 Playbook

选择 CodeQL 后，在 ql-mcp 可用且支持目标操作时优先使用 ql-mcp；进入本文件前必须先完整阅读 `codeql-guide.md`。本文件只定义 ql-mcp 的当前工具契约、MCP 特有运行约束、工具目录、兼容 patch、维护方式与直接 CLI 降级场景。DB 差异见对应 DB guide，codebadger 见 `codebadger-guide.md`。

> **验证环境**: codeql-development-mcp-server v2.26.2，CodeQL CLI 2.26.1
> **当前状态**: 本地兼容 patch 必须已应用；用 `tools/codeql/patch-ql-mcp-schema.sh --check` 确认。ql-mcp 的 65 个工具均应暴露正确 schema。
> **功能验证**: 38 个工具通过实测（20 个受 patch 影响的工具 + 18 个回归）；1 个已知 handler bug；4 个重操作工具仅验证 schema、未做功能实测。

## 目录

- [当前运行契约](#当前运行契约)
- [兼容 patch](#兼容-patch)
- [工具目录](#工具目录)
- [已知问题](#已知问题)
- [环境依赖工具](#环境依赖工具)
- [高价值使用场景](#高价值使用场景)
- [ql-mcp 工作流](#ql-mcp-工作流)
- [反模式](#反模式)
- [验证记录](#验证记录)
- [维护](#维护)

## 当前运行契约

### `codeql_query_run` 是同步的，MCP 层先超时

`codeql_query_run` 同步阻塞直到 codeql 子进程结束。**MCP 请求层有自己的超时，早于你传的 codeql `--timeout`**：
- 传 `timeout=900` **不能**让 MCP 等 900s——MCP 在 ~60s 级就返回 `MCP error -32001: Request timed out`。
- codeql 子进程**不被杀**，变孤儿继续跑（实测：进程仍在，写完 bqrs 后退出）。
- 任何预期 >60s 的查询（冷缓存 setup ~5.7min build / ~11min no-build、global taint、全量 `count` 枚举）**必触发此超时**。

**正确做法（长查询）**：
1. **后台 warm-up**：DB 选定后，从 skill 根目录运行 `scripts/warm_db.sh <db>` 后台焐热 dataflow 缓存（复用 MCP server 的 `--common-caches`，使后续 MCP 查询命中热缓存 ~20s）。见 [`../SKILL.md`](../SKILL.md) Step 0。
2. **后台跑 + 轮询**：冷查询用 bash `nohup codeql query run --database=<db> --common-caches=<mcp-cache> --output=<logdir>/results.bqrs <q.ql> &`，记 logdir，轮询 `results.bqrs` 出现即完成。`warm_db.sh` 已自动检测 `--common-caches` 并打印现成 poll 命令。
3. **不中途 SIGKILL**：杀在途查询 → 缓存没完整落盘 → 下一查询重做 setup。要么等完，要么改有界查询（`exists` 短路，别用全量 `count`）。

### IMB 锁：同 DB 串行

同一 DB 上**不能并行** `codeql query run`（磁盘缓存互斥锁，fatal）。warm-up 跑着时，不要同 DB 再起查询。不同 DB 可并行。

### 非 `@kind` 查询的 metadata 警告

非 `@kind`（纯表）查询会打印 `Query interpretation failed - Query metadata is incomplete. Missing required field(s): kind`。**非致命**——BQRS 照常写出，照常用 `codeql_bqrs_decode` 读。忽略即可。

### MCP 与后台 CLI 的边界

仅当查询 **预期 <60s**（热缓存、有界结构查询、`exists` 短路）时，`codeql_query_run` 才一次返回。冷 DB / global taint / 全量枚举 → 必须 bash 后台。**判断：先 `codeql_bqrs_info` 不可能（没跑）；按 DB 冷热预估——冷就走 warm_db.sh + 后台。**

---

### 当前能力摘要

| 类别 | 数量 | 状态 |
|------|------|------|
| ql-mcp 工具 | 65 | 兼容 patch 生效时 0 个空 schema |
| 功能实测通过 | 38 | 20 个受 patch 影响的工具 + 18 个回归 |
| 已知 handler bug | 1 | `codeql_generate_log-summary` |
| 重操作、未做功能实测 | 4 | `codeql_database_create`、`codeql_test_run/accept/extract` |

**已知问题**：
- `codeql_lsp_diagnostics` — 只接受内联 `ql_code`，不能解析 `import cpp`（设计限制，非 bug）
- `codeql_generate_log-summary` — handler 级 bug：CLI 传 `--inputLog=` 而非位置参数 `<input>`（与 schema patch 无关）
- `codeql_database_create` / `codeql_test_run` / `codeql_test_accept` / `codeql_test_extract` — schema 正确但未实测（操作太重）
- `list_codeql_databases` / `list_query_run_results` / `list_mrva_run_results` — 需设置环境变量

**Patch 状态**：
```bash
tools/codeql/patch-ql-mcp-schema.sh --check
tools/codeql/patch-ql-mcp-schema.sh
tools/codeql/patch-ql-mcp-schema.sh --revert
```

---

## 兼容 patch

### Patch 目标

服务器有 65 个工具。24 个 CLI 包装工具（`codeql_bqrs_info`、`codeql_query_compile` 等）的**工具定义中本来就有正确的 Zod schema**（如 `codeql_bqrs_info` 定义了 `file: z.string().describe("BQRS file to examine")`）。

但 `registerCLITool()` 函数（dist 第 194700 行）调用 `buildEnhancedToolSchema(inputSchema)`（第 189257 行），该函数把 raw shape 包成 `z.object(shape).passthrough().transform(...)`（ZodEffects）。

`zod-to-json-schema` 转换器（第 180818-180852 行）**无法从 ZodEffects 中提取内层 shape**，输出空 schema `{properties:{}, additionalProperties:false}`。

MCP 框架执行 `additionalProperties: false`，阻止调用者传递任何参数。handler 内部验证报错 "must have required property 'X'"。

### Patch 内容

改 dist 第 194709 行一行：

```diff
- const enhancedSchema = buildEnhancedToolSchema(inputSchema);
+ const enhancedSchema = inputSchema;
```

raw shape 直接传给 `getZodSchemaObject()`，它识别为 Zod raw shape，调用 `objectFromShape()` 创建标准 `z.object(shape)`。JSON Schema 转换器正确输出 `properties: { file: {type:"string"}, format: {enum:["text","json"]}, ... }`。

**代价**：丢失 `buildEnhancedToolSchema` 的属性名纠错功能（如把 `File` 建议为 `file`），但 MCP 客户端应使用 schema 定义的精确属性名，不影响功能。

### Patch 验证

通过原始 MCP `tools/list` 请求验证：**65 个工具，0 个空 schema，全部有正确 properties + required 字段**。

功能实测：受 patch 影响的 20 个工具可用（包括核心链路 compile→run→BQRS info/decode/interpret→SARIF diff），1 个 handler 级 bug，18 个回归工具无回归。

详见“验证记录”。

---

## 工具目录

### 3.1 LSP 代码导航家族（★写查询时首选）

**关键**：4 个工具接受 `file_path`（磁盘文件），能解析 `import cpp`。`lsp_diagnostics` 只接受 `ql_code`（内联），不能解析 import。

| 工具 | 必需参数 | 可选参数 | 功能 | 实测 |
|------|----------|----------|------|------|
| `codeql_lsp_document_symbols` | `file_path` | `workspace_uri`, `names_only`, `search_path`, `file_content` | 列出 .ql/.qll 文件中的所有符号 | ✅ 4 个符号 |
| `codeql_lsp_definition` | `file_path`, `line`, `character` | `workspace_uri`, `search_path`, `file_content` | 跳转到符号定义（包括库文件） | ✅ → BitwiseOperation.qll:52 |
| `codeql_lsp_completion` | `file_path`, `line`, `character` | `workspace_uri`, `search_path`, `file_content` | 光标位置补全（含文档） | ✅ 76 个补全，含 getTarget() |
| `codeql_lsp_references` | `file_path`, `line`, `character` | `workspace_uri`, `search_path`, `file_content` | 查找符号所有引用（跨文件） | ✅ 17 处引用 |
| `codeql_lsp_diagnostics` | `ql_code` | `search_path`, `workspace_uri`, `log_level` | ⚠️ 内联语法检查，不能解析 `import cpp` | ⚠️ 设计限制 |

**LSP 使用要点**：
- `workspace_uri` 必须指向包含 `qlpack.yml` 的目录（`file:///path/to/qlpack/dir`）
- `line` / `character` 是 **0-based**（`find_predicate_position` 返回 1-based，需 -1 转换）
- 先运行 `codeql_pack_install` 安装依赖，LSP 才能解析 import

### 3.2 查询执行与编译（★patch 修复）

| 工具 | 必需参数 | 可选参数 | 功能 | 实测/警告 |
|------|----------|----------|------|----------|
| `codeql_query_compile` | `query` | `dump-dil`, `library`, `logDir`, `output`, `warnings`, `verbose`, `additionalArgs` | 编译检查（**不接 DB**） | ✅ 编译成功。⚠️ `database` 参传了会 `Unknown option: '--database'`（`codeql query compile` 是编译期，无 DB）。⚠️ 默认 `dump-dil` 开 → DIL 巨大 → stdout 溢出 `ERR_CHILD_PROCESS_STDIO_MAXBUFFER`；**必须传 `dump-dil:false`**。有 `import` 的查询用本工具（`codeql_lsp_diagnostics` 内联不解析 import）。 |
| `codeql_query_run` | `database` | `query` 或 `queryName`+`queryLanguage`, `queryPack`, `sourceFiles`, `format`, `interpretedOutput`, `evaluator-log`, `timeout`, `threads`, `ram`, `logDir`, ... | 运行查询→BQRS→SARIF | ⚠️ **同步**：MCP 层 ~60s 级超时早于 `timeout` 参数（传 `timeout=900` 不让 MCP 等）→子进程孤儿继续跑。冷/长查询走 warm-up + 后台 poll。热缓存实测 18–26s。**同 DB 串行**。 |
| `codeql_database_analyze` | `database`, `queries` | `output`, `format`, `download-location`, `threads`, `ram`, `timeout`, `logDir`, `rerun`, `format`, `verbose`, `additionalArgs` | 批量分析数据库 | ✅ 2.9MB SARIF 输出；同样受同步超时约束 |
| `codeql_database_create` | `database` | `language`, `source-root`, `command`, `build-mode`, `threads`, `ram`, `overwrite`, `extractorEnv`, ... | 创建 CodeQL 数据库 | Schema 正确，未测 |
| `codeql_query_format` | `files` | `output`, `in-place`, `check-only`, `backup`, `no-syntax-errors`, `verbose`, `additionalArgs` | 格式化 .ql 文件 | ✅ check-only 通过 |

### 3.3 BQRS 结果分析（★patch 修复）

| 工具 | 必需参数 | 可选参数 | 功能 | 实测 |
|------|----------|----------|------|------|
| `codeql_bqrs_info` | `file` | `format`, `paginate-rows`, `paginate-result-set`, `verbose`, `additionalArgs` | 查看 BQRS result set 元数据 | ✅ 20 rows, 2 cols |
| `codeql_bqrs_decode` | `files` | `format`, `output`, `result-set`, `sort-key`, `sort-direction`, `no-titles`, `entities`, `rows`, `start-at`, `verbose`, `additionalArgs` | 解码 BQRS 为 text/csv/json | ✅ 5 行 text 表格。⚠️ **大结果内联截断**（实测 242KB+ → 截断 + 存文件，提示 "use Task tool to process"）。先 `codeql_bqrs_info` 看 `rows` 数；大结果传 `output=<file>` 写盘 + `maxLines`/`rows` 分页 + `entities=url` 拿定位串；脚本按 `(func,file,param)` 去重。 |
| `codeql_bqrs_interpret` | `file`, `format`, `t` | `output`, `database`, `max-paths`, `sarif-*`, `csv-location-format`, `threads`, ... | BQRS → SARIF/CSV/graph | ✅ SARIF 转换成功 |

**BQRS 工作流**：
```
codeql_query_run → results.bqrs
  → codeql_bqrs_info(results.bqrs) → 列出 result sets
  → codeql_bqrs_decode(results.bqrs, format=text) → 读结果
  → codeql_bqrs_interpret(results.bqrs, format=sarif-latest, t=["kind=problem","id=..."]) → SARIF
```

### 3.4 SARIF 结果分析

| 工具 | 必需参数 | 可选参数 | 功能 | 实测 |
|------|----------|----------|------|------|
| `sarif_list_rules` | — | `sarifPath` / `cacheKey` | 列出规则 + 结果数 | ✅ 1 rule, 42 results |
| `sarif_store` | — | `sarifPath` / `sarifContent`, `label` | 缓存 SARIF，返回 cacheKey | ✅ |
| `sarif_extract_rule` | `ruleId` | `sarifPath` / `cacheKey` | 提取单条规则全部结果 | ✅ 42 条 |
| `sarif_diff_runs` | — | `cacheKeyA`/`sarifPathA`, `cacheKeyB`/`sarifPathB`, `labelA`, `labelB` | 对比两次运行 added/removed/changed | ✅ Q1(42) vs Q2(3) |
| `sarif_rule_to_markdown` | `ruleId` | `sarifPath` / `cacheKey` | 渲染 Markdown 表格 | ✅ |
| `sarif_compare_alerts` | `alertA`, `alertB` | `overlapMode` | 对比两个 alert 位置重叠 | Schema 正确 |
| `sarif_deduplicate_rules` | — | `cacheKeyA`/`sarifPathA`, `cacheKeyB`, `overlapThreshold` | 去重跨文件重复规则 | Schema 正确 |
| `sarif_diff_by_commits` | `refRange` | `sarifPath`/`cacheKey`, `repoPath`, `granularity` | git diff 分类 new vs pre-existing | Schema 正确 |

### 3.5 查询开发辅助

| 工具 | 必需参数 | 可选参数 | 功能 | 实测 |
|------|----------|----------|------|------|
| `search_ql_code` | `pattern`, `paths` | `includeExtensions`, `caseSensitive`, `contextLines`, `maxResults` | 搜索 .ql/.qll 文件内容 | ✅ 7 处匹配 |
| `validate_codeql_query` | `query` | `language` | 快速语法检查（不编译） | ✅ |
| `find_codeql_query_files` | `queryPath` | `language`, `resolveMetadata` | 解析查询文件元数据 + 依赖 | ✅ |
| `find_predicate_position` | `file`, `name` | — | 查找谓词行列位置（1-based） | ✅ L61:11 |
| `find_class_position` | `file`, `name` | — | 查找类行列位置（1-based） | Schema 正确 |
| `create_codeql_query` | `basePath`, `queryName`, `language` | `description`, `queryId` | 创建查询脚手架 | Schema 正确 |
| `quick_evaluate` | `file`, `db`, `symbol` | `output_path` | 验证符号存在 + 返回输出路径 | ✅ |

### 3.6 Resolve/Pack 工具（★patch 修复）

| 工具 | 必需参数 | 可选参数 | 功能 | 实测 |
|------|----------|----------|------|------|
| `codeql_resolve_database` | `database` | `format`, `verbose`, `additionalArgs` | DB 元数据 | ✅ srcArchive/datasetFolder/languages |
| `codeql_resolve_files` | `dir` | `include-extension`, `include`, `exclude`, `prune`, `follow-symlinks`, `format`, `verbose`, `additionalArgs` | 查找 QL 文件 | ✅ 7 个 .ql |
| `codeql_resolve_metadata` | `query` | `format`, `verbose`, `additionalArgs` | 查询 @name/@kind/@id 等 | ✅ |
| `codeql_resolve_library-path` | `query` | `format`, `verbose`, `additionalArgs` | 解析库路径 | ✅ --dbscheme + --full-library-path |
| `codeql_resolve_packs` | `search-path` | `format`, `verbose`, `additionalArgs` | 列出 packs | ✅ g2d-sec-variant + 全部 codeql |
| `codeql_resolve_qlref` | `qlref` | `format`, `verbose`, `additionalArgs` | .qlref → .ql 解析 | ✅ |
| `codeql_resolve_tests` | `tests` | `format`, `verbose`, `additionalArgs` | 测试路径解析 | ✅ |
| `codeql_resolve_languages` | — | `format`, `verbose`, `additionalArgs` | 列出提取器 | ✅ 15 个 |
| `codeql_resolve_queries` | — | `directory`, `language`, `format`, `additional-packs`, `verbose` | 列出查询套件 | ✅ 60+ 个 .qls |
| `codeql_pack_install` | — | `packDir`, `force`, `no-strict-mode`, `verbose`, `additionalArgs` | 安装 pack 依赖 | ✅ |
| `codeql_pack_ls` | — | `dir`, `format`, `groups`, `verbose`, `additionalArgs` | 列出 packs | ✅ g2d-sec-variant@0.0.1 |

### 3.7 测试工具（★patch 修复，schema 正确但未测）

| 工具 | 必需参数 | 可选参数 | 功能 | 状态 |
|------|----------|----------|------|------|
| `codeql_test_run` | `tests` | `show-extractor-output`, `keep-databases`, `check-diff-informed`, `threads`, `ram`, `verbose`, ... | 运行查询测试 | Schema 正确，未测 |
| `codeql_test_accept` | `tests` | `verbose`, `additionalArgs` | 接受测试结果 | Schema 正确，未测 |
| `codeql_test_extract` | `tests` | `language`, `threads`, `ram`, `verbose`, `additionalArgs` | 提取测试数据库 | Schema 正确，未测 |

### 3.8 其他工具（★patch 修复）

| 工具 | 必需参数 | 可选参数 | 功能 | 状态 |
|------|----------|----------|------|------|
| `codeql_generate_query-help` | `query` | `outputFile`, `format`, `verbose`, `additionalArgs` | 生成查询帮助文档 | ✅ 报告无 .qhelp |
| `codeql_generate_log-summary` | `inputLog` | `outputFile`, `format`, `minify-output`, `utc`, `verbose`, `additionalArgs` | ⚠️ Handler bug：传 `--inputLog=` 而非位置参数 | ⚠️ 见“已知问题” |

### 3.9 性能分析与缓存

| 工具 | 必需参数 | 可选参数 | 功能 | 状态 |
|------|----------|----------|------|------|
| `profile_codeql_query` | `query`, `database` | `evaluatorLog`, `outputDir` | 运行查询 + 性能分析 | Schema 正确 |
| `profile_codeql_query_from_logs` | `evaluatorLog` | `outputDir`, `topN` | 从日志分析性能 | Schema 正确 |
| `query_results_cache_lookup` | — | `cacheKey`/`queryName`/`ruleId`/`databasePath`/`language` | 检查缓存 | ✅ |
| `query_results_cache_retrieve` | `cacheKey` | `lineRange`, `resultIndices`, `fileFilter`, `maxLines`, `maxResults` | 检索缓存 | Schema 正确 |
| `query_results_cache_compare` | — | `queryName`/`ruleId`/`language` | 跨 DB 对比 | Schema 正确 |
| `query_results_cache_clear` | — | `cacheKey`/`queryName`/`ruleId`/`databasePath`/`all` | 清除缓存 | Schema 正确 |

### 3.10 数据库与源码

| 工具 | 必需参数 | 可选参数 | 功能 | 实测 |
|------|----------|----------|------|------|
| `register_database` | `db_path` | — | 注册 DB（验证结构） | ✅ |
| `read_database_source` | `databasePath` | `filePath`/`prefix`, `startLine`/`endLine`, `maxEntries` | 从 DB src.zip 读源码 | ✅ rs_image_cache.cpp:140-160 |
| `list_codeql_databases` | — | `language` | ⚠️ 需 `CODEQL_DATABASES_BASE_DIRS` | ⚠️ 见“环境依赖工具” |
| `list_query_run_results` | — | `language`/`queryName`/`queryPath` | ⚠️ 需 `CODEQL_QUERY_RUN_RESULTS_DIRS` | ⚠️ 见“环境依赖工具” |
| `list_mrva_run_results` | — | `runId` | ⚠️ 需 `CODEQL_MRVA_RUN_RESULTS_DIRS` | 未使用 |

### 3.11 Annotation/Audit 工具

10 个工具（`annotation_create`/`get`/`list`/`update`/`delete`/`search` + `audit_store_findings`/`list_findings`/`add_notes`/`clear_repo`），全部有正确 schema。

---

## 已知问题

### 4.1 `codeql_generate_log-summary` handler bug

**与 schema patch 无关的独立 bug**。

Schema 正确（`inputLog: z.string()` 必填），但 handler 将参数构造为 `--inputLog=<path>`，而 CLI 期望位置参数 `<input>`：

```
$ codeql generate log-summary --help
Usage: codeql generate log-summary [options] <input>
```

Handler 输出：`codeql generate log-summary --inputLog=<path>` → "Missing required parameter: '<input>'"

**替代方案**：用 bash `codeql generate log-summary <evaluator-log.jsonl>`

**影响**：仅此 1 个工具。其他 64 个工具均正常。

### 4.2 `codeql_lsp_diagnostics` 设计限制

只接受 `ql_code`（内联），不能解析 `import cpp`。即使设置 `search_path` 和 `workspace_uri` 也不行。

**替代方案**：用 `codeql_lsp_document_symbols` / `codeql_lsp_completion` / `codeql_lsp_definition` / `codeql_lsp_references`（接受 `file_path`，能解析 import），或用 `codeql_query_compile` 编译检查。

---

## 环境依赖工具

### 5.1 `list_codeql_databases`

需要 `CODEQL_DATABASES_BASE_DIRS` 环境变量（冒号分隔的目录列表）。

```bash
export CODEQL_DATABASES_BASE_DIRS=/srv/workspace/G2D-Sec/codeql-dbs
```

**替代**：用 `register_database` + `read_database_source`（直接传 `databasePath`，不依赖环境变量）。

### 5.2 `list_query_run_results`

需要 `CODEQL_QUERY_RUN_RESULTS_DIRS` 环境变量。

```bash
export CODEQL_QUERY_RUN_RESULTS_DIRS=/tmp/opencode/ql-results
```

**替代**：直接用 `sarif_list_rules(sarifPath=<file.sarif>)` + `sarif_extract_rule`。

### 5.3 `list_mrva_run_results`

需要 `CODEQL_MRVA_RUN_RESULTS_DIRS` 环境变量。当前不使用。

---

## 高价值使用场景

### 场景 1：用 LSP document_symbols 防止类名错误

```
codeql_lsp_document_symbols(
    file_path = "/opt/codeql/2.26.1/codeql/qlpacks/codeql/cpp-all/12.0.0/experimental/semmle/code/cpp/rangeanalysis/extensions/ConstantShiftExprRange.qll",
    workspace_uri = "file:///opt/codeql/2.26.1/codeql/qlpacks/codeql/cpp-all/12.0.0/"
)
```
→ ✅ 列出文件中所有类/谓词，直接看到 `RShiftExpr` 而非 `ShiftExpr`。

### 场景 2：用 LSP definition 查看方法定义

```
codeql_lsp_definition(
    file_path = "<query.ql>",
    line = 35, character = 23,    # VariableAccess 位置（0-based）
    workspace_uri = "file:///<qlpack-dir>"
)
```
→ ✅ 返回 `BitwiseOperation.qll:52` 定义位置。

### 场景 3：用 LSP completion 加速 API 发现

```
codeql_lsp_completion(
    file_path = "<query.ql>",
    line = 46, character = 7,     # `va.` 后的位置（0-based）
    workspace_uri = "file:///<qlpack-dir>"
)
```
→ ✅ 76 个补全，含 `getTarget()` + 文档 "Gets the accessed variable"。

### 场景 4：用 quick_evaluate 验证谓词存在

```
quick_evaluate(
    file = "/path/to/query.ql",
    db = "/path/to/codeql-db",
    symbol = "vulnerableCacheMethod"
)
```
→ ✅ 验证谓词存在 + 返回输出路径。

### 场景 5：用 sarif_diff_runs 精确对比查询迭代

```
cacheKey1 = sarif_store(sarifPath="result1.sarif", label="Q1-broad")
cacheKey2 = sarif_store(sarifPath="result2.sarif", label="Q2-precise")
sarif_diff_runs(cacheKeyA=cacheKey1, cacheKeyB=cacheKey2)
```
→ ✅ 输出 added/removed/changed rules + result count delta。

### 场景 6：用 read_database_source 读 DB 源码

```
read_database_source(
    databasePath = "/srv/workspace/G2D-Sec/codeql-dbs/graphic_2d-cpp-none-db",
    filePath = "rosen/modules/render_service_base/src/render/rs_image_cache.cpp",
    startLine = 140, endLine = 160
)
```
→ ✅ 从 DB src.zip 读源码，行号与 DB 一致。

**注意**：`filePath` 不需要前导 `/`。先不传 `filePath` 列出所有文件。

### 场景 7：用 profile_codeql_query 分析慢查询

```
profile_codeql_query(
    query = "/path/to/slow-query.ql",
    database = "/path/to/codeql-db",
    outputDir = "/tmp/opencode/profile"
)
```
→ Schema 正确，需 query + database。提供 `evaluatorLog` 可直接分析已有日志。

---

## ql-mcp 工作流

```
你要做什么？
│
├─ 写/编辑 QL 查询
│  ├─ 查看文件中有哪些符号 → codeql_lsp_document_symbols
│  ├─ 查看类型/方法定义 → codeql_lsp_definition
│  ├─ 补全方法名 → codeql_lsp_completion
│  ├─ 查找符号引用 → codeql_lsp_references
│  ├─ 查找谓词位置 → find_predicate_position
│  ├─ 快速语法检查 → validate_codeql_query
│  └─ 格式化 → codeql_query_format
│
├─ 编译/运行查询（当前 schema 可调用；运行仍受同步超时约束）
│  ├─ DB 选定后 warm-up → bash tool-forge/scripts/warm_db.sh <db>（后台，复用 MCP cache）
│  ├─ 编译检查（API/语法错误不到达 DB）→ codeql_query_compile(query=<.ql>, dump-dil:false)  ⚠️ 不传 database
│  ├─ 短查询（热缓存/<60s，有界/exists）→ codeql_query_run(database, query, format, interpretedOutput)  ✅ MCP 一次返回
│  ├─ 长查询（冷/global taint/全量 count）→ bash nohup codeql query run --common-caches=<mcp> ... & + poll results.bqrs  ⚠️ MCP 必超时
│  ├─ 批量分析 → codeql_database_analyze(database, queries, format, output)（同样受同步超时约束）
│  └─ 安装依赖 → codeql_pack_install(packDir=<qlpack-dir>)
│
├─ 分析结果
│  ├─ 查看 BQRS 元数据 → codeql_bqrs_info(file=<.bqrs>)
│  ├─ 解码 BQRS → codeql_bqrs_decode(files=[<.bqrs>], format="text")
│  ├─ BQRS → SARIF → codeql_bqrs_interpret(file=<.bqrs>, format="sarif-latest", t=["kind=...","id=..."], output=<out>)
│  ├─ 列出 SARIF 规则 → sarif_list_rules
│  ├─ 提取单条规则 → sarif_extract_rule
│  ├─ 对比两次运行 → sarif_diff_runs
│  ├─ 渲染报告 → sarif_rule_to_markdown
│  └─ 缓存 SARIF → sarif_store
│
├─ 读源码
│  ├─ 从 DB 读（行号一致）→ read_database_source
│  ├─ 从 build-tree 读 → read 工具（行号可能漂移）
│  └─ 搜索 .ql 文件 → search_ql_code
│
├─ 数据库管理
│  ├─ 注册 DB → register_database
│  ├─ 解析 DB 元数据 → codeql_resolve_database(database=<db>)
│  ├─ 列出 DB → list_codeql_databases (需环境变量) 或 register + read_database_source
│  └─ 创建 DB → codeql_database_create (schema 正确，未测) 或 bash: codeql database create
│
├─ 查询元数据与依赖
│  ├─ 解析 @name/@kind/@id → codeql_resolve_metadata(query=<.ql>)
│  ├─ 解析库路径 → codeql_resolve_library-path(query=<.ql>)
│  ├─ 列出 packs → codeql_resolve_packs(search-path=<dir>)
│  ├─ 列出 packs in dir → codeql_pack_ls(dir=<qlpack-dir>)
│  ├─ 查找 QL 文件 → codeql_resolve_files(dir=<dir>)
│  ├─ 解析 .qlref → codeql_resolve_qlref(qlref=<.qlref>)
│  └─ 查询文件元数据 → find_codeql_query_files(queryPath=<.ql>)
│
└─ 性能分析
   ├─ 分析慢查询 → profile_codeql_query
   └─ 从日志分析 → profile_codeql_query_from_logs
```

**需要 bash 的场景（不止 log-summary）**：
1. `codeql_generate_log-summary`（handler bug，见 §4.1）。
2. **冷/长查询的后台运行 + 轮询**：`codeql_query_run` 同步，MCP 层约 60 秒超时；冷 DB setup（5.7–11 分钟）/global taint/全量 count 必须 `nohup ... &` + poll `results.bqrs`。用 `tool-forge/scripts/warm_db.sh` 自动化。

---

## 反模式

### ❌ 不要用 lsp_diagnostics 验证有 import 的查询

`lsp_diagnostics` 只接受 `ql_code`（内联），不能解析 `import cpp`。

**替代**：用 `codeql_lsp_document_symbols`（接受 `file_path`）或 `codeql_query_compile`。

### ❌ 不要混淆失败类型

| 失败信息 | 含义 | 行动 |
|----------|------|------|
| "must have required property 'X'" | patch 未应用或 npm update 覆盖了 patch | 运行 `tools/codeql/patch-ql-mcp-schema.sh` |
| "No database base directories configured" | 环境变量未设置 | 设 `CODEQL_DATABASES_BASE_DIRS` 或用 `register_database` |
| "could not resolve module cpp" | lsp_diagnostics 内联限制 | 用 `codeql_lsp_document_symbols` 代替 |
| "Missing required parameter: '<input>'" | `codeql_generate_log-summary` handler bug | 用 bash `codeql generate log-summary <file>` |

### ❌ 不要在 npm update 后忘记重新 patch

`npm update codeql-development-mcp-server` 会覆盖 dist 文件，24 个工具的 schema 会重新变为空。

**检查**：`tools/codeql/patch-ql-mcp-schema.sh --check`
**修复**：`tools/codeql/patch-ql-mcp-schema.sh`

---

## 验证记录

### 测试环境

| 项 | 值 |
|---|---|
| MCP 服务器 | codeql-development-mcp-server v2.26.2 |
| 服务器路径 | /root/.local/lib/node_modules/codeql-development-mcp-server/ |
| CodeQL CLI | 2.26.1 (/opt/codeql/2.26.1/codeql/codeql) |
| 测试数据库 | build: `/srv/workspace/.../codeql/graphic_2d_db` (C/C++, **1.26M LoC**, 真实 ninja 构建)；no-build: `/srv/workspace/G2D-Sec/codeql-dbs/graphic_2d-cpp-none-db` (过度索引, 4M+ 表达式/743K 函数) |
| 测试查询 | /srv/workspace/G2D-Sec/reports/variant-hunt/CachePidDecodedNoCallingPidCheck.ql |
| 测试 SARIF | result.sarif (42 results) + result2.sarif (3 results) |

---

### 工具验证（2026-08-04）

#### 受兼容 patch 影响的工具

| # | 工具 | 参数 | 结果 |
|---|------|------|------|
| 1 | `codeql_bqrs_info` | `file` | ✅ 20 rows, 2 cols |
| 2 | `codeql_bqrs_decode` | `files`, `format`, `rows` | ✅ 5 行 text 表格 |
| 3 | `codeql_bqrs_interpret` | `file`, `format`, `t`, `output` | ✅ BQRS → SARIF |
| 4 | `codeql_query_compile` | `query`, `dump-dil=false` | ✅ 编译成功（⚠️ 默认 dump-dil 溢出 stdout；⚠️ 传 `database` 被拒） |
| 5 | `codeql_query_run` | `database`, `query`, `format`, `interpretedOutput` | ✅ 18–26s 全链路（**热缓存**）；冷查询 MCP 同步超时→后台运行 |
| 6 | `codeql_query_format` | `files`, `check-only` | ✅ |
| 7 | `codeql_database_analyze` | `database`, `queries`, `format`, `output`, `threads` | ✅ 2.9MB SARIF |
| 8 | `codeql_resolve_database` | `database` | ✅ DB 元数据 |
| 9 | `codeql_resolve_files` | `dir`, `include-extension` | ✅ 7 个 .ql |
| 10 | `codeql_resolve_metadata` | `query` | ✅ @name/@kind/@id |
| 11 | `codeql_resolve_library-path` | `query` | ✅ --dbscheme + --full-library-path |
| 12 | `codeql_resolve_packs` | `search-path` | ✅ 全部 packs |
| 13 | `codeql_resolve_qlref` | `qlref` | ✅ .qlref → .ql |
| 14 | `codeql_resolve_tests` | `tests` | ✅ |
| 15 | `codeql_pack_install` | `packDir` | ✅ 12 个 pack 依赖 |
| 16 | `codeql_pack_ls` | `dir` | ✅ g2d-sec-variant@0.0.1 |
| 17 | `codeql_generate_query-help` | `query`, `format` | ✅ |
| 18 | `codeql_generate_log-summary` | `inputLog`, `format` | ⚠️ handler bug |
| 19 | `codeql_database_create` | — | 未测（太重） |
| 20 | `codeql_test_run` | — | 未测 |
| 21 | `codeql_test_accept` | — | 未测 |
| 22 | `codeql_test_extract` | — | 未测 |
| 23 | `codeql_resolve_languages` | — | ✅ 15 个提取器 |
| 24 | `codeql_resolve_queries` | — | ✅ 60+ 个套件 |

#### 回归工具

18/18 全部通过，无回归。

#### 兼容 patch 对比

| 指标 | Patch 前 | Patch 后 |
|------|----------|----------|
| 空 schema 工具数 | 24 | **0** |
| 可用工具总数 | 41 | **65** |
| 实测通过 | 18 | **38+** |
| handler 级 bug | 24 | **1** |
| 核心查询链路（schema 可调用性） | ❌ 未应用 patch 时需 bash 包装 | ✅ 应用 patch 后 MCP 可调；冷/长查询仍需后台 CLI |

---

## 维护

### Patch 维护

- **npm update 后**：`tools/codeql/patch-ql-mcp-schema.sh` 重新应用
- **检查状态**：`tools/codeql/patch-ql-mcp-schema.sh --check`
- **回退**：`tools/codeql/patch-ql-mcp-schema.sh --revert`
- **手动应用**（仓库根目录）：`PKG=$(npm root -g)/codeql-development-mcp-server && patch -d "$PKG" -p1 < tools/codeql/ql-mcp-schema-fix.patch`
- **服务器升级后**：如果上游修复了此 bug（`buildEnhancedToolSchema` 不再产生空 schema），patch 脚本会检测目标行不匹配并拒绝应用

### 上游 bug 报告

- 仓库: https://github.com/advanced-security/codeql-development-mcp-server
- Bug: `buildEnhancedToolSchema()` (src/lib/tool-schema.ts) 用 `z.object(shape).passthrough().transform()` 包裹 raw shape，导致 `zod-to-json-schema` 转换器输出空 schema
- 修复建议: 在 `registerCLITool()` 中直接传 raw shape 给 `registerTool(inputSchema)`，或让 `getZodSchemaObject()` / `normalizeObjectSchema()` 正确解包 ZodEffects
