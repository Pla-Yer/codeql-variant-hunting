# rg Guide — grep 在变体狩猎中的实际用法

grep 的强维度：**Guard**（逐 case 文本对比守卫有无）、**Boundary**（IPC stub 文件枚举）、**盲区扫描**（同文件兄弟、sink family、放大因子）。

grep 的盲维度：**Sink**（不能按语义枚举 mutator 类——只能搜已知类名）、**Path**（不能跟踪调用图）、**Source**（函数名匹配假阳性高）。

## 逐 case 守卫审计（Guard 维度）

**这是 grep 的核心价值——CodeQL 在此维度返回 0 命中。**

对每个 IPC stub 文件，提取所有 case + uint64 读取 + 守卫调用，然后人工对比：

```bash
grep -n "case static_cast\|ReadUint64\|UnmarshallingPidPlusId\|IsValidCallingPid\|ExtractPid" \
  rs_client_to_render_connection_stub.cpp
```

输出示例：
```
466: case static_cast<uint32_t>(...CREATE_NODE): ... IsValidCallingPid(ExtractPid(nodeId), callingPid)  ✓ 守卫
1303: case static_cast<uint32_t>(...CLEAR_UIFIRST_CACHE): ... ClearUifirstCache(nodeId)              ✗ 无守卫
```

对每个读 uint64 的 case block：检查同一 case 内是否有 `IsValidCallingPid` 或 `ExtractPid` 调用。标记：`guarded` / `unguarded` / `partial_guard`（如 V8 只设 `isSystemCalling` 但缺 `selfCapture`）。

**关键：** cache mutator 调用通常不在 stub 内而在命令处理路径。CodeQL 的 `FindIpcStubCacheCallMissingPidCheck` 查询"stub 函数内直接调用 cache 单例"——但实际调用在 `rs_main_thread.cpp:1954`，不在 stub 内。所以 CodeQL 返回 0。grep 不受此限制——它只看文本。

## 同文件兄弟扫描（盲区扫描 3a）

**基线教训：** V20 (`TAKE_UI_CAPTURE_IN_RANGE`, line 964) 在 V8 (`TAKE_SURFACE_CAPTURE_WITH_ALL_WINDOWS`, line 1039) **前 75 行**、同文件、同模式（`UnmarshallingPidPlusId` + 缺 `selfCapture`）。三次运行全部漏掉 V20——因为搜索者在找到 V8 后认知上"关闭"了对同文件其他 case 的检查。

**规则：** 找到一个变体后，**不要停止扫描同文件**。对同文件的每个其他 `case static_cast` 行，检查是否有相同的 uint64 读取 + 缺守卫模式。

```bash
# 找到 V8 后，扫描同文件所有其他 case
grep -n "case static_cast" rs_client_to_render_connection_stub.cpp
# 逐个检查每个 case 是否有同样的缺守卫模式
```

## Sink Family 枚举（盲区扫描 3b）

**基线教训：** V21 (AvcodecCache) 列在 pattern profile 的 sink family 清单中，但三次运行都没人显式搜索它。

**规则：** 从种子分析中列出所有已知 sink family。即使 CodeQL 没有命中，也要逐个显式 grep 搜索。

```bash
# 对每个已知 cache/resource 类，grep 其操作方法
grep -rn "AvcodecVideo\|AvcodecCache" --include="*.cpp" --include="*.h"
grep -rn "UifirstCache\|ClearUifirst" --include="*.cpp" --include="*.h"
```

## 放大因子搜索（盲区扫描 3d）

grep 适合搜索三类系统性放大因子：

### 基类 no-op 守卫

```bash
# 搜索 IsCallingPidValid 基类实现是否 return true (no-op)
grep -A5 "IsCallingPidValid" --include="*.cpp" --include="*.h" | grep "return.*true"
```

**基线发现：** `RSCommand::IsCallingPidValid` 基类默认 `return true` → 113 个属性模板实例不校验（Run 2 Q9 发现）。

### 源头无校验

```bash
# 搜索 UnmarshallingPidPlusId 实现是否做源头校验
grep -B5 -A15 "UnmarshallingPidPlusId" --include="*.cpp" | grep -c "IsValidCallingPid\|ExtractPid"
# 如果 0 → 源头无校验 → 1 处修复覆盖 130 调用点
```

### log-only 守卫（日志不阻断）

```bash
# 搜索 IsCallingPidValid 失败后是否仅日志不阻断
grep -B2 -A5 "IsCallingPidValid.*failed\|IsCallingPidValid.*fail" --include="*.cpp"
# 检查：日志后是否有 return/break？如果没有 → log-only
```

**基线发现（V9）：** `COMMIT_TRANSACTION` handler 中 `IsCallingPidValid` 检查失败后仅 `RS_LOGE` 记日志，**不 return/break**，继续执行 `CommitTransaction(transactionData)`。仅 Run 1 发现。

## IPC Stub 边界枚举（Boundary 维度）

```bash
# 列出所有 IPC stub 文件
grep -rln "OnRemoteRequest" --include="*_stub*.cpp" .
```

对每个 stub：检查是否有 `IsValidCallingPid` 调用。基线发现 `rs_service_to_render_connection_stub.cpp` 整个 stub **零守卫且无 GetCallingPid**（Run 1 发现 V10）。

## EvidenceRecord 格式

每行 grep 输出可转成一条 L0 EvidenceRecord：

```json
{
  "record_id": "EV-H1-R1-000",
  "evidence_class": "L0",
  "tool": "rg",
  "claim_ref": "H1",
  "fact_kind": "text_match",
  "location": "rs_client_to_render_connection_stub.cpp:1310",
  "supports": ["missing_enforcement"],
  "raw": {"matched_text": "ClearUifirstCache(nodeId)"},
  "command": "rg -n ClearUifirstCache rs_client_to_render_connection_stub.cpp"
}
```

`supports: ["missing_enforcement"]` — grep 文本匹配确实能看到"缺守卫"（对比同文件有守卫的 case）。但不能支持 `attacker_influence` / `security_consequence` / `runtime_effect`——这些需要结构分析或运行时证据。
