// patterns/ipc-ownership-guard/SiblingShapes.qll
import cpp
import SiblingScope

// Shared candidate predicate — s1a AND s1b both call this (I1: candidate sets equal).
predicate isSiblingShapeCandidate(FunctionCall fc, string shapeId, string candidateRole) {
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

// SOURCE shape: first param is a non-const lvalue reference.
// Verified: ReferenceType.getBaseType(); Type.isConst(); resolveTypedefs() preserves ref.
predicate hasWritableFirstLvalueReferenceParameter(FunctionCall fc) {
  exists(Parameter p |
    p = fc.getTarget().getParameter(0) and
    p.getType().resolveTypedefs() instanceof LValueReferenceType and
    not p.getType().resolveTypedefs().(LValueReferenceType).getBaseType().isConst()
  )
}

// SINK shape: uint64-width key, no calling-Pid param. Three-layer type match
// (declared name / fully-resolved unsigned integral size 8 / configured alias)
// so a typedef-named param like NodeId resolves through the FULL typedef chain
// (getUnspecifiedType) instead of a single getUnderlyingType step. The alias
// layer is size=8-guarded so a NodeId=uint32_t alias does NOT hit.
predicate isConfiguredUnsigned64Alias(Type t) {
  t.getName() = "NodeId" and t.getSize() = 8
}

// `reason` documents which layer fired (audit). Layers are mutually exclusive
// (each guarded by `not` the prior layers) so `reason` binds exactly once per
// matching parameter -- keeps typeMatchReason single-valued, avoiding duplicate
// S1a rows / I2 callsite-identity collisions.
predicate isUnsigned64KeyParameter(Parameter p, string reason) {
  ( p.getType().getName() = "uint64_t" and reason = "declared:uint64_t" )
  or
  ( not (p.getType().getName() = "uint64_t") and
    exists(IntegralType base |
      base = p.getUnspecifiedType() and
      base.isUnsigned() and base.getSize() = 8) and
    reason = "semantic:unspecified-unsigned-integral-size-8" )
  or
  ( not (p.getType().getName() = "uint64_t") and
    not (exists(IntegralType base |
      base = p.getUnspecifiedType() and
      base.isUnsigned() and base.getSize() = 8)) and
    isConfiguredUnsigned64Alias(p.getType()) and
    reason = "configured-alias:" + p.getType().getName() )
}

predicate hasUint64KeyWithoutCallingPidParam(FunctionCall fc) {
  exists(Parameter p | p = fc.getTarget().getParameter(0)) and
  not exists(Parameter q |
    q = fc.getTarget().getParameter(_) and
    q.getName().matches("%alling%id%")
  ) and
  isUnsigned64KeyParameter(fc.getTarget().getParameter(0), _)
}

string typeMatchReason(FunctionCall fc) {
  isUnsigned64KeyParameter(fc.getTarget().getParameter(0), result)
  or
  (not exists(string r | isUnsigned64KeyParameter(fc.getTarget().getParameter(0), r))
   and result = "none")
}

// ---------- IPC entry + receiver classifiers (L1, profile-specific) ----------

// [residual #1] Implements ALL 5 §8.1 IPC-entry conditions, not just name+override.
predicate isIpcEntryOverride(FunctionCall fc) {
  fc.getEnclosingFunction().getName() = "OnRemoteRequest" and
  fc.getEnclosingFunction().isOverride() and
  // parameter at configured index (1) exists, named data, MessageParcel family
  exists(fc.getEnclosingFunction().getParameter(1)) and
  fc.getEnclosingFunction().getParameter(1).getName() = "data" and
  fc.getEnclosingFunction().getParameter(1).getType().resolveTypedefs().(LValueReferenceType).getBaseType().(Class)
    .hasQualifiedName("OHOS", "MessageParcel")
}

// Configured Parcel read-family declaring types. Explicit type-family list
// (NOT inheritance, NOT name-only matching): a same-name class in a foreign
// namespace (e.g. other::Parcel) cannot match hasQualifiedName("OHOS", ...).
// Real OpenHarmony declares the Read% APIs on base OHOS::Parcel (MessageParcel
// inherits them), so the seed data.ReadUint64 resolves to OHOS::Parcel::ReadUint64
// -- MessageParcel-only matching dropped the seed (Task-21 Finding A). Auditable:
// add a base here only after confirming the real DB declares Read% APIs on it.
predicate isConfiguredParcelReadDeclaringType(Class c) {
  c.hasQualifiedName("OHOS", "Parcel") or
  c.hasQualifiedName("OHOS", "MessageParcel")
}

// NOTE: ReadPositionOnlyHelper is a profile-specific known non-source exclusion.
// Hardcoded by name; fragile by design (L1, IPC-specific). Replace with a
// structural rule if a 3rd false positive of this shape appears. (residual #4)
predicate isParcelReadFamilyTarget(FunctionCall fc) {
  exists(Class declaringType |
    declaringType = fc.getTarget().getDeclaringType() and
    isConfiguredParcelReadDeclaringType(declaringType)
  ) and
  fc.getTarget().getName().matches("Read%") and
  not fc.getTarget().getName() = "ReadPositionOnlyHelper"
}

// direct: receiver is the `data` param (index 1) of the enclosing OnRemoteRequest
predicate isDirectInputParcelReceiver(FunctionCall fc) {
  exists(Variable dataParam |
    dataParam = fc.getEnclosingFunction().getParameter(1) and
    fc.getQualifier().(VariableAccess).getTarget() = dataParam
  )
}

// one-layer ref alias: receiver is a local ref var whose DECLARATION INITIALIZER is `data`
// (NOT Variable.getAnAssignedValue() — that includes later assignments; §8.4)
// Controller-verified API: LocalVariable.getInitializer().getExpr() (cpp-all 2.26.1,
// Variable.qll:41,130 + Stmt.qll:2289). Resolves C1 (VariableDeclaration does not exist).
predicate isOneLayerReferenceAliasOfInputParcel(FunctionCall fc) {
  exists(Variable dataParam, Variable alias |
    dataParam = fc.getEnclosingFunction().getParameter(1) and
    alias.(LocalVariable).getInitializer().getExpr().(VariableAccess).getTarget() = dataParam and
    fc.getQualifier().(VariableAccess).getTarget() = alias
  )
}

// known non-input: receiver is the `reply` param (index 2) or another named Parcel
predicate isKnownNonInputParcelReceiver(FunctionCall fc) {
  exists(Variable v |
    v = fc.getEnclosingFunction().getParameter(2) and   // reply
    fc.getQualifier().(VariableAccess).getTarget() = v
  ) or
  ( fc.getQualifier().(VariableAccess).getTarget().getName() = "reply" )
}

// unsupported: receiver is a pointer, copy, call-expr, or other non-VariableAccess form
predicate isUnsupportedParcelReceiverForm(FunctionCall fc) {
  not exists(VariableAccess va | va = fc.getQualifier()) and
  exists(fc.getQualifier())
}

predicate classifyInputParcelReceiver(FunctionCall fc, string receiverClass, string reasonCode) {
  ( isDirectInputParcelReceiver(fc) and
    receiverClass = "input" and reasonCode = "RECEIVER_DIRECT_INPUT" )
  or
  ( isOneLayerReferenceAliasOfInputParcel(fc) and
    receiverClass = "input" and reasonCode = "RECEIVER_ONE_REF_ALIAS_INPUT" )
  or
  ( isKnownNonInputParcelReceiver(fc) and
    receiverClass = "known_non_input" and reasonCode = "RECEIVER_KNOWN_NON_INPUT" )
  or
  ( isUnsupportedParcelReceiverForm(fc) and
    receiverClass = "unsupported" and reasonCode = "RECEIVER_ALIAS_UNSUPPORTED" )
}

// Sink co-occurrence re-applied in Q1 (kept source in same function).
// NOTE: references isSiblingSourceCall from SiblingModel at Q1 time — but
// SiblingShapes must NOT import SiblingModel. This predicate is only used by
// s1b (classifySink) where it calls classifySource("keep"). For Q1 reuse it is
// regenerated inside SiblingModel. Keep here for s1b only.

// ---------- S1b callsite classifiers (I-1 drift fix) ----------
// classifySource / classifySink are defined HERE (in this importable .qll) so
// that BOTH s1b-sibling-classify.ql (production) AND
// tests/s1-sibling/s1b-classify-test.ql (test) import the SAME definitions —
// the test exercises the production classifier directly, eliminating the
// duplicated-copy drift risk flagged in the Task-10 review (I-1).
//
// Layering note: SiblingShapes is L1; these classifiers are L2 profile logic.
// Placing them here is a deliberate, minimal concession — this is the only .qll
// both consumers already import, and the single-definition guarantee is
// preferable to maintaining byte-identical copies (which no automated check
// could guard against drift).
//
// Relational disjunction (not if-then-else) binds the string output params —
// CodeQL 2.26.1 does not bind string predicate parameters via `if cond then
// x = "lit"` then-branches (Task-9 lesson). Each disjunct is one
// mutually-exclusive branch of the original if-then-else and calls the SAME
// Task-8 APIs defined above (isIpcEntryOverride, isParcelReadFamilyTarget,
// classifyInputParcelReceiver). Decision order per §8.5: IPC-entry (1) →
// read-family (2) → receiver (3-5), preserved exactly.

predicate classifySource(FunctionCall fc, string decision, string reasonCode, string reasonDetail) {
  isSiblingDiscoveryScope(fc) and
  isSiblingShapeCandidate(fc, "writable_first_lvalue_ref", "source") and
  (
    (not isIpcEntryOverride(fc) and
     decision = "drop" and reasonCode = "SOURCE_NOT_IPC_ENTRY" and
     reasonDetail = "enclosing fn does not satisfy the IPC entry contract")
    or
    (isIpcEntryOverride(fc) and not isParcelReadFamilyTarget(fc) and
     decision = "drop" and reasonCode = "SOURCE_TARGET_NOT_READ_FAMILY" and
     reasonDetail = "target is not a configured MessageParcel Read-family API")
    or
    (isIpcEntryOverride(fc) and isParcelReadFamilyTarget(fc) and
     classifyInputParcelReceiver(fc, "input", _) and
     decision = "keep" and reasonCode = "SOURCE_KEEP" and
     reasonDetail = "IPC entry + Read-family target + input Parcel receiver")
    or
    (isIpcEntryOverride(fc) and isParcelReadFamilyTarget(fc) and
     classifyInputParcelReceiver(fc, "known_non_input", _) and
     decision = "drop" and reasonCode = "SOURCE_RECEIVER_KNOWN_NON_INPUT" and
     reasonDetail = "receiver is a known non-input Parcel")
    or
    (isIpcEntryOverride(fc) and isParcelReadFamilyTarget(fc) and
     not classifyInputParcelReceiver(fc, "input", _) and
     not classifyInputParcelReceiver(fc, "known_non_input", _) and
     decision = "unknown" and reasonCode = "SOURCE_RECEIVER_UNSUPPORTED" and
     reasonDetail = "receiver form is outside the v1 alias model")
  )
}

predicate classifySink(FunctionCall fc, string decision, string reasonCode, string reasonDetail) {
  isSiblingDiscoveryScope(fc) and
  isSiblingShapeCandidate(fc, "uint64_key_no_calling_pid", "sink") and
  (
    (exists(FunctionCall src |
       classifySource(src, "keep", _, _) and
       src.getEnclosingFunction() = fc.getEnclosingFunction()) and
     decision = "keep" and reasonCode = "SINK_COOCCURRENCE_CANDIDATE" and
     reasonDetail = "co-occurs with a kept source candidate in the same function")
    or
    (not exists(FunctionCall src |
       classifySource(src, "keep", _, _) and
       src.getEnclosingFunction() = fc.getEnclosingFunction()) and
     exists(FunctionCall src |
       classifySource(src, "unknown", _, _) and
       src.getEnclosingFunction() = fc.getEnclosingFunction()) and
     decision = "unknown" and reasonCode = "SINK_SOURCE_CONTEXT_UNRESOLVED" and
     reasonDetail = "only unresolved source candidates in the same function")
    or
    (not exists(FunctionCall src |
       classifySource(src, "keep", _, _) and
       src.getEnclosingFunction() = fc.getEnclosingFunction()) and
     not exists(FunctionCall src |
       classifySource(src, "unknown", _, _) and
       src.getEnclosingFunction() = fc.getEnclosingFunction()) and
     decision = "drop" and reasonCode = "SINK_NO_SOURCE_COOCCURRENCE" and
     reasonDetail = "no kept or unresolved source candidate in the same function")
  )
}
