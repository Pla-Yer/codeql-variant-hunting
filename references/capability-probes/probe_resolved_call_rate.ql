/**
 * Capability probe: FunctionCall.getTarget() resolution rate.
 *
 * Counts resolved vs total FunctionCall instances. A low resolution
 * rate (<0.50) means source/sink modeling by target name may miss
 * results — consider adding additional modeling.
 *
 * The percentage column uses a zero-guard so an empty DB does not
 * divide by zero (reporting 0% rather than failing the query).
 *
 * @kind table
 * @id probe/resolved-call-rate
 */
import cpp

from int total, int resolved, int pct
where
  total = count(FunctionCall fc) and
  resolved = count(FunctionCall fc | exists(fc.getTarget())) and
  if total = 0 then pct = 0 else pct = resolved * 100 / total
select
  total.toString(),
  resolved.toString(),
  pct.toString() + "%"
