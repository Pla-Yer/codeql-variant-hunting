/**
 * Q0 diagnostic: independently enumerate configured source calls.
 * A zero result diagnoses extraction, naming, or call-resolution coverage;
 * it says nothing about whether source-to-sink flow exists.
 */
import cpp
import VariantModel

from FunctionCall source, Function enclosing
where
  isRawReadFunction(source.getTarget()) and
  source.getEnclosingFunction() = enclosing
select source,
  source.getTarget().getName(),
  enclosing.getName(),
  source.getLocation().getFile().getRelativePath(),
  source.getLocation().getStartLine(),
  "source-inventory"
