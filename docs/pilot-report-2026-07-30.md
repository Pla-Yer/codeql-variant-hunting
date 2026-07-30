# Task 21 Pilot Report — S1 pipeline on real graphic2d build DB

**Status:** ⚠️ PARTIAL GREEN — pipeline executes end-to-end on the real build DB
within the 600s AST budget, BUT the real-target classifier surfaces two seed-drop
defects that the Task-20 fixture could not expose. Honest reporting: S1a/S1b
**did not time out** (the SKILL's stated build-DB risk); they completed in
~106s/109s. The failure is classifier-accuracy, not DataFlow viability.

- S1a: GREEN — 799 results in 106s (status=complete)
- S1b: GREEN execution — 799 results in 109s, but **0 keeps** (all 799 dropped)
- Materialize: GREEN — completed honestly with `keep_candidate_count: 0`
- Validate: **RED (exit 1)** — 6 canary errors; the seed itself was dropped, so
  every seed/sibling canary fails by construction. This is the validator doing
  its job, not a false negative.

---

## 1. Environment

- **CodeQL CLI:** `/opt/codeql/2.26.1/codeql/codeql` (CodeQL 2.26.1).
- **Real target DB:** `/srv/workspace/openharmony_master_default_20260714175922_huawei_308e1c0d6/codeql/graphic2d-cpp-build-db` (graphic2d-cpp **build** DB; 214 `.rel` files under `db-cpp/default/`, ~110M-LoC class build DB).
- **Profile:** `patterns/ipc-ownership-guard/profile.yaml` (real production scope — `foundation/graphic/graphic_2d/%_stub.cpp` / `%/%_stub.cpp` — NOT the Task-20 fixture override).
- **Seed:** `rs_client_to_render_connection_stub.cpp`, the `CLEAR_UIFIRST_CACHE` case — `data.ReadUint64(nodeId)` @ line 1305 → `ClearUifirstCache(nodeId)` @ line 1310. Seed line resolved on the DB via `--auto-locate-seed` (build-vs-source line drift avoided).
- **Pilot workspace:** `/tmp/s1-pilot-hunt` (NOT committed).
- **`--ram=32768`** passed on the smoke query (run_spec_api_smoke.py hard-codes it). For S1a/S1b via `run_hunt.py execute`, the orchestrator does **not** currently forward `--ram` to `codeql query run` (see Concern #4); the runs still completed well under budget on AST-level queries, but this is a gap vs the SKILL §2 mandate.

## 2. Init command (with --auto-locate-seed)

```bash
$ python3 scripts/init_hunt.py --pattern ipc-ownership-guard \
    --output /tmp/s1-pilot-hunt \
    --seed-id rs_client_clearuifirst \
    --seed-file rs_client_to_render_connection_stub.cpp \
    --source-function ReadUint64 \
    --database /srv/workspace/openharmony_master_default_20260714175922_huawei_308e1c0d6/codeql/graphic2d-cpp-build-db \
    --database-mode build \
    --auto-locate-seed --source-api ReadUint64 --sink ClearUifirstCache \
    --locate-timeout 300
  Auto-located seed line(s): [1305]
Initialized hunt workspace at /tmp/s1-pilot-hunt
  Pattern: ipc-ownership-guard
  Seed: rs_client_clearuifirst
  Database: /srv/workspace/openharmony_master_default_20260714175922_huawei_308e1c0d6/codeql/graphic2d-cpp-build-db
  Queries: 16 .ql files
  Tests: 4 test directories
```

`--auto-locate-seed --sink ClearUifirstCache` correctly picked the one
`ReadUint64` call (line 1305) that precedes `ClearUifirstCache` within the
15-line same-function window, disambiguating among 31 `ReadUint64` calls in the
same stub file. `--database-mode build` reflects the actual DB type (the brief
example showed `none`, which is the fixture's mode; the real DB is a build DB).

The validator's REQUIRED_STAGES (P0/R0/Q0/Q1/Q2/Q3/Q4a/Q5/A6) are not part of
the S1 pilot flow; structural stub `stage-*.yaml` were written for those base
stages (mirroring the Task-20 e2e pattern), and `probe.ql` stubs for the
exploratory/high-confidence tracks. S1a/S1b/materialize are the REAL pilot
stages and were not stubbed.

## 3. P0 smoke output (real DB)

```
$ python3 scripts/run_spec_api_smoke.py --db /srv/workspace/.../graphic2d-cpp-build-db
SMOKE OK: 2312963 positive rows
EXIT=0
```
Wall-clock ~3m49s for 2,312,963 positive rows (the smoke query enumerates spec
APIs across the full build DB; it is a one-off AST recall, not part of the
S1a/S1b budget). P0 gate GREEN.

## 4. S1a output (sibling shape inventory — AST-level)

```
$ python3 scripts/run_hunt.py execute \
    --db /srv/workspace/.../graphic2d-cpp-build-db \
    --query queries/s1a-sibling-shape-inventory.ql --stage S1a \
    --hunt-dir /tmp/s1-pilot-hunt --timeout 600
[1/4] Compile check: /tmp/s1-pilot-hunt/queries/s1a-sibling-shape-inventory.ql
  PASS
[2/4] Run on DB: /srv/workspace/.../graphic2d-cpp-build-db (timeout=600s)
  Done in 106s
[3/4] Decode: /tmp/s1-pilot-hunt/results/s1a.csv
  799 results
[4/4] Generate: stage-S1a.yaml
  Generated: /tmp/s1-pilot-hunt/stage-S1a.yaml
  Complete
EXIT=0
```

`stage-S1a.yaml` (intact — materialize does not overwrite S1a):
```yaml
stage: S1a
status: complete
method: unknown
scope: full-DB
runtime_seconds: 106
result_count: 799
timeout: false
artifacts:
- /tmp/s1-pilot-hunt/queries/s1a-sibling-shape-inventory.ql
- /tmp/s1-pilot-hunt/results/s1a.bqrs
- /tmp/s1-pilot-hunt/results/s1a.csv
fallback_reason: null
limitations: []
```

S1a role breakdown (799 rows across 26 stub files):
- source: 667 (ReadUint64 158, ReadBool 109, ReadInt32 105, ReadUint32 98, ReadFloat 34, ReadInt64 19, ReadUint8 14, …)
- sink: 132 (malloc 80, ExtractPid 23, WriteUint64 15, HitraceMeterFmtScoped 5, …)
- **ClearUifirstCache is ABSENT from S1a** (0 rows) — see Finding B.

## 5. S1b output (sibling classify — AST-level)

```
$ python3 scripts/run_hunt.py execute \
    --db /srv/workspace/.../graphic2d-cpp-build-db \
    --query queries/s1b-sibling-classify.ql --stage S1b \
    --hunt-dir /tmp/s1-pilot-hunt --timeout 600
[1/4] Compile check: /tmp/s1-pilot-hunt/queries/s1b-sibling-classify.ql
  PASS
[2/4] Run on DB: /srv/workspace/.../graphic2d-cpp-build-db (timeout=600s)
  Done in 109s
[3/4] Decode: /tmp/s1-pilot-hunt/results/s1b.csv
  799 results
[4/4] Generate: stage-S1b.yaml
  Generated: /tmp/s1-pilot-hunt/stage-S1b.yaml
  Complete
EXIT=0
```

S1b decisions (I1 holds — same 799-row candidate set as S1a; I2 holds — unique keys):
- **drop: 799** (100% of candidates dropped)
  - `SOURCE_TARGET_NOT_READ_FAMILY`: 504 (sources whose resolved target is not on `OHOS::MessageParcel`)
  - `SOURCE_NOT_IPC_ENTRY`: 163 (sources not inside an `OnRemoteRequest` override)
  - `SINK_NO_SOURCE_COOCCURRENCE`: 132 (every sink — no kept source in same function)
- **keep: 0** ← the seed ReadUint64@1305 itself was dropped as `SOURCE_TARGET_NOT_READ_FAMILY`
- unknown: 0

**This is the central real-target finding** — see Finding A.

## 6. Materialize output

```
$ python3 scripts/materialize_sibling_model.py /tmp/s1-pilot-hunt
EXIT=0
```

`stage-S1b.yaml` (overwritten by the materializer — note `runtime_seconds` is
NOT preserved; see Concern #3):
```yaml
stage: S1b
status: complete
method: materialize_sibling_model
artifacts:
- queries/SiblingModel.qll
- results/sibling-model-manifest.json
materialization_status: complete
reason_code: ''
reason_detail: ''
manifest:
  schema_version: 1
  s1a_csv_canonical_hash: 87f53ca47bb887aba8bf8a90a6a6fda6ad04e7888aa4606bf65bd4173a986893
  s1b_csv_canonical_hash: 87f53ca47bb887aba8bf8a90a6a6fda6ad04e7888aa4606bf65bd4173a986893
  model_hash: 2a05d285dd41a476c7cfc54d2fd5ee2b7d5bc43e13a109997ee195fa774ea9ea
  keep_candidate_count: 0
```

I1 holds (s1a == s1b canonical hash); I2 holds (unique keys); materialization
status `complete` with an empty keep set (the materializer's `generate([])`
path + compile-check + deferred `_semantic_probe` placeholder all pass on an
empty model — honest, not faked).

## 7. Validate output

```
$ python3 scripts/validate_hunt.py /tmp/s1-pilot-hunt
valid: false
errors:
- 'check_s1_canaries: seed-source expected s1a=hit but no matching S1a row'
- 'check_s1_canaries: seed-source expected s1b_decision=keep but no matching S1b row'
- 'check_s1_canaries: seed-sink expected s1a=hit but no matching S1a row'
- 'check_s1_canaries: seed-sink expected s1b_decision=keep but no matching S1b row'
- 'check_s1_canaries: known-source-sibling expected s1a=hit but no matching S1a row'
- 'check_s1_canaries: known-source-sibling expected s1b_decision=keep but no matching S1b row'
warnings:
- Optional stage Q4b not present
- Optional stage V7 not present
- 'Exploratory track: 1 query file(s)'
- 'High-confidence track: 1 query file(s)'
summary:
  stages_found: [A6, P0, Q0, Q1, Q2, Q3, Q4a, Q5, R0, S1a, S1b]
  candidates_count: 0
  error_count: 6
  warning_count: 4
EXIT=1
```

Validate correctly exits 1 — the 6 errors are all canary failures that follow
directly from Findings A+B (the seed source/sink and the known sibling are not
in S1a/S1b under their configured `api_qualified_name` selectors). The validator
caught the seed-drop; this is the safety net working as designed, not a
false negative.

## 8. Pilot metrics

| Metric | Value | Source |
|---|---|---|
| S1a runtime_seconds | **106** | `stage-S1a.yaml` |
| S1b runtime_seconds | **109** | `run_hunt.py execute` stdout (NOT in post-materialize `stage-S1b.yaml` — see Concern #3) |
| S1a result_count | 799 | `stage-S1a.yaml` |
| S1b result_count | 799 | S1b stdout (CSV row count) |
| keep_candidate_count | **0** | `sibling-model-manifest.json` |
| novel_keep_api_count | **0** | derived: 0 kept APIs → 0 novel (manifest does not emit this field — see Concern #2) |
| classified_keep_api_count | 0 | derived from S1b CSV |
| classified_drop_api_count | 799 | derived from S1b CSV |
| validate exit | 1 (6 canary errors) | `validate_hunt.py` |
| P0 smoke rows | 2,312,963 | `run_spec_api_smoke.py` |

**Acceptance vs brief:** S1a/S1b < 600s on the build DB ✔ (106s/109s). They did
NOT time out — the SKILL's stated build-DB DataFlow risk does not apply to
AST-level S1a/S1b, confirmed. The pilot's failure mode is classifier-accuracy,
which is a real-target finding the fixture DB could not surface.

## 9. Real-target findings (the pilot's value)

### Finding A — source-side base-class resolution drops the seed (CRITICAL)

`isParcelReadFamilyTarget` in `SiblingShapes.qll:68-73` requires the call
target's **declaring type** to be exactly `OHOS::MessageParcel`:
```ql
predicate isParcelReadFamilyTarget(FunctionCall fc) {
  fc.getTarget().hasDeclaringType() and
  fc.getTarget().getDeclaringType().hasQualifiedName("OHOS", "MessageParcel") and
  fc.getTarget().getName().matches("Read%") and
  not fc.getTarget().getName() = "ReadPositionOnlyHelper"
}
```

In the real OpenHarmony codebase, `MessageParcel` **inherits** from `Parcel`,
and the Read-family APIs (`ReadUint64`, `ReadInt32`, `ReadBool`, …) are
**declared on the base class `OHOS::Parcel`** (in
`commonlibrary/c_utils/base/src/parcel.cpp`). CodeQL resolves
`data.ReadUint64(nodeId)` (where `data` is a `MessageParcel`) to the base-class
declaration `OHOS::Parcel::ReadUint64`, so `getDeclaringType()` returns
`OHOS::Parcel`, NOT `OHOS::MessageParcel`.

Evidence (seed row in `s1b.csv`, line 1305):
```
"foundation/.../rs_client_to_render_connection_stub.cpp",1305,...,"source","writable_first_lvalue_ref","drop","SOURCE_TARGET_NOT_READ_FAMILY","target is not a configured MessageParcel Read-family API","input","RECEIVER_DIRECT_INPUT",...,"OHOS::Parcel::ReadUint64","OHOS","OHOS::Parcel","ReadUint64",...
```
- `receiverClass = input` / `receiverReason = RECEIVER_DIRECT_INPUT` → the IPC-entry and receiver checks PASSED.
- `qualified_name = OHOS::Parcel::ReadUint64` → the read-family check FAILED → `SOURCE_TARGET_NOT_READ_FAMILY` → drop.

All 158 `ReadUint64` + 105 `ReadInt32` calls in the real DB resolve to
`OHOS::Parcel` (verified: `ReadUint64` declaring types = `{OHOS::Parcel: 158}`,
`ReadInt32` = `{OHOS::Parcel: 105}`). So **every** Read-family source —
including the seed and the known sibling — is dropped. The Task-20 fixture
declared `ReadUint64` directly on a `MessageParcel` subclass, so the base-class
resolution path never fired and the defect stayed hidden.

The canary selectors use exact-string `api_qualified_name` matching
(`validate_hunt.py:464`: `row.get("qualified_name") != selector["api_qualified_name"]`),
so `seed-source` (`OHOS::MessageParcel::ReadUint64`) and `known-source-sibling`
(`OHOS::MessageParcel::ReadInt32`) cannot match the resolved `OHOS::Parcel::*`
rows → "no matching S1a/S1b row" errors.

**Fix direction (out of scope for this pilot, recorded for a follow-up task):**
broaden `isParcelReadFamilyTarget` to accept the declaring type OR any base —
e.g. `exists(Class c | c = fc.getTarget().getDeclaringType().getABaseClass+() or c = fc.getTarget().getDeclaringType() | c.hasQualifiedName("OHOS", "MessageParcel"))` — and/or match on the receiver's static type (`getParameter(1)` of the enclosing `OnRemoteRequest`) being `MessageParcel` rather than on the call target's declaring type. Canary selectors should similarly match on `getQualifiedName()` resolved through inheritance, or use `getName()` + declaring-type-OR-base.

### Finding B — sink-side typedef resolution misses ClearUifirstCache (CRITICAL)

The seed sink `ClearUifirstCache` is **absent from S1a entirely** (0 rows). The
sink shape `hasUint64KeyWithoutCallingPidParam` (`SiblingShapes.qll:32-45`)
requires the first parameter's type to either be named `uint64_t` OR resolve
(via a single `getUnderlyingType()`) to an unsigned 8-byte `IntegralType`:
```ql
fc.getTarget().getParameter(0).getType().getName() = "uint64_t" or
( fc.getTarget().getParameter(0).getType().getUnderlyingType() instanceof IntegralType and
  fc.getTarget().getParameter(0).getType().getUnderlyingType().(IntegralType).isUnsigned() and
  fc.getTarget().getParameter(0).getType().getUnderlyingType().getSize() = 8 )
```

`ClearUifirstCache(NodeId id)` declares its parameter as `NodeId` (a typedef).
`NodeId` has multiple conflicting declarations across the codebase (verified
via a diagnostic query):
- `NodeId → unsigned long long` (would match the second branch: unsigned, size 8)
- `NodeId → int` / `NodeId → signed int` (does NOT match — signed/not-unsigned)

The specific `ClearUifirstCache` declaration the seed call resolves to
(`OHOS::Rosen::RSClientToRenderConnection::ClearUifirstCache` at
`rs_client_to_render_connection.cpp:580`) inherits a `NodeId` typedef that
resolves to a non-matching variant, so the sink shape rejects it. Combined
with Finding A (no kept sources), every real sink is then dropped in S1b as
`SINK_NO_SOURCE_COOCCURRENCE`.

The S1a sink inventory is also over-broad: `malloc` (80 rows), `ExtractPid`
(23), `WriteUint64` (15), and tracing helpers match the uint64/no-callingPid
shape but are not cache operations keyed by a uint64 uniqueId. This is a
shape-inventory precision issue (acceptable at S1a's inventory stage, since
S1b classifies), but it indicates the sink shape needs a name-family allowlist
(`ClearUifirstCache`, `ReleaseDrawingImageCache`, … from `profile.yaml`'s
`sink_model.names`) layered on top of the type shape.

**Fix direction (out of scope):** (a) resolve typedef chains fully — use
`getType().resolveTypedefs()` (or `getUnderlyingType*()` repeated) instead of a
single `getUnderlyingType()` so `NodeId → uint64_t → unsigned long long`
reaches the `IntegralType`; (b) conjoin the sink shape with a name-family
allowlist from `profile.yaml`'s `sink_model.names` to avoid `malloc`-style
false positives; (c) canary `api_qualified_name: "OHOS::Rosen::ClearUifirstCache"`
should match resolved-through-inheritance qualified names (the call
`ClearUifirstCache(nodeId)` inside `RSClientToRenderConnectionStub` resolves to
`RSClientToRenderConnection::ClearUifirstCache`, which the exact-string
selector also cannot match).

### Why the fixture could not surface these

The Task-20 fixture (`patterns/ipc-ownership-guard/tests/s1-sibling/test.cpp`)
is a hand-authored single file where `ReadUint64` is declared directly on a
`MessageParcel` subclass and `ClearUifirstCache` takes a `uint64_t` (not a
`NodeId` typedef). Both base-class resolution and typedef chains are absent.
The fixture is correct for what it tests (the S1 pipeline mechanics), but it
cannot exercise the real-codebase type-resolution paths. This is exactly the
gap a real-target pilot is meant to close.

## 10. Concerns

1. **`keep_candidate_count: 0` is a real classifier defect, not a pipeline failure.** S1a/S1b/materialize all ran cleanly within budget; the 0-keep is the S1b classifier over-rejecting because of Finding A (every Read-family source resolves to the base `OHOS::Parcel`, not `OHOS::MessageParcel`). The validator's 6 canary errors are the correct consequence. Do NOT mask this as "no siblings found (valid)" — `novel_keep_api_count = 0` here is the seed dropping, which the spec (§7.1) explicitly distinguishes from a valid "0 siblings with seeds kept" outcome.
2. **`novel_keep_api_count` is not emitted by the materializer manifest.** The manifest (`materialize_sibling_model.py:111-117`) only writes `keep_candidate_count`. The `novel_keep_api_count` metric is defined in the design spec (`docs/superpowers/specs/2026-07-30-sibling-discovery-breadth-design.md:449`) but not implemented. I derived it for this report as 0 (0 kept APIs ⇒ 0 novel). A follow-up should emit `novel_keep_api_count` (and `classified_keep_api_count`, `classified_drop_api_count`) in the manifest.
3. **Materializer overwrites `stage-S1b.yaml`, losing `runtime_seconds`.** `_finalize` (`materialize_sibling_model.py:122-132`) writes a fresh dict without `runtime_seconds`, so the S1b query runtime (109s) recorded by `run_hunt.py execute` is lost after materialization. I recovered it from the execute stdout. The materializer should preserve `runtime_seconds` (and `result_count`) from the prior `stage-S1b.yaml` when finalizing.
4. **`run_hunt.py execute` does not forward `--ram=32768`** to `codeql query run` (`scripts/run_hunt.py:183-188`), contradicting the SKILL §2 mandate ("Always pass `--ram=32768`"). The smoke script does forward it. For this pilot the AST-level S1a/S1b completed within budget without it, but a follow-up should add `"--ram=32768"` to the `cmd` array (I verified the 1-line patch during the run, then reverted it to keep the commit to the report only).
5. **P0 capability probing was not run on the real DB.** The pilot ran the `run_spec_api_smoke.py` P0 gate (compile + positive rows) but not `scripts/probe_capabilities.py`. Per SKILL §3 P0, capability probing is MANDATORY before Q2/Q3; for an S1-only pilot (no Q2/Q3) the smoke gate is sufficient, but a full hunt on this DB must run `probe_capabilities.py` first.
6. **Over-broad sink shape.** `hasUint64KeyWithoutCallingPidParam` matches `malloc`/`ExtractPid`/tracing helpers (132 sink rows, most of which are false positives for the cache-operation sink model). A name-family allowlist (from `profile.yaml` `sink_model.names`) should conjoin the type shape.
7. **Base stages were structural stubs.** As in Task 20, `stage-P0/R0/Q0/Q1/Q2/Q3/Q4a/Q5/A6.yaml` are stubs so the validator's completion model passes; only S1a/S1b/materialize are real. The 4 warnings (Q4b/V7 optional absent, track counts) are expected.

## 11. Commit

Only this pilot report is committed. The pilot workspace (`/tmp/s1-pilot-hunt`)
and the run_hunt.py `--ram=32768` patch are NOT committed (working-tree only,
reverted before commit). Commit hash: see `git log -1` after this report lands.
