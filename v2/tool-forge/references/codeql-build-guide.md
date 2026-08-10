# CodeQL Guide — build DB

只在 `routing-principles.md` 选择 build DB 后读取。先读 `codeql-guide.md`；本文件只定义 build-DB 特有行为、查询形状和实测基线。

## 目录

- [行为契约](#行为契约)
- [查询形状](#查询形状)
- [健康检查与零结果](#健康检查与零结果)

## 行为契约

build DB 追踪真实编译命令并与实际产物对齐：

| 维度 | build DB 行为 | 查询影响 |
|---|---|---|
| 类型解析 | 通常完整 | `getDeclaringType()`、参数类型和调用目标可用；`PointerWrapper` 低覆盖仍是例外 |
| 调用点 | 调用者通常在 DB，目标可解析 | 调用点侧与定义侧都可枚举 |
| 跨函数 dataflow | 调用图闭合 | 可做 source→sink；首跑代价高，先做有界 canary |
| 代码面 | 实际编译 TU | 更适合安全审计；仍记录未编译/排除范围 |
| 结果噪声 | 模板与头文件可按 TU 重复 | 按 entity 和 `(function,file,parameter/location)` 聚合 |

实测 graphic_2d build DB：约 1.26M LoC，冷缓存约 5.7 分钟，热缓存约 20 秒/条，`calls_with_explicit_target` 为 100%。首次使用仍需按 `budget-rules.md` 做健康检查，不能把该基线套到其他 DB。

## 查询形状

### shared_ptr 解引用 sink

```ql
import cpp

class SharedPtrParameter extends Parameter {
  SharedPtrParameter() {
    this.getType().getName().matches("%shared_ptr%")
  }
}

from SharedPtrParameter p, FunctionCall deref, Function f
where
  deref.getTarget().getName() in ["operator->", "operator*"] and
  deref.getQualifier() = p.getAnAccess() and
  f = deref.getEnclosingFunction() and
  f.getName().regexpMatch("(?i).*(attach|apply|detach|unmarshal|onattach).*")
select deref, p.getName(), f.getName(),
  deref.getLocation().getFile().getBaseName(),
  deref.getLocation().getStartLine()
```

这是 name-based 回退模板。不要用 `PointerWrapper` 的 0 结果形成否定；不要用 `OverloadedPointerDereferenceExpr` 表示 `operator->`。

### mutator 调用点 inventory

```ql
import cpp

from FunctionCall call, Function target, Parameter key, Class owner
where
  call.getTarget() = target and
  target.getName().regexpMatch("(?i).*(release|erase|clear|remove|discard|unregister|destroy|purge).*") and
  key = target.getAParameter() and
  key.getType().getName() in ["uint64_t", "uint64", "NodeId"] and
  owner = target.getDeclaringType() and
  exists(owner.getMember("Instance"))
select owner, target,
  call.getLocation().getFile().getAbsolutePath(),
  call.getLocation().getStartLine()
```

### getter 调用点 inventory

```ql
import cpp

from FunctionCall call, Function target, Parameter key, Class owner
where
  call.getTarget() = target and
  target.getName().regexpMatch("(?i).*(get|has|find|lookup).*") and
  key = target.getAParameter() and
  key.getType().getName() in ["uint64_t", "uint64", "NodeId"] and
  owner = target.getDeclaringType() and
  exists(owner.getMember("Instance"))
select owner, target,
  call.getLocation().getFile().getAbsolutePath(),
  call.getLocation().getStartLine()
```

Getter 必须与 mutator 独立查询，并继续验证外部 read/callback 路径。

### Parcel / unmarshalling source inventory

```ql
import cpp

from FunctionCall call, Function enclosing
where
  call.getTarget().getName().regexpMatch("(?i).*(unmarshalling|readfromparcel).*") and
  enclosing = call.getEnclosingFunction()
select enclosing,
  call.getLocation().getFile().getAbsolutePath(),
  call.getLocation().getStartLine()
```

以上模板只提供 inventory。加入真实 source/sink 值节点和 DataFlow 配置后，才能形成关系证据。

## 健康检查与零结果

运行 `budget-rules.md` 的 Telemetry 检查，并用种子 canary 确认目标代码在 DB。build DB 的 0 通常优先检查 API/AST 建模和 scope，但仍不能跳过覆盖诊断。

跨函数或冷查询预期超过 MCP 同步窗口时，按 `ql-mcp-playbook.md` 后台运行并轮询 BQRS；同一 DB 严格串行。
