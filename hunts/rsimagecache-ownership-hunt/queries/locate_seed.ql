import cpp

from FunctionCall src, FunctionCall snk, Function enc
where
  src.getTarget().getName() = "ReadUint64" and
  snk.getTarget().getName() = "ClearUifirstCache" and
  src.getEnclosingFunction() = enc and snk.getEnclosingFunction() = enc and
  src.getLocation().getFile().getBaseName() = "rs_client_to_render_connection_stub.cpp" and
  src.getLocation().getStartLine() < snk.getLocation().getStartLine() and
  snk.getLocation().getStartLine() - src.getLocation().getStartLine() <= 15
select src.getLocation().getStartLine(), snk.getTarget().getName(), "seed"
