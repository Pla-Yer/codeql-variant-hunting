import cpp
import case_scope_diag
from FunctionCall a, FunctionCall b
where sameCaseBlock(a, b)
select a.getLocation().getStartLine(), b.getLocation().getStartLine()
