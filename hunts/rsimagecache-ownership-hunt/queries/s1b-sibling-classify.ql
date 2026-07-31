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

// classifySource / classifySink are defined in SiblingShapes.qll (imported
// above) and shared with tests/s1-sibling/s1b-classify-test.ql — both the
// production query and the test call the SAME predicate definitions, so the
// test exercises the production classifier directly (I-1 drift fix). They use
// a relational disjunction (not if-then-else) to bind their string output
// parameters — CodeQL 2.26.1 does not bind string predicate parameters via
// `if cond then x = "lit"` then-branches. Decision order per §8.5: IPC-entry
// (1) → read-family (2) → receiver (3-5), preserved exactly.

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
