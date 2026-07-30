// patterns/ipc-ownership-guard/s1b-sibling-classify.ql
/**
 * S1b — callsite classifier over the SAME Scope∩Shape set as S1a.
 * @kind table
 * @id oh/g2d/s1b-sibling-classify
 */
import cpp
import VariantModel
import SiblingShapes
import SiblingIdentity

// classifySource / classifySink use a relational disjunction (not if-then-else)
// to bind their string output parameters — CodeQL 2.26.1 does not bind string
// predicate parameters via `if cond then x = "lit"` then-branches (the brief's
// verbatim if-then-else form fails to compile, see report). The decision tree
// semantics are preserved exactly: each disjunct is one mutually-exclusive
// branch of the original if-then-else, and calls the SAME Task-8 APIs
// (isIpcEntryOverride, isParcelReadFamilyTarget, classifyInputParcelReceiver).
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

// Wrapper helpers for the receiver_class / receiver_reason columns. The brief's
// verbatim WHERE used `if classifyInputParcelReceiver(...) then true else (cls="n/a")`
// which CodeQL 2.26.1 rejects as a term ("expected a term but found an expression").
// These helpers call classifyInputParcelReceiver (SAME API) and fall back to "n/a"
// when fc has no receiver classification. Correctness relies on
// classifyInputParcelReceiver's branches being mutually exclusive (direct / one-ref
// / known-non-input / unsupported — disjoint by construction in SiblingShapes.qll),
// so receiverClassOf × receiverReasonOf yields exactly one paired row per fc.
predicate receiverClassOf(FunctionCall fc, string cls) {
  classifyInputParcelReceiver(fc, cls, _)
  or
  (not exists(string c, string r | classifyInputParcelReceiver(fc, c, r)) and cls = "n/a")
}

predicate receiverReasonOf(FunctionCall fc, string reason) {
  classifyInputParcelReceiver(fc, _, reason)
  or
  (not exists(string c, string r | classifyInputParcelReceiver(fc, c, r)) and reason = "n/a")
}

from FunctionCall fc, string candidateRole, string shapeId, string decision,
     string reasonCode, string reasonDetail, string receiverClass, string receiverReason
where
  isSiblingDiscoveryScope(fc) and
  isSiblingShapeCandidate(fc, shapeId, candidateRole) and
  (
    (candidateRole = "source" and classifySource(fc, decision, reasonCode, reasonDetail) and
     receiverClassOf(fc, receiverClass) and receiverReasonOf(fc, receiverReason))
    or
    (candidateRole = "sink" and classifySink(fc, decision, reasonCode, reasonDetail) and
     receiverClass = "n/a" and receiverReason = "n/a")
  )
select
  callsiteRelativeFile(fc),
  fc.getLocation().getStartLine(), fc.getLocation().getStartColumn(),
  fc.getLocation().getEndLine(), fc.getLocation().getEndColumn(),
  candidateRole, shapeId, decision, reasonCode, reasonDetail,
  receiverClass, receiverReason,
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
  declarationStartColumn(fc.getTarget())
