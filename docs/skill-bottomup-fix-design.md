# Skill 自底向上模块化修复设计

**日期：** 2026-07-29
**状态：** 已批准，执行中
**作用域 skill：** `/srv/workspace/G2D-Sec/codeql-variant-hunting`（dev 版，分支 `codeql-biopsy`）
**依据：** `docs/codeql-biopsy-experiment-design.md` + `docs/codeql-biopsy-experiment-plan.md` + `/srv/workspace/G2D-Sec/hunts/codeql-biopsy/results/biopsy/recipe.md`（穿刺实验结论）

---

## 0. 目标

按模块、自底向上夯实 skill 的 CodeQL 基本能力。每模块定义 I/O 契约 → 写探针 → 修复 → 探针验证 → commit。模块间串行（低层未夯实不动上层）。SKILL.md（调度/管理）最后改。

## 1. 执行顺序（自底向上）

```
Module 2 (smoke/API 兼容，最小前置)
  → Module 1A (ipc-ownership-guard pattern model)
  → Module 1B (raw-byte-dereference pattern model)
  → Module 3 (pattern queries Q0-Q5)
  → Module 4 (scripts)
  → Module 5 (references 指引)
  → Module 6 (schemas/templates)
  → Module 7 (SKILL.md，最后)
```

Module 2 先行：cpp-all API 正确性/便携解析是 pattern model 的前置（model 用 cpp-all API，API 参考错则 model 错）。

## 2. 模块 I/O 契约

| # | 模块 | 文件 | 输入 | 输出 |
|---|---|---|---|---|
| 2 | smoke/API 兼容 | `references/codeql-compat/2.26.1-cpp-all-12.0.0/{smoke_*.ql,qlpack.yml,codeql-pack.lock.yml}` | cpp-all 12.0.0 API | 便携解析 cpp-all 的 qlpack + 编译验证的 API 范例（含纠错 API） |
| 1A | ipc pattern model | `patterns/ipc-ownership-guard/{VariantModel,guard_model,case_scope_diag}.qll` | ipc 语义 | 谓词：isReadUint64Output(asDefiningArgument)/effectiveGuard/sameCaseBlock(getAStmt+)/getGuardCheckedValue |
| 1B | raw-byte pattern model | `patterns/raw-byte-dereference/{VariantModel,...}.qll` | raw-byte 语义 | 谓词：source(asExpr 返回值)/sink/guard（按 raw-byte 语义，与 ipc 不同） |
| 3 | pattern queries | `patterns/<pattern>/q*.ql` | Module 1 谓词 + Module 2 API | 候选结果行（E0-E5 证据） |
| 4 | scripts | `scripts/{run_query_with_budget,probe_capabilities,init_hunt,validate_hunt,run_hunt}.py` | query+DB+config | results+stage YAML+capabilities+validation（诚实 status + 进程回收） |
| 5 | references | `references/{cpp-query-playbook,budget-protocol,evidence-levels,stage-contracts,...}.md` | API 知识 + recipe 纠错事实 | agent 用法指引（与纠错 API 一致） |
| 6 | schemas/templates | `schemas/canonical-model.yaml` + `templates/*.yaml` | 字段规则 | 校验 + 候选模板（与 evidence-levels 一致） |
| 7 | SKILL.md | `SKILL.md` | 全部低层模块 | agent 协议（阶段调度/DB 选型/--ram/qlpack/Q3 集合差） |

## 3. 破绽（recipe/biopsy 实证）

- **Module 2**: `codeql-pack.lock.yml` deps 空（非便携）；smoke 不覆盖 `asDefiningArgument`/`SwitchCase.getAStmt+`（E4/E8 纠错 API）
- **Module 1A**: `case_scope_diag.qll:15` 用 `getEnclosingStmt+`（E8 三库全 0，文件却注释"Verified compiles"——编译≠运行正确）；guard_model/VariantModel 已用 asDefiningArgument（v1.6.1，保留）
- **Module 1B**: raw-byte source 待核（应 asExpr 返回值，非 asDefiningArgument——各 pattern source 语义不同）
- **Module 3**: 部分查询钉 build 行号（rosen 漂移 +21/+1）；q2-local-taint.ql 名实不符（实为 variable-access+line-proximity）
- **Module 4**: `run_query_with_budget.py` 无进程回收（D2，biopsy 的 run_biopsy_query.py 已修待回填）；超时记 0 非 unknown
- **Module 5**: budget per-pair 当回退（应默认）；evidence supported_static 不一致；stage Phase 标记矛盾
- **Module 6**: supported_static 分类不在 SKILL.md 表（F1）
- **Module 7**: 无 DB 选型指引（agent 用 110M 死区）；无 qlpack 内跑要求；Phase 标记

## 4. 每模块节奏
契约 → 写/跑探针（断言输出契约，RED）→ 修复 → 探针通过（GREEN）→ commit。模块内闭环，模块间串行。

## 5. Module 1A 完成门（5 条全过）
1. API smoke 通过（Module 2 产出）
2. toy 正负语义测试通过（sameCaseBlock 正例命中、负例空）
3. rosen 精确 witness 通过（effectiveGuard 正例 count=1 + testIsTrue 正确）
4. timeout 不再等价于 0（脚本记 unknown）
5. 无废弃 API 警告（用 .new.* 非 legacy；smoke 无 deprecation 噪声）

## 6. 不在本轮
SKILL.md（Module 7）须等 1-6 全部夯实后才改。深模式 pattern（RSImageCache 间接流 isAdditionalFlowStep 建模）留后续。
