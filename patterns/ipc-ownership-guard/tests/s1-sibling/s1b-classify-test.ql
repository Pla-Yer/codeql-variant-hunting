// patterns/ipc-ownership-guard/tests/s1-sibling/s1b-classify-test.ql
//
// Test for the S1b classifier. classifySource/classifySink are defined in
// SiblingShapes.qll and imported here — the SAME predicate definitions the
// production s1b-sibling-classify.ql imports, so this test exercises the
// production classifier directly (no duplicated copy, no drift — I-1 fix).
import cpp
import SiblingShapes
import SiblingIdentity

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
