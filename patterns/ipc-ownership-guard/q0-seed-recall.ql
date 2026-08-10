/**
 * Q0 — Seed recall. Verify the seed ReadUint64 + sink are in the DB.
 * @kind table
 * @id oh/g2d/q0-seed-recall
 */
import cpp
import VariantModel

from FunctionCall readCall, FunctionCall sinkCall, Function enclosing
where
  isSeedReadCall(readCall) and
  isCacheOperationCall(sinkCall) and
  readCall.getEnclosingFunction() = enclosing and
  sinkCall.getEnclosingFunction() = enclosing
select
  enclosing.getName(),
  enclosing.getLocation().getFile().getRelativePath(),
  readCall.getLocation().getStartLine(),
  readCall.getTarget().getName(),
  sinkCall.getLocation().getStartLine(),
  sinkCall.getTarget().getName(),
  "seed-recall"
