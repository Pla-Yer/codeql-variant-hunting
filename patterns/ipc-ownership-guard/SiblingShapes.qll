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

// SINK shape: uint64-width key, no calling-Pid param. type_match_reason avoids
// conflating typedef-name with resolved name (getUnderlyingType resolves typedefs).
predicate hasUint64KeyWithoutCallingPidParam(FunctionCall fc) {
  exists(Parameter p | p = fc.getTarget().getParameter(0)) and
  not exists(Parameter q |
    q = fc.getTarget().getParameter(_) and
    q.getName().matches("%alling%id%")
  ) and (
    fc.getTarget().getParameter(0).getType().getName() = "uint64_t" or
    (
      fc.getTarget().getParameter(0).getType().getUnderlyingType() instanceof IntegralType and
      fc.getTarget().getParameter(0).getType().getUnderlyingType().(IntegralType).isUnsigned() and
      fc.getTarget().getParameter(0).getType().getUnderlyingType().getSize() = 8
    )
  )
}

string typeMatchReason(FunctionCall fc) {
  if fc.getTarget().getParameter(0).getType().getName() = "uint64_t"
  then result = "declared:uint64_t"
  else if fc.getTarget().getParameter(0).getType().getUnderlyingType() instanceof IntegralType
  then result = "semantic:unsigned-integral-size-8"
  else result = "none"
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

predicate isParcelReadFamilyTarget(FunctionCall fc) {
  fc.getTarget().hasDeclaringType() and
  fc.getTarget().getDeclaringType().hasQualifiedName("OHOS", "MessageParcel") and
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
// (NOT Variable.getAnAssignedValue() — that includes later assignments)
// BLOCKED — compile error (verbatim), surfaced per P0-5 lesson:
//   ERROR: could not resolve type VariableDeclaration (SiblingShapes.qll:86,46-65)
// `VariableDeclaration` is not a resolvable type in codeql/cpp-all 2.26.1.
// Original intended body preserved (commented) for controller resolution.
// TODO(controller): determine correct CodeQL CPP type for a local variable's
//   declaration+initializer (candidate: `Variable.getInitializer()` directly,
//   since `Variable` may itself carry the initializer in the CPP lib — NOT
//   verified here). Do NOT silently swap the API; this is flagged BLOCKED.
/*
predicate isOneLayerReferenceAliasOfInputParcel(FunctionCall fc) {
  exists(Variable dataParam, Variable alias, VariableDeclaration decl |
    dataParam = fc.getEnclosingFunction().getParameter(1) and
    decl.getVariable() = alias and
    decl.getInitializer().(VariableAccess).getTarget() = dataParam and
    fc.getQualifier().(VariableAccess).getTarget() = alias
  )
}
*/
predicate isOneLayerReferenceAliasOfInputParcel(FunctionCall fc) { none() }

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
