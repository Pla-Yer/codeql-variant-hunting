# Resource Budgets Policy (spec §5, §6.5)

## Query budget rules
1. compile-check FIRST — API errors must not reach DB execution
2. Data-flow queries: pass on test DB before real DB
3. On real DB: scope to files/functions first, then enable flow
4. Same query timed out → do NOT retry unchanged. Change scope or method.
5. Degraded stages: record fallback_reason + limitations
6. Before flow queries, run capability probes (§6.1)

## result_count
- Timeout/failure → `result_count: "unknown"` (NEVER 0)
- 0 conflates "no results" with "did not finish"
