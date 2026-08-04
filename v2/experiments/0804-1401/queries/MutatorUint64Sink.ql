/**
 * @name Mutator sinks with uint64 key on singleton cache/resource classes
 * @description Finds calls to mutator methods (release/erase/clear/remove/discard/unregister/decrease/destroy/end/purge)
 *              that take a uint64_t/NodeId first parameter, on classes with an Instance() singleton.
 *              These are candidate sinks for the missing-ExtractPid-guard variant pattern.
 * @kind problem
 * @id cpp/mutator-uint64-sink
 * @problem.severity info
 */

import cpp

from FunctionCall fc, Function g, Parameter p
where
  fc.getTarget() = g and
  g.getName().regexpMatch("(?i).*(release|erase|clear|remove|discard|unregister|decrease|destroy|end|purge).*") and
  p = g.getParameter(0) and
  p.getType().getName().regexpMatch("(uint64_t|uint64|NodeId|ScreenId|FrameRateLinkerId|listenerId|uniqueId|id)") and
  // Filter to functions in classes that look like cache/resource managers
  g.getDeclaringType().hasName(".*Cache.*|.*Manager.*|.*Callback.*|.*Registry.*|.*Pool.*|.*Store.*|.*Table.*|.*Service.*")
select fc, "Mutator sink " + g.getName() + " on " + g.getDeclaringType().getName() + " takes uint64 key"
