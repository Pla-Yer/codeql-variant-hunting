// patterns/ipc-ownership-guard/s1a-sibling-shape-inventory.ql
/**
 * S1a — pure shape inventory. No IPC-entry/receiver/family classification.
 * @kind table
 * @id oh/g2d/s1a-sibling-shape-inventory
 */
import cpp
import VariantModel
import SiblingShapes
import SiblingIdentity

string sinkTypeMatchReason(FunctionCall fc, string candidateRole) {
  candidateRole in ["source", "sink"] and
  if candidateRole = "sink" then result = typeMatchReason(fc) else result = "n/a"
}

from FunctionCall fc, string shapeId, string candidateRole
where
  isSiblingDiscoveryScope(fc) and
  isSiblingShapeCandidate(fc, shapeId, candidateRole)
select
  callsiteRelativeFile(fc),
  fc.getLocation().getStartLine(),
  fc.getLocation().getStartColumn(),
  fc.getLocation().getEndLine(),
  fc.getLocation().getEndColumn(),
  candidateRole,
  shapeId,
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
  sinkTypeMatchReason(fc, candidateRole)
