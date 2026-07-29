import cpp
from SwitchStmt ss, SwitchCase sc, Stmt s
where
  ss.getEnclosingFunction().getName() = "f" and
  sc = ss.getASwitchCase() and
  s = sc.getAChild+()
select sc.toString(), s.toString(), s.getLocation().getStartLine()
