/**
 * Relation-scale profiling query.
 *
 * For each function, counts:
 * - total statements
 * - ReadUint64 calls (source count)
 * - cache operation calls (sink count)
 * - source × sink pair upper bound
 * - switch case count
 *
 * This query is pattern-aware (uses ReadUint64 + cache operation names).
 * For other patterns, replace the source/sink name lists.
 *
 * @kind table
 * @id probe/relation-scale
 */
import cpp

/** Source calls: Parcel uint64 reads. */
predicate isSourceCall(FunctionCall fc) {
  fc.getTarget().getName() = "ReadUint64"
}

/** Sink calls: cache operations keyed by uint64. */
predicate isSinkCall(FunctionCall fc) {
  fc.getTarget().getName() in [
    "ReleaseDrawingImageCache", "GetDrawingImageCache",
    "ReleasePixelMapCache", "GetPixelMapCache",
    "ClearUifirstCache",
    "RegisterTypeface", "UnRegisterTypeface", "HasTypeface",
    "AvcodecVideoGet", "AvcodecVideoStop"
  ]
}

from Function f, int stmtCount, int srcCount, int sinkCount, int pairUpper, int caseCount
where
  srcCount = count(FunctionCall fc | isSourceCall(fc) and fc.getEnclosingFunction() = f) and
  sinkCount = count(FunctionCall fc | isSinkCall(fc) and fc.getEnclosingFunction() = f) and
  stmtCount = count(Stmt s | s.getEnclosingFunction() = f) and
  caseCount = count(SwitchCase sc | sc.getEnclosingFunction() = f) and
  pairUpper = srcCount * sinkCount and
  srcCount > 0 and
  sinkCount > 0
select
  f.getLocation().getFile().getBaseName(),
  f.getName(),
  f.getLocation().getStartLine(),
  stmtCount,
  srcCount,
  sinkCount,
  pairUpper,
  caseCount
