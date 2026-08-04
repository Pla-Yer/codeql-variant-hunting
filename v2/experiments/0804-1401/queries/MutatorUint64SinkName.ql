/**
 * @name Mutator sinks with uint64 key (name-based)
 * @description Find calls to mutator verbs (release/erase/clear/remove/discard/unregister/decrease/destroy/end/purge)
 *              whose first argument is a uint64/NodeId. Name-based query for none-build DB.
 * @kind problem
 * @id cpp/mutator-uint64-sink-name
 * @problem.severity info
 */

import cpp

from FunctionCall fc, Function g
where
  fc.getTarget() = g and
  g.getName().regexpMatch("(?i).*(release|erase|clear|remove|discard|unregister|decrease|destroy|purge).*") and
  // First argument at the call site is a uint64-typed expression or variable
  exists(fc.getArgument(0)) and
  fc.getArgument(0).getType().getSize() = 8 and
  fc.getArgument(0).getType().getUnderlyingType().getName().regexpMatch("(?i).*(uint64|long|unsigned).*")
select fc, "Mutator sink " + g.getName() + " with uint64 arg at " + fc.getLocation().getFile().getBaseName() + ":" + fc.getLocation().getStartLine().toString()
