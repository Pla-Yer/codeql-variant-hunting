# Runtime Guide

## Step 0 实况 probe

在 capability plan 前验证当前环境是否实际具备构建目标、运行 harness/fuzzer/sanitizer、访问目标服务/设备以及保存 replay 的权限。记录编译器/构建入口、运行环境、权限、可用 sanitizer/harness、失败原因和 hashed probe artifact。工具安装不等于目标可运行；环境不可用时将 runtime 标为 `unavailable` 并保留静态状态上限，工具可用但本次不要求 L5 时才可写 `not_applicable`。

## L5 运行时证据

运行时证据证明可达、越权、状态变化——这是最高的证据等级。但 fuzz crash 不自动解释根因，不证明与种子同源。

## IPC harness

伪造 PID → 验证真实跨 PID 效果：

1. 构造伪造身份的 IPC 请求
2. 发送到目标服务
3. 观察资源状态变化（cache 清除、资源释放等）
4. 记录：命令、输入、输出、环境、源码 revision

## fuzz + sanitizer

```bash
# ASan + libFuzzer
codeql database create ... --command=...  # 或直接编译
./fuzz_target -max_len=4096 -max_total_time=60
```

crash → L5 EvidenceRecord：
```json
{
  "record_id": "EV-H1-RUNTIME-001",
  "evidence_class": "L5",
  "tool": "fuzz",
  "claim_ref": "H1",
  "fact_kind": "crash",
  "location": "runtime",
  "supports": ["runtime_effect"],
  "artifact": {"path": "runs/crash-001.log", "sha256": "..."}
}
```

## EvidenceRecord 格式

| 字段 | 值 |
|------|-----|
| `evidence_class` | `L5` |
| `supports` | 含 `runtime_effect`（机械要求 L5） |
| `fact_kind` | `crash` / `privilege_escalation` / `state_change` |
| `artifact` | crash log / replay artifact（path + sha256） |

## confirmed 状态需要

`confirmed` 是最高候选状态。validate.py 强制以下机械条件：

- L5 evidence supports `runtime_effect`（schema 层面：runtime_effect → evidence_class=L5）
- `runtime_provenance`（在 Candidate 上）：
  - `source_revision`：分析的源码 git commit
  - `environment`：运行环境描述
  - `replay_artifact_ref`：重放 artifact 的 EvidenceRecord ID

没有 L5 + runtime_provenance，候选最多到 `security_relevant`。validate.py 会拒绝 `confirmed` 状态如果缺少这些。

## 局限

- fuzz crash 不自动证明与种子共享根因
- IPC harness 伪造成功不自动解释漏洞机制
- 运行时证据是行为证明，根因解释仍需源码审计（Key B）
