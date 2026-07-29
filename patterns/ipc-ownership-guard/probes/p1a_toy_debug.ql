import cpp
from FunctionCall fc
where fc.getEnclosingFunction().getName() = "f"
select fc.getLocation().getStartLine(), fc.getTarget().getName(), "call"
