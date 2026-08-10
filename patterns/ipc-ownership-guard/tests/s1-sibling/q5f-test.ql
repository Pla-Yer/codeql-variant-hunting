// patterns/ipc-ownership-guard/tests/s1-sibling/q5f-test.ql
//
// Test for the q5f independent name-family oracle. The two oracle predicates
// (isIndependentMessageParcelReadFamily, dispositionForSourceOracle) are
// defined HERE locally because (a) CodeQL cannot import a `.ql` (only `.qll`)
// and (b) the Task-18 commit rule restricts the diff to the two `.ql` files,
// so moving them into SiblingShapes.qll is out of scope for this task. The
// definitions below are byte-identical to the production q5f-sibling-coverage.ql
// so this test exercises the same oracle logic on the test.cpp fixture.
import cpp
import SiblingShapes

// Add a ReadRaw (return-value shape) to test.cpp fixture so q5f flags shape_review_required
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

from FunctionCall fc, string mk, string disp
where
  fc.getLocation().getFile().getBaseName() = "test.cpp" and
  isIndependentMessageParcelReadFamily(fc) and
  not isSiblingShapeCandidate(fc, _, "source") and
  (if not isSiblingDiscoveryScope(fc) then mk = "scope_miss" else mk = "shape_miss") and
  dispositionForSourceOracle(fc, mk, disp)
select fc.getTarget().getName(), mk, disp
