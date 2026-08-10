# rg Guide — grep 在变体狩猎中的文本对照审计

> 本文中的 grep 泛指 `rg/grep`；命令默认使用 `rg`。

## 目录

- [证据边界](#证据边界)
- [Step 0 实况 probe](#step-0-实况-probe)
- [核心方法：单元—锚点—对照—闭包](#核心方法单元锚点对照闭包)
- [通用执行流程](#通用执行流程)
- [系统性放大因子](#系统性放大因子)
- [方法迁移示例](#方法迁移示例)
- [IPC PID/所有权示例](#示例ipc-case-的-pid所有权守卫审计)
- [EvidenceRecord](#evidencerecord)
- [强制检查](#强制检查)

## 证据边界

grep 的核心价值不是直接证明漏洞，而是把代码组织成**可枚举、可对照、可复核的候选集合**。

强维度：

- **Boundary**：枚举入口、模块、文件、类和处理器。
- **Inventory**：枚举已知 API、字段、状态、资源操作和错误处理。
- **Contrast**：比较同形代码单元，发现缺失、部分实现、顺序异常。
- **Amplifier**：定位会把单点缺陷扩大到多个调用者、子类或路径的公共实现。

盲维度：

- **Semantic discovery**：不能按语义自动发现未知 source/sink/guard family。
- **Path**：不能证明跨函数、跨文件的数据流和调用路径。
- **Consequence**：不能证明攻击者可控、运行时可达或安全后果。

因此，grep 产物是 **L0 文本证据和候选清单**，不是最终漏洞结论。

## Step 0 实况 probe

在 capability plan 前实际验证 `rg` 接口、版本和 declared roots 的可读性，并对 resolved seed 的文件/符号运行最小有界 canary。保存命令、根目录、完整输出、退出状态和 SHA-256；命中旧路径、错误 revision 或未授权 root 不算成功。该 probe 只证明文本召回可执行，不完成 boundary inventory 或任何安全结论。

---

## 核心方法：单元—锚点—对照—闭包

不要为每种漏洞硬编码一条巨大正则。先把种子问题抽象成四个要素，再生成搜索命令。

### 1. 定义审计单元（Audit Unit）

审计单元是“预期安全关系应在其中成立”的最小逻辑范围，例如：

- 一个 `case`、handler 或函数；
- 一个成功路径或错误路径；
- 一组 acquire/release、lock/unlock 生命周期操作；
- 一个类的虚函数实现；
- 一个协议字段或配置项的处理分支。

**先定义单元，再判断缺失。** `rg -C 10` 的固定上下文不是逻辑单元，不能仅凭十几行内没出现校验或释放，就断言漏洞成立。

### 2. 建立锚点集合（Anchor Set）

从种子和安全实现中提取需要观察的锚点：

| 锚点 | 含义 | 例子 |
|---|---|---|
| `unit_start` | 单元起点 | `case`、函数名、回调 |
| `input` | 外部输入或不可信值 | 参数、反序列化、配置读取 |
| `effect` | 敏感操作或状态变化 | 写共享状态、除法、索引、资源获取 |
| `enforcement` | effect 前应成立的约束 | 权限、范围、锁、有效性检查 |
| `failure_stop` | 失败后的阻断动作 | `return`、`break`、`throw` |
| `cleanup` | 生命周期配对动作 | `free`、`close`、`unlock`、回滚 |
| `alias` | 包装器、宏、重载、别名 | helper、wrapper、宏封装 |

锚点必须是**集合**，不能只记录一个种子函数名。项目中的等价校验、资源释放和包装路径往往有多个名称。

### 3. 选择安全对照（Safe Contrast）

安全对照是与候选结构相近、但实现了正确约束的代码单元。它用于确定：

- 正确实现应出现哪些锚点；
- 锚点应位于 effect 前还是后；
- 失败后是否真正阻断；
- 是否需要多个联合条件；
- 项目中是否存在 wrapper、宏或命名变体。

没有安全对照时，grep 只能做字符串召回；有安全对照后，才能进行文本差分审计。

### 4. 完成闭包扩展（Closure）

发现一个候选后，至少完成：

1. **同单元闭包**：查看完整函数、case 或错误路径。
2. **同文件闭包**：扫描所有兄弟分支和相邻实现。
3. **同 family 闭包**：枚举同类 API、字段、资源或状态操作。
4. **同边界闭包**：应用到所有同类入口、parser、handler、callback。
5. **别名闭包**：搜索 wrapper、宏、重载、基类和派生类。
6. **放大因子闭包**：检查公共 helper、默认实现和中心路径。

发现一个问题、守卫或安全实现只会扩大闭包，不会结束搜索。

### 5. 穷尽结果并达到固定点

每次边界、候选或 family 搜索都必须建立 review ledger：

1. 保存未截断的完整输出；结果过大时按目录、文件或 family 分区，分区并集必须覆盖原始 scope，不能抽样。
2. 逐条遍历全部匹配，并逐个打开命中文件，检查其中所有相关审计单元和兄弟分支；不能只看命中上下文或首个 sink/guard。
3. 给每项记录 `candidate`、`safe`、`not_applicable`、`duplicate`、`out_of_scope` 或 `blocked`，并写理由。
4. 将新发现的别名、wrapper、family、边界和共享实现加入下一轮搜索。
5. 重复完整扫描，直到一轮没有新增项；仅当 `reviewed_count == enumerated_count`、各 disposition 数之和等于总数、`pending_count == 0`、没有 `blocked` 项，且语义复核确认没有遗漏相关文件或 family 时达到固定点。

输出被截断、分页未读完、存在未打开文件或未处置结果时，搜索仍未完成。预算不足时标记 `blocked` 和限制，不能声明闭包完成。

---

## 通用执行流程

### Step 1：写最小审计契约

```yaml
audit_unit: <case | function | error_path | lifecycle_pair>
boundary: <files/directories/entry family>
required_anchors:
  - <input/effect/enforcement/cleanup/...>
safe_contrasts:
  - <known-safe location>
falsified_if:
  - <出现什么证据时，应否定当前缺陷假设>
```

`falsified_if` 必须可检查，例如：

- effect 前存在有效范围检查，失败后立即返回；
- 每个 acquire 后的所有退出路径都执行 release；
- 共享状态访问均位于同一把锁的临界区；
- 除数在使用前被证明非零。

### Step 2：先枚举边界，再枚举候选

```bash
# 边界文件或入口
rg -l '<BOUNDARY_ANCHOR>' <scope> -g '*.{cpp,h,c,cc}'

# effect / sink family
rg -n '<EFFECT_1>|<EFFECT_2>|<EFFECT_ALIAS>' <scope> -g '*.{cpp,h,c,cc}'

# enforcement / cleanup family
rg -n '<CHECK_1>|<CHECK_2>|<CLEANUP_1>' <scope> -g '*.{cpp,h,c,cc}'
```

边界枚举和候选枚举应分开。否则一条过窄正则会把命名不同的入口整体漏掉。

### Step 3：生成审计条带

对每个候选文件，把关键锚点一起显示：

```bash
rg -n '<UNIT_START>|<INPUT>|<EFFECT>|<ENFORCEMENT>|<FAILURE_STOP>|<CLEANUP>' \
  <candidate-file>
```

目标不是“命中越多越好”，而是让同一审计单元内的锚点和顺序可见。

### Step 4：按关系分类

- `complete`：锚点齐全、顺序正确、失败后阻断。
- `missing_required_anchor`：缺少必需校验、同步或清理。
- `partial`：只覆盖部分输入、状态、资源或分支。
- `misordered`：校验、锁或检查发生在 effect 之后。
- `non_enforcing`：有检查或日志，但失败后继续执行。
- `asymmetric`：成功/错误路径或 acquire/release 不对称。
- `unknown`：文本不足，需要结构分析或运行时证据。

grep 不应输出不可审计的风险分数。每个状态必须能回溯到具体锚点和安全对照。

### Step 5：执行盲区扫描

```bash
# 同文件所有兄弟单元
rg -n '<UNIT_START>' <candidate-file>

# 同 family 的 API、字段、类、别名
rg -n '<CLASS>|<FIELD>|<API_PREFIX>|<ALIAS>' <scope> -g '*.{cpp,h,c,cc}'

# 所有同类边界
rg -l '<BOUNDARY_ANCHOR>' <scope> -g '*.{cpp,h,c,cc}'
```

family 不只是同名函数，还包括：

- create/update/delete/query；
- acquire/release、lock/unlock、register/unregister；
- 同一数值参与的索引、除法、分配和转换；
- 同一共享状态的多个读写入口；
- 同一协议字段的读取、传递和消费位置。

### Step 6：关闭 review ledger

核对完整原始结果、命中文件/审计单元和 disposition 计数。若本轮发现新 family 或边界，返回 Step 2；若仍有未读结果、未打开文件或 `pending_count > 0`，不得结束 grep 审计。

---

## 系统性放大因子

grep 特别适合搜索“一个局部缺陷为何影响更多路径”。

### 宽松默认或 no-op

```bash
rg -n -A 6 '<CHECK_OR_POLICY_FUNCTION>' <scope> | \
  rg 'return\s+(true|0|SUCCESS)|\{\s*\}'
```

基类、默认策略或兼容层无条件成功，会影响所有未覆写的子类或调用者。

### 中心入口缺失约束

```bash
rg -n '<DISPATCHER>|<PARSER>|<FACTORY>|<SHARED_HELPER>' <scope>
```

公共 source、dispatcher 或 mutator 缺陷会放大到整个调用族。

### log-only / assert-only

```bash
rg -n -B 3 -A 8 '<CHECK>.*(fail|invalid|error)|assert\s*\(' <scope>
```

失败后没有 `return/break/throw/回滚`，或只在调试构建生效，均不能自动视为有效防护。

### 校验后置

```bash
rg -n '<EFFECT>|<ENFORCEMENT>' <candidate-file>
```

若 effect 已发生，随后才检查范围、权限、状态或返回值，应标记为 `misordered`。

### 替代路径绕过

```bash
rg -n '<API>|<FAST_PATH>|<FALLBACK>|<WRAPPER>|<MACRO>' <scope>
```

主路径已修复，但重载、快速路径、缓存路径或兼容层可能仍绕过约束。

### 生命周期不对称

```bash
rg -n '<ACQUIRE>|<RELEASE>|<LOCK>|<UNLOCK>|<REGISTER>|<UNREGISTER>' \
  <candidate-file>
```

重点检查 early return、错误码、循环跳转和异常路径。

### 错误被吞掉

```bash
rg -n -B 3 -A 8 '<CALL_THAT_CAN_FAIL>|<ERROR_CODE>' <scope>
```

返回值未使用、被覆盖、只记日志或失败后继续执行，均是系统性候选。

---

## 方法迁移示例

| 漏洞类型 | 审计单元 | effect | 预期锚点 |
|---|---|---|---|
| 权限/所有权缺失 | case / handler | 敏感资源操作 | 身份提取、权限判断、失败阻断 |
| 除零 | function / expression consumer | `/`、`%` | 除数非零检查或上游约束 |
| 越界/整数问题 | function / loop / parser | 索引、长度、分配、转换 | 范围、溢出、符号、宽度检查 |
| 竞态 | function / callback | 共享状态读写 | lock/atomic、同一锁域 |
| 资源泄漏 | function / error path | acquire/open/new | 所有退出路径 release/close/delete |
| 浮点非法转换 | conversion site | cast、取整、尺寸计算 | `isfinite`、范围、NaN/Inf 处理 |
| 状态机错误 | transition handler | 状态写入、动作触发 | 前置状态、失败回滚、对称迁移 |

核心不变：**定义单元，枚举锚点，提供安全对照，检查关系，完成闭包。**

---

## 示例：IPC case 的 PID/所有权守卫审计

以下是上述方法在 IPC-cache-ownership 问题上的一个实例，不是 grep 方法论本身。

### 审计契约

```yaml
audit_unit: IPC case block
boundary: OnRemoteRequest / *_stub*.cpp
required_anchors:
  input: [ReadUint64, UnmarshallingPidPlusId]
  effect: [cache/resource mutator]
  enforcement: [IsValidCallingPid, ExtractPid, callingPid comparison]
  failure_stop: [return, break, error code]
safe_contrasts:
  - guarded CREATE_NODE-like case
falsified_if:
  - effect 前存在有效 PID/owner 校验，失败后阻断该 case
```

### 边界枚举

```bash
rg -l 'OnRemoteRequest' . -g '*_stub*.cpp'
```

若某 stub 有大量 IPC 输入和敏感操作，却完全没有身份相关锚点，应标记为“边界级零防护”候选。

### 逐 case 审计

```bash
rg -n 'case static_cast|ReadUint64|UnmarshallingPidPlusId|IsValidCallingPid|ExtractPid|callingPid' \
  <stub-file>.cpp
```

示例：

```text
466:  case ... CREATE_NODE: ... IsValidCallingPid(ExtractPid(nodeId), callingPid)  ✓
1303: case ... CLEAR_CACHE: ... ClearCache(nodeId)                               ✗
```

对每个读取 ID 并触发敏感 effect 的 case，检查：

1. 是否提取 owner/PID；
2. 是否与 calling PID 比较；
3. 校验是否发生在 effect 前；
4. 失败后是否 `return/break`；
5. 是否只覆盖部分字段或分支。

### 同文件与跨文件闭包

```bash
# 同文件所有 case
rg -n 'case static_cast' <stub-file>.cpp

# 其他具有 uint64 输入的 stub
rg -l 'ReadUint64|UnmarshallingPidPlusId' . -g '*_stub*.cpp'

# cache/resource mutator family
rg -n '<CacheClass>|<Alias>|<MutatorFamily>' . -g '*.{cpp,h}'
```

即使 CodeQL 或其他结构化查询返回 0，也不能跳过同文件、同 stub family 和 sink family 的显式枚举。

### IPC 场景中的放大因子

```bash
# 基类 no-op 守卫
rg -n -A 6 'IsCallingPidValid' . -g '*.{cpp,h}' | rg 'return\s+true'

# 中心 handler/source 无校验
rg -n -B 5 -A 20 '<SourceOrHandlerFunction>' . -g '*.cpp'

# log-only 守卫
rg -n -B 3 -A 8 'IsCallingPidValid.*(fail|invalid)|calling pid.*(fail|invalid)' \
  . -g '*.cpp'
```

实验中已出现三类系统性问题：基类默认 `return true`、源头无校验、校验失败后只记日志但不阻断。这些都不是单一 case 问题，而会影响一组调用路径。

### 为什么该场景适合 grep

cache mutator 可能不在 stub 内直接调用，而位于后续命令处理路径。依赖“stub 内直接调用 cache 单例”的 CodeQL 查询可能返回 0；grep 仍可在 IPC 边界审计输入进入时是否执行身份约束，并用安全 case 做局部对照。

但 grep 只能支持“该审计单元内缺少预期文本锚点”的候选判断，不能单独证明攻击者可控、跨函数路径可达或运行时安全后果。

---

## EvidenceRecord

单条命中只能记录为 `text_match`：

```json
{
  "record_id": "EV-H1-R1-000",
  "evidence_class": "L0",
  "tool": "rg",
  "claim_ref": "H1",
  "fact_kind": "text_match",
  "location": "<file>:<line>",
  "supports": [],
  "raw": {"matched_text": "<matched text>"},
  "command": "rg -n '<pattern>' <file>"
}
```

`missing_enforcement`、`missing_cleanup` 等关系不能由单行命中直接支持，必须记录完整审计单元和安全对照：

```json
{
  "record_id": "EV-H1-R1-001",
  "evidence_class": "L0",
  "tool": "rg+manual_contrast",
  "claim_ref": "H1",
  "fact_kind": "audit_unit_contrast",
  "location": "<file>:<unit-start>-<unit-end>",
  "supports": ["missing_enforcement"],
  "raw": {
    "audit_unit": "<case/function/error-path>",
    "expected_anchors": ["<enforcement>", "<failure_stop>"],
    "observed_anchors": ["<input>", "<effect>"],
    "safe_contrast": "<file:lines>"
  },
  "command": "rg -n '<unit-and-anchor-pattern>' <file>"
}
```

L0 文本证据不能支持：`attacker_influence`、`interprocedural_reachability`、`runtime_effect`、`security_consequence`。这些需要 AST/CodeQL、调用图、人工语义分析、测试或 PoC。

---

## 强制检查

每次 grep 变体搜索结束前，必须确认：

- 首个问题、守卫或安全实现之后仍遍历了全部结果和全部相关文件/审计单元；
- 完整结果未被截断或抽样，review ledger 的 `reviewed_count == enumerated_count`、处置数闭合、`pending_count == 0`、没有 `blocked` 项，且语义复核确认最后一轮没有新项；
- 已定义逻辑审计单元，而不是只看固定上下文行；
- 已列出所需锚点集合，而不是只有一个种子字符串；
- 已提供至少一个安全对照；
- 已检查锚点顺序和失败后是否真正阻断；
- 已完成同文件、同 family、同边界和别名闭包；
- 已搜索 no-op、中心入口、log-only、后置校验、替代路径和生命周期不对称等放大因子；
- grep 结论被限制在 L0 文本事实，没有越级声称可达性或安全影响。
