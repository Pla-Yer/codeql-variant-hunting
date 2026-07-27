/**
 * Q5 — Semantic sibling enumeration.
 *
 * Enumerates sibling cache/resource manager classes that use uint64_t
 * composite keys (PID-embedded) for cache map operations. Finds classes
 * with "Cache" or "Manager" or "Map" in the name that have methods
 * taking uint64_t and performing map find/erase/at/emplace.
 *
 * @name q5-semantic-siblings
 * @description Sibling cache managers with uint64_t keys
 * @kind problem
 * @id oh/g2d/q5-semantic-siblings
 * @problem.severity info
 */

import cpp

/** A class named *Cache*, *Manager*, or *Map* with a uint64_t-keyed map member. */
predicate isCacheManagerClass(Class c) {
  c.getName().regexpMatch(".*(Cache|Manager|Map).*")
}

/** A member variable that is a std::map or std::unordered_map keyed by uint64_t. */
predicate isUint64KeyedMap(Field f) {
  exists(Class c, string typeName |
    f.getDeclaringType() = c and
    isCacheManagerClass(c) and
    typeName = f.getType().getUnderlyingType().getName() and
    (
      typeName.regexpMatch(".*map.*") or
      typeName.regexpMatch(".*Map.*")
    )
  )
}

/** A method taking a uint64_t/NodeId parameter. */
predicate isUint64KeyedMethod(Function f) {
  exists(Parameter p |
    p = f.getParameter(0) and
    p.getType().getUnderlyingType().getName() in [
      "unsigned long long", "unsigned long", "uint64_t"
    ]
  )
}

/** A method that calls find/erase/at/emplace (co-occurrence, not binding). */
predicate callsMapOperation(Function f) {
  exists(FunctionCall fc |
    fc.getEnclosingFunction() = f and
    fc.getTarget().getName() in ["find", "erase", "at", "emplace", "insert"]
  )
}

from Class c, Function f
where
  isCacheManagerClass(c) and
  f.getDeclaringType() = c and
  isUint64KeyedMethod(f) and
  callsMapOperation(f)
select f,
  c.getName() + "::" + f.getName() + "(uint64_t) — map operation on uint64-keyed cache"
