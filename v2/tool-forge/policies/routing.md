# Tool Routing Policy (spec §5.1)

> Cheap tools map, structural tools verify, runtime tools prove.

Route by claim → evidence need → tool, NOT "CodeQL first then fallback".

| Evidence need | First choice | Escalate to |
|---------------|-------------|-------------|
| Name/location recall | rg | — |
| AST type/field identity | CodeQL AST / clangd | Joern |
| Local value flow | CodeQL localFlow / Semgrep taint | — |
| Cross-function call chain | CodeQL callgraph (if probe passes) | Joern CPG / manual bridge |
| Global path | CodeQL global flow | manual path + source bridge |
| Authority/invariant | source audit + independent query | — |
| Reachable/privilege/state | IPC harness / fuzz + sanitizer | — |
