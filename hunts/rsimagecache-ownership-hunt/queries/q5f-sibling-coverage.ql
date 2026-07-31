// patterns/ipc-ownership-guard/q5f-sibling-coverage.ql
/**
 * q5f — independent name-family oracle. NOT self-proving (rev5 §14).
 * @kind table
 * @id oh/g2d/q5f-sibling-coverage
 */
import cpp
import SiblingShapes

predicate isIndependentMessageParcelReadFamily(FunctionCall fc) {
  fc.getTarget().hasDeclaringType() and
  fc.getTarget().getDeclaringType().hasQualifiedName("OHOS", "MessageParcel") and
  fc.getTarget().getName().matches("Read%")
}

predicate dispositionForSourceOracle(FunctionCall fc, string missKind, string disposition) {
  (
    missKind = "scope_miss" and disposition = "scope_review_required"
  ) or
  (
    missKind = "shape_miss" and
    (
      (fc.getTarget().getParameter(0).getType().resolveTypedefs() instanceof LValueReferenceType and
       fc.getTarget().getParameter(0).getType().resolveTypedefs().(LValueReferenceType).getBaseType().isConst() and
       disposition = "valid_non_source")
      or
      (not (fc.getTarget().getParameter(0).getType().resolveTypedefs() instanceof LValueReferenceType) and
       disposition = "shape_review_required")
      or
      disposition = "false_oracle_match"
    )
  )
}

from FunctionCall fc, string missKind, string disposition
where
  isSiblingDiscoveryChallengeScope(fc) and
  isIndependentMessageParcelReadFamily(fc) and
  not (isSiblingDiscoveryScope(fc) and isSiblingShapeCandidate(fc, _, "source")) and
  (if not isSiblingDiscoveryScope(fc) then missKind = "scope_miss" else missKind = "shape_miss") and
  dispositionForSourceOracle(fc, missKind, disposition)
select
  fc.getLocation().getFile().getRelativePath(),
  fc.getLocation().getStartLine(),
  fc.getTarget().getQualifiedName(),
  missKind, disposition
