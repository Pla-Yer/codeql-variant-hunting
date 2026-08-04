# Routing Principles

> 用便宜工具形成地图，用结构工具验证关系，用运行时工具证明效果。

路由不是"先 CodeQL 再 fallback"，而是"这条假设需要哪种证据、哪种工具最经济地产生它"。

| 证据需求 | 首选工具 | 升级到 |
|----------|----------|--------|
| 名称/位置/词汇召回 | rg | — |
| AST 类型/字段身份 | CodeQL AST / clangd | Joern（构建不全时） |
| 局部值流 | CodeQL localFlow / Semgrep taint | — |
| 跨函数调用链 | CodeQL callgraph（仅当 probe 通过） | Joern CPG / 手工源码桥接 |
| 全局路径 | CodeQL global flow | 手工 path + 源码桥接 |
| 授权/语义不变量 | 源码审计 + 独立查询 | — |
| 可达/越权/状态变化 | IPC harness / fuzz + sanitizer | — |

## 添加工具

添加 Joern、Semgrep 或 fuzz 时，只需写新的 reference guide（如 `references/joern-guide.md`），不需要改 schemas.py 或 validate.py。工具的 evidence_class 和 supports 在 run contract 中声明，validate.py 统一检查。
