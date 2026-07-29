import cpp
import case_scope_diag
from FunctionCall a, FunctionCall b
where
  a.getTarget().getName() in ["aa", "bb", "cc"] and
  b.getTarget().getName() in ["aa", "bb", "cc"] and
  sameCaseBlock(a, b)
select a.getTarget().getName(), b.getTarget().getName()
