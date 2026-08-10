// patterns/ipc-ownership-guard/tests/s1-sibling/s1a-inventory-test.ql
import cpp
import SiblingShapes
import SiblingIdentity

from FunctionCall fc, string shapeId, string candidateRole
where
  fc.getLocation().getFile().getBaseName() = "test.cpp" and
  isSiblingShapeCandidate(fc, shapeId, candidateRole)
select fc.getTarget().getName(), candidateRole, shapeId
