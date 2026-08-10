# CodeQL Guide — no-build DB

只在 `routing-principles.md` 选择 no-build DB 后读取。先读 `codeql-guide.md`；本文件只定义 no-build 的低保真边界、探针、查询形状和实测基线。

## 目录

- [行为契约](#行为契约)
- [强制健康检查](#强制健康检查)
- [查询形状](#查询形状)
- [能力探针](#能力探针)
- [稳健回退](#稳健回退)

## 行为契约

no-build DB 通过推断编译单元和 include path 抽取，不与真实构建产物等价。

| 维度 | no-build 行为 | 必须采取的动作 |
|---|---|---|
| 类型解析 | 依赖头缺失时 `getDeclaringType()`/类型名可为空 | 用函数名、文件位置和参数名做宽召回；类型只作可选 S1b 约束 |
| 调用点 | IPC stub 等调用者可能不在 DB | 先查 `Function` 定义，不以 `FunctionCall` 的 0 结果否定 sink |
| 跨函数 dataflow | source→sink 路径可能断裂 | 不用于全局否定；切 build DB、codebadger 或 `rg`/Read 闭合 |
| 覆盖 | 可能过度索引测试与第三方头，同时漏依赖 | 记录 include/编译健康与排除范围 |
| 结论 | 只代表当前抽取和查询范围 | 默认标 `coverage_bounded: true` |

## 强制健康检查

```bash
DB=<your-no-build-db>
TELEMETRY=/opt/codeql/2.26.1/codeql/qlpacks/codeql/cpp-queries/1.7.0/Telemetry
codeql query run --database "$DB" "$TELEMETRY/DatabaseQuality.ql"
codeql query run --database "$DB" "$TELEMETRY/MissingIncludes.ql"
codeql query run --database "$DB" "$TELEMETRY/ExtractionMetrics.ql"
```

按 `budget-rules.md` 的阈值解释。seed 依赖头出现在 `MissingIncludes` 时，所有相关结论都必须标有界。

实测 `graphic_2d-cpp-none-db`（2026-08-06）：

- `compilations_without_errors`: 21.2%；
- `source_files_without_errors`: 40.9%；
- `resolved_includes`: 88.6%，未解析项包含 Skia `SkImage.h`/`SkTypeface.h` 与 OHOS framework `parameter.h`/`accesstoken_kit.h`；
- `calls_with_explicit_target`: 100.0%，但不代表函数指针/回调或未抽取调用者完整；
- 过度索引达到 4M+ expressions / 743K functions，冷缓存约 11 分钟。

该实测 DB 处于危险区，只适合定义侧枚举、覆盖良好子模块的方法内 local flow 和有界侦察。

## 查询形状

### 定义侧 sink inventory

```ql
import cpp

from Function target
where
  target.getName().regexpMatch("(?i).*(release|erase|clear|remove|discard|unregister|destroy|purge).*") and
  not target.getLocation().getFile().getAbsolutePath().matches("%third_party%")
select target,
  target.getLocation().getFile().getAbsolutePath(),
  target.getLocation().getStartLine()
```

先召回定义，再用参数名/类型、owner、目录和源码审计做 S1b 分类。不要把可能未解析的类型或 declaring class 作为 S1a 必要条件。

### 定义侧 getter inventory

```ql
import cpp

from Function target
where
  target.getName().regexpMatch("(?i).*(get|has|find|lookup).*") and
  not target.getLocation().getFile().getAbsolutePath().matches("%third_party%")
select target,
  target.getLocation().getFile().getAbsolutePath(),
  target.getLocation().getStartLine()
```

Getter 与 mutator 分开，并通过其他工具验证调用者与边界。

### 已知 Parcel source

```ql
import cpp

from FunctionCall call, Function enclosing
where
  call.getTarget().getName() in
    ["UnmarshallingPidPlusId", "UnmarshallingPidPlusIdNoChange"] and
  enclosing = call.getEnclosingFunction()
select enclosing,
  call.getLocation().getFile().getAbsolutePath(),
  call.getLocation().getStartLine()
```

`not exists(guard-call)` 只能作为已知名称的结构筛选，不能代替 `rg-guide.md` 的完整审计单元判断。

### no-op guard amplifier

```ql
import cpp

from Function guard, Class owner, ReturnStmt ret
where
  guard.getName() = "IsCallingPidValid" and
  owner = guard.getDeclaringType() and
  ret.getEnclosingFunction() = guard and
  ret.getExpr().toString() = "true"
select owner, guard,
  guard.getLocation().getFile().getAbsolutePath(),
  guard.getLocation().getStartLine()
```

若 declaring type 不解析，回退到函数名 inventory + 源码阅读，不将 0 解释成没有 no-op。

## 能力探针

探针必须与真实 stage 查询同构；结构不同的探针会产生假阴性并导致过早降级。

| 探针 | 验证能力 |
|---|---|
| `probe_ast_identity` | 目标 AST/字段身份可用 |
| `probe_resolved_call_rate` | 调用目标解析率；partial 时标有界 |
| `probe_switchcase_scope` | `SwitchCase` 范围查询可用 |
| `probe_local_taint_seed` | 种子上的 local taint 可用；超时仍是未知 |
| `probe_local_flow` | 方法内 local flow 可用 |

`capabilities.yaml` 必须绑定 DB 指纹，不能跨 DB 复用。一次失败只说明该 DB/探针组合不可用，不代表 CodeQL 永久不支持。

## 稳健回退

- `getParameter(0)` → `getAParameter()`；
- 过严类型字面匹配 → 名称/位置宽召回后再用 `stripType()` 等结构约束；
- `getDeclaringType()` 作为必要条件返回 0 → 先去掉 owner 约束，再在 S1b 检查；
- 调用点为 0 → 定义侧；
- 跨函数 flow 断裂 → build DB、codebadger caller 反查或人工 trace；
- IR/guard 查询超时 → 按 `budget-rules.md` 缩小 scope；line proximity 仅作启发式，候选最多 `static_candidate`。

零结果仍按 `codeql-guide.md` 的覆盖→API→模式顺序诊断，超时记 `unknown`。
