// patterns/ipc-ownership-guard/tests/s1-sibling/shapes-test.ql
import cpp
import SiblingShapes

from FunctionCall fc, string shapeId, string role
where isSiblingShapeCandidate(fc, shapeId, role)
select fc.getTarget().getName(), shapeId, role
