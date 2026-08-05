# Output Format — 两个必需交付物

## 1. 问题清单 CSV

文件名：`<repo>_<seed>-安全扫描汇总问题清单.csv`

**文件名占位符**（两个交付物共用）：

| 占位符 | 含义 | 示例 |
|--------|------|------|
| `<repo>` | 扫描仓库名 | `graphic_2d` |
| `<seed>` | 种子标识 — 优先 CVE ID（可读）；无 CVE 时用种子的**简短可读描述**（漏洞模式 + 受影响组件，连字符拼接）。不要用 fix commit hash（对人完全不可读） | `CVE-2024-12345`、`ipc-cache-pid-missing` |

示例：`graphic_2d_CVE-2024-12345-安全扫描汇总问题清单.csv`；`graphic_2d_ipc-cache-pid-missing-安全扫描汇总问题清单.csv`

> 命名理由：`repo + seed` 唯一标识一次变体狩猎运行；seed 用 CVE 或可读描述（非 hash）保证人眼可辨；日期已在报告正文「扫描时间」中记录，无需冗余进文件名。

### 列定义

| 列 | 说明 | 示例 |
|----|------|------|
| 序号 | 递增编号 | 1 |
| 仓库 | 扫描仓库名 | graphic_2d |
| 类别 | 安全类别（权限校验/反序列化/资源竞争/文件描述符泄漏/...） | 权限校验 |
| 规则 ID | 规则标识 | VULN-1 |
| 规则名称 | 简短描述 | Missing PID validation in XXX — cross-process cache access |
| 严重程度 | CRITICAL / HIGH / MEDIUM / LOW | HIGH |
| 文件 | 相对路径 | rosen/modules/.../rs_stub.cpp |
| 行号 | 行号范围 | 1303-1312 |
| 函数 | 函数名 | OnRemoteRequest::CLEAR_UIFIRST_CACHE |
| 问题描述 | 详细描述（含前缀标签） | 【变体狩猎】【PID校验缺失】XXX case 读取 uint64 nodeId 后直接调用 CacheMutator 无 IsValidCallingPid 守卫 |
| 影响 | 安全影响描述 | 跨进程缓存访问/释放，恶意应用可操作其他进程资源 |
| 修复建议 | 具体修复方案 | 添加 IsValidCallingPid(ExtractPid(nodeId), callingPid) 校验，参照同文件 CREATE_NODE case |
| 问题代码 | 问题代码片段（含 ← 标注） | 代码块 |
| 上下文代码 | 正确模式对比代码 | 代码块（如：有守卫的兄弟 case） |

### CSV 注意事项

- 字段含逗号/换行时用双引号包裹
- 代码字段内的双引号用 `""` 转义
- 一个变体一行

### 示例行

```csv
序号,仓库,类别,规则 ID,规则名称,严重程度,文件,行号,函数,问题描述,影响,修复建议,问题代码,上下文代码
1,graphic_2d,权限校验,VULN-1,"Missing PID validation in CLEAR_CACHE — cross-process cache access",HIGH,rosen/.../rs_stub.cpp,1303-1312,OnRemoteRequest::CLEAR_CACHE,"【变体狩猎】【PID校验缺失】CLEAR_CACHE case 读取 uint64 nodeId 后直接调用 ClearCache(nodeId) 无 IsValidCallingPid 守卫","跨进程缓存清除，恶意应用可清除其他进程缓存","添加 IsValidCallingPid(ExtractPid(nodeId), callingPid) 校验，参照 CREATE_NODE case (line 466)","// :1303-1312
case CLEAR_CACHE:
    NodeId nodeId = {};
    data.ReadUint64(nodeId);      // ← 攻击者控制
    ClearCache(nodeId);            // ← 无守卫！","// :466 — 有守卫的兄弟 case
case CREATE_NODE:
    NodeId nodeId = {};
    data.ReadUint64(nodeId);
    if (IsValidCallingPid(ExtractPid(nodeId), callingPid)) {  // ← 正确
        CreateNode(nodeId);
    }"
```

---

## 2. 详细安全扫描报告 (Markdown)

文件名：`<repo>_<seed>-安全扫描报告-zh.md`

占位符定义见上文「问题清单 CSV」的占位符表。示例：`graphic_2d_CVE-2024-12345-安全扫描报告-zh.md`

### 报告结构

```markdown
# 安全扫描报告

**扫描目标:** `<repo>`
**种子标识:** `<seed>` （CVE ID / bug ID / fix commit 短 hash，变体狩猎的语义种子）
**发现问题总数:** <N>
**扫描时间:** YYYY-MM-DD HH:MM

## 按严重程度汇总

| 严重程度 | 数量 |
|----------|-------|
| CRITICAL | N |
| HIGH | N |
| MEDIUM | N |
| LOW | N |
| **Total** | **N** |

## 按规则统计

| 规则 ID | 规则名称 | 数量 |
|----------|----------|-------|
| VULN-1 | ... | 1 |

## 按安全类别统计

| 安全类别 | 问题数 |
|---------|--------|
| 权限校验 | N |
| 反序列化 | N |

---

## <SEVERITY> Severity

#### <SEVERITY>-<N>: <规则名称>

**基本信息**

| 字段 | 值 |
|-------|-------|
| **规则 ID** | `VULN-N` |
| **规则名称** | ... |
| **分类** | 权限校验 |
| **严重程度** | HIGH |
| **文件** | `path/to/file.cpp` |
| **行号** | 1303-1312 |
| **函数** | `FunctionName` |
| **CWE** | CWE-862 |

**问题描述**

【变体狩猎】<详细描述>

**数据流分析**

- **SOURCE**: <攻击者可控数据入口>
- **PROPAGATION**: <数据如何传播>
- **SINK**: <危险操作>

**攻击路径**

1. **入口**: <攻击者如何到达 source>
2. **传播**: <数据如何流向 sink>
3. **利用**: <如何触发危险操作>
4. **影响**: <安全后果>

**问题代码**

```cpp
// file.cpp:1303-1312 — [标注]
case CLEAR_CACHE:
    NodeId nodeId = {};
    data.ReadUint64(nodeId);      // ← 攻击者控制
    ClearCache(nodeId);            // ← 无守卫！
```

**上下文代码**

```cpp
// file.cpp:466 — 有守卫的兄弟 case（对比）
case CREATE_NODE:
    NodeId nodeId = {};
    data.ReadUint64(nodeId);
    if (IsValidCallingPid(ExtractPid(nodeId), callingPid)) {  // ← 正确
        CreateNode(nodeId);
    }
```

**影响**: <安全影响描述>

**修复建议**: <具体修复方案>

---

（重复每个变体）

---

## 扫描方法

| 维度 | 工具 | 查询/模式 | 结果 |
|------|------|----------|------|
| Sink | CodeQL | ... | N 命中 |
| Guard | grep | ... | N guarded, N unguarded |
| ... | ... | ... | ... |

## 交叉验证

| 发现来源 | 验证工具 | 验证内容 | 结果 |
|---------|---------|---------|------|
| CodeQL sink | grep guard | IPC 可达性 | ✓ |
| ... | ... | ... | ... |

## 盲区扫描

| 盲区类型 | 执行情况 | 发现 |
|---------|---------|------|
| 同文件兄弟 | 全部 case 扫描 | N 个兄弟 |
| Sink family | N 个 family 搜索 | ... |
| 误报验证 | N 个"已防护"验证 | ... |
| 放大因子 | 3 类搜索 | ... |
```

### 报告注意

- 按严重程度分组（CRITICAL → HIGH → MEDIUM → LOW）
- 每个变体的问题代码必须有 `←` 标注关键行
- 上下文代码必须是有守卫的正确模式（对比用）
- 攻击路径必须 4 步（入口→传播→利用→影响）
- 末尾附扫描方法 + 交叉验证 + 盲区扫描表
