/**
 * Q5b — Unknown buffer readers.
 *
 * Finds functions that return pointers to untrusted data (buffer
 * readers) not in the source list. These may be unrecognized sources.
 *
 * @kind table
 * @id rbd/q5b-unknown-buffer-readers
 */
import cpp
import VariantModel

from Function f, FunctionCall fc
where
  f.getType().getName().matches("%*%") and
  fc.getTarget() = f and
  not isRawReadFunction(f) and
  // Called in functions that also have reinterpret_cast dereferences
  exists(ReinterpretCast c |
    c.getEnclosingFunction() = fc.getEnclosingFunction())
select
  f.getName(),
  f.getType().getName(),
  fc.getLocation().getFile().getBaseName(),
  fc.getLocation().getStartLine(),
  "UNKNOWN-READER: " + f.getName() + " returns pointer, not in source list"
