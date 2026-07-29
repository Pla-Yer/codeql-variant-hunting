/** Module 1A rosen witness: effectiveGuard on positive control (skill's guard_model.qll).
 *  Positive: src ReadUint64@2125, sink HasTypeface@2132, guard@2131 (client_to_service).
 *  Expect count=1 (guard proven) — mirrors biopsy E6-3 but from the SKILL's guard_model.qll. */
import cpp
import VariantModel
import guard_model
from FunctionCall src, FunctionCall sink, GuardCondition gc
where
  isReadUint64Call(src) and src.getLocation().getStartLine() = 2125 and
  isCacheOperationCall(sink) and sink.getLocation().getStartLine() = 2132 and
  effectiveGuard(src, sink, gc)
select "effectiveGuard-witness", gc.(Expr).getLocation().getStartLine()
