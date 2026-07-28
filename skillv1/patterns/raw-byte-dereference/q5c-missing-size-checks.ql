/**
 * Q5c — Missing size checks before dereference.
 *
 * Finds reinterpret_cast dereferences where the cast type size is
 * not checked against the buffer size before dereference. This is
 * the raw-byte-dereference equivalent of guard asymmetry.
 *
 * @kind table
 * @id rbd/q5c-missing-size-checks
 */
import cpp
import VariantModel

from ReinterpretCast cast, PointerDereferenceExpr deref, Function enclosing
where
  isDereferencedReinterpretCast(cast, deref) and
  cast.getEnclosingFunction() = enclosing and
  // Check if there's a size/length guard in the same function
  not exists(FunctionCall fc |
    fc.getEnclosingFunction() = enclosing and
    fc.getTarget().getName().matches("%size%") and
    fc.getLocation().getStartLine() < cast.getLocation().getStartLine() and
    cast.getLocation().getStartLine() - fc.getLocation().getStartLine() <= 20
  )
select
  cast.getLocation().getFile().getBaseName(),
  cast.getLocation().getStartLine(),
  cast.getType().toString(),
  "NO-SIZE-CHECK: reinterpret_cast dereference without preceding size() call"
