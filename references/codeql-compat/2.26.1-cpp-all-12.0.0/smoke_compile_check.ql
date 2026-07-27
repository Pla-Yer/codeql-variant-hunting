/**
 * Smoke query: minimal compile-check target.
 *
 * The simplest possible query. Use this to verify that
 * `codeql query compile --check-only` works and the qlpack
 * dependencies resolve correctly.
 *
 * Verified: codeql query compile --check-only PASSED on cpp-all 12.0.0
 */
import cpp

from Function f
select f, f.getName()
