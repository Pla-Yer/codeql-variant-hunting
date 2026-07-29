import cpp
import semmle.code.cpp.dataflow.new.DataFlow

/**
 * Case-specific Q0 anchor. Replace placeholder strings with your seed's
 * actual file path and line numbers. The placeholders are valid QL that
 * compile but match nothing — safe for template distribution.
 */
predicate isSeedCast(ReinterpretCast cast) {
  cast.getLocation().getFile().getRelativePath() = "__SEED_FILE__" and
  cast.getLocation().getStartLine() in [-1]
}

/** A raw-byte read whose RETURN VALUE is the source for this query family.
 *  Replace the name list with your seed's source function names.
 *
 *  IMPORTANT: the source is the call's RETURN VALUE (a pointer/buffer), NOT
 *  a reference-write. So the source DataFlow node uses `asExpr()` /
 *  `DataFlow::exprNode(fc)` (see isRawReadOutput below) — NOT
 *  `asDefiningArgument()`, which is for reference-output APIs like
 *  ReadUint64(uint64_t&). Confusing the two yields zero results: asExpr on a
 *  reference-write tracks the pre-call input value; asDefiningArgument on a
 *  return-value call has no result. See references/codeql-compat/.../
 *  smoke_as_defining_argument.ql for the distinction. */
predicate isRawReadFunction(Function function) {
  function.getName() in ["__SOURCE_FUNCTION__"]
}

/** A DataFlow::Node representing the RETURN VALUE of a raw-byte read call.
 *  This is the correct source node for raw-byte-dereference: the call's
 *  return value, obtained via `DataFlow::exprNode(fc)` (= `asExpr()`). Do NOT
 *  use `asDefiningArgument` here — the raw-byte source is not a reference
 *  write. (Recipe §5: raw-byte source uses asExpr, ipc source uses
 *  asDefiningArgument — different source semantics per pattern.) */
predicate isRawReadOutput(DataFlow::Node n) {
  exists(FunctionCall fc |
    isRawReadFunction(fc.getTarget()) and
    n = DataFlow::exprNode(fc)
  )
}

/**
 * The concrete sink shape used by this template:
 *
 *   *reinterpret_cast<T *>(rawBytes)
 *
 * Robust across extraction modes. In AST-preserving extractions
 * (e.g. build-mode=none) the cast IS the deref's operand. In real
 * compiled builds (e.g. g++) the cast is often elided/decoupled and the
 * deref's operand is the cast's own inner operand; co-locate by start
 * line to avoid pairing an unrelated cast with an unrelated deref.
 */
predicate isDereferencedReinterpretCast(
  ReinterpretCast cast, PointerDereferenceExpr dereference
) {
  dereference.getOperand() = cast
  or
  (
    dereference.getOperand() = cast.getExpr() and
    dereference.getLocation().getStartLine() = cast.getLocation().getStartLine()
  )
}
