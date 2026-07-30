// patterns/ipc-ownership-guard/tests/s1-sibling/q1-sibling-test.ql
import cpp
import VariantModel
import SiblingModel

predicate isQ1SourceCall(FunctionCall fc) {
  isSeedSourceCall(fc) or isSiblingSourceCall(fc)
}
predicate isQ1SinkCall(FunctionCall fc) {
  isSeedSinkCall(fc) or isSiblingSinkCall(fc)
}

from FunctionCall src, FunctionCall sink, Function enclosing
where
  isQ1SourceCall(src) and isQ1SinkCall(sink) and
  src.getEnclosingFunction() = enclosing and
  sink.getEnclosingFunction() = enclosing
select src.getTarget().getName(), sink.getTarget().getName()
