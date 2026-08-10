# Sibling API Discovery — Breadth Enhancement Design (rev 5)

**Date:** 2026-07-30  
**Status:** Design contract — implementation-ready after mandatory P0 smoke/preflight gates  
**Scope:** Broaden sibling/variant discovery within one pattern profile  
**CodeQL target:** CLI 2.26.1, `codeql/cpp-all` 12.0.0  
**Primary reference:** CodeQL C/C++ language guide and standard-library documentation

---

## 0. Review disposition

Rev 5 retains the approved rev 4 architectural direction and closes the remaining contract issues
identified in the third review:

- removes unsupported ordered template-argument APIs from the normative identity contract;
- defines every helper referenced by S1a/S1b and places the complete helpers behind one compile and
  positive-result smoke gate;
- makes canary selectors use only columns actually emitted by S1 artifacts;
- defines canonical seed aliases over the existing `VariantModel.qll` predicates;
- preserves the existing `compile_failed` status for backward compatibility;
- adds a mandatory runtime assertion for the raw `File.getRelativePath()` format;
- removes unverified macro-expansion identity from v1 and makes same-location identity collisions an
  explicit hard error.

Rev 5 retains the approved architectural direction:

- sibling discovery runs before Q1;
- S1a separates high-recall shape enumeration from S1b semantic classification;
- S1 stages produce discovery artifacts, not vulnerability evidence;
- downstream Q2/Q3/Q4 prove flow, guard, and exploitability properties;
- any S1 failure degrades to the seed model without silently accepting an invalid sibling model;
- L0 remains profile-independent and new profiles require no L0 source-code changes.

Rev 5 retains the rev 4 callsite-exact solution and closes the remaining review issues by making one simplifying architectural decision:

> **The materialized model is callsite-exact, not API-global.**

S1b classifies callsites, so the generated `SiblingModel.qll` matches exactly the S1b `keep`
callsites. It does not deduplicate them into API-wide predicates and does not re-expand one kept
callsite to every callsite of the same API.

This removes the following failure classes:

1. a dropped or unknown callsite re-entering Q1 because another callsite of the same API was kept;
2. circular imports among `SiblingShapes.qll`, `SiblingApiModel.qll`, and `SiblingModel.qll`;
3. stale API models being reused after scope, classifier, database, or profile changes;
4. the need to reproduce the S1b classifier a second time inside Q1;
5. ambiguity over whether the authoritative classification unit is an API or a callsite.

API identities are still computed for audit, canaries, grouping, and counts. They are not the
runtime matching key used by Q1.

---

## 1. Problem and goal

The existing hunt flow starts from one known source/sink/guard model. Q5 challenges completeness
inside that model but does not enumerate sibling APIs with the same structural role. Consequently,
a valid variant can be missed before Q1 if it uses a semantically equivalent read or sink API.

The goal is to add a bounded, auditable sibling-discovery stage that:

1. enumerates structurally similar source and sink callsites;
2. classifies every enumerated callsite as `keep`, `drop`, or `unknown`;
3. materializes exactly the kept callsites into the Q1 model;
4. records enough provenance to explain why each sibling candidate entered Q1;
5. degrades to seed-only operation when the discovery premise cannot be validated.

### 1.1 Non-goals

- cross-pattern sibling discovery;
- repository-wide call-graph neighborhood expansion;
- standard CodeQL query suites as automatic seed expanders;
- YAML-to-QL generation of arbitrary semantic shapes;
- global taint tracking in S1;
- proving a vulnerability in S1;
- carrying a sibling model across databases or hunts.

---

## 2. Non-negotiable invariants

The implementation must preserve all of the following invariants.

### I1. Candidate-set equality

Let:

```text
C1a = { candidate keys emitted by S1a }
C1b = { candidate keys emitted by S1b }
```

When S1a and S1b-query complete successfully:

```text
C1a = C1b
```

S1b must classify every S1a candidate and must not introduce candidates outside S1a.

### I2. Functional classification

For every `candidate_key`, S1b emits exactly one row with exactly one decision:

```text
decision ∈ {keep, drop, unknown}
```

A candidate may not have two decisions, duplicate rows, or an empty reason code.

### I3. Exact materialization

Let:

```text
K = { (candidate_key, role) | S1b decision = keep }
M = { (candidate_key, role) | generated SiblingModel matches }
```

After successful materialization:

```text
K = M
```

The generated model may not match an API globally or infer additional callsites.

### I4. No evidence inflation

S1a and S1b produce no E0-E5 evidence. A kept sibling becomes a candidate only at Q1 and receives
E1 under the existing evidence taxonomy.

### I5. No stale active model

Q1 may use a sibling model only when:

- `stage-S1b.yaml.status = complete`;
- `materialization_status = complete`;
- model hash matches the active model file;
- all recorded input hashes match the current database/profile/query artifacts.

Otherwise Q1 must use a generated `none()` stub.

### I6. Explicit scope

Discovery scope and challenge scope are profile-declared, repo-relative, hashable, and testable.
They may not be hidden in an unreviewed hard-coded basename list.

### I7. Independent completeness challenge

q5f must challenge the complete S1a premise:

```text
DiscoveryScope(callsite) AND Shape(callsite)
```

It must distinguish scope misses from shape misses and may not use a self-contradictory oracle.

---

## 3. Pipeline and stage boundaries

```text
P0 → R0 → S1a → S1b-query → S1b-materialize → Q0 → Q1 → Q2 → Q3
   → Q4a → Q4b → Q5(q5f) → A6 → V7
```

### 3.1 S1a — Shape inventory

Purpose: high-recall structural enumeration.

S1a:

- scans only `isSiblingDiscoveryScope(fc)`;
- enumerates source and sink shape candidates;
- performs no IPC-entry, receiver-direction, family, co-occurrence, flow, or guard classification;
- emits one auditable row per `(callsite, role, shape)` candidate;
- emits total-string identity fields used to compute `candidate_key` and `api_key`.

Outputs:

```text
stage-S1a.yaml
results/s1a.csv
```

### 3.2 S1b-query — Callsite classifier

Purpose: precision filtering without global data flow.

S1b-query:

- evaluates the exact same `Scope ∩ Shape` set as S1a;
- emits `keep`, `drop`, or `unknown` for every candidate;
- applies a deterministic ordered classifier;
- emits granular reason codes;
- does not generate or overwrite a QL model.

Outputs:

```text
stage-S1b.yaml                 status=query_complete
results/s1b.csv
```

### 3.3 S1b-materialize — Exact callsite model

Purpose: validate S1 artifacts and create the active Q1 sibling model.

Materialization:

- verifies S1a/S1b candidate-set equality;
- verifies classification functionality and schema;
- canonicalizes and hashes all inputs;
- generates a temporary callsite-exact `SiblingModel.qll` from S1b keep rows;
- compile-checks the complete Q1-facing model;
- atomically replaces the active model only after successful validation;
- records provenance hashes and marks S1b complete.

Outputs:

```text
workspace/queries/SiblingModel.qll
stage-S1b.yaml                 status=complete
results/sibling-model-manifest.json
```

### 3.4 Q1 — Candidate recall

Q1 recalls:

```text
seed source/sink model
OR
exact S1b-kept sibling callsites
```

Q1 also exports sibling discovery records so the validator can join Q1 output back to S1b.

---

## 4. Layering and file layout

### 4.1 Layer responsibilities

| Layer | Location | Responsibility | Domain vocabulary |
|---|---|---|---|
| L0 mechanism | `scripts/`, `schemas/`, `references/` | stage execution, scope generation, CSV validation, canonical hashes, callsite-model generation, state transitions | prohibited |
| L1 profile semantics | `patterns/<pattern>/SiblingShapes.qll`, `profile.yaml` | shapes, IPC entry semantics, receiver classification, source/sink family semantics, canaries | allowed |
| L2 profile queries | `patterns/<pattern>/s1a-*.ql`, `s1b-*.ql`, `q5f-*.ql` | inventory, classification, independent challenge | allowed |
| Generated hunt state | `workspace/queries/SiblingScope.qll`, `SiblingModel.qll` | materialized scope and kept callsite model | generated only |

### 4.2 Files

```text
patterns/<pattern>/
├── profile.yaml
├── VariantModel.qll       # adds canonical seed aliases for Q1 integration
├── SiblingShapes.qll
├── s1a-sibling-shape-inventory.ql
├── s1b-sibling-classify.ql
├── q5f-sibling-coverage.ql
└── tests/s1-sibling/

scripts/
├── generate_sibling_scope.py
├── materialize_sibling_model.py
├── generate_sibling_callsite_model.py
├── smoke_spec_apis.ql
├── scope_path_format_probe.ql
├── run_spec_api_smoke.py
├── validate_hunt.py
├── init_hunt.py
└── run_hunt.py

workspace/queries/
├── SiblingScope.qll       # generated from profile scope
├── SiblingIdentity.qll    # generic total identity helpers
├── SiblingShapes.qll      # copied profile semantics
└── SiblingModel.qll       # initial none() stub, then exact kept callsites

results/
├── s1a.csv
├── s1b.csv
├── q1-sibling.csv
├── q5f.csv
└── sibling-model-manifest.json
```

### 4.3 Dependency graph

```text
SiblingScope.qll       import cpp only
SiblingIdentity.qll    import cpp only
SiblingShapes.qll      import cpp + SiblingScope
s1a query              import cpp + VariantModel + SiblingShapes + SiblingIdentity
s1b query              import cpp + VariantModel + SiblingShapes + SiblingIdentity
SiblingModel.qll       import cpp + SiblingIdentity
Q1                     import VariantModel + SiblingModel
q5f                    import cpp + SiblingScope + SiblingShapes
```

`SiblingShapes.qll` must never import `SiblingModel.qll`. The generated model must never import
profile classifiers. This makes S1a/S1b compilable before materialization and prevents circular
imports.

---

## 5. Profile contract

### 5.1 `profile.yaml`

```yaml
sibling_discovery:
  enabled: true

  scope:
    pattern_syntax: codeql_matches
    include:
      - "foundation/graphic/graphic_2d/%_stub.cpp"
      - "foundation/graphic/graphic_2d/%/%_stub.cpp"
    exclude:
      - "%/test/%"
      - "%/tests/%"
      - "%/mock/%"
      - "%/fuzz/%"

  challenge_scope:
    pattern_syntax: codeql_matches
    include:
      - "foundation/graphic/graphic_2d/%.cpp"
      - "foundation/graphic/graphic_2d/%/%.cpp"
    exclude:
      - "%/test/%"
      - "%/tests/%"
      - "%/mock/%"
      - "%/fuzz/%"

  entry_contract:
    function_name: OnRemoteRequest
    must_be_override: true
    input_parcel_parameter:
      index: 1
      expected_name: data
      expected_type_name: MessageParcel

  queries:
    inventory: s1a-sibling-shape-inventory.ql
    classify: s1b-sibling-classify.ql
    challenge: q5f-sibling-coverage.ql

  shape_library: SiblingShapes.qll

  known_canaries:
    - id: seed-source
      selector:
        role: source
        api_qualified_name: "OHOS::MessageParcel::ReadUint64"
      expected:
        s1a: hit
        s1b_decision: keep
        reason_code: SOURCE_KEEP

    - id: seed-sink
      selector:
        role: sink
        api_qualified_name: "OHOS::Rosen::ClearUifirstCache"
      expected:
        s1a: hit
        s1b_decision: keep
        reason_code: SINK_COOCCURRENCE_CANDIDATE

    - id: known-source-sibling
      selector:
        role: source
        api_qualified_name: "OHOS::MessageParcel::ReadInt32"
      expected:
        s1a: hit
        s1b_decision: keep
        reason_code: SOURCE_KEEP

    - id: reply-negative
      selector:
        role: source
        api_qualified_name: "OHOS::MessageParcel::ReadInt32"
        # Optional selectors below should be added when stable in the target DB:
        # relative_file_pattern: "foundation/graphic/graphic_2d/%_stub.cpp"
        # start_line: 214
      expected:
        s1a: hit
        s1b_decision: drop
        reason_code: SOURCE_RECEIVER_KNOWN_NON_INPUT

```

### 5.2 Scope pattern rules and path-format preflight

- Patterns apply to the raw value of `File.getRelativePath()`.
- v1 profile patterns are normalized as repo-relative strings and must not begin with `/`.
- `%` matches any sequence and `_` matches one character, following CodeQL `string.matches`.
- `challenge_scope` must be a strict or equal superset of `scope` after exclusions.
- `init_hunt.py` generates `SiblingScope.qll` from the profile block.
- The generated scope file and profile scope block are hashed.
- A scope inventory must emit at least the seed file and every declared scope canary.

Because the concrete formatting of `getRelativePath()` is database/source-root dependent, P0 runs
`scope_path_format_probe.ql` against a known seed declaration before S1a. The probe must establish:

```text
raw_relative_path is non-empty
raw_relative_path does not begin with "/"
raw_relative_path matches at least one configured discovery include
seed declaration/callsite is present in the resulting discovery scope
```

Failure produces `RELATIVE_PATH_FORMAT_MISMATCH` or `SCOPE_SEED_NOT_MATCHED` and is a hard stop. v1
does not silently strip a leading slash or rewrite paths, because such normalization would change
the hashed scope contract. A profile may be revised only after inspecting the raw probe output.

### 5.3 Canary matching contract

Canary selectors may use only columns emitted by `s1a.csv`/`s1b.csv`:

```text
role
api_qualified_name
relative_file_pattern   optional
start_line              optional
shape_id                optional
```

Expected decision and reason are assertions, not selector fields. A canary passes when at least one
artifact row matches every declared selector and the expected result. When a selector intentionally
identifies one fixture callsite, the validator requires exactly one match; otherwise multiple
matching production callsites are allowed. Receiver variable source names are not part of the v1
artifact contract and may not be used as canary selectors.

### 5.4 Profiles without sibling discovery

When `sibling_discovery.enabled` is absent or false:

- S1a and S1b are `not_applicable` or omitted;
- `init_hunt.py` generates a `SiblingModel.qll` with `none()` predicates;
- Q1 remains seed-only;
- no profile-specific sibling files are required.

---

## 6. Canonical identity contract

The query outputs identity components. Python computes hashes from canonical JSON. QL must not
construct candidate hashes by string concatenation.

### 6.1 Callsite identity fields

Every S1a and S1b row contains:

```yaml
callsite:
  relative_file: string
  start_line: int
  start_column: int
  end_line: int
  end_column: int
```

### 6.2 Candidate dimension fields

```yaml
candidate:
  role: source | sink
  shape_id: string
```

The same physical callsite may legitimately produce multiple candidates when it matches multiple
roles or shapes. Each `(callsite, role, shape_id)` is a separate candidate.

### 6.3 API identity fields

Every row also contains total-string target identity fields:

```yaml
api:
  declaration_kind: member | free | unknown
  qualified_name: string
  namespace_qualified_name: string
  declaring_type_qualified_name: string
  base_name: string
  return_type: string
  ordered_parameter_types: string
  parameter_count: int
  member_this_type: string
  ref_qualifier: none | lvalue | rvalue
  declaration_relative_file: string
  declaration_start_line: int
  declaration_start_column: int
```

No query may directly select a potentially absent QL entity such as `getDeclaringType()` and expect
Python to receive null. Every optional semantic property must be converted by a total helper into a
string or integer sentinel.

### 6.4 Complete normative helper contract

Every helper referenced by §10, §11, or generated-model clauses is listed here. No query may use an
additional identity/path helper until it is added to this table and to the complete smoke pack.

| Helper | Layer | Normative output | API basis / gate |
|---|---|---|---|
| `callsiteRelativeFile(FunctionCall)` | L0 | raw `getRelativePath()` string, never absent | location/file APIs; format asserted by §5.2 runtime probe |
| `declarationKind(Function)` | L0 | `member` when `hasDeclaringType()`, otherwise `free` | `hasDeclaringType` verified; complete helper smoke-gated |
| `namespaceQualifiedName(Function)` | L0 | namespace qualified name or `""` | `getNamespace` verified; optional-result conversion smoke-gated |
| `declaringTypeQualifiedName(Function)` | L0 | declaring type qualified name or `""` | `hasDeclaringType`/`getDeclaringType` verified |
| `orderedParameterTypes(Function)` | L0 | parameter type strings in ascending parameter index, separated by `U+001F`; zero parameters → `""` | `getNumberOfParameters`, indexed `getParameter`, `Parameter.getType`; full concat helper smoke-gated |
| `memberThisType(Function)` | L0 | `MemberFunction.getTypeOfThis().toString()` or `""` | verified member-function APIs |
| `refQualifier(Function)` | L0 | `lvalue`, `rvalue`, or `none` | verified member-function qualifier APIs |
| `declarationRelativeFile(Function)` | L0 | declaration raw relative path or `""` | declaration location/file APIs; complete helper smoke-gated |
| `declarationStartLine(Function)` | L0 | declaration start line or `0` | location API verified; total sentinel helper smoke-gated |
| `declarationStartColumn(Function)` | L0 | declaration start column or `0` | location API verified; total sentinel helper smoke-gated |
| `typeMatchReason(FunctionCall)` | L1 | `declared:uint64_t`, `semantic:unsigned-integral-size-8`, or `none` | same verified type primitives as sink shape; full helper smoke-gated |

Representative total helpers:

```ql
string declarationKind(Function f) {
  if f.hasDeclaringType() then result = "member"
  else result = "free"
}

string declaringTypeQualifiedName(Function f) {
  if f.hasDeclaringType() then result = f.getDeclaringType().getQualifiedName()
  else result = ""
}

string orderedParameterTypes(Function f) {
  if f.getNumberOfParameters() = 0
  then result = ""
  else result = concat(int i |
    i = [0 .. f.getNumberOfParameters() - 1]
  |
    f.getParameter(i).getType().toString(), "\u001f" order by i
  )
}

string memberThisType(Function f) {
  if f instanceof MemberFunction
  then result = f.(MemberFunction).getTypeOfThis().toString()
  else result = ""
}

string refQualifier(Function f) {
  if f instanceof MemberFunction and f.(MemberFunction).isLValueRefQualified()
  then result = "lvalue"
  else if f instanceof MemberFunction and f.(MemberFunction).isRValueRefQualified()
  then result = "rvalue"
  else result = "none"
}
```

The exact bodies of optional-result location/namespace helpers are normative only after the full
`SiblingIdentity.qll` compiles and emits positive rows in §18.7. Isolated API existence is not
sufficient.

### 6.5 Template and macro identity boundary

v1 does **not** claim deterministic ordered template-argument identity for `Function`. The target
library exposes `getATemplateArgument()` but does not provide the indexed Function APIs required by
the rev 4 design. Therefore:

- `ordered_template_arguments` is not part of the v1 schema or `api_key`;
- distinct function-template instantiations may conservatively share an `api_key`;
- exact Q1 materialization remains correct because `candidate_key` includes the physical callsite;
- canaries must not require template instantiations to have distinct `api_key` values;
- indexed/stable function-template identity is deferred to v1.1 and must be separately smoke-gated.

v1 also does not use a macro-expansion API or emit a `macro_expansion` identity field. If two CodeQL
`FunctionCall` entities produce identical callsite location, role, shape, and API identity fields,
`check_s1_candidate_keys_unique` fails with:

```text
CALLSITE_IDENTITY_COLLISION_UNSUPPORTED
```

The implementation must not silently merge or ordinalize such rows. Macro-expansion-aware
callsite disambiguation is deferred to v1.1.

### 6.6 Canonical hashes

`candidate_key` is SHA-256 over canonical JSON containing:

```text
relative_file, start_line, start_column, end_line, end_column,
role, shape_id,
api_key
```

`api_key` is SHA-256 over canonical JSON containing all v1 API identity fields in §6.3. Template arguments and macro-expansion state are deliberately excluded under §6.5.

Canonical JSON rules:

- UTF-8;
- sorted object keys;
- no insignificant whitespace;
- `\n` line endings;
- integers serialized as decimal numbers;
- missing strings serialized as `""`, never omitted;
- fixed schema version included as `identity_schema_version`.

---

## 7. Scope and shape predicates

### 7.1 Generated `SiblingScope.qll`

```ql
import cpp

predicate isSiblingDiscoveryScope(FunctionCall fc) {
  // generated include clauses
  (
    fc.getLocation().getFile().getRelativePath().matches(
      "foundation/graphic/graphic_2d/%_stub.cpp"
    )
    or
    fc.getLocation().getFile().getRelativePath().matches(
      "foundation/graphic/graphic_2d/%/%_stub.cpp"
    )
  )
  and
  // generated excludes
  not fc.getLocation().getFile().getRelativePath().matches("%/test/%")
  and not fc.getLocation().getFile().getRelativePath().matches("%/tests/%")
  and not fc.getLocation().getFile().getRelativePath().matches("%/mock/%")
  and not fc.getLocation().getFile().getRelativePath().matches("%/fuzz/%")
}

predicate isSiblingDiscoveryChallengeScope(FunctionCall fc) {
  // generated from challenge_scope; wider than discovery scope
  ...
}
```

The generator must reject:

- a leading `/` in any pattern;
- an empty include list;
- a challenge scope that does not include every discovery-scope canary;
- patterns containing unsupported glob syntax.

### 7.2 `SiblingShapes.qll`

```ql
import cpp
import SiblingScope

predicate isSiblingShapeCandidate(
  FunctionCall fc,
  string shapeId,
  string candidateRole
) {
  (
    candidateRole = "source" and
    shapeId = "writable_first_lvalue_ref" and
    hasWritableFirstLvalueReferenceParameter(fc)
  )
  or
  (
    candidateRole = "sink" and
    shapeId = "uint64_key_no_calling_pid" and
    hasUint64KeyWithoutCallingPidParam(fc)
  )
}

predicate hasWritableFirstLvalueReferenceParameter(FunctionCall fc) {
  exists(Parameter p |
    p = fc.getTarget().getParameter(0) and
    p.getType().resolveTypedefs() instanceof LValueReferenceType and
    not p.getType().resolveTypedefs()
      .(LValueReferenceType).getBaseType().isConst()
  )
}

predicate hasUint64KeyWithoutCallingPidParam(FunctionCall fc) {
  exists(Parameter p | p = fc.getTarget().getParameter(0)) and
  not exists(Parameter q |
    q = fc.getTarget().getParameter(_) and
    q.getName().matches("%alling%id%")
  ) and
  (
    fc.getTarget().getParameter(0).getType().getName() = "uint64_t"
    or
    (
      fc.getTarget().getParameter(0).getType().getUnderlyingType()
        instanceof IntegralType and
      fc.getTarget().getParameter(0).getType().getUnderlyingType()
        .(IntegralType).isUnsigned() and
      fc.getTarget().getParameter(0).getType().getUnderlyingType().getSize() = 8
    )
  )
}
```

The source shape proves only a writable-reference-shaped declaration. It does not prove that the
callee writes attacker-controlled data. That semantic decision belongs to S1b.

---

## 8. IPC source classifier

### 8.1 IPC entry contract

A source can be kept only inside an IPC entry satisfying all v1 conditions:

```text
function name = OnRemoteRequest
function is a virtual override
parameter at configured index exists
parameter name matches configured name
parameter type belongs to MessageParcel input family
```

The v1 contract does not prove the full override chain reaches `IRemoteStub` or `IRemoteBroker`.
That limitation must be recorded. A false-positive canary for an unrelated `OnRemoteRequest`
override is required.

### 8.2 Read-family target

The v1 read-family predicate is not merely “declaring type is MessageParcel.” It requires:

```text
declaring type = configured MessageParcel family
AND function name matches Read%
AND function is not in an explicit exclusion set
```

Normative predicate:

```ql
predicate isParcelReadFamilyTarget(FunctionCall fc) {
  fc.getTarget().getDeclaringType()
    .hasQualifiedName("OHOS", "MessageParcel") and
  fc.getTarget().getName().matches("Read%") and
  not fc.getTarget().getName() in [
    "ReadPositionOnlyHelper"
  ]
}
```

The exact `hasQualifiedName` overload must be pinned by the API smoke query for the installed
`cpp-all` version. The semantic contract above is normative.

### 8.3 Receiver classification is three-state

Receiver resolution returns a classification relation, not a boolean predicate:

```text
input             proven to reference configured input Parcel
known_non_input   proven to reference another Parcel, such as reply
unsupported       expression form is outside the v1 alias model
```

```ql
predicate classifyInputParcelReceiver(
  FunctionCall fc,
  string receiverClass,
  string reasonCode
) {
  (
    isDirectInputParcelReceiver(fc) and
    receiverClass = "input" and
    reasonCode = "RECEIVER_DIRECT_INPUT"
  )
  or
  (
    isOneLayerReferenceAliasOfInputParcel(fc) and
    receiverClass = "input" and
    reasonCode = "RECEIVER_ONE_REF_ALIAS_INPUT"
  )
  or
  (
    isKnownNonInputParcelReceiver(fc) and
    receiverClass = "known_non_input" and
    reasonCode = "RECEIVER_KNOWN_NON_INPUT"
  )
  or
  (
    isUnsupportedParcelReceiverForm(fc) and
    receiverClass = "unsupported" and
    reasonCode = "RECEIVER_ALIAS_UNSUPPORTED"
  )
}
```

### 8.4 Supported receiver forms

Supported:

```cpp
data.ReadInt32(value);                  // direct
MessageParcel& alias = data;
alias.ReadInt32(value);                 // one-layer lvalue-reference initializer alias
```

Known non-input:

```cpp
reply.ReadInt32(value);
otherParcel.ReadInt32(value);
```

Unsupported in v1:

```cpp
MessageParcel* p = &data;
p->ReadInt32(value);                    // pointer alias

MessageParcel copy = data;
copy.ReadInt32(value);                  // copy

MessageParcel& alias = reply;
alias = data;
alias.ReadInt32(value);                 // assignment-after-declaration

wrapper(data).ReadInt32(value);         // call-expression receiver
```

The one-layer alias implementation must inspect the local variable initializer, not
`Variable.getAnAssignedValue()`, because the latter also includes later assignments and returns an
expression rather than a variable.

The complete receiver predicate, including initializer unwrapping, must be compiled and exercised
by the API/semantic smoke pack. Compiling isolated API calls is insufficient.

### 8.5 Source decision order

The decision order is normative and prevents misleading reason codes:

```text
1. not IPC entry                         → drop    SOURCE_NOT_IPC_ENTRY
2. target not Parcel Read family         → drop    SOURCE_TARGET_NOT_READ_FAMILY
3. receiver = input                      → keep    SOURCE_KEEP
4. receiver = known_non_input            → drop    SOURCE_RECEIVER_KNOWN_NON_INPUT
5. receiver = unsupported/unresolved      → unknown SOURCE_RECEIVER_UNSUPPORTED
```

A `WriteInt32` call must be dropped by step 2 even if its receiver expression is unsupported.
A `reply.ReadInt32` call reaches step 4 and is dropped, not marked unknown.

---

## 9. Sink classifier

The sink shape remains high-recall. S1b classifies the callsite based on source context without
claiming a proven vulnerability.

For a sink candidate `fc`:

```text
kept source candidate in same enclosing function
    → keep    SINK_COOCCURRENCE_CANDIDATE

no kept source, but unknown source candidate in same function
    → unknown SINK_SOURCE_CONTEXT_UNRESOLVED

no kept or unknown source candidate in same function
    → drop    SINK_NO_SOURCE_COOCCURRENCE
```

The keep decision means only “classified sink candidate.” Q2 must prove source-to-sink relation and
Q3 must prove missing/insufficient guard semantics.

---

## 10. S1a query contract

`patterns/<pattern>/s1a-sibling-shape-inventory.ql`:

```ql
import cpp
import VariantModel
import SiblingShapes
import SiblingIdentity

from FunctionCall fc, string shapeId, string candidateRole
where
  isSiblingDiscoveryScope(fc) and
  isSiblingShapeCandidate(fc, shapeId, candidateRole)
select
  // callsite identity
  callsiteRelativeFile(fc),
  fc.getLocation().getStartLine(),
  fc.getLocation().getStartColumn(),
  fc.getLocation().getEndLine(),
  fc.getLocation().getEndColumn(),

  // candidate dimensions
  candidateRole,
  shapeId,

  // total API identity fields
  declarationKind(fc.getTarget()),
  fc.getTarget().getQualifiedName(),
  namespaceQualifiedName(fc.getTarget()),
  declaringTypeQualifiedName(fc.getTarget()),
  fc.getTarget().getName(),
  fc.getTarget().getType().toString(),
  orderedParameterTypes(fc.getTarget()),
  fc.getTarget().getNumberOfParameters(),
  memberThisType(fc.getTarget()),
  refQualifier(fc.getTarget()),
  declarationRelativeFile(fc.getTarget()),
  declarationStartLine(fc.getTarget()),
  declarationStartColumn(fc.getTarget()),

  // audit-only shape detail
  if candidateRole = "sink" then typeMatchReason(fc) else "n/a"
```

`SiblingIdentity.qll` is a generic L0 helper copied into the workspace. It contains only identity
serialization helpers and no profile/domain vocabulary.

S1a CSV must include a header and at least one positive seed-source row when complete.

---

## 11. S1b query contract

### 11.1 Candidate set

S1b uses exactly:

```ql
isSiblingDiscoveryScope(fc) and
isSiblingShapeCandidate(fc, shapeId, candidateRole)
```

It must not rederive a looser or narrower candidate universe.

### 11.2 Source classifier

```ql
predicate classifySource(
  FunctionCall fc,
  string decision,
  string reasonCode,
  string reasonDetail
) {
  isSiblingDiscoveryScope(fc) and
  isSiblingShapeCandidate(fc, "writable_first_lvalue_ref", "source") and
  (
    if not isIpcEntryOverride(fc)
    then
      decision = "drop" and
      reasonCode = "SOURCE_NOT_IPC_ENTRY" and
      reasonDetail = "enclosing function does not satisfy the IPC entry contract"
    else if not isParcelReadFamilyTarget(fc)
    then
      decision = "drop" and
      reasonCode = "SOURCE_TARGET_NOT_READ_FAMILY" and
      reasonDetail = "target is not a configured MessageParcel Read-family API"
    else if classifyInputParcelReceiver(fc, "input", _)
    then
      decision = "keep" and
      reasonCode = "SOURCE_KEEP" and
      reasonDetail = "IPC entry + Read-family target + receiver bound to input Parcel"
    else if classifyInputParcelReceiver(fc, "known_non_input", _)
    then
      decision = "drop" and
      reasonCode = "SOURCE_RECEIVER_KNOWN_NON_INPUT" and
      reasonDetail = "receiver is a known non-input Parcel"
    else
      decision = "unknown" and
      reasonCode = "SOURCE_RECEIVER_UNSUPPORTED" and
      reasonDetail = "receiver form is outside the v1 alias model"
  )
}
```

### 11.3 Sink classifier

```ql
predicate classifySink(
  FunctionCall fc,
  string decision,
  string reasonCode,
  string reasonDetail
) {
  isSiblingDiscoveryScope(fc) and
  isSiblingShapeCandidate(fc, "uint64_key_no_calling_pid", "sink") and
  (
    if exists(FunctionCall src |
      classifySource(src, "keep", _, _) and
      src.getEnclosingFunction() = fc.getEnclosingFunction()
    )
    then
      decision = "keep" and
      reasonCode = "SINK_COOCCURRENCE_CANDIDATE" and
      reasonDetail = "co-occurs with a kept source candidate in the same function"
    else if exists(FunctionCall src |
      classifySource(src, "unknown", _, _) and
      src.getEnclosingFunction() = fc.getEnclosingFunction()
    )
    then
      decision = "unknown" and
      reasonCode = "SINK_SOURCE_CONTEXT_UNRESOLVED" and
      reasonDetail = "only unresolved source candidates occur in the same function"
    else
      decision = "drop" and
      reasonCode = "SINK_NO_SOURCE_COOCCURRENCE" and
      reasonDetail = "no kept or unresolved source candidate in the same function"
  )
}
```

### 11.4 Output

S1b emits the same identity columns as S1a plus:

```text
decision
reason_code
reason_detail
receiver_class
receiver_reason_code
```

For sink candidates, receiver fields are `n/a`. Canary matching uses the common location,
role, shape, and API columns plus the S1b decision/reason columns; source variable names are not
required or emitted.

---

## 12. Exact callsite materialization

### 12.1 Initial stub

Every hunt starts with:

```ql
import cpp

predicate isSiblingSourceCall(FunctionCall fc) { none() }
predicate isSiblingSinkCall(FunctionCall fc) { none() }

predicate siblingDiscoveryRecord(
  FunctionCall fc,
  string candidateKey,
  string candidateRole,
  string shapeId,
  string reasonCode
) { none() }
```

`init_hunt.py` writes this stub unconditionally. A model from a previous hunt is never copied into a
new hunt.

### 12.2 Generated model

The generator reads only S1b rows with `decision=keep` and emits one exact callsite clause per
candidate. It does not deduplicate by API.

Illustrative generated clause:

```ql
predicate matchesCandidate_4f9a(FunctionCall fc) {
  fc.getLocation().getFile().getRelativePath() =
    "foundation/graphic/graphic_2d/rosen/modules/render_service/core/pipeline/rs_x_stub.cpp" and
  fc.getLocation().getStartLine() = 214 and
  fc.getLocation().getStartColumn() = 13 and
  fc.getLocation().getEndLine() = 214 and
  fc.getLocation().getEndColumn() = 35 and
  fc.getTarget().getQualifiedName() = "OHOS::MessageParcel::ReadInt32" and
  orderedParameterTypes(fc.getTarget()) = "int32_t &"
}

predicate isSiblingSourceCall(FunctionCall fc) {
  matchesCandidate_4f9a(fc)
  or matchesCandidate_91bc(fc)
}

predicate isSiblingSinkCall(FunctionCall fc) {
  matchesCandidate_a082(fc)
}

predicate siblingDiscoveryRecord(
  FunctionCall fc,
  string candidateKey,
  string candidateRole,
  string shapeId,
  string reasonCode
) {
  matchesCandidate_4f9a(fc) and
  candidateKey = "4f9a..." and
  candidateRole = "source" and
  shapeId = "writable_first_lvalue_ref" and
  reasonCode = "SOURCE_KEEP"
  or
  ...
}
```

The generated model imports only `cpp` and generic `SiblingIdentity`. It does not import
`SiblingShapes`, `VariantModel`, or profile-specific classifier predicates.

### 12.3 Materialization algorithm

`materialize_sibling_model.py <hunt_dir>`:

```text
1. Require S1a status=complete and S1b status=query_complete.
2. Validate s1a.csv and s1b.csv schemas.
3. Compute api_key and candidate_key from canonical identity fields.
4. Assert S1a and S1b candidate-key multisets are equal.
5. Assert each candidate_key occurs exactly once in each artifact.
6. Assert every S1b decision/reason combination is valid.
7. Canonical-sort S1a/S1b rows by candidate_key.
8. Compute canonical hashes.
9. Generate SiblingModel.qll.tmp from S1b keep rows.
10. Generate sibling-model-manifest.json.tmp.
11. Compile a smoke query importing the temporary model.
12. Execute a semantic model probe and verify generated matches = S1b keep set.
13. fsync temporary files.
14. Atomically replace active SiblingModel.qll.
15. Atomically replace sibling-model-manifest.json.
16. Atomically write final stage-S1b.yaml status=complete.
```

### 12.4 Failure behavior

On any failure after step 1:

- archive any prior active model under `diagnostics/previous-sibling-model/`;
- atomically install the `none()` stub as the active model;
- remove temporary files;
- write `stage-S1b.yaml status=compile_failed` for query/model compilation failures, otherwise
  `status=error` for schema, invariant, semantic-probe, or I/O failures;
- do not permit Q1 to use a prior model.

Preserving a file for diagnostics is not equivalent to making it active.

### 12.5 Manifest

```json
{
  "schema_version": 1,
  "database_fingerprint": "...",
  "profile_hash": "...",
  "scope_model_hash": "...",
  "shape_library_hash": "...",
  "identity_library_hash": "...",
  "s1a_query_hash": "...",
  "s1a_csv_canonical_hash": "...",
  "s1b_query_hash": "...",
  "s1b_csv_canonical_hash": "...",
  "model_hash": "...",
  "keep_candidate_count": 12,
  "generated_at": "2026-07-30T00:00:00Z"
}
```

Q1 preflight validates this manifest before query execution.

---

## 13. Q1 integration and provenance

### 13.1 Canonical seed interface and candidate recall

Each profile's `VariantModel.qll` exposes the canonical aliases expected by Q1. For the current
`ipc-ownership-guard` profile, the aliases wrap the existing predicates rather than assuming new
predicates already exist:

```ql
predicate isSeedSourceCall(FunctionCall fc) {
  isReadUint64Call(fc)
}

predicate isSeedSinkCall(FunctionCall fc) {
  isCacheOperationCall(fc)
}
```

A source-only profile defines `isSeedSinkCall` as `none()`. Q1 then uses only the canonical aliases:

```ql
predicate isQ1SourceCall(FunctionCall fc) {
  isSeedSourceCall(fc) or isSiblingSourceCall(fc)
}

predicate isQ1SinkCall(FunctionCall fc) {
  isSeedSinkCall(fc) or isSiblingSinkCall(fc)
}
```

The alias addition is part of the profile change set and is covered by the profile smoke query.

### 13.2 Sibling-origin artifact

Q1 must emit `results/q1-sibling.csv` containing one row per sibling discovery record:

```text
candidate_key
candidate_role
shape_id
classifier_reason_code
relative_file
start_line
start_column
q1_candidate_id
```

This output is generated by joining Q1 callsites with `siblingDiscoveryRecord(...)`.

### 13.3 Q1 invariant

When S1b is complete:

```text
{candidate_key, role in q1-sibling.csv}
=
{candidate_key, role in s1b.csv where decision=keep}
```

A mismatch means the generated model omitted a kept callsite or matched an unkept callsite.

### 13.4 Discovery provenance at A6

A6 aggregates one or more discovery records into the candidate:

```yaml
discovery:
  origin: sibling_s1b
  records:
    - candidate_key: 4f9a...
      role: source
      shape_id: writable_first_lvalue_ref
      classifier_reason_code: SOURCE_KEEP
      s1b_csv_canonical_hash: ...
```

This metadata explains discovery origin. It is not vulnerability evidence.

---

## 14. q5f independent completeness challenge

### 14.1 Oracle definition

For source-family challenge candidates:

```text
ChallengeScope(fc)
AND MessageParcelReadFamilyByIndependentName(fc)
AND NOT (DiscoveryScope(fc) AND SourceShape(fc))
```

The subtraction must include both scope and shape. A wider challenge scope is otherwise unable to
find discovery-scope misses.

### 14.2 Miss classification

```text
not DiscoveryScope(fc)                         → scope_miss
DiscoveryScope(fc) and not SourceShape(fc)    → shape_miss
```

### 14.3 Dispositions

Every q5f row receives one of:

```text
scope_review_required
shape_review_required
valid_non_source
out_of_profile_scope
false_oracle_match
```

q5f must not automatically label every non-reference `Read%` function as `new_shape_required`.
Name-family membership is an independent review signal, not proof of source semantics.

### 14.4 Source q5f sketch

```ql
from FunctionCall fc, string missKind, string disposition
where
  isSiblingDiscoveryChallengeScope(fc) and
  isIndependentMessageParcelReadFamily(fc) and
  not (
    isSiblingDiscoveryScope(fc) and
    isSiblingShapeCandidate(fc, _, "source")
  ) and
  (
    if not isSiblingDiscoveryScope(fc)
    then missKind = "scope_miss"
    else missKind = "shape_miss"
  ) and
  dispositionForSourceOracle(fc, missKind, disposition)
select
  fc.getLocation().getFile().getRelativePath(),
  fc.getLocation().getStartLine(),
  fc.getTarget().getQualifiedName(),
  missKind,
  disposition
```

A sink-family oracle is required and follows the same structure.

### 14.5 Feedback loop

Accepted changes trigger selective invalidation:

```text
accepted scope change
or accepted shape change
or accepted classifier change
    → invalidate S1a, S1b, SiblingModel, Q1 and all downstream artifacts
    → install none() model
    → rerun from S1a
```

No rerun occurs for `valid_non_source`, `out_of_profile_scope`, or `false_oracle_match`.

---

## 15. Counts and coverage

### 15.1 S1a counts

```yaml
counts:
  configured_seed_api_count: 2
  matched_seed_api_count: 2
  shape_candidate_api_count: 9
  novel_shape_api_count: 7
  candidate_count: 52
  physical_callsite_count: 47
```

`candidate_count` may exceed `physical_callsite_count` because one callsite can match multiple
roles or shapes.

### 15.2 S1b callsite counts

```yaml
counts:
  keep_candidate_count: 12
  drop_candidate_count: 35
  unknown_candidate_count: 5
  keep_physical_callsite_count: 11
  drop_physical_callsite_count: 31
  unknown_physical_callsite_count: 5
  novel_keep_api_count: 1
```

“Zero siblings found” means:

```text
novel_keep_api_count = 0
```

with all configured seed canaries still passing.

### 15.3 API decision groups

API-level decisions are overlapping at callsite level. Report them as explicit groups:

```yaml
api_decision_groups:
  any_keep_api_count: 3
  all_drop_api_count: 4
  all_unknown_api_count: 1
  mixed_decision_api_count: 2
```

An API is `mixed` when its callsites receive more than one decision. Mixed classification is valid
and expected; it demonstrates why materialization is callsite-exact.

### 15.4 Coverage states

```yaml
coverage:
  seed_source_in_s1a_shape_set: true | false | unknown | not_applicable
  seed_source_in_s1b_keep_set: true | false | unknown | not_applicable
  seed_sink_in_s1a_shape_set: true | false | unknown | not_applicable
  seed_sink_in_s1b_keep_set: true | false | unknown | not_applicable
  scope_canaries_present: true | false | unknown
```

Rules:

- `complete + false` is a hard error;
- `degraded/timeout + unknown` is a valid seed-only degradation;
- no-sink profiles use `not_applicable` for sink fields.

---

## 16. Stage state machine

### 16.1 Status enum

```text
pending
running
query_complete
complete
degraded
timeout
blocked
compile_failed
error
not_applicable
invalidated
```

`blocked` is a status, not a stage name.

### 16.2 S1 transitions

```text
S1a pending → running → complete
                    ↘ degraded | timeout | compile_failed | error

S1b pending → blocked                    when S1a != complete
S1b pending → running → query_complete   when query succeeds
S1b pending/running → compile_failed     when the S1b query does not compile
S1b query_complete → complete            only through materializer
S1b query_complete → compile_failed      generated-model/import compile failure
S1b query_complete → error               schema, invariant, semantic-probe, or I/O failure
S1b complete → invalidated               scope/shape/classifier/input hash changed
```

### 16.3 Degradation matrix

| Outcome | S1a | S1b | Active model | Q1 behavior |
|---|---|---|---|---|
| normal, N siblings | complete | complete | exact generated model | seed ∪ kept siblings |
| zero novel siblings | complete | complete | generated seed-only/empty-sibling model | seed-only |
| S1a timeout | timeout/degraded | blocked | none stub | seed-only |
| S1b-query timeout | complete | timeout/degraded | none stub | seed-only |
| candidate-set mismatch | complete | error | none stub | hard stop |
| model compile failure | complete | compile_failed | none stub | seed-only after failure is recorded |
| semantic model probe failure | complete | error | none stub | seed-only after error is recorded |
| input hash changed | complete | invalidated | none stub | rerun from S1a |
| receiver unsupported | complete | complete | unknown excluded | proceed with limitation |

Q1 must never use “the previous valid model” as an implicit fallback.

---

## 17. Validator contract

`validate_hunt.py` adds:

### 17.1 Profile and stage checks

- S1a/S1b required only when `sibling_discovery.enabled=true`.
- S1b `blocked` requires `blocked_by: S1a` and a non-complete S1a status.
- `complete` requires `materialization_status: complete`.
- `blocked` may not be placed in the stage-name enum.
- `compile_failed` remains a valid status for backward compatibility with existing stage YAMLs and
  `run_hunt.py`; rev 5 does not migrate it into `error`.

### 17.2 Scope checks

- include patterns non-empty;
- no leading `/`;
- supported pattern syntax only;
- challenge canaries cover discovery canaries;
- seed file and declared scope canaries appear in scope inventory;
- generated `SiblingScope.qll` hash matches profile scope hash.

### 17.3 Candidate checks

- `check_s1_candidate_sets_equal`;
- `check_s1_candidate_keys_unique`;
- `check_s1b_decision_functional`;
- `check_s1b_reason_code_valid`;
- `check_identity_fields_total`;
- `check_api_key_determinism_same_inputs`: repeated canonicalization with identical DB/profile/query/schema hashes and arbitrary CSV row order must produce identical `api_key` values; no cross-DB or cross-CodeQL-version stability is claimed.

### 17.4 Model checks

- active model hash equals manifest;
- manifest hashes match current inputs;
- generated model has no profile/domain imports;
- generated match set equals S1b keep set;
- failure/degraded states use the exact none stub;
- no diagnostic/previous model is imported by Q1.

### 17.5 Q1 checks

- `q1-sibling.csv` set equals S1b keep set;
- each sibling Q1 row carries candidate key, role, shape, and reason;
- seed-origin candidates are not incorrectly tagged as sibling-only;
- sibling provenance hash equals the current S1b canonical hash.

### 17.6 q5f checks

- every q5f row has `miss_kind` and disposition;
- `scope_miss` and `shape_miss` are distinguished;
- accepted changes invalidate S1a-and-after artifacts;
- unresolved q5f rows prevent V7 final validation.

---

## 18. Testing strategy

### 18.1 Query test pack

```text
patterns/ipc-ownership-guard/tests/s1-sibling/
├── test.cpp
├── s1a-inventory-test.ql
├── s1a-inventory-test.expected
├── s1b-classify-test.ql
├── s1b-classify-test.expected
├── q5f-test.ql
└── q5f-test.expected
```

Expected files must contain positive result rows. Warnings-only or empty learned outputs are not
accepted.

### 18.2 Required C++ scenarios

| Scenario | S1a | S1b | Purpose |
|---|---|---|---|
| `data.ReadUint64(uint64_t&)` | source hit | keep | seed source |
| `data.ReadInt32(int32_t&)` | source hit | keep | true sibling |
| `reply.ReadInt32(int32_t&)` | source hit | drop known non-input | receiver direction |
| `otherParcel.ReadInt32(...)` | source hit | drop known non-input | non-input Parcel |
| `MessageParcel& a=data; a.ReadInt32(...)` | source hit | keep | supported one-ref alias |
| pointer alias to data | source hit | unknown | unsupported alias |
| copy of data | source hit | unknown | unsupported copy |
| assignment-after-declaration alias | source hit | unknown | v1 boundary |
| `data.WriteInt32(int32_t&)` | source-shape hit | drop target family | read-family precision |
| non-IPC `OnRemoteRequest` name only | source hit | drop IPC entry | override contract |
| unrelated override named `OnRemoteRequest` | source hit | drop/canary failure until hardened | known limitation |
| `ReadRaw(ptr,len)` | no writable-ref hit | q5f shape review | shape boundary |
| `ReadX(const T&)` | no writable-ref hit | valid non-source | const exclusion |
| sink with kept source same function | sink hit | keep candidate | sink context |
| sink with unknown source only | sink hit | unknown | sink uncertainty |
| sink without source | sink hit | drop | sink precision |
| free function `ReadFoo(T&)` | row survives | target-family drop | total free identity |
| overloads differing in second parameter | separate api keys | independent decisions | full parameter list |
| const/non-const member overloads | separate api keys | independent decisions | `member_this_type` |
| lvalue/rvalue ref-qualified overloads | separate api keys | independent decisions | ref qualifier |
| same API: data + reply callsites | same api key, mixed decisions | keep + drop | callsite materialization |
| identical extracted callsite identity (including macro-produced collision) | inventory collision | hard error `CALLSITE_IDENTITY_COLLISION_UNSUPPORTED` | no silent merge |

### 18.3 Scope tests

- `scope_path_format_probe.ql` emits the raw seed path, proves it is non-empty and has no leading slash, and proves the configured include matches it;
- leading slash is rejected;
- test/mock/fuzz files are excluded;
- challenge scope finds a valid `scope_miss` outside discovery scope;
- seed file and known sibling file are scope canaries;
- zero-hit scope is a hard error, not valid “zero siblings.”

### 18.4 Identity tests

- same rows in different order produce identical hashes;
- free functions emit empty declaring type, not missing rows;
- overloads produce distinct `api_key`;
- same API callsites share `api_key` but have distinct `candidate_key`;
- template instantiations are not required to have distinct `api_key` values in v1; their physical callsites still have distinct `candidate_key` values unless the explicit unsupported-collision condition is reached;
- optional fields are emitted as sentinels, never absent.

### 18.5 Materializer tests

- mixed keep/drop/unknown input generates only keep callsite clauses;
- generated match set equals keep set;
- injected extra model clause fails semantic probe;
- omitted keep clause fails semantic probe;
- compile failure installs none stub and preserves diagnostics only;
- stale manifest blocks Q1;
- CSV row-order changes do not change canonical hashes;
- duplicate candidate key fails;
- one candidate with two decisions fails;
- interrupted write never produces `status=complete` with mismatched model hash.

### 18.6 Q1 integration

Run Q1 with:

1. initial none stub;
2. successfully materialized model;
3. failed/stale model state.

Acceptance:

- run 1 recalls seeds only;
- run 2 recalls seeds plus exactly S1b keep callsites;
- reply/unknown callsites do not appear;
- run 3 refuses stale model and runs seed-only or stops according to stage policy;
- `q1-sibling.csv` equals S1b keep set.

### 18.7 Spec/API smoke pack

The smoke pack must compile and evaluate the complete helpers used by the design, not merely invoke
individual APIs in isolation.

It covers:

- complete `callsiteRelativeFile`, declaration-location, and namespace total helpers;
- raw repo-relative path formatting and the §5.2 seed-path assertions;
- `FunctionCall.getTarget()` and `Call.getQualifier()`;
- parameter count and indexed parameter access;
- type resolution and reference constness;
- `Declaration.getQualifiedName`, `getNamespace`, `hasDeclaringType`, `getDeclaringType`;
- `MemberFunction.getTypeOfThis`, lvalue/rvalue ref qualifiers;
- variable initializer and expression unwrapping;
- full direct/one-reference-alias receiver classifier;
- ordered parameter-type `concat` helper, including zero-parameter functions;
- `typeMatchReason` and every helper listed in §6.4;
- generated-model clause compilation.

The P0 preflight for an enabled profile fails if this smoke pack does not compile or its positive
semantic rows are empty.

---

## 19. Implementation order

### Phase A — contracts and probes

1. Add schema enums (retaining `compile_failed`) and profile block.
2. Add canonical seed aliases to `VariantModel.qll`.
3. Implement the raw relative-path format probe and scope generator.
4. Implement every §6.4 `SiblingIdentity.qll` total helper.
5. Implement the complete spec/API/semantic smoke pack.
6. Run path, identity, and receiver probes against the seed DB.
7. Freeze CSV column names and identity schema version only after all P0 probes pass.

### Phase B — S1 queries

8. Implement `SiblingShapes.qll`.
9. Implement S1a inventory query and positive tests.
10. Implement three-state receiver classifier.
11. Implement S1b source/sink classifiers and positive/negative/unknown tests.
12. Add scope and canary artifacts using only emitted selector columns.

### Phase C — materialization

13. Implement canonical CSV reader and hashes.
14. Implement candidate-set, collision, decision, and canary validators.
15. Implement exact callsite-model generator.
16. Implement compile and semantic model probes.
17. Implement atomic active-model/manifest/stage transitions.

### Phase D — integration and challenge

18. Integrate Q1 and `q1-sibling.csv` provenance.
19. Implement q5f source and sink oracles.
20. Implement selective invalidation and rerun from S1a.
21. Run the complete end-to-end test pack on the small fixture DB.
22. Run a bounded pilot on the target 110M-LoC database.

---

## 20. Acceptance criteria

The design is implemented only when all conditions below pass.

### Functional

- S1a contains seed and known sibling canaries.
- S1b classifies every S1a candidate exactly once.
- direct input and one-reference alias are kept.
- reply/known-other Parcel calls are dropped.
- unsupported aliases are unknown.
- `Write%` calls are not accepted as read-family sources.
- sinks distinguish kept-source, unknown-source, and no-source contexts.

### Model integrity

- generated model matches exactly S1b keep candidates;
- no API-global re-expansion occurs;
- no circular imports exist;
- a materialization failure leaves the active none stub;
- Q1 refuses stale or mismatched manifests.

### Auditability

- every S1a candidate is visible;
- every S1b row has decision and reason;
- every Q1 sibling has candidate-key provenance;
- API-level mixed decisions are visible;
- scope and challenge scope are explicit and hashed;
- q5f distinguishes scope and shape misses.

### Performance

- S1a and S1b stay inside the profile stage budget on the target DB;
- no global data flow is invoked in S1;
- no unbounded repository scan is introduced by q5f;
- timeout behavior produces seed-only degradation with explicit limitations.

### Regression

- query expected files contain positive rows;
- spec/API smoke compiles without deprecated data-flow APIs;
- fixture end-to-end run is deterministic across CSV row-order changes;
- existing profiles and stage artifacts using `compile_failed` continue to validate unchanged;
- enabled profiles fail preflight on unverified relative-path formatting or helper compilation;
- existing profiles without sibling discovery continue to validate and run unchanged.

---

## 21. Resolved decisions

1. **Classification unit:** callsite, not API.
2. **Generated model:** exact S1b keep callsites.
3. **API identity:** audit/grouping/canary only; never used to globally expand Q1.
4. **Receiver semantics:** three-state; direct and one-reference alias supported in v1.
5. **Scope:** explicit profile include/exclude patterns, repo-relative, no leading slash.
6. **q5f:** challenge `Scope ∩ Shape`, distinguish scope miss and shape miss.
7. **Failure fallback:** active none stub; diagnostic prior models are never active.
8. **Identity:** total-string non-template schema fixed in this spec; no null assumptions.
   Ordered Function template arguments and macro-expansion identity are explicitly unsupported in v1.
9. **Canaries:** selectors use only emitted artifact columns; expected decision/reason are assertions.
10. **Seed interface:** each profile exposes canonical `isSeedSourceCall`/`isSeedSinkCall` aliases.
11. **State model:** `blocked` is a status; `query_complete` precedes materialization;
    `compile_failed` is retained for backward compatibility.
12. **Path contract:** raw `getRelativePath()` formatting is a mandatory P0 runtime assertion.
13. **Open questions:** none for v1. Additional alias forms, template identity, macro-aware callsite
    disambiguation, and full IPC override-chain proof are explicitly deferred to v1.1.

---

## 22. Future work

- bounded `localExprFlow` support for pointer and copy receiver aliases;
- deterministic Function template-instantiation identity after verified library support/probes;
- macro-expansion-aware callsite disambiguation for identical extracted source locations;
- full override-chain proof to `IRemoteStub`/`IRemoteBroker`;
- declarative reusable shape libraries after at least three profiles establish stable primitives;
- call-graph-neighborhood sibling discovery;
- cross-pattern semantic shape reuse;
- automated profile authoring assistance from accepted q5f reviews.
