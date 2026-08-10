/**
 * Smoke query: typedef type-name resolution diagnostic.
 *
 * Verifies that getUnderlyingType().getName() does NOT return typedef
 * names like "uint64_t" — it returns the canonical type name after
 * typedef resolution (e.g. "unsigned long long" on Linux ARM).
 *
 * This means: do NOT use type-name matching for typedef'd types.
 * Use function-name matching or parameter position instead.
 *
 * Verified: codeql query compile --check-only PASSED on cpp-all 12.0.0
 * Stage: Q0 (seed recall diagnostic), Q1 (source inventory)
 *
 * To get the typedef name, try: getType().(TypedefType).getDeclaration().getName()
 * (may not work in all extraction modes).
 */
import cpp

from Function f, string typeName
where
  f.getParameter(0).getType().getUnderlyingType().getName() = typeName and
  f.getName() = "ReleaseDrawingImageCache"
select f, "param0 underlying type = " + typeName
