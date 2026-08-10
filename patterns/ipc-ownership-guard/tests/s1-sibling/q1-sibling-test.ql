// patterns/ipc-ownership-guard/tests/s1-sibling/q1-sibling-test.ql
import cpp
import VariantModel
import SiblingModel

predicate isQ1SourceCall(FunctionCall fc) {
  isSeedSourceCall(fc) or isSiblingSourceCall(fc)
}
predicate isQ1SinkCall(FunctionCall fc) {
  isSeedSinkCall(fc) or isSiblingSinkCall(fc)
}

// Q1 sibling provenance (Task 23, spec §12.2). One row per kept sibling
// callsite, joined back to its S1b keep record via `siblingDiscoveryRecord`
// (one disjunct per keep row, materialized by generate_sibling_callsite_model.py
// from s1b.csv). Emits the q1-sibling.csv schema so the I3 validator
// (check_q1_sibling_subset_s1b_keep) can assert:
//
//   {(candidate_key, role) in results/q1-sibling.csv}
//     == {(candidate_key, role) in results/s1b.csv where decision=keep}
//
// The join with siblingDiscoveryRecord restricts output to the S1b KEEP set
// (the predicate only has disjuncts for keep rows), so a generated model that
// omits a kept callsite OR matches an unkept one surfaces as an I3 mismatch.
//
// Column order is load-bearing — the validator reads columns 0 (candidate_key)
// and 1 (candidate_role) by position, because the codeql bqrs decoder names
// columns after bound variables (camelCase) and the canonical schema uses
// snake_case; positional reads are robust to that naming split:
//   0 candidate_key, 1 candidate_role, 2 shape_id,
//   3 classifier_reason_code, 4 relative_file, 5 start_line,
//   6 start_column, 7 q1_candidate_id.
from FunctionCall fc, string candidateKey, string candidateRole,
     string shapeId, string reasonCode
where
  (isQ1SourceCall(fc) or isQ1SinkCall(fc)) and
  siblingDiscoveryRecord(fc, candidateKey, candidateRole, shapeId, reasonCode)
select candidateKey, candidateRole, shapeId, reasonCode,
  fc.getLocation().getFile().getRelativePath(),
  fc.getLocation().getStartLine(),
  fc.getLocation().getStartColumn(),
  fc.getLocation().getFile().getRelativePath() + ":" +
    fc.getLocation().getStartLine().toString() + ":" +
    fc.getLocation().getStartColumn().toString()
