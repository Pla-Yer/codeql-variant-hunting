---
name: forge-variant-hunting
description: Use when finding sibling/variant vulnerabilities from a known C/C++ vulnerability (CVE, internal bug, fix commit) — a confirmed issue must exist as the semantic seed. Also use when triaging CodeQL or grep matches into evidence-backed variant candidates across a C/C++ codebase.
---

# FORGE — Variant Hunt

## Overview

Variant vulnerability = same vulnerability semantics, different in at least one dimension. No single tool covers all dimensions. Search orthogonally: 5 dimensions × right tool per dimension × cross-validate × blind-spot scan.

**Core principle:** 用便宜工具形成地图，用结构工具验证关系，用运行时工具证明效果。

**⚠️ 使用任何工具前，必须先读对应的参考文档。** 每个工具的参考文档包含正确的 API/类型名、可直接复制的查询模板、已知盲点和陷阱。凭记忆写查询会导致语法错误（类型名写错、方法名写错）和遗漏盲点。读文档是使用工具的前置条件，不是可选步骤。

| 工具 | 必读文档 | 读什么 |
|------|---------|--------|
| CodeQL | `references/codeql-guide.md` | 查询模板（可复制）、正确的类型名和方法名、none-build 实践 |
| CodeQL MCP | `references/ql-mcp-playbook.md` | 65 个 MCP 工具、工作流（compile→run→decode）、决策树 |
| codebadger | `references/codebadger-guide.md` | CPGQL 有效模式、c2cpg 覆盖限制、必做工作流（验证文件在 CPG） |
| grep | `references/rg-guide.md` | 逐 case guard 审计模式、同文件兄弟扫描、sink family 枚举 |
| 工具-维度适配 | `references/routing-principles.md` | 哪个工具管哪个维度、盲点交叉覆盖、0 结果诊断流程 |

文档短且聚焦——读 2 分钟，修语法错误要 10 分钟以上。

## When to Use

- You have a **confirmed vulnerability** (CVE, bug, fix commit) as a semantic seed
- You have a **codebase** to search for same-semantic variants
- You need **systematic coverage** — not just "grep and hope"

**When NOT to use:**
- No known seed (use general security review)
- Style issues or non-vulnerability patterns
- Single-file audit without cross-file variant search

## Step 0: Seed Analysis (5 min)

Extract the vulnerability four-tuple from the seed:

```
V_seed = (Source, Sink, Guard, Path)
```

| Element | What to extract | IPC ownership example |
|---------|-----------------|---------------------|
| **Source** | Attacker-controlled data entry (IPC Parcel, file, network) | Parcel uint64 reader (e.g. `UnmarshallingPidPlusId`) |
| **Sink** | Dangerous operation (cache mutator, resource release, privilege op) | Cache/resource class operation with uint64 key, no caller-id check |
| **Guard** | Should exist but may be missing | Caller-id validation (e.g. `IsValidCallingPid(ExtractPid(id), callingPid)`) |
| **Path** | Source → Sink route (direct, command, callback, destructor) | IPC Parcel → unmarshalling → cache mutator |

Then derive 5 search dimensions:

| Dimension | What to search | From seed |
|-----------|---------------|-----------|
| **Sink** | Same-pattern sinks (same container, same primitive, same manager field, same dispatcher) | Sink's verb + parameter type + class pattern |
| **Source** | All attacker-controlled uint64 entry points | Source function + sibling Parcel readers |
| **Guard** | All IPC cases that read uint64 — which have guard, which don't | Guard function name + where it should be |
| **Path** | All route types from source to sink (not just the obvious one) | Seed's path + alternative paths |
| **Boundary** | All IPC stub files — which boundaries are checked | Seed's stub + sibling stubs |

Write `case.yaml` with the four-tuple + `safe_contrasts` (peer-safe cases with guard). **safe_contrasts must be explicitly disposed** — `provided` with evidence, or `unavailable` with reason + search evidence. Empty array is rejected by schema.

## Step 0.5: Project Understanding (before searching)

Don't assume the seed's functions/patterns are the only ones. This codebase may use different functions for the same security primitive. Read project documentation and code to discover ALL relevant patterns:

1. **Read project docs** — README, architecture docs, security design docs, API references, code comments. Understand the project's IPC framework, security model, naming conventions, and resource management patterns. The project may have docs explaining its security architecture, resource lifecycle, IPC boundaries.

2. **Discover all guard functions** — From the seed's guard, search for ALL functions that serve the same purpose (identity extraction, permission check, ownership validation). The codebase may use different function names for different resource types — don't assume there's only one guard function.

3. **Discover all source functions** — From the seed's source, search for ALL functions that read attacker-controlled data into the same type. Different code paths may use different reader functions — don't assume there's only one.

4. **Discover all sink families** — From the seed's sink, search broadly for similar resource operations. Don't limit to families you already know — actively discover new ones through project docs, code patterns (singleton + uint64 parameter), codebadger typeDecl/parameter reverse lookup, and CodeQL queries. **A family you didn't discover is a blind spot you don't even know you have.**

This understanding informs Steps 1-3: you search for ALL patterns you discovered, not just the seed's patterns.

**Search all layers regardless of seed framing.** The seed tells you WHERE the vulnerability is, not WHERE TO SEARCH. The seed may point to a sink class, an IPC stub case, or a data flow path — but variants exist across ALL layers. Regardless of where the seed points:
- **Audit ALL IPC stub files** — even if the seed points to a sink class (not a stub), other stub cases may reach OTHER sinks with the same missing guard
- **Trace ALL sink families** — even if the seed points to a specific IPC stub case, the same guard pattern may be missing on entirely different resource types reachable via command/data deserialization paths (not direct stub cases)
- **Check ALL path types** — even if the seed describes one path, "hidden sinks" may exist: sinks not directly in any IPC stub but reachable via transaction data deserialization, command processing, or object lifecycle

## Step 1: Five-Dimension Parallel Search

Each tool has **structural blind spots** — not accidental, but inherent to its cognitive architecture. Match tools to dimensions:

| Dimension | Right tool(s) | Why | Wrong tool + failure |
|-----------|--------------|-----|---------------------|
| **Sink** | CodeQL (mutator verb + uint64 param + Instance() pattern) **or** codebadger (`parameter.name("uniqueId")` reverse lookup) | CodeQL matches semantic patterns across classes; codebadger matches by AST parameter slot | grep — can only search known class names, can't enumerate by pattern |
| **Source** | CodeQL (Parcel reader call enumeration) **or** codebadger (same parameter reverse lookup) | Can enumerate all call sites | grep — too many false positives on function name |
| **Guard** | **grep** (per-case text comparison) **or** codebadger (negative evidence: `cpg.call.name(".*Guard.*")` → 0 = no guard) | grep does per-case; codebadger gives whole-CPG negative signal | CodeQL — `not exists` on case-block level is structurally unresolvable, returns 0 hits |
| **Path** | codegraph + CodeQL DataFlow (call chain tracing) | Can follow cross-function paths | grep — can't trace call graph; codebadger — cross-CPG chains broken, in-CPG only |
| **Boundary** | grep (ALL stub files with uint64 reads — apply per-case guard audit to EACH) | Per-file guard audit scales to all stubs | codebadger — CPG scope limited, external files need grep |

**Cross-file search:** For EACH stub file that reads uint64, apply the same per-case guard audit grep pattern. Don't just search the seed's stub file — other stub files may have the same unguarded pattern. Cross-file variants are easy to miss if you only search the seed's file.

**codebadger CPG 生成需要 30-90 秒。** 在 Step 1 开始时立即 `generate_cpg`（异步加载），这样 grep/CodeQL 搜索完成时 CPG 已就绪。不要因为"要等加载"而跳过 codebadger——先启动再做其他搜索。**使用 codebadger 前必须读 `references/codebadger-guide.md`**——它包含必做工作流（先验证目标文件在 CPG 再查询）和有效的 CPGQL 模式。

**CodeQL 查询：必须先读 `references/codeql-guide.md` 再写。** 它包含正确的类型名（如 `ReinterpretCast` 而非 `ReinterpretExpr`）、正确的方法名（如 `getExpr()` 而非 `getOperand()`）、可直接复制的查询模板。**Getter must be queried independently from mutator** — a common mistake is to only match destructive operations (release/erase/clear) and miss read operations (get/has/find/lookup), which can be the strongest variant path.

**Guard audit** (per-case grep): **必须先读 `references/rg-guide.md`**——它包含逐 case grep 模式、同文件兄弟扫描技术、amplification factor 搜索模式。CodeQL returns 0 for guard dimension — structural limitation (see `references/routing-principles.md` for two-level analysis). Must use grep.

**0 results ≠ no vulnerability.** Diagnose: extraction failure? source-node modeling error? call resolution incomplete? true no-result? See `references/routing-principles.md` for diagnosis flowchart. Record `result_count: "unknown"` on timeout — never `0`.

## Step 2: Path Completeness (Per Sink, 5 Path Types)

A common failure is to only check the most obvious path (write/release via IPC stub). The strongest variants are often on **alternative paths** — especially read/callback paths that bypass IPC stub guards entirely.

For each sink found in Step 1, check ALL 5 path types. **Sinks may be "hidden"** — not directly in any IPC stub case but reachable via transaction data deserialization, command processing, or object lifecycle. If the seed points to a sink class (not a stub case), trace backward to find ALL entry paths to that sink, including command/data-deserialization paths that bypass IPC stub guards entirely.

| Path type | What to check | How |
|-----------|--------------|-----|
| **Write/release** (IPC stub → mutator) | Does the IPC case have guard? | grep (Step 1 Guard dimension) |
| **Read/callback** (callback → getter) | Is there a callback registration that reaches the getter without guard? | grep for callback registration patterns taking uint64; codegraph trace callback callers |
| **Command** (IPC → command → processing → mutator) | Does command processing check caller-id validity? | CodeQL DataFlow source→sink; grep command handler for log-only-or-no-block guards |
| **Destructor** (object lifecycle → destructor → mutator) | Does destructor reach sink? | codegraph: trace destructor callers |
| **Getter** (object → getter → mutator) | Is getter called externally without guard? | CodeQL: getter + external caller (separate from mutator query) |

**"Already guarded" verification:** When judging a candidate as "safe" because one path has guard, verify ALL paths. A class can have guard on its write/release path but NO guard on its read/callback path — and the read path is often the directly exploitable one. Single-path verification is the most dangerous misjudgment.

**Deferred guard check:** Some IPC frameworks store `remotePid_ = GetCallingPid()` at connection creation and pass it to agent methods. The stub may lack guard, but the agent layer MAY have a downstream `ExtractPid(id) != remotePid` guard. For each unguarded stub case: trace whether `remotePid_` is passed to the agent, and whether the agent actually uses it for caller-id comparison (not just stores it as metadata).

## Step 3: Blind Spot Scanning (After Main Search)

After completing the 5-dimension search, perform explicit blind-spot scanning. These failures are **structural** — they happen because of how human/agent cognition works, not because of tool limitations.

### 3a: Same-File Sibling Scan

After finding a variant in a file, **do not stop scanning that file.** A sibling variant can exist just tens of lines away, using the same pattern, and be missed because of cognitive closure ("this file is done"). For each finding: grep the same file for all other case blocks / uint64 reads / guard calls, and check each for the same missing-guard pattern. **READ `references/rg-guide.md`** for the same-file sibling scan technique.

### 3b: Sink Family Discovery + Checklist

Don't just "list known sink families" — **actively discover new ones** before checking:

1. From project docs (Step 0.5): what resource types, cache types, manager classes exist in this codebase?
2. From code: grep for `Instance()` singleton + uint64 parameter methods — these are potential sinks you may not know about
3. From codebadger: `cpg.typeDecl.name(".*<pattern>.*")` or `cpg.method.parameter.name("<key-param>")` reverse lookup
4. From CodeQL: parameter type + method name pattern matching

Then **explicitly search each discovered family, even if no tool hit it.** A family listed but not searched is a structural blind spot — the tool may not have matched the pattern, but the variant still exists.

### 3c: False-Positive Verification

For each candidate judged "guarded" or "not a variant": verify the judgment checked ALL path types, not just one. **READ `references/acceptance-checklist.md`** for the verification checklist.

### 3d: Amplification Factor Search

Search for **systematic amplifiers** — one fix closes many variants:

| Amplifier | Pattern | How to search |
|-----------|--------|---------------|
| Base-class no-op guard | Base class guard method returns `true` unconditionally | grep guard method in base class; check return value |
| Source-level no validation | Source function distributes attacker input without validating | Check source function implementation for validation before distribution |
| Log-only guard | Guard check logs failure but does not return/break | grep for guard-failure logging; check if control flow continues past the log |

See `references/rg-guide.md` for grep patterns. **使用前先读 `references/rg-guide.md`**——它包含 base-class no-op guard、source-level no validation、log-only guard 三类 amplification factor 的 grep 模式。

## Step 4: Cross-Validation

Each finding must be validated by a **different tool** from a different dimension:

| Finding from | Validate with | Check |
|-------------|---------------|-------|
| CodeQL sink | grep | Is this sink reachable from an unguarded IPC case? |
| grep unguarded case | codegraph | Does the uint64 actually reach a sink? |
| Human "guarded" judgment | All paths | Did you check read/callback path, not just write/release? |
| Amplification factor | CodeQL | How many call sites are affected? |

## Step 5: Evidence Recording + Validation

Write `hypothesis-*.yaml` for each search direction. Write `raw-evidence/*.jsonl` for each tool result. Write `candidate-*.yaml` referencing evidence. Shape examples: `references/artifact-contracts.md` (`schemas.py` is normative). If producing a report (not a formal hunt directory), safe_contrasts can be documented as a table in the seed analysis section.

**`falsified_if` must be a real observable condition** — `TBD`/`N/A`/`TODO`/`unknown` are rejected by schema.

**`evidence_refs` reference real EvidenceRecords** — `evidence_profile` is derived by `validate.py`, not hand-written. You cannot write `evidence_profile: [L5]` — you must reference an L5 EvidenceRecord.

Run `python validate.py <hunt-dir>`. If it fails, go back and fix the specific issue.

## Step 6: Output (Two Required Deliverables)

Produce **two** output files:

### 1. 问题清单 CSV

A machine-readable issue list, one row per variant. Format: see `references/output-format.md`.

### 2. 详细安全扫描报告 (Markdown)

A human-readable report with: summary tables (by severity, by rule, by category) + per-variant detail (基本信息表 + 问题描述 + 数据流分析 + 攻击路径 + 问题代码 + 上下文代码 + 影响 + 修复建议). Format: see `references/output-format.md`.

**Each variant must include:**
- 数据流分析 (SOURCE → PROPAGATION → SINK)
- 攻击路径 (入口 → 传播 → 利用 → 影响)
- 问题代码 (annotated code with ← markers)
- 上下文代码 (correct pattern for comparison, e.g., a guarded sibling case)

## State Ceiling (What validate.py Enforces)

| State | Mechanical requirement |
|-------|----------------------|
| `exploratory` | ≥1 evidence ref |
| `static_candidate` | evidence supports `missing_enforcement` + `semantic_bridge` ∈ {proven, not_required} + safe_contrasts disposed |
| `security_relevant` | above + evidence supports `attacker_influence` AND `security_consequence` |
| `confirmed` | above + L5 evidence supports `runtime_effect` + `runtime_provenance` |

**Static finding ≠ vulnerability.** `confirmed` requires L5 runtime proof.

## Rationalization Table

| Excuse | Reality |
|--------|--------|
| "CodeQL returned 0 hits for guard dimension → no vulnerability" | CodeQL can't express "case block missing guard" — returns 0 for structural reasons. Use grep for guard dimension. |
| "This file already checked (found a variant) → move on" | A sibling variant can exist just tens of lines away in the same file, same pattern. Same-file sibling scan is mandatory. |
| "This class has guard on the write path → safe" | Only checked write/release path. Read/callback path may have NO guard — often the strongest variant. Must check ALL 5 path types. |
| "Sink family listed in case contract but no tool hit → skip" | Sink family checklist requires explicit search even if no tool hit. Variants exist regardless of tool coverage. |
| "CodeQL timed out → result_count: 0, no results" | Timeout = `result_count: "unknown"`, NOT 0. 0 conflates "no results" with "didn't finish." |
| "line-proximity shows guard right before sink → high_confidence" | line-proximity is heuristic only — max `static_candidate`, never `high_confidence_static`. |
| "Static candidate is clearly exploitable → call it vulnerability" | Static finding ≠ vulnerability. `confirmed` needs L5 runtime PoC. |
| "I'll just use CodeQL for everything" | CodeQL returns 0 for guard dimension. grep returns incomplete for sink taxonomy. codebadger can't close cross-CPG chains. Each tool has structural blind spots — must match tool to dimension. |
| "codebadger CPG has the file → all queries are valid" | c2cpg coverage is non-deterministic — entire directories can be missing. Must verify target files in CPG before querying (`cpg.file.name(".*target.*").name.l`). See `references/codebadger-guide.md`. |
| "CodeQL confirmed the sink → no need for grep cross-validation" | Cross-validation catches false positives. CodeQL sink hit doesn't prove IPC reachability. Each finding must be validated by a different tool from a different dimension. |
| "Found a variant → hunt complete" | One variant is just the start. 5-dimension search + 5 path types + blind spot scanning must ALL complete before the hunt is done. |
| "I found the obvious sink families → that's all" | Less obvious families may exist (frame stability, watermark, listener registration, etc.). Discover systematically via project docs + grep Instance() + codebadger typeDecl + CodeQL parameter lookup. A family you didn't discover is a blind spot you don't know you have. |
| "Only searching the seed's stub file is enough" | Other stub files may have the same unguarded pattern. Cross-file variants are easy to miss. Apply per-case guard audit to EACH stub with uint64 reads. |
| "The seed points to a sink class → I only need to search that sink's paths" | The seed tells you WHERE the vulnerability is, not WHERE TO SEARCH. Other sink families, other IPC stub cases, and hidden command-path sinks may share the same missing guard. Search all layers: audit all stubs, trace all families, check all path types. |
| "MCP tools failed → use bash" | MCP is now patched (65/65 tools, 38 verified). Use MCP for query dev/compile/run/decode. See `references/ql-mcp-playbook.md`. |
| "I know the CodeQL/CPGQL API from memory → no need to read the guide" | CodeQL C++ API type names are non-obvious (`ReinterpretCast` not `ReinterpretExpr`, `getExpr()` not `getOperand()`). CPGQL has specific syntax patterns. ALWAYS read the reference guide first — it has correct names and copy-paste templates. 凭记忆写查询 = 语法错误 + 浪费时间. |
| "grep/CodeQL already found the answer → skip codebadger" | Each tool has structural blind spots. codebadger provides negative evidence for Guard (`find_bounds_checks`) and intraprocedural data flow for Path (`get_variable_flow`) that grep/CodeQL can't. Skipping any tool leaves blind spots uncovered. |
| "codebadger CPG takes too long to load → skip it" | Start CPG generation at the beginning of Step 1 (async). It will be ready by the time grep/CodeQL finish. The 90s wait is cheaper than a missed blind spot. |

## Red Flags — STOP and Re-check

- About to skip same-file sibling scan after finding a variant
- About to judge "guarded" after checking only one path type
- About to skip a sink family because no tool hit it
- About to write `result_count: 0` after a timeout
- About to label a static candidate as `confirmed`
- About to use only one tool for all dimensions
- About to skip cross-validation
- About to use codebadger without verifying target files are in CPG
- About to search only the seed's stub file (other stubs may have cross-file variants)
- About to search only the layer the seed points to (sink class / IPC stub / path — search ALL layers)
- About to skip project docs reading (codebase may use different function names for same security primitive)
- About to write a CodeQL/CPGQL query without reading the corresponding reference guide first (`references/codeql-guide.md` / `references/codebadger-guide.md`)
- About to skip codebadger because grep/CodeQL "already found the answer" — each tool has blind spots the others don't cover

## MCP Tools (Now Patched — 65/65 Working)

Key workflow: `codeql_lsp_completion` → `codeql_query_compile` → `codeql_query_run` → `codeql_bqrs_decode` → `sarif_diff_runs` → `read_database_source`. **使用 MCP 工具前先读 `references/ql-mcp-playbook.md`**——它包含 65 个工具的完整参考、决策树和 7 个高价值场景。

**CodeQL practical constraints** (IMB lock, capability probes, canary, none-build boundaries): see `references/budget-rules.md` and `references/codeql-guide.md`.

## References

| Document | Content |
|----------|---------|
| `references/codeql-guide.md` | Query templates (mutator/getter/source/no-op), structural blind spots, capability probes, IMB lock, 0-result diagnosis, none-build boundaries, canary |
| `references/ql-mcp-playbook.md` | 65 MCP tools, decision tree, 7 high-value scenarios, patch maintenance |
| `references/rg-guide.md` | Per-case guard audit, same-file sibling scan, sink family enumeration, amplification factor search (3 types with grep patterns) |
| `references/routing-principles.md` | Tool-dimension matching table, structural blind spot analysis, 0-result diagnosis flowchart, cross-validation requirements |
| `references/acceptance-checklist.md` | Key A (mechanical, validate.py) + Key B (semantic, independent review) + 4 blind spot checks + cross-validation |
| `references/evidence-levels.md` | L0–L5 definitions, supports field, evidence_refs derivation (not hand-written profile) |
| `references/state-rules.md` | State ceiling table, semantic_bridge, bounded negatives, evidence honesty |
| `references/budget-rules.md` | IMB lock, probe false negatives, canary base_name, query budget, timeout→unknown, stop conditions |
| `references/runtime-guide.md` | L5 evidence (IPC harness/fuzz), runtime_provenance, confirmed state requirements |
| `references/output-format.md` | CSV 问题清单 + Markdown 详细报告模板 |
| `references/codebadger-guide.md` | CPGQL effective patterns, c2cpg coverage limits, known issues, workarounds |
| `references/artifact-contracts.md` | Concrete YAML/JSON shape examples for the 4 hunt artifacts (case.yaml / hypothesis / evidence JSONL / candidate); `schemas.py` is normative |
| `schemas.py` | Pydantic models — 4 structural checkpoints (falsified_if, evidence_refs, state ceiling, safe_contrasts) |
| `validate.py` | Reference integrity + artifact hash + semantic_bridge check + safe_contrasts disposal + state ceiling |
| `normalize_bqrs.py` | Official CLI → normative EvidenceRecord JSONL (no BQRS parsing, no semantic guessing) |
