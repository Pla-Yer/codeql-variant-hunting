# rg Guide — grep 在变体狩猎中的实际用法

grep 的强维度：**Guard**（逐 case 文本对比守卫有无）、**Boundary**（IPC stub 文件枚举）、**盲区扫描**（同文件兄弟、sink family、放大因子）。

grep 的盲维度：**Sink**（不能按语义枚举 mutator 类——只能搜已知类名）、**Path**（不能跟踪调用图）、**Source**（函数名匹配假阳性高）。

## 逐 case 守卫审计（Guard 维度）

**这是 grep 的核心价值——CodeQL 在此维度返回 0 命中。**

对每个 IPC stub 文件，提取所有 case + uint64 读取 + 守卫调用，然后人工对比：

```bash
grep -n "case static_cast\|ReadUint64\|UnmarshallingPidPlusId\|IsValidCallingPid\|ExtractPid" \
  <stub-file>.cpp
```

输出示例：
```
466: case static_cast<uint32_t>(...CREATE_NODE): ... IsValidCallingPid(ExtractPid(nodeId), callingPid)  ✓ 守卫
1303: case static_cast<uint32_t>(...CLEAR_CACHE): ... ClearCache(nodeId)                              ✗ 无守卫
```

对每个读 uint64 的 case block：检查同一 case 内是否有守卫调用。标记：`guarded` / `unguarded` / `partial_guard`（如某 case 只设了一个权限标志但缺另一个必需的校验）。

**关键：** cache mutator 调用通常不在 stub 内而在命令处理路径。CodeQL 的 `FindIpcStubCacheCallMissingPidCheck` 查询"stub 函数内直接调用 cache 单例"——但实际调用在 `rs_main_thread.cpp:1954`，不在 stub 内。所以 CodeQL 返回 0。grep 不受此限制——它只看文本。

## 同文件兄弟扫描（盲区扫描 3a）

**教训：** 实验中多次出现同文件兄弟漏检——同模式变体在已发现变体附近几十行内，因认知闭合（"这文件检查完了"）而被跳过。

**规则：** 找到一个变体后，**不要停止扫描同文件**。对同文件的每个其他 `case static_cast` 行，检查是否有相同的 uint64 读取 + 缺守卫模式。

```bash
# 找到变体后，扫描同文件所有其他 case
grep -n "case static_cast" <stub-file>.cpp
# 逐个检查每个 case 是否有同样的缺守卫模式
```

## Sink Family 枚举（盲区扫描 3b）

**教训：** 实验中出现过 sink family 列在 case contract 中但无人显式搜索的情况——工具没命中不代表变体不存在。

**规则：** 从种子分析中列出所有已知 sink family。即使 CodeQL 没有命中，也要逐个显式 grep 搜索。

```bash
# 对每个已知 cache/resource 类，grep 其操作方法
grep -rn "<CacheClassName>\|<CacheClassAlias>" --include="*.cpp" --include="*.h"
```

## 放大因子搜索（盲区扫描 3d）

grep 适合搜索三类系统性放大因子：

### 基类 no-op 守卫

```bash
# 搜索 IsCallingPidValid 基类实现是否 return true (no-op)
grep -A5 "IsCallingPidValid" --include="*.cpp" --include="*.h" | grep "return.*true"
```

**实验发现：** 某基类守卫方法默认 `return true`（no-op）→ 大量子类实例不校验。

### 源头无校验

```bash
# 搜索 source 函数实现是否做源头校验
grep -B5 -A15 "<SourceFunctionName>" --include="*.cpp" | grep -c "IsValidCallingPid\|ExtractPid"
# 如果 0 → 源头无校验 → 1 处修复覆盖所有调用点
```

### log-only 守卫（日志不阻断）

```bash
# 搜索守卫检查失败后是否仅日志不阻断
grep -B2 -A5 "IsCallingPidValid.*failed\|IsCallingPidValid.*fail" --include="*.cpp"
# 检查：日志后是否有 return/break？如果没有 → log-only
```

**实验发现：** 某命令处理器中守卫检查失败后仅记日志，**不 return/break**，继续执行危险操作。这类系统性缺陷影响所有经过该路径的命令。

## IPC Stub 边界枚举（Boundary 维度）

```bash
# 列出所有 IPC stub 文件
grep -rln "OnRemoteRequest" --include="*_stub*.cpp" .
```

对每个 stub：检查是否有守卫调用。实验中发现某 stub 整个文件**零守卫且无获取调用者 PID 的调用**。

**跨文件变体搜索：** 对每个有 uint64 reads 的 stub 文件，应用同样的逐 case 守卫审计 grep 模式：

```bash
# 对每个有 uint64 reads 的 stub，重复 guard audit
grep -n "case static_cast\|ReadUint64\|UnmarshallingPidPlusId\|IsValidCallingPid\|ExtractPid" <stub-file>.cpp
```

种子文件的守卫审计模式可直接复用到其他 stub 文件——每个文件的 case 都需要人工对比守卫有无。

## EvidenceRecord 格式

每行 grep 输出可转成一条 L0 EvidenceRecord：

```json
{
  "record_id": "EV-H1-R1-000",
  "evidence_class": "L0",
  "tool": "rg",
  "claim_ref": "H1",
  "fact_kind": "text_match",
  "location": "<stub-file>.cpp:1310",
  "supports": ["missing_enforcement"],
  "raw": {"matched_text": "<CacheMutatorCall>(nodeId)"},
  "command": "rg -n <CacheMutatorCall> <stub-file>.cpp"
}
```

`supports: ["missing_enforcement"]` — grep 文本匹配确实能看到"缺守卫"（对比同文件有守卫的 case）。但不能支持 `attacker_influence` / `security_consequence` / `runtime_effect`——这些需要结构分析或运行时证据。
