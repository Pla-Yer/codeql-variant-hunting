# Q2 Flow Test Pack

## Test cases

| Test | Pattern | Expected | Status |
|------|---------|----------|--------|
| test1 | direct flow (ReadUint64 → var → sink) | MATCH | PASS |
| test2 | field flow (ReadUint64 → target.id → sink) | should MATCH | FALSE NEGATIVE |
| test3 | cast flow (ReadUint64 → static_cast → sink) | MATCH | PASS |
| test4 | multi-hop (ReadUint64 → var1 → var2 → sink) | MATCH | PASS |
| test5 | unrelated (different vars) | NO MATCH | PASS |

## Key finding: localFlow vs localTaint for reference parameters

`DataFlow::localFlow` does NOT trace flow through reference parameters that are
written by a function call. When `ReadUint64(uint64_t& v)` writes to `v` via
reference, `localFlow` from `exprNode(fc.getArgument(0))` to the sink returns
nothing — localFlow models the "in" value of the argument, not the post-call
"out" value.

`TaintTracking::localTaint` DOES trace this pattern — it propagates taint
through reference parameters by default. The test query uses `localTaint`
for this reason.

**Decision tree correction for IPC Parcel patterns:**
```
For reference-parameter writes (ReadUint64, ReadInt32, etc.):
  1. TaintTracking::localTaint (handles reference parameter writes)
  2. DataFlow::localFlow (does NOT handle reference parameter writes)

For value-preserving assignments (var = source; sink(var)):
  1. DataFlow::localFlow (sufficient, faster)
```

## Known false negative: field access

test2 (`target.id`) is a false negative. `localTaint` does not trace flow
through struct field reference parameters (`ReadUint64(target.id)`). This
requires `fieldFlowBranchLimit` configuration or an additional flow step.

This matches the real hunt finding: FRAME_STABILITY candidates using
`target.id` were not matched by Q2.
