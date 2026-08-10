/**
 * @name Dataflow library warm-up
 * @description Triggers the CodeQL C++ dataflow library foundation (CFG, SSA, points-to, call graph, DataFlowImplCommon::Cached, base Element/Expr relations) so it lands in the shared on-disk cache. Run ONCE in the background at task start (scripts/warm_db.sh); subsequent dataflow/localExprFlow queries on the same DB hit cache (~20s) instead of cold setup (~5.7min build / ~11min no-build). Seed-agnostic — does not depend on the hunt's source/sink.
 * @id cpp/dataflow-warmup
 */

import cpp
import semmle.code.cpp.dataflow.DataFlow

// `exists` short-circuits at the first local-flow edge, but the dataflow
// FOUNDATION (the expensive global prerequisite relations) is computed in full
// before any edge is evaluated. So this query's cost ≈ the foundation setup,
// and it caches exactly what later Step-1 dataflow queries reuse.
from int warm
where
  warm = 1 and
  exists(Expr source, Expr sink | DataFlow::localExprFlow(source, sink))
select warm
