# Hunt Summary — RSImageCache ownership-guard variant hunt

- **Pattern**: ipc-ownership-guard (IPC Parcel uint64 read → cache op, missing ExtractPid/IsValidCallingPid ownership guard)
- **DB**: rosen-cpp-none-db (none-mode, 991K LoC)
- **Seed**: `ClearUifirstCache` case in `rs_client_to_render_connection_stub.cpp` (ReadUint64(nodeId)→ClearUifirstCache(nodeId), no guard)
- **Analysis maturity**: **degraded** (localTaint unsupported on the ~1989-line OnRemoteRequest switch → Q2/Q3 degraded to variable-access + guard-absence; candidates cap at `static_candidate`)

## Findings — 7 unguarded cache operations (static_candidate, CWE-639)

All: attacker-supplied `uniqueId` (high 32 bits = arbitrary pid) reaches a cache op inside an `OnRemoteRequest` IPC stub with **no** `ExtractPid`/`IsValidCallingPid` ownership guard → cross-process cache access/release.

| # | Sink | Stub (side) | DB src→sink | Source API | Guard? |
|---|------|------|-------------|------------|-------|
| C1 | ClearUifirstCache | rs_client_to_render (render↔render) | 1284→1289 | ReadUint64 | NONE (seed) |
| C2 | AvcodecVideoGet | rs_service_to_render (render_process) | 269→274 | ReadUint64 | NONE |
| C3 | AvcodecVideoGet | rs_client_to_service (render_server) | 3398→3403 | ReadUint64 | NONE |
| C4 | RegisterTypeface | rs_service_to_render (render_process) | 629→638 | ReadUint64 | NONE |
| C5 | UnRegisterTypeface | rs_service_to_render (render_process) | 653→659 | ReadUint64 | NONE |
| C6 | AvcodecVideoStop | rs_service_to_render (render_process) | 254→260 | ReadUInt64Vector | NONE |
| C7 | AvcodecVideoStop | rs_client_to_service (render_server) | 3383→3389 | ReadUInt64Vector | NONE |

## Excluded (properly guarded — source-verified)

`rs_client_to_service_connection_stub.cpp` (render_server) wraps these in `if (IsValidCallingPid(ExtractPid(uniqueId), callingPid))`:
- HasTypeface @2133, RegisterTypeface @2165, UnRegisterTypeface @2192

## Key variant pattern (q5c guard-asymmetry)

The **render_process** stub (`rs_service_to_render`) MISSED the ownership guards that the **render_server** stub (`rs_client_to_service`) has on RegisterTypeface/UnRegisterTypeface — the same operations guarded on one side are unguarded on the other. AvcodecVideoGet/AvcodecVideoStop are unguarded on **both** sides. q5c's "guarded" labels for the Avcodec ops are cross-case false positives (no case-scope/variable binding) — resolved via Q3 variable-identity + source reading.

## Fix pattern
Add `if (!IsValidCallingPid(ExtractPid(uniqueId), callingPid)) { break; }` (or `if (ExtractPid(uniqueId) != callingPid) { break; }`) in the 7 unguarded case blocks, mirroring the render_server Typeface cases. For AvcodecVideoStop (vector), validate each element's pid.

## Evidence per candidate
E0(grep) + E1(Q1 AST co-occurrence) + E2(Q2 variable-access, bounded) + E3(Q3 guard-ABSENCE, deterministic no-guard-in-window) + E4a(Q4a IPC-Parcel boundary). Classification `static_candidate` (capped by E2-bounded ceiling; NOT confirmed — CodeQL discovery must not promote without E5 runtime PoC).

## Completeness (Q5)
- q5a: 84 unclassified sinks — mostly ScreenId-based (correctly excluded, ScreenId≠PID); a subset (GetBitmap/SetLayerTopForHWC/etc.) are sink-model-expansion candidates for a future profile, not dropped current candidates.
- q5c: confirmed the Typeface guard asymmetry (real) + flagged AvcodecVideoStop (vector source).
- q5d: 0 field/cast/alias alt-shapes; the vector-source gap covered by supplementary q2/q3-vector queries.
- q5f: 222 sibling-coverage rows (ReadInterfaceToken/ReadFileDescriptor — different Parcel APIs, not source-family siblings).

## Validator (V7)
6 residual errors, ALL `check_s1_canaries`: profile canary selectors use fixture-format qualified names (`OHOS::MessageParcel::ReadUint64`, `OHOS::Rosen::ClearUifirstCache`) that don't match the real DB (resolves to base class `OHOS::Parcel::ReadUint64` + declaring-class in sink qname). Canary INTENT (seed kept) verified separately (S1b decision=keep). Non-fixable on a real DB without editing the frozen profile (§8). All other checks pass. `analysis_maturity: degraded`.

## Artifacts
- Workspace: `g2d-discovery-run/codeql/hunts/rsimagecache-ownership-hunt/`
- Candidates: `candidates/C1-clearuifirst.yaml` … `C7-avcodecstop-rcts.yaml`
- Stages: `stage-P0.yaml` … `stage-V7.yaml`
- Degraded Q3 queries: `queries/q3-guard-minimal.ql`, `q3-guard-minimal-vec.ql`, `q2-vector-access.ql`
