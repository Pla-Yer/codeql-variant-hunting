// patterns/ipc-ownership-guard/tests/s1-sibling/s1b-classify-test.ql
//
// Test for the S1b classifier. classifySource/classifySink are defined in
// s1b-sibling-classify.ql (a query file, not importable as a .qll), so the
// test carries verbatim copies of the SAME predicate bodies so it can execute
// them against the test.cpp fixture. The production query is the source of
// truth; this test must be kept in lock-step if the classifier logic changes.
import cpp
import SiblingShapes
import SiblingIdentity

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

from FunctionCall fc, string role, string decision, string reason
where
  fc.getLocation().getFile().getBaseName() = "test.cpp" and
  fc.getEnclosingFunction().getName() = "OnRemoteRequest" and
  isSiblingShapeCandidate(fc, _, role) and
  (
    (role = "source" and classifySource(fc, decision, reason, _)) or
    (role = "sink" and classifySink(fc, decision, reason, _))
  )
select fc.getTarget().getName(), role, decision, reason
