// patterns/ipc-ownership-guard/tests/s1-sibling/sink-type-test.ql
//
// Distinguishes the Defect-B sink cases by parameter type + typeMatchReason so
// the hit (uint64_t / NodeId=uint64) and miss (int64_t / uint32_t / NodeId=uint32
// / callingPid) cases are individually verifiable. The s1a-inventory/s1b-classify
// tests select only the API name (deduped), so they cannot tell a NodeId-typed
// hit from a uint64_t-typed hit. This query selects the param-0 type name +
// typeMatchReason for every sink candidate in the fixture.
import cpp
import SiblingShapes
import SiblingIdentity

from FunctionCall fc, string shapeId
where
  fc.getLocation().getFile().getBaseName() = "test.cpp" and
  isSiblingShapeCandidate(fc, shapeId, "sink")
select
  fc.getTarget().getName(),
  fc.getTarget().getParameter(0).getType().getName(),
  typeMatchReason(fc)
