# Sibling API Discovery — Breadth Enhancement Design (rev 3)

**Date:** 2026-07-30 (rev 3 after second code review + further CodeQL source verification)
**Status:** Design — rev 3 contract revision (architecture approved; P0-1..P0-6 + P1-1..P1-6 fixed)
**Scope:** Broaden sibling/variant discovery within a single pattern profile
**Reference:** https://codeql.github.com/docs/codeql-language-guides/codeql-for-cpp/
**API verification:** claims checked against `/opt/codeql/2.26.1/codeql/qlpacks/codeql/cpp-all/12.0.0/semmle/`. Rev 2 overstated "all API verified"; rev 3 corrects two compile risks found in review (`fc.getNumberOfParameters()`, `getReceiver()`) and adds a spec-API smoke query (§9.7) so this claim is never again unverified.

## 0. Review disposition (rev 2 → rev 3)

Architecture direction approved (S1 before Q1; recall/precision split; S1 produces no evidence;
seed-only degrade; layering). Rev 3 fixes 6 blocking (P0) + 6 important (P1) issues + resolves
the 2 open questions. The most important fix is `[P0-3]`: rev 2's generator emitted API-global
predicates, so callsites S1b *dropped* re-entered Q1. Rev 3 splits the model into an API-identity
layer (generated) + a callsite-classifier layer (re-applied in Q1), so S1b's precision survives.

## 1. Problem and goal

(unchanged) Q5 only swaps within one source/sink/guard model; never enumerates sibling APIs
sharing the seed source's semantic shape. Goal: shape-query-driven sibling discovery feeding
Q1's candidate set. Non-goals: cross-pattern discovery; standard-query-suite seed expansion;
declarative yaml→QL generation (YAGNI).

## 2. Approach (rev 3)

Two-stage sibling discovery before Q0; each stage atomic and independently degradable; plus a
materialization step. Stages mirror the Q4a/Q4b precedent:

```
P0 → R0 → S1a → S1b(query) → S1b(materialize) → Q0 → Q1 → Q2 → Q3 → Q4a → Q4b → Q5 → A6 → V7
```

- **S1a — Shape Inventory (pure recall):** `[P0-1]` enumerates ALL callsites matching a
  structural shape across BOTH source and sink candidate roles, within a bounded discovery
  scope. NO classification. Output: `stage-S1a.yaml` + `results/s1a.csv` with a canonical
  `candidate_key` `[P0-2]` and full function-identity fields `[P0-6]`.
- **S1b-query — Shape Classifier (callsite-precision):** `[P0-1]` over `Scope ∩ Shape` (the
  SAME set as S1a — sets are EQUAL, not just subset), applies callsite context/semantic
  filters, and for EVERY S1a candidate emits `decision ∈ {keep,drop,unknown}` + a granular
  `reason_code` `[P1-1]`. Output: `results/s1b.csv` (full audit, keep/drop/unknown for every
  S1a candidate).
- **S1b-materialize — Atomic materialization:** `[P0-4]` extracts kept callsites, dedups to
  API identities, generates a **temporary** `SiblingApiModel.qll`, compile-checks it in a
  temp pack, `fsync` + `os.replace` (atomic), writes full provenance hashes `[P1-5]`, and
  only then writes `stage-S1b.yaml status: complete`. On failure, the prior valid model is
  preserved (broken model never lands in workspace).
- **Q1:** imports `SiblingApiModel` (generated API-identity set) AND the callsite-classifier
  predicates; a callsite is a sibling source/sink ONLY if `isDiscoveredSibling...Api(target)
  AND callsite-classifier(fc)` hold `[P0-3]`. S1b's precision is enforced at Q1, not lost.

**Why split recall from precision / two stages / atomic materialize:** (unchanged rationale
from rev 2, plus `[P0-3]` callsite-vs-API distinction and `[P0-4]` atomicity.)

## 3. Layering and naming discipline

(unchanged principle; tightened: the generated model is now `SiblingApiModel.qll` — API
identity only, L0-generic; the callsite classifier stays in the profile's `SiblingShapes.qll`.)

| Layer | Location | Responsibility | Domain words? |
|-------|----------|----------------|---------------|
| **L0 mechanism (generic)** | `scripts/`, `schemas/`, `references/stage-contracts.md`, generic `SiblingModel.qll` stub, `SiblingApiModel.qll` template | stage contract, stub synthesis, `materialize_sibling_model.py`, validator checks, artifact schemas | Never |
| **L1 shape + classifier predicates (per profile)** | `patterns/<pattern>/SiblingShapes.qll` | `isSiblingDiscoveryScope`, `isSiblingShapeCandidate`, callsite classifiers (`isIpcInputParcelReceiver`, `isParcelReadFamilyTarget`, `hasKeptSiblingSourceInSameFunction`) | Yes |
| **L2 queries (per profile)** | `patterns/<pattern>/s1a-*.ql`, `s1b-*.ql`, `q5f-*.ql` | recall + classify + independent oracle | Yes |

L0 generic names: `isDiscoveredSiblingSourceApi(Function)`, `isDiscoveredSiblingSinkApi(Function)`,
`isSiblingSourceCall(FunctionCall)`, `isSiblingSinkCall(FunctionCall)`, stages `S1a`/`S1b`,
`materialize_sibling_model.py`, coverage fields. IPC words only in `patterns/ipc-ownership-guard/`.

**Acceptance:** a new profile adds sibling discovery with zero L0 code changes (L1+L2 files +
`sibling_discovery` block in `profile.yaml`). `init_hunt.py` synthesizes the generic stub for
profiles without one.

## 4. Components

### 4.1 New / modified files

| File | Action | Layer | Purpose |
|------|--------|-------|---------|
| `patterns/<pattern>/SiblingShapes.qll` | new | L1 | scope, shape candidate, AND callsite classifiers `[P0-3]` |
| `patterns/<pattern>/s1a-sibling-shape-inventory.ql` | new | L2 | pure-shape recall, both roles, canonical key `[P0-2]` |
| `patterns/<pattern>/s1b-sibling-classify.ql` | new | L2 | classify over `Scope∩Shape`; keep/drop/unknown + granular reason `[P1-1]` |
| `patterns/<pattern>/SiblingModel.qll` | new (stub) | L1 | generic `none()` stub; init copies; materialize regenerates `SiblingApiModel.qll` |
| `patterns/<pattern>/q5f-sibling-coverage.ql` | new | L2 | independent name-family oracle (source AND sink) with disposition `[P1-3]` |
| `scripts/materialize_sibling_model.py` | new | L0 | atomic S1b completion: CSV validate → canonical sort → tmp model → compile → atomic replace → hashes `[P0-4,P1-5]` |
| `scripts/generate_sibling_api_model.py` | new | L0 | pure generator (called by materialize); emits API-identity predicates only `[P0-3]` |
| `scripts/smoke_spec_apis.ql` + runner | new | L0 | compile-only smoke exercising EVERY API call used in this spec `[P0-5]` |
| `schemas/canonical-model.yaml` | modify | L0 | stage enum +`S1a`,`S1b`,`blocked`; `sibling_discovery` profile field |
| `patterns/<pattern>/profile.yaml` | modify | L1 | `sink_model.shape`; `sibling_discovery: {enabled, scope, inventory_query, classify_query, shape_library, known_canaries}` `[P1-2]` |
| `references/stage-contracts.md` | modify | L0 | S1a/S1b contract (incl. `blocked`, `query_complete`/`materialization_status`) |
| `scripts/validate_hunt.py` | modify | L0 | profile-aware S1a/S1b requirement + `check_s1_*` invariants `[P0-2,P0-3,P0-4]` |
| `scripts/init_hunt.py` | modify | L0 | synthesize generic `SiblingModel.qll` stub when profile ships none |
| `scripts/run_hunt.py` | modify (minimal) | L0 | `execute` for stage `S1b` writes `status: query_complete` + `materialization_status: pending` (not `complete`) `[P0-4]` |

### 4.2 Shape + classifier predicates (L1, revised) `[P0-1,P0-3,P0-5,P0-6,Q1]`

`patterns/ipc-ownership-guard/SiblingShapes.qll` — verified API facts in comments:

```ql
import cpp

// [P1-2] Discovery scope: repo-relative path prefix + family rules, not fixed basenames.
// (rev 2's fixed basename list was a recall ceiling; q5f reuses a WIDER scope.)
predicate isSiblingDiscoveryScope(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath().matches("/graphic_2d/%_stub.cpp") or
  fc.getLocation().getFile().getRelativePath().matches("/graphic_n:%/%_stub.cpp")
}

// [P0-1] Shared candidate predicate — s1a AND s1b BOTH call this, so the candidate sets
// are EQUAL (s1b's all-decisions set == s1a's candidate set).
predicate isSiblingShapeCandidate(FunctionCall fc, string shapeId, string candidateRole) {
  // [P0-5] SOURCE shape — verified: ReferenceType.getBaseType() (Type.qll:1409,
  // SideEffects.qll:23); Type.isConst() (Class.qll:341); resolveTypedefs() preserves ref
  // structure (Type.qll:1398-9). Predicate renamed (rev 2 over-promised "write").
  (
    candidateRole = "source" and shapeId = "writable_first_lvalue_ref" and
    hasWritableFirstLvalueReferenceParameter(fc)
  )
  or
  // [P0-5] SINK shape — verified: IntegralType.isUnsigned() (Type.qll:511), getSize()
  // (Type.qll:120). type_match_reason avoids conflating typedef-name with resolved name.
  (
    candidateRole = "sink" and shapeId = "uint64_key_no_calling_pid" and
    hasUint64KeyWithoutCallingPidParam(fc)
  )
}

predicate hasWritableFirstLvalueReferenceParameter(FunctionCall fc) {
  exists(Parameter p |
    p = fc.getTarget().getParameter(0) and
    p.getType().resolveTypedefs() instanceof LValueReferenceType and
    not p.getType().resolveTypedefs().(LValueReferenceType).getBaseType().isConst()
  )
}

predicate hasUint64KeyWithoutCallingPidParam(FunctionCall fc) {
  exists(Parameter p | p = fc.getTarget().getParameter(0)) and
  not exists(Parameter q |
    q = fc.getTarget().getParameter(_) and q.getName().matches("%alling%id%")
  ) and (
    fc.getTarget().getParameter(0).getType().getName() = "uint64_t" or
    (fc.getTarget().getParameter(0).getType().getUnderlyingType() instanceof IntegralType and
     fc.getTarget().getParameter(0).getType().getUnderlyingType().(IntegralType).isUnsigned() and
     fc.getTarget().getParameter(0).getType().getUnderlyingType().getSize() = 8)
  )
}

string typeMatchReason(FunctionCall fc) { /* declared: uint64_t | semantic: unsigned int size=8 | none */ }

// ===== [P0-3] CALLSITE CLASSIFIERS (re-applied in Q1, NOT folded into the generated model) =====
// These stay in the profile (L1) — Q1 imports them. The generated model only emits API identity.

// [Q1-resolved] IPC-entry check: enclosing function is a virtual override named OnRemoteRequest.
// Verified: Function.isOverride() (Function.qll:60). Stronger than bare name match (rev 2's flaw).
// Full override-chain-to-IRemoteBroker base = v1.1 hardening (API to verify in plan).
predicate isIpcEntryOverride(FunctionCall fc) {
  fc.getEnclosingFunction().getName() = "OnRemoteRequest" and
  fc.getEnclosingFunction().isOverride()
}

// [Q1-resolved] Receiver-binding semantic boundary — FIXED IN SPEC (not deferred to plan):
//   - direct receiver: SUPPORTED (receiver expr is the `data` param)
//   - one-layer reference alias (`MessageParcel& a = data;`): SUPPORTED
//   - pointer alias (`MessageParcel* p`): v1 NOT supported → reason SOURCE_ALIAS_UNSUPPORTED
//   - assignment-after-declaration/copy: v1 NOT supported → SOURCE_ALIAS_UNSUPPORTED
//   - localExprFlow/localFlow: v1 NOT used (avoids 110M DataFlow dead zone)
//   - alias search scope: enclosing function only
//   - unresolvable: decision = unknown (NOT keep, NOT drop) → excluded from siblings, audited
// Verified API: Call.getQualifier() (Call.qll:47). NOT getReceiver() (does not exist on
// FunctionCall — rev 2 error). Exact alias QL in plan; semantic boundary fixed here.
predicate isIpcInputParcelReceiver(FunctionCall fc) {
  // direct: qualifier is the `data` parameter, OR one-layer ref alias of it (enclosing-fn scope)
  exists(Variable dataParam |
    dataParam = fc.getEnclosingFunction().getParameter(1) and   // data is 2nd param of OnRemoteRequest
    ( fc.getQualifier().(VariableAccess).getTarget() = dataParam
      or exists(VariableAccess va |
        va.getTarget().getAnAssignedValue() = dataParam and     // one-layer alias
        fc.getQualifier().(VariableAccess).getTarget() = va.getTarget())
    )
  )
}

predicate isParcelReadFamilyTarget(FunctionCall fc) {
  // target's declaring type is MessageParcel (or Parcel read family)
  fc.getTarget().getDeclaringType().hasQualifiedName(_, _, "MessageParcel")
}

// [P0-3] sink co-occurrence re-applied in Q1 (kept-source-in-same-function)
predicate hasKeptSiblingSourceInSameFunction(FunctionCall fc) {
  exists(FunctionCall src |
    (isReadUint64Call(src) or isDiscoveredSiblingSourceApi(src.getTarget())) and
    isIpcEntryOverride(src) and isIpcInputParcelReceiver(src) and
    src.getEnclosingFunction() = fc.getEnclosingFunction())
}
```

`isDiscoveredSiblingSourceApi` / `isDiscoveredSiblingSinkApi` are the GENERATED predicates
(§4.5) — `SiblingShapes.qll` imports them from `SiblingApiModel` (generated).

### 4.3 s1a — pure-shape recall (L2) `[P0-2,P0-5,P0-6]`

```ql
import cpp
import VariantModel
import SiblingShapes

from FunctionCall fc, Function enclosing, File file, string shapeId, string candidateRole
where
  enclosing = fc.getEnclosingFunction() and           // [P0-5] bound join (rev 2 cartesian bug)
  file = fc.getLocation().getFile() and
  isSiblingDiscoveryScope(fc) and                    // [P0-1] scope IN s1a
  isSiblingShapeCandidate(fc, shapeId, candidateRole)
select
  // [P0-2] canonical key components (materializer computes the SHA-256 candidate_key from
  // canonical JSON of these — NOT hand-concatenated in QL, so s1a/s1b can't diverge on format)
  file.getRelativePath(),
  fc.getLocation().getStartLine(), fc.getLocation().getStartColumn(),
  fc.getLocation().getEndLine(), fc.getLocation().getEndColumn(),
  candidateRole, shapeId,
  // [P0-6] full function identity (NOT bare name; handles free functions + overloads + templates)
  fc.getTarget().getName(),                          // base_name
  fc.getTarget().getDeclaringType(),                 // null for free fns → declaration_kind=free
  fc.getTarget().getNamespace(),                     // namespace_qualifier
  fc.getTarget().getNumberOfParameters(),            // [P0-5] on Function, not FunctionCall (rev 2 error)
  // [P0-6] param TYPES (list) — verified form: getParameter(int) (Function.qll:175) + Parameter.getType()
  // (Variable.qll:72). NOTE: getAParameterType() exists but on Type (Type.qll:1739), NOT Function —
  // do NOT use fc.getTarget().getAParameterType() (compile error). Exact concat QL pinned in plan.
  fc.getTarget().getParameter(0).getType(),          // first param type (concrete col; full list via concat in plan)
  // [P0-6] cv-qualifiers + template identity: assembled in PLAN from verified primitives
  // (hasSpecifier for cv; TemplateFunction (QualifiedName.qll:203) + template-argument APIs for
  // templates). getMemberSignature() does NOT exist — do not use. [§12 Q2]
  fc.getLocation().getFile().getRelativePath()       // relative_file (identity field, not just display)
```

`fc.getTarget().getDeclaringType()` returning no result for a free function does NOT drop the
row here (it's a select column, not an `exists` guard) — the materializer encodes
`declaration_kind=free` when the type is null. `[P0-6]`

### 4.4 s1b — classify over Scope∩Shape (L2) `[P0-1,P0-3,P1-1]`

```ql
import cpp
import VariantModel
import SiblingShapes

// [P0-1] s1b's candidate set == s1a's (Scope ∩ Shape) — every S1a candidate gets a decision.
predicate classifySource(FunctionCall fc, string decision, string reasonCode, string reasonDetail) {
  isSiblingDiscoveryScope(fc) and                     // [P0-1] MUST be present (else S1b⊄S1a)
  isSiblingShapeCandidate(fc, "writable_first_lvalue_ref", "source") and
  (
    if not isIpcEntryOverride(fc)
    then decision = "drop" and reasonCode = "SOURCE_NOT_IPC_ENTRY"
         and reasonDetail = "enclosing fn is not an OnRemoteRequest override"
    else if not isIpcInputParcelReceiver(fc)
    then decision = "unknown" and reasonCode = "SOURCE_RECEIVER_UNRESOLVED"   // [Q1] unknown, not drop
         and reasonDetail = "receiver not bound to input Parcel via direct/one-alias (v1)"
    else if not isParcelReadFamilyTarget(fc)
    then decision = "drop" and reasonCode = "SOURCE_TARGET_NOT_READ_FAMILY"
         and reasonDetail = "target declaring type not in Parcel/read family"
    else decision = "keep" and reasonCode = "SOURCE_KEEP"
         and reasonDetail = "IPC-entry override + input-Parcel receiver + read-family target"
  )
}

predicate classifySink(FunctionCall fc, string decision, string reasonCode, string reasonDetail) {
  isSiblingDiscoveryScope(fc) and
  isSiblingShapeCandidate(fc, "uint64_key_no_calling_pid", "sink") and
  (
    if not exists(FunctionCall src | classifySource(src, "keep", _, _) and
                  src.getEnclosingFunction() = fc.getEnclosingFunction())
    then decision = "drop" and reasonCode = "SINK_NO_SOURCE_COOCCURRENCE"
    else decision = "keep" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE"  // [Q1] candidate, Q2/Q3 prove
  )
}

from FunctionCall fc, string candidateRole, string shapeId, string decision,
     string reasonCode, string reasonDetail
where
  isSiblingDiscoveryScope(fc) and                    // [P0-1] same set as s1a
  isSiblingShapeCandidate(fc, shapeId, candidateRole) and
  ((candidateRole = "source" and classifySource(fc, decision, reasonCode, reasonDetail))
   or (candidateRole = "sink" and classifySink(fc, decision, reasonCode, reasonDetail)))
select
  // [P0-2] same canonical key components as s1a (materializer cross-checks equality)
  fc.getLocation().getFile().getRelativePath(),
  fc.getLocation().getStartLine(), fc.getLocation().getStartColumn(),
  fc.getLocation().getEndLine(), fc.getLocation().getEndColumn(),
  candidateRole, shapeId, decision, reasonCode, reasonDetail,
  // [P0-6] full identity (same columns as s1a, for cross-row API dedup in materialize)
  fc.getTarget().getName(), fc.getTarget().getDeclaringType(), fc.getTarget().getNamespace(),
  fc.getTarget().getNumberOfParameters(), fc.getTarget().getParameter(0).getType()
  // (cv-qualifiers + template identity assembled in plan from verified primitives — [§12 Q2])
```

### 4.5 Generated model — API identity ONLY, callsite classifier re-applied in Q1 `[P0-3]`

`generate_sibling_api_model.py` reads ONLY `decision=keep` rows, dedups to unique API identities,
emits `SiblingApiModel.qll` with **API-identity** predicates (NOT callsite predicates):

```ql
// GENERATED — API identity set only. Source: results/s1b.csv (decision=keep, deduped to API).
import cpp
// [P0-6] full identity match: namespace+type+name+param-count+param-types+member-signature.
// NOT bare hasQualifiedName (strips templates — QualifiedName.qll:146-7) alone.
predicate isDiscoveredSiblingSourceApi(Function f) {
  // one clause per kept unique source API identity (canonicalized from CSV fields)
  exists |
    f.getName() = "ReadInt32" and
    f.getDeclaringType().hasQualifiedName(_, _, "MessageParcel") and
    f.getNumberOfParameters() = 1 and
    f.getParameter(0).getType().toString() = "int32_t &"
  or ...  // more kept identities
}
predicate isDiscoveredSiblingSinkApi(Function f) { /* kept sink identities */ }
```

The Q1-facing `SiblingModel.qll` (stub + regenerated) then re-applies the callsite classifier:

```ql
import cpp
import SiblingApiModel            // generated API-identity predicates
import SiblingShapes              // callsite classifiers (profile L1)
// [P0-3] callsite-level: API identity AND callsite classifier. S1b's precision is enforced
// here — a dropped callsite (e.g. reply.ReadInt32) does NOT match because isIpcInputParcelReceiver
// fails, even though isDiscoveredSiblingSourceApi(ReadInt32) holds.
predicate isSiblingSourceCall(FunctionCall fc) {
  isDiscoveredSiblingSourceApi(fc.getTarget()) and
  isSiblingDiscoveryScope(fc) and
  isIpcEntryOverride(fc) and
  isIpcInputParcelReceiver(fc) and
  isParcelReadFamilyTarget(fc)
}
predicate isSiblingSinkCall(FunctionCall fc) {
  isDiscoveredSiblingSinkApi(fc.getTarget()) and
  isSiblingDiscoveryScope(fc) and
  hasKeptSiblingSourceInSameFunction(fc)
}
```

`[P0-3]` Regression gate (validator `check_q1_sibling_subset_s1b_keep`): every callsite Q1
classifies as a sibling MUST appear in `results/s1b.csv` with `decision=keep`. A sibling
callsite not in S1b-keep → error (precision classifier bypassed).

### 4.6 q5f — independent oracle + disposition + feedback loop `[P1-3,P0-3]`

q5f is NOT self-proving (rev 2 flaw: `shape(x) AND NOT shape(x)` = empty). It is an
independent name-family oracle with a WIDER scope `[P1-2]` and dispositions:

```ql
// Independent oracle: MessageParcel::Read* family MINUS s1a shape inventory, wider scope.
from FunctionCall fc, string disposition
where
  fc.getTarget().getName().matches("Read%") and
  fc.getTarget().getDeclaringType().hasQualifiedName(_, _, "MessageParcel") and
  isSiblingDiscoveryChallengeScope(fc) and            // [P1-2] wider than isSiblingDiscoveryScope
  not isSiblingShapeCandidate(fc, _, "source") and
  // [P1-3] disposition assigned per result
  (
    if not exists(Parameter p | p = fc.getTarget().getParameter(0) and
                  p.getType().resolveTypedefs() instanceof LValueReferenceType)
    then disposition = "new_shape_required"           // different shape → feeds back to SiblingShapes
    else if fc.getTarget().getParameter(0).getType().resolveTypedefs().(LValueReferenceType).getBaseType().isConst()
    then disposition = "valid_non_source"             // const ref → not attacker-writable
    else disposition = "false_oracle_match"
  )
select fc.getTarget().getQualifiedName(), fc.getLocation().getStartLine(), disposition
```

`[P1-3]` Feedback loop: `disposition = new_shape_required` → modify `SiblingShapes.qll` →
invalidate S1a/S1b/SiblingApiModel/Q1-and-after artifacts → selective re-run from S1a (not
full hunt). Sink oracle analogous (cache-family name oracle). Defined now `[Q2-resolved]`.

## 5. Data flow, atomic materialization, state machine `[P0-4]`

```
init:        copies stub SiblingModel.qll (none()) into workspace/queries/ (synthesized if absent)
R0:          text recall (unchanged)
S1a execute: pure-shape recall → stage-S1a.yaml (status=complete|degraded|timeout) + results/s1a.csv
             [if S1a not complete → S1b stage emits status=blocked, blocked_by=S1a; see below]
S1b execute: classify over Scope∩Shape → writes results/s1b.csv
             + stage-S1b.yaml status=query_complete, materialization_status=pending   [P0-4]
             [only when S1a complete AND execute exits 0]
materialize_sibling_model.py <hunt_dir>   [P0-4 atomic]
   1. validate results/s1b.csv schema (canonical key fields + decision + reason + identity fields)
   2. assert S1b candidate-key set == S1a candidate-key set   [P0-1] (equality, not subset)
      assert every S1a candidate has a decision in s1b          [P0-2/P1 audit]
   3. canonical-sort s1b.csv by candidate key (deterministic — not CodeQL row order)   [P1-5]
   4. generate_sibling_api_model.py → SiblingApiModel.qll.tmp (kept unique API identities)
   5. compile-check SiblingApiModel.qll.tmp in a temp query pack importing it + SiblingShapes
   6. if compile FAILS: delete .tmp, keep prior valid model, write stage-S1b.yaml
      status=error (do NOT leave broken model in workspace)   [P0-4 atomicity]
   7. fsync SiblingApiModel.qll.tmp; os.replace(tmp, SiblingApiModel.qll)   [P0-4 atomic]
   8. write final stage-S1b.yaml: status=complete, materialization_status=complete,
      + provenance hashes   [P1-5]:
        database_fingerprint, profile_hash, shape_library_hash,
        s1a_query_hash, s1a_csv_canonical_hash, s1b_query_hash, s1b_csv_canonical_hash,
        model_hash (sha256 of SiblingApiModel.qll)
Q0 execute:  seed recall (unchanged)
Q1 execute:  import VariantModel + SiblingModel(API identity + callsite classifier re-applied)   [P0-3]
             → recalls seed ∪ kept siblings (callsite-precise) → all stamped E1
             → discovery provenance recorded per candidate (§6, [P1-6])
Q2/Q3/Q4:    PROMOTE/DEMOTE only; candidates never disappear
Q5 (incl q5f): adversarial challenge + independent oracle with disposition
```

`[P0-4]` State machine additions:
- `blocked` added to `stage.status` enum. `stage-S1b.yaml` with `status: blocked, blocked_by:
  S1a, reason_code: UPSTREAM_STAGE_NOT_COMPLETE` is valid when S1a is `degraded`/`timeout` —
  satisfies the S1b-required rule without a false "complete".
- `execute` for `--stage S1b` writes `status: query_complete, materialization_status: pending`
  (NOT `complete`). Only `materialize_sibling_model.py` writes `status: complete`. No
  false-completion window between execute and materialize.
- `[P1-5]` Provenance: CSVs are canonicalized (sorted by candidate key, normalized newlines/
  encoding) before hashing, so hashes are deterministic across CodeQL row-order drift.

## 6. Evidence model + discovery provenance `[P1-6]`

S1a/S1b are discovery stages, produce no evidence. Output becomes candidates at Q1 (stamps E1).
E0–E5 taxonomy, `evidence_chain`, `disposition_rules` — unchanged.

`[P1-6]` Discovery provenance (NOT evidence) recorded per candidate at A6:
```yaml
discovery:
  origin: sibling_s1b
  candidate_id: <canonical key SHA-256>
  shape_id: writable_first_lvalue_ref
  classifier_reason_code: SOURCE_KEEP
  s1b_csv_canonical_hash: <hash from stage-S1b.yaml>
```
Lets a reviewer answer "why was this candidate added by sibling discovery?" without re-deriving
S1b. Not a safety claim.

## 7. Counts, coverage, degradation `[P0-4,P1-4]`

### 7.1 Split counts (S1a ≠ S1b semantics) `[P1-4]`

```yaml
# stage-S1a.yaml
counts:
  configured_seed_api_count: 2        # profile-declared seed APIs (source+sink, or source-only)
  matched_seed_api_count: 2          # seeds actually matched by a shape
  shape_candidate_api_count: 9       # unique APIs matching a shape
  novel_shape_api_count: 7           # shape APIs that are NOT the seed
  callsite_count: 47                 # total callsites (pre dedup)
# stage-S1b.yaml
counts:
  classified_keep_api_count: 3       # unique kept APIs (incl seed)
  classified_drop_api_count: 4       # unique dropped APIs
  classified_unknown_api_count: 2   # [Q1] unresolvable-receiver APIs
  novel_keep_api_count: 1            # kept AND not the seed  ← "0 siblings" = THIS = 0
  keep_callsite_count: 12
  drop_callsite_count: 30
  unknown_callsite_count: 5
```
"0 siblings found (valid)" = `novel_keep_api_count = 0` with seeds kept. No-sink profile →
sink counts/coverage `not_applicable` (seed_api_count not forced to 2).

### 7.2 Coverage three-state (unchanged from rev 2, +unknown plumbing)

`seed_source_in_s1a_shape_set` / `seed_source_in_s1b_classified_set` ∈ {true,false,unknown,
not_applicable}. `complete`+`false`→hard stop; `degraded`+`unknown`→seed-only degrade allowed.

### 7.3 Degradation matrix (revised)

| S1 outcome | S1a status | S1b status | SiblingModel | Downstream |
|------------|-----------|------------|--------------|------------|
| Normal, N novel | complete | complete | generated | Q1 seed∪kept (callsite-precise) |
| 0 novel (seeds kept) | complete | complete | generated (seed-only API set) | Q1 seed-only |
| S1a timeout | degraded/timeout | **blocked** (blocked_by=S1a) | stays stub | Q1 seed-only |
| S1b-query timeout | complete | degraded | stays stub | Q1 seed-only |
| materialize compile fail | complete | **error** | prior valid model kept `[P0-4]` | Q1 seed-only (or prior model) |
| Cross-check false on complete | complete | error | — | hard stop |
| Receiver unresolved | complete | complete (decisions incl unknown) | generated (excludes unknown) | Q1 excludes unknown callsites |

Stub's `none()` fallback guarantees non-blocking degrade except hard stops (cross-check false,
materialize error uninvestigated).

## 8. Validator changes (L0) `[P0-2,P0-3,P0-4,P0-6,P1-3]`

- Profile-aware REQUIRED_STAGES: `sibling_discovery.enabled=true` → S1a/S1b required; absent
  → omitted/`not_applicable` accepted. `blocked` is a valid S1b status when `blocked_by` set.
- `check_s1_candidate_sets_equal` `[P0-1]`: S1a and S1b candidate-key sets (materializer-computed
  SHA-256) must be EQUAL (S1b decides every S1a candidate). Only when both `complete`.
- `check_s1b_decisions_complete` `[P0-2]`: every S1a candidate has a `decision` +
  non-empty `reason_code` in s1b.csv. Both-complete precondition.
- `check_materialized_model` `[P0-4]`: S1b `complete` ⇒ `stage-S1b.yaml` has non-empty
  `model_hash`+`s1b_csv_canonical_hash`; workspace `SiblingApiModel.qll` sha256 == `model_hash`;
  status `complete` requires `materialization_status: complete`. Mismatch/stale → error.
- `check_q1_sibling_subset_s1b_keep` `[P0-3]`: every callsite Q1 classifies as sibling must be
  in `results/s1b.csv` `decision=keep`. Precision-bypass error if not.
- `check_s1_canaries` `[P1-3]`: each `known_canaries` entry (full identity) must match its
  `expected_s1a` (shape hit) and `expected_s1b_decision`/`expected_reason_code`.
- `check_function_identity_fields` `[P0-6]`: s1a/s1b.csv rows must carry declaration_kind,
  namespace, base_name, param-types, member-signature (no bare-name-only identity).
- `canonical-model.yaml`: stage enum +`S1a`,`S1b`,`blocked`; status enum +`query_complete`,
  `blocked`; `profile.sibling_discovery` schema.

## 9. Testing strategy (revised)

### 9.1 Test pack — `patterns/ipc-ownership-guard/tests/s1-sibling/`

### 9.2 Required `test.cpp` scenarios (each maps to a fix tag)

| Scenario | s1a | s1b decision | Validates |
|----------|-----|--------------|-----------|
| `ReadUint64(uint64_t& v)` on `data` (seed source) | hit | keep (SOURCE_KEEP) | cross-check |
| `ReadInt32(int32_t& v)` on `data` (true sibling) | hit | keep (SOURCE_KEEP) | recall+classify |
| `ReadInt32` on `reply` Parcel (not input) | hit | **unknown** (SOURCE_RECEIVER_UNRESOLVED) `[Q1]` | receiver-direction precision |
| `WriteInt32(int32_t& v)` (output direction) | hit | drop (SOURCE_TARGET_NOT_READ_FAMILY) | direction over name |
| `ReadRaw(ptr,len)` (return-value shape) | not hit | — | `[P0-5]` shape boundary |
| `SomeHelper(uint64_t&)` outside scope | not hit | — | `[P1-2]` scope |
| `using RefT=int32_t&; f(RefT)` (typedef ref) | hit | — | `[P0-5]` resolveTypedefs |
| `ReadX(const uint64_t&)` (const ref) | not hit | — | isConst on getBaseType |
| `ClearUifirstCache(uint64_t)` (seed sink) | hit | keep (SINK_COOCCURRENCE_CANDIDATE) | cross-check |
| two namespaces both `ReadInt32(int32_t&)` | both hit | only `OHOS::MessageParcel` keep | `[P0-6]` qualified identity |
| `Read(int32_t&, int)` vs `Read(int32_t&, bool)` overloads | both hit | — | `[P0-6]` param-types |
| `ClearUifirstCache` from 3 stubs | 3 rows | 3 decisions, 1 API | callsite vs API dedup |
| free function `ReadFoo(uint64_t&)` (no declaring type) | hit | drop (SOURCE_TARGET_NOT_READ_FAMILY) | `[P0-6]` free-fn row survives |
| reply callsite of a kept API | — | drop/unknown | `[P0-3]` Q1 excludes (callsite-precise) |
| `Read` template instantiations `Read<T>` | per-instantiation rows | — | `[P0-6]` template identity (not hasQualifiedName) |

`.expected` files MUST contain positive rows (non-empty) — prevents zero-result regression masked
by empty/warnings-only learned file.

### 9.3 Materializer/generator tests (L0, generic, no IPC words)

- mock s1b.csv (generic `Foo`/`Bar`, mixed keep/drop/unknown) → assert `SiblingApiModel.qll`
  contains only `keep` APIs, by full identity (not bare name); `unknown` excluded.
- stale-hash: tamper `SiblingApiModel.qll` → `check_materialized_model` errors.
- atomicity: inject compile-fail → `.tmp` deleted, prior model intact, stage status=error.
- candidate-set-equality: s1b row absent from s1a → `check_s1_candidate_sets_equal` errors.
- canonical sort: feed same rows in two orders → identical `s1b_csv_canonical_hash`.
- `[P0-3]` Q1-subset gate: a Q1 sibling callsite absent from s1b-keep → validator errors.

### 9.4 Profile-aware validator tests

- profile WITHOUT `sibling_discovery` → passes without S1a/S1b.
- profile WITH `enabled=true` but missing S1a → errors.
- S1a `degraded` → S1b `blocked` accepted (not error).
- no-sink profile → sink coverage `not_applicable`, no error.

### 9.5 Q1 integration regression

Same `test.cpp`, Q1 run twice (stub vs generated) → generated recall strictly larger;
`[P0-3]` a dropped callsite (e.g. reply) does NOT appear in Q1 results even though its API is kept.

### 9.6 q5f test

- a `Read*` family member with non-reference first param → disposition `new_shape_required`.
- a `Read*(const T&)` → `valid_non_source`.
- feedback loop: accepting `new_shape_required` invalidates S1a→ artifacts.

### 9.7 `[P0-5]` Spec-API smoke query

`scripts/smoke_spec_apis.ql` exercises EVERY CodeQL API call used in this spec
(`getRelativePath`, `getStartColumn`, `getEndLine`, `getEndColumn`, `getTarget`,
`getNumberOfParameters`, `getParameter` (Function.qll:175), `getType` (Parameter via Variable.qll),
`getDeclaringType` (Declaration.qll:209, returns Class), `getNamespace`, `hasQualifiedName`,
`getQualifier` (Call.qll:47), `isOverride` (Function.qll:60), `resolveTypedefs`,
`getBaseType` (ReferenceType), `isConst`, `getUnderlyingType`, `isUnsigned`, `getSize`,
`getEnclosingFunction`, `getName`, `getAnAssignedValue` (Variable.qll:129)) — `codeql query compile
--check-only` must pass. This is the gate that prevents a repeat of rev 2's `getNumberOfParameters`/
`getReceiver` and rev 3's `getAParameterType`/`getMemberSignature` compile risks. cv-qualifier and
template-identity primitives (hasSpecifier, TemplateFunction) are added to the smoke query in the
plan when the exact identity-column QL is pinned. Run in P0 preflight for any profile with
`sibling_discovery.enabled`.

## 10. Out of scope / future work

(unchanged) cross-pattern; standard-query-suite seed expander; declarative yaml→QL generation;
call-graph neighborhood. Plus (v1.1): full override-chain-to-IRemoteBroker base verification;
pointer/copy receiver-alias support via bounded localExprFlow.

## 11. Resolved design decisions

1. `[P0-3]` Two-layer model: generated `SiblingApiModel.qll` = API identity only;
   `SiblingModel.qll` (stub + regenerated) re-applies callsite classifiers at Q1. S1b precision
   is enforced at Q1, not lost to API-globalization.
2. `[P0-4]` Atomic materialize via `.tmp` + compile + `os.replace`; `execute` writes
   `query_complete`/`pending`, `materialize_sibling_model.py` writes `complete`; `blocked` stage
   status for upstream-failed S1b.
3. `[P0-2]` Canonical candidate key (start_column/end_line/end_column + role + shape + identity);
   SHA-256 computed by materializer from canonical JSON, not QL string concat.
4. `[P0-5]` API fixes: `fc.getTarget().getNumberOfParameters()` (not `fc.getNumberOfParameters()`);
   `getQualifier()` (not `getReceiver()`); spec-API smoke query as gate.
5. `[P0-6]` Full function identity fields; free functions handled (declaration_kind=free);
   template instances distinguished (not bare `hasQualifiedName`).
6. `[Q1-resolved]` Receiver-binding semantic boundary fixed in spec (direct + one-alias supported;
   pointer/copy unsupported→unknown; no localExprFlow in v1; alias scope = enclosing fn; unresolved
   →unknown). Exact alias QL in plan.
7. `[Q2-resolved]` q5f defined: independent name-family oracle (source + sink), wider scope,
   disposition per result, feedback loop on `new_shape_required`.

## 12. Open questions for user review

1. `[P1-2]` The discovery scope is now `repo-relative path prefix + family rules` (e.g.
   `/graphic_2d/%_stub.cpp`). Is the prefix family-rule acceptable for v1, or should the
   profile declare explicit include/exclude path lists (more verbose, stricter)?
2. The exact identity-column QL for (a) the full parameter-type list (a verified concat over
   `fc.getTarget().getParameter(i).getType()` — `getParameter` Function.qll:175, `getType` via
   Variable.qll:72) and (b) cv-qualifiers + template identity (assembled from `hasSpecifier` for
   cv, `TemplateFunction` QualifiedName.qll:203 + template-argument APIs for templates) — needs
   verification against the seed during the plan. `getMemberSignature()` does not exist and
   `getAParameterType()` is on `Type` not `Function`; both are removed from the illustrative QL.
   Acceptable to pin the exact identity-column QL in the plan, or verify now?
