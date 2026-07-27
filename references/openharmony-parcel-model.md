# OpenHarmony Parcel/Source Model

## Trust boundary

In OpenHarmony, the trust boundary for variant analysis is the IPC Parcel/MessageParcel deserialization. Data reconstructed from Parcel is attacker-controlled.

## Source families (Parcel reads)

| API | Pattern | CodeQL modeling |
|-----|---------|-----------------|
| `MessageParcel::ReadUint64` | Reads uint64_t by reference | `FunctionCall.getTarget().getName() = "ReadUint64"` |
| `MessageParcel::ReadUint32` | Reads uint32_t by reference | Same pattern, name = "ReadUint32" |
| `MessageParcel::ReadInt32` | Reads int32_t by reference | Same pattern, name = "ReadInt32" |
| `MessageParcel::ReadString` | Reads string by value | Same pattern, name = "ReadString" |
| `MessageParcel::ReadBool` | Reads bool by reference | Same pattern, name = "ReadBool" |
| `MessageParcel::ReadRemoteObject` | Reads IPC object | Same pattern, name = "ReadRemoteObject" |
| `Parcel::ReadUnpadBuffer` | Reads raw bytes | Same pattern, name = "ReadUnpadBuffer" |

## PID-embedded composite keys

OpenHarmony uses a common pattern where a uint64_t encodes a PID in the high 32 bits:

```cpp
uint64_t uniqueId = (static_cast<uint64_t>(pid) << 32) | localId;
pid_t pid = uniqueId >> 32;  // ExtractPid
```

### Key extraction functions

| Function | Purpose | Guard role |
|----------|---------|------------|
| `ExtractPid(uint64_t id)` | Returns high 32 bits as pid_t | Used in ownership guards |
| `IsValidCallingPid(pid_t pid, pid_t callingPid)` | Validates caller owns the PID | Blocking guard |

### Composite key types

| Typedef | Underlying type | PID-embedded? |
|--------|----------------|----------------|
| `NodeId` | `uint64_t` | Yes (high 32 = pid) |
| `FrameRateLinkerId` | `uint64_t` | Yes |
| `ScreenId` | `uint64_t` | No (screen, not PID) |
| `uint64_t uniqueId` | `uint64_t` | Yes (by convention) |

**Note:** `ScreenId` does NOT embed a PID — it identifies a physical screen. `ExtractPid` on a ScreenId is meaningless. Exclude ScreenId reads from PID-ownership variant candidates.

## IPC stub dispatch pattern

OpenHarmony IPC stubs use a single `OnRemoteRequest` function with a giant switch:

```cpp
int OnRemoteRequest(uint32_t code, MessageParcel& data, MessageParcel& reply, MessageOption& option) {
    pid_t callingPid = GetCallingPid();
    switch (code) {
        case SOME_COMMAND: {
            uint64_t uniqueId;
            data.ReadUint64(uniqueId);  // source: attacker-controlled
            if (ExtractPid(uniqueId) != callingPid) { break; }  // guard (may be present or missing)
            SomeOperation(uniqueId);  // sink: cache/resource operation
            break;
        }
        case OTHER_COMMAND: { ... }
    }
}
```

### Guard scoping

Guards must be scoped to the same case block, not the entire function. Use `oh_ipc_case_scope.qll`:

```ql
import oh_ipc_case_scope
// guardInSameCase(sourceCall, guardCall) — same SwitchCase, guard after source
```

### Unresolved call targets

In build-mode=none databases, `getTarget()` may not resolve member function calls on abstract types (`MessageParcel`, `Parcel`). Use grep fallback to find calls by text pattern, then feed candidates to CodeQL for type analysis.

## Sink families

| Pattern | Examples | Risk |
|---------|---------|------|
| Cache map find/erase | `RSImageCache::ReleaseDrawingImageCache`, `ClearUifirstCache` | Cross-process resource release |
| Surface creation/release | `CreateCanvasDrawingNodeSurface`, `ReleaseCanvasDrawingNodeSurface` | Cross-process UAF |
| Callback register/unregister | `RegisterFrameStabilityDetection`, `UnregisterFrameStabilityDetection` | Cross-process DoS |
| Information read | `GetRefreshInfoToSP`, `GetPixelMapByProcessId` | Cross-process info disclosure |

## Ownership guard model

A guard is EFFECTIVE only if ALL of:
1. `isOwnershipGuard(guardCall)` — calls ExtractPid or IsValidCallingPid
2. `guardInSameCase(sourceCall, guardCall)` — in the same case block, after the source
3. `sameSemanticValue(getGuardedValue(guardCall), sinkArgument)` — checks the same value flowing to sink
4. The guard blocks (break/return) the failure branch — use IRGuards for dominance proof

See `ownership_guard.qll` for the CodeQL model of rules 1-3.
