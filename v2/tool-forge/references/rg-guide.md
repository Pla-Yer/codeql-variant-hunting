# rg Guide

rg (ripgrep) 产生 L0 文本证据：名称、位置、词汇、召回。不能证明数据流、控制或资源修改——只证"此文本存在"。

## 用法

```bash
rg --no-heading -n "<pattern>" <codebase>
```

输出格式：`path:line:content`

## 写 EvidenceRecord

每行输出一条 EvidenceRecord：

```json
{
  "record_id": "EV-H1-R1-000",
  "evidence_class": "L0",
  "tool": "rg",
  "claim_ref": "H1",
  "fact_kind": "text_match",
  "location": "src/seed.c:4",
  "supports": ["missing_enforcement"],
  "raw": {"matched_text": "ClearUifirstCache(nodeId)"},
  "tool_version": "ripgrep 13.0.0",
  "command": "rg --no-heading -n ClearUifirstCache src/"
}
```

## 能做什么

- 枚举 uniqueId、PID 提取、资源效果和安全兄弟
- 高召回的名称/位置匹配
- 发现 dispatcher 表、宏定义、测试用例
- 发现 CodeQL 未解析的间接调用

## 不能做什么

- 证明数据流/guard 控制/函数改共享资源
- 区分种子代码和安全对照代码（两者都含相同函数名）
- 这些须 CodeQL 结构事实或受审查算子（Key B）

## 在 FORGE 中的角色

> 用便宜工具形成地图，用结构工具验证关系，用运行时工具证明效果。

rg 是"形成地图"的工具——搜索入口，不是验收工具。
