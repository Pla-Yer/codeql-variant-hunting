// references/sibling-discovery/smoke_spec_apis.ql
// Exercises every CodeQL API call used by the spec. Compile-gate + positive-row gate.
import cpp
import SiblingIdentity

from FunctionCall fc
where
  exists(fc.getLocation().getFile().getRelativePath()) and
  fc.getLocation().getStartLine() > 0 and
  fc.getLocation().getStartColumn() > 0 and
  fc.getLocation().getEndLine() > 0 and
  fc.getLocation().getEndColumn() > 0 and
  fc.getTarget().getNumberOfParameters() >= 0 and
  fc.getQualifier().toString() = fc.getQualifier().toString() and
  (fc.getEnclosingFunction().isOverride() or not fc.getEnclosingFunction().isOverride()) and
  // Added (brief omitted): direct exercise of remaining spec APIs.
  (fc.getTarget().getNumberOfParameters() > 0 implies
     fc.getTarget().getParameter(0).getType().toString() = fc.getTarget().getParameter(0).getType().toString()) and
  (exists(fc.getTarget().getNamespace()) or not exists(fc.getTarget().getNamespace())) and
  (fc.getTarget().hasDeclaringType() implies
     fc.getTarget().getDeclaringType().getQualifiedName() = fc.getTarget().getDeclaringType().getQualifiedName()) and
  (fc.getTarget() instanceof MemberFunction implies
     fc.getTarget().(MemberFunction).getTypeOfThis().toString() = fc.getTarget().(MemberFunction).getTypeOfThis().toString()) and
  (fc.getTarget() instanceof MemberFunction implies
     (fc.getTarget().(MemberFunction).isLValueRefQualified() or not fc.getTarget().(MemberFunction).isLValueRefQualified())) and
  (fc.getTarget() instanceof MemberFunction implies
     (fc.getTarget().(MemberFunction).isRValueRefQualified() or not fc.getTarget().(MemberFunction).isRValueRefQualified()))
select
  callsiteRelativeFile(fc),
  fc.getLocation().getStartLine(),
  fc.getTarget().getName(),
  fc.getTarget().getQualifiedName(),
  declarationKind(fc.getTarget()),
  namespaceQualifiedName(fc.getTarget()),
  declaringTypeQualifiedName(fc.getTarget()),
  orderedParameterTypes(fc.getTarget()),
  memberThisType(fc.getTarget()),
  refQualifier(fc.getTarget())
