// patterns/ipc-ownership-guard/tests/s1-sibling/receiver-test.ql
import cpp
import SiblingShapes

from FunctionCall fc, string cls, string reason
where classifyInputParcelReceiver(fc, cls, reason)
select fc.getTarget().getName(), cls, reason, fc.getQualifier().toString()
