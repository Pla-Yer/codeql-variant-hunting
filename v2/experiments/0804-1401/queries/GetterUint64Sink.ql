/**
 * @name Getter sinks with uint64 key on singleton cache/resource classes
 * @description Finds calls to getter methods (get/has/find/lookup) that take a uint64_t/NodeId
 *              first parameter, on classes with an Instance() singleton — read-path variants.
 * @kind problem
 * @id cpp/getter-uint64-sink
 * @problem.severity info
 */

import cpp

from FunctionCall fc, Function g, Parameter p
where
  fc.getTarget() = g and
  g.getName().regexpMatch("(?i).*(get|has|find|lookup).*") and
  p = g.getParameter(0) and
  p.getType().getName().regexpMatch("(uint64_t|uint64|NodeId|ScreenId|FrameRateLinkerId|listenerId|uniqueId|id)") and
  g.getDeclaringType().hasName(".*Cache.*|.*Manager.*|.*Callback.*|.*Registry.*|.*Pool.*|.*Store.*|.*Table.*|.*Service.*")
select fc, "Getter sink " + g.getName() + " on " + g.getDeclaringType().getName() + " takes uint64 key"
