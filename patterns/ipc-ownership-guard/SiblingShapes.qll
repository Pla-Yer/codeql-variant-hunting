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
