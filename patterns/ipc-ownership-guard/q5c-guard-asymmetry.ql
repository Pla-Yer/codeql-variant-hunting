/**
 * Q5c — Guard asymmetry detector.
 *
 * Finds sink functions (from the sink list) that appear in multiple
 * IPC stub case blocks, where SOME have ExtractPid/IsValidCallingPid
 * guards and OTHERS don't. This asymmetry reveals missing guards.
 *
 * @kind table
 * @id oh/g2d/q5c-guard-asymmetry
 */
import cpp
import VariantModel

/** A sink call with an ownership guard in the same function, between
 *  the source and the sink (line-proximity heuristic). */
predicate hasGuardInFunction(FunctionCall source, FunctionCall sink) {
  exists(FunctionCall guard |
    isOwnershipGuard(guard) and
    guard.getEnclosingFunction() = sink.getEnclosingFunction() and
    source.getLocation().getStartLine() < guard.getLocation().getStartLine() and
    guard.getLocation().getStartLine() < sink.getLocation().getStartLine() and
    guard.getLocation().getStartLine() - source.getLocation().getStartLine() <= 15
  )
}

from FunctionCall source1, FunctionCall sink1, FunctionCall source2, FunctionCall sink2,
  Function enclosing1, Function enclosing2, File file1, File file2
where
  // First pair: source -> sink WITH guard
  isReadUint64Call(source1) and
  isCacheOperationCall(sink1) and
  source1.getEnclosingFunction() = enclosing1 and
  sink1.getEnclosingFunction() = enclosing1 and
  enclosing1.getName() = "OnRemoteRequest" and
  file1 = source1.getLocation().getFile() and
  hasGuardInFunction(source1, sink1) and
  // Second pair: source -> sink WITHOUT guard
  isReadUint64Call(source2) and
  isCacheOperationCall(sink2) and
  source2.getEnclosingFunction() = enclosing2 and
  sink2.getEnclosingFunction() = enclosing2 and
  enclosing2.getName() = "OnRemoteRequest" and
  file2 = source2.getLocation().getFile() and
  not hasGuardInFunction(source2, sink2) and
  // Same sink function in both — this is the asymmetry
  sink1.getTarget().getName() = sink2.getTarget().getName() and
  // Different files or different functions
  (file1 != file2 or enclosing1 != enclosing2)
select
  sink1.getTarget().getName(),
  file1.getBaseName(),
  sink1.getLocation().getStartLine(),
  "GUARDED",
  file2.getBaseName(),
  sink2.getLocation().getStartLine(),
  "UNGUARDED",
  "ASYMMETRY: " + sink1.getTarget().getName() + " — guarded in " + file1.getBaseName() + " but unguarded in " + file2.getBaseName()
