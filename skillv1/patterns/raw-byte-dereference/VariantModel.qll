import cpp

/**
 * Case-specific Q0 anchor. Replace placeholder strings with your seed's
 * actual file path and line numbers. The placeholders are valid QL that
 * compile but match nothing — safe for template distribution.
 */
predicate isSeedCast(ReinterpretCast cast) {
  cast.getLocation().getFile().getRelativePath() = "__SEED_FILE__" and
  cast.getLocation().getStartLine() in [-1]
}

/** A raw-byte read whose return value is the source for this query family.
 *  Replace the name list with your seed's source function names. */
predicate isRawReadFunction(Function function) {
  function.getName() in ["__SOURCE_FUNCTION__"]
}

/** A function call matching the source pattern (e.g. ReadUint64 from Parcel).
 *  Edit the name to match your seed's source API. */
predicate isReadUint64Call(FunctionCall fc) {
  fc.getTarget().getName() = "ReadUint64"
}

/** A function call matching the sink pattern (e.g. cache release/lookup).
 *  Edit the name list to match your seed's sink operation API. */
predicate isCacheOperationCall(FunctionCall fc) {
  fc.getTarget().getName() in [
    "ReleaseDrawingImageCache", "GetDrawingImageCache",
    "ReleasePixelMapCache", "GetPixelMapCache",
    "ClearUifirstCache", "ReleaseCanvasDrawingNodeSurface"
  ]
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
