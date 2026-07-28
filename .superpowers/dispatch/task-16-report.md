# Task 16 — Phase 2 Integration Test Report

**Status:** PASS (with 1 bug found and fixed during the test)

## Commits

- `probe_capabilities.py` + `profile_relation_scale.py` orphan-on-timeout fix (this report's commit)

## Test Summary (one line per step)

| Step | Result | Detail |
|---|---|---|
| 1. Compile-check all queries | PASS | All 7 `.ql` files (6 probes + `profile_relation_scale.ql`) compile with `Done [1/1]` |
| 2. Run `probe_capabilities.py` on real DB | PASS (after fix) | Runs all 6 probes end-to-end on 110M-LoC DB, exits 0, writes YAML, prints matrix |
| 3. Verify `capabilities.yaml` | PASS | Has `capabilities:` and `probe_results:` sections with accurate values |
| 4. Run `profile_relation_scale.py` on real DB | PASS | Profiling query completed in 52s; 3 functions profiled |
| 5. Verify `profiling.yaml` | PASS | `functions:` array; each entry has statement_count, source_count, sink_count, pair_upper_bound, switch_case_count, recommended_q2_method |
| 6. Docs reference correct paths | PASS | `budget-protocol.md` + `stage-contracts.md` reference both scripts |
| 7. Cleanup | PASS | Temp YAMLs removed |
| 8. Commit | DONE | Script fix + this report committed |

## Capability Matrix (accurate, post-fix)

```
field_output_flow:          timeout   (>180s on 110M-LoC DB)
irguards_dominance:        timeout   (>180s)
local_taint_seed:           timeout   (>180s) — expected per spec
path_query_actual:          timeout   (>180s)
resolved_call_target_rate:  0.9967    (7,765,633 / 7,791,647 calls resolved = 99.67%)
switch_case_scope:          supported (2,796 functions with switchcase-reachable scopes, 27s)
```

## Relation-Scale Profile (3 functions)

| Function (file) | src | sink | pair_upper | switch_cases | Q2 method |
|---|---|---|---|---|---|
| OnRemoteRequest (rs_client_to_render_connection_stub.cpp) | 32 | 1 | 32 | 53 | per_pair_localTaint |
| OnRemoteRequest (rs_service_to_render_connection_stub.cpp) | 12 | 5 | 60 | 64 | per_pair_localTaint |
| OnRemoteRequest (rs_client_to_service_connection_stub.cpp) | 82 | 6 | 492 | 163 | variable_access |

Decision matrix correctly applied: pair≤20 → full_localTaint (none here), 20<pair≤100 → per_pair_localTaint, pair>100 → variable_access.

## Concerns

### 1. CRITICAL: orphan-on-timeout bug — FIXED

**Root cause.** Both scripts used `subprocess.run(cmd, timeout=...)`. When a probe exceeded the timeout, `subprocess.run` raised `TimeoutExpired` and killed only the `codeql` CLI launcher (the direct child). The CodeQL **Java query-engine grandchild** survived as an orphan, kept consuming RAM (7+ GB each), and held the **IMB disk-cache lock** (`db-cpp/default/cache/.lock`). Every subsequent probe then failed fast with:

> `A fatal error occurred: Error initializing the IMB disk cache: the cache directory is already locked by another running process.`

**Impact.** On the first (pre-fix) run of `probe_capabilities.py`, the very first probe (`field_output_flow`, alphabetically first) timed out and orphaned a Java engine. The remaining 5 probes all returned `error` → mapped to `unsupported` / `0.0`. The capability matrix was **completely wrong** (5 "unsupported", 0 timeouts) — an artifact of lock poisoning, not real probe behavior. The script itself did not crash (exit 0, wrote YAML), so this did NOT trip the task's "crashes → BLOCKED" criterion, but it silently produced invalid results whenever any probe timed out — which is the **expected** case on a large DB per the task spec.

**Verification.** I confirmed the root cause by running each probe in isolation with hard whole-process-group kills (`setsid` + group `SIGKILL`) and stale-lock removal between runs. The isolated results were completely different from the poisoned run: 2 OK (`switch_case_scope`, `resolved_call_target_rate`) + 4 genuine `timeout` — NOT 5 errors.

**Fix.** Both scripts now:
- Run each query with `subprocess.Popen(..., start_new_session=True)` so the command is a session/process-group leader.
- On `TimeoutExpired`, call `os.killpg(os.getpgid(pid), signal.SIGKILL)` to SIGKILL the entire process group (CLI launcher + Java engine), then reap with a 10s `communicate` grace.
- Remove the stale IMB cache lock (`clear_cache_lock`) before each probe and after every timeout.
- A best-effort `_kill_java_orphans()` scans `/proc/*/comm` for leftover `java` processes and SIGKILLs them (used because `pkill`/`ps` hang under memory pressure when orphans are thrashing).

**Post-fix re-run.** `probe_capabilities.py` now produces the accurate matrix: `field_output_flow`/`irguards_dominance`/`local_taint_seed`/`path_query_actual` cleanly `timeout`; `resolved_call_target_rate: 0.9967`; `switch_case_scope: supported`. No lock poisoning — each timed-out probe's Java engine is group-killed and the lock cleared before the next probe starts.

### 2. Probes that timed out (expected — demonstrates degradation path)

Four of six probes exceed 180s on the 110M-LoC build DB. This is **expected** and confirms the budget-protocol degradation design: heavy taint/path/IR-guard queries are infeasible at full-DB scale and must be scoped to security slices before Q2.

- `field_output_flow` — field-sensitive output dataflow across the whole DB
- `irguards_dominance` — IR-level guard dominance analysis
- `local_taint_seed` — local taint seeding (spec explicitly predicted timeout)
- `path_query_actual` — actual path-problem evaluation

### 3. Operational note: memory pressure

A single orphaned CodeQL Java engine consumes ~7 GB RSS. Under the pre-fix bug, multiple orphans piled up and drove the host into memory thrash (MemFree dropped below 2 GB on a 98 GB box); `pkill`/`ps`/`pgrep` then hung scanning `/proc`, making cleanup via the usual tools impossible. The fix prevents the pile-up; the `/proc`-scan fallback in `_kill_java_orphans()` works when `pkill`/`ps` cannot.

## Files Changed

- `scripts/probe_capabilities.py` — orphan-safe timeout handling (`run_probe_cmd`), `clear_cache_lock`, `_kill_java_orphans`; lock cleared before each probe and after each timeout.
- `scripts/profile_relation_scale.py` — same orphan-safe handling (`run_query_cmd`), `clear_cache_lock`, `_kill_java_orphans`.
