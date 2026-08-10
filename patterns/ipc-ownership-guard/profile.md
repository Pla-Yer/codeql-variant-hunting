# Pattern: ipc-ownership-guard

## Seed abstraction

OpenHarmony IPC stubs (OnRemoteRequest) read a pid-embedded uint64_t
(NodeId/uniqueId) from an attacker-controlled Parcel, then pass it
directly to a cache/resource operation (ClearUifirstCache,
ReleaseDrawingImageCache, etc.) without validating that the pid embedded
in the uniqueId matches the IPC framework's callingPid.

## Source family

`MessageParcel::ReadUint64(uint64_t& v)` — writes a uint64_t by reference.
The high 32 bits encode the originating process pid per OH convention:
`pid_t ExtractPid(uint64_t id) { return id >> 32; }`

## Sink family

Cache/resource operations keyed by uint64_t uniqueId:
- RSImageCache: GetDrawingImageCache, ReleaseDrawingImageCache, ReleasePixelMapCache, ...
- UifirstCache: ClearUifirstCache(NodeId)
- RSTypefaceCache: RegisterTypeface, UnRegisterTypeface, HasTypeface
- AvcodecCache: AvcodecVideoGet, AvcodecVideoStop

All accept uint64_t uniqueId with no callingPid parameter.

## Guard family

- `ExtractPid(uint64_t id)` — returns high 32 bits as pid_t
- `IsValidCallingPid(pid_t pid, pid_t callingPid)` — validates caller owns the PID

A guard is EFFECTIVE only if:
1. GuardCondition.controls(sinkBlock, testIsTrue) — sink only reachable when guard holds (IRGuards primary)
2. strictlyDominates(guardBlock, sinkBlock) — all paths to sink go through guard (Dominance supplementary)
3. Guard checks the same semantic value that reaches the sink (localTaint binding)
4. The guard's false branch leads to break/return (sink unreachable on failure)

## Trust boundary

IPC Parcel/MessageParcel deserialization in OnRemoteRequest.
`data` parameter is attacker-controlled cross-process Parcel data.
`GetCallingPid()` at function entry confirms a calling process.

## Variant dimensions

- Sibling IPC stub cases (same OnRemoteRequest, different case blocks)
- Sibling cache classes (RSImageCache, RSTypefaceCache, UifirstCache, AvcodecCache)
- Renamed ExtractPid wrappers or inline `id >> 32` idioms
- Guard variants: IsValidCallingPid wrapper vs inline ExtractPid == callingPid
- Alternative flow shapes: field access (target.id), cast wrapping (static_cast), alias

## Fix pattern

Add `IsValidCallingPid(ExtractPid(uniqueId), callingPid)` guard in the
unguarded case blocks, following the pattern of guarded peer cases
(CREATE_NODE, GET_BITMAP, SET_HARDWARE_ENABLED).
