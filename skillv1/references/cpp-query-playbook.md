# C/C++ query playbook

## Q2 flow decision tree (MUST follow this order)

```
1. DataFlow::localFlow(src, sink)
   - Value-preserving: assignments, field accesses, casts that preserve value
   - Faster and more precise than localTaint
   - Use for most bug patterns (IPC key → cache operation, length → copy, etc.)
   ↓ misses known positive

2. TaintTracking::localTaint(src, sink)
   - Adds non-value-preserving steps (arithmetic, string conversion)
   - Only upgrade when localFlow misses a confirmed positive
   - More expensive; may time out on large DBs (>10M LoC)
   ↓ times out

3. Variable-access tracing (DEGRADED)
   - Check if same Variable appears as source arg and sink arg
   - Misses: struct fields (target.id), cast wrapping (static_cast), multi-hop
   - Record as status=degraded with fallback_reason and limitations
```

## API reference: use smoke queries, not text

All API examples are in `references/codeql-compat/2.26.1-cpp-all-12.0.0/` as compile-verified `.ql` files. Copy and modify these instead of writing from memory. Each file is checked with `codeql query compile --check-only`.

## Recommended order

1. Record `codeql version`, resolved packs, database language, source revision, and extraction mode.
2. Inspect exact AST and resolved targets around the seed.
3. Build a syntax-only Q0/Q1 query.
4. Add `DataFlow::localFlow` first; upgrade to `TaintTracking::localTaint` only if localFlow misses.
5. Model guards with `IRGuards` and control-flow dominance.
6. Relate equivalent expressions with value numbering when syntax equality is insufficient.
7. Add global flow and project-specific models last (Q4b only).

## API conventions (cpp-all 12.0.0)

- Call resolution: `FunctionCall.getTarget().getName()` — `FunctionCall` is preferred over `Call` for resolved targets
- Node creation: `DataFlow::exprNode(expr)` — do NOT cast `Expr` to `DataFlow::Node`
- Node to Expr: `node.asExpr()` — reverse conversion
- Local flow: `DataFlow::localFlow(DataFlow::Node, DataFlow::Node)` or `DataFlow::localExprFlow(Expr, Expr)`
- Local taint: `TaintTracking::localTaint(DataFlow::Node, DataFlow::Node)` or `TaintTracking::localExprTaint(Expr, Expr)`
- Global path: `DataFlow::ConfigSig` + `DataFlow::Global<Config>` + `import Flow::PathGraph` + `flowPath`
- Guards: `import semmle.code.cpp.controlflow.IRGuards` — `GuardCondition` class
- Legacy `semmle.code.cpp.dataflow.*` (non-`.new`) is deprecated; warnings pollute `.expected`

## Performance anti-patterns

| Anti-pattern | Fix |
|-------------|-----|
| `where A and B or C` (or precedence) | Use `in [...]` list syntax |
| `getUnderlyingType().getName() = "uint64_t"` | Returns "unsigned long long"; use function name or parameter position |
| `Expr.(DataFlow::Node)` cast | Use `DataFlow::exprNode(expr)` |
| Function-level guard exclusion in switch-case | Use case-block scope; line-proximity is hint only |
| `@kind path-problem` without `import PathGraph` | MUST import `Flow::PathGraph` |
| Broad regex matching many functions | Use exact names or `in [...]` list |
| Unscoped dataflow on large DB | Scope to `getBaseName() in [...]` first |

## Compile in layers

Use this debugging ladder instead of writing a large query at once:

1. Select the exact seed AST node.
2. Select all candidate sources/controllers.
3. Select all candidate sinks independently.
4. Add local flow and confirm the seed path.
5. Add one guard idiom.
6. Add project-specific flow steps or global flow.
7. Convert to `@kind path-problem` only after ordinary results are stable.

Before joining flow, keep two diagnostic queries:

```text
source inventory -> every intended source plus resolution evidence
sink inventory   -> every intended sink plus use-shape evidence
```

This distinguishes missing extraction or call resolution from missing flow.

If a flow query returns nothing, inspect source and sink sets separately. Use partial flow to find where propagation stops; do not immediately add unconstrained flow steps.

## Useful exploratory questions

- What CodeQL class represents the seed sink: `FunctionCall`, `ArrayExpr`, overloaded `operator[]`, pointer dereference, or API argument?
- Does `getTarget()` resolve the relevant call?
- Is the source a return value, receiver, input argument, or out parameter?
- Is the controller a field, call return, `size()`, parameter, or derived arithmetic expression?
- Is propagation local to one function?
- Which CFG block contains the sink?
- Which condition truly proves the lower or upper bound?
- Are the checked container and accessed container the same semantic value?

## Query evolution

### Q0: exact seed

Use exact location-independent semantic anchors when possible: qualified function, enclosing type, relevant field, and sink kind. A file regex is acceptable only as a temporary coverage check.

### Q1: dangerous structure

Examples:

```text
A.size() controls i; B[i] is evaluated; A and B differ
derived count controls i; C[i] is evaluated
pointer comes from A; length comes from B or an independent count
deserialized count controls resize, allocation, copy, or loop bound
```

Return multiple evidence columns during exploration rather than only the sink.

Describe same-function results as co-occurrence. They are useful for Q1 recall but do not prove that the source controls the sink.

### Q2: local flow

Use value-preserving flow for assignments and expressions. Use taint when arithmetic transformations should remain relevant. Avoid global taint until a local query recalls the seed and produces understandable evidence.

Prefer the library to manual patterns such as “one `AssignExpr` from the source and one `VariableAccess` at the sink.” Such patterns miss declaration initializers, aliases, and multiple hops.

### Q3: guards

A safety predicate should encode all of:

```text
guard controls sink
checked bound corresponds to final index/length
checked object corresponds to accessed object
comparison direction and off-by-one relation are valid
no relevant mutation invalidates the proof
```

Treat `empty()`, `size()`, `min`, early return, assertion, and helper validators as separate idioms learned from actual results.

For multi-container invariants, validate the complete relation. A check on `A.size()` does not prove `B[i]` safe, and individual upper bounds do not prove a product or sum fits `C`.

### Q3 guard analysis (updated: IRGuards primary)

#### Primary method: GuardCondition.controls()

```ql
import semmle.code.cpp.controlflow.IRGuards

// Find GuardConditions that control the sink's basic block
from GuardCondition gc, BasicBlock sinkBlock, boolean testIsTrue
where gc.controls(sinkBlock, testIsTrue)
select gc, sinkBlock, testIsTrue
```

`GuardCondition.controls(BasicBlock controlled, boolean testIsTrue)` holds if
all paths to `controlled` go via the `testIsTrue` edge. This proves the sink
is only reachable when the guard evaluates to a specific value.

#### Supplementary: Dominance

```ql
import semmle.code.cpp.controlflow.Dominance

// Prove all paths to sink go through guard
strictlyDominates(guardBlock, sinkBlock)
```

#### When IRGuards is unavailable

Fall back to:
1. AST sameCaseBlock (case_scope_diag.qll) — diagnostic, not proof
2. Line-proximity — heuristic only, classification max=static_candidate

### Q4: global path

Define narrow sources and sinks first. Add flow summaries for project wrappers and barriers for successful validation or fail-closed returns. Produce a path query when reviewers need reachability evidence.

## Running an exploratory query

```bash
codeql version
codeql resolve qlpacks

codeql query run \
  --database="$DB" \
  --output="$OUT/query.bqrs" \
  path/to/Query.ql

codeql bqrs decode \
  "$OUT/query.bqrs" \
  --format=csv \
  --output="$OUT/query.csv"
```

Record the CLI and query-pack versions with the output.

For a stable test pack:

```bash
codeql pack install path/to/test-pack
codeql test run --learn path/to/test-or-directory
# Inspect the generated .expected file.
codeql test run path/to/test-or-directory
```

Keep query tests in a dedicated test pack with `extractor: cpp`. Include a negative case where an unrelated source and sink merely occur in the same function.

When queries and tests are sibling packs in a generated hunt workspace, run from the workspace root with `--search-path=.` so the test pack can resolve the source query pack.

For interpreted SARIF, add valid query metadata and run the query or suite with `codeql database analyze`. Do not require production metadata during rapid Q0/Q1 development when `query run` is sufficient.

## Triage discipline

Do not add a filter from a single false positive unless it expresses a reusable safety proof or explicit scope boundary. Keep test, third-party, and generated findings as labels during exploration; exclude them only in the CI-oriented query when policy requires it.

Use a stable result identity based on repository revision, normalized file path, start line, sink kind, and root invariant. This makes result deltas auditable when message text or selected columns change.

## Existing-query failure patterns

- A dereference class is declared but never used by the final query.
- A read and write API are grouped as the same untrusted source role.
- A query description claims flow while the code checks only co-occurrence or one assignment.
- File and line anchors survive into generalized queries.
- A template-definition cast is mistaken for a list of proven concrete instantiations.
- An absent class field is treated as proof even though the type definition was not extracted.
- A dependency lock is empty despite a declared `cpp-all` dependency.
- A `*reinterpret_cast<T*>(x)` sink is matched only via `PointerDereferenceExpr.getOperand() = cast`, which holds in AST-preserving extractions (build-mode=none) but fails on real compiled builds where the cast is elided and the deref operand is the cast's inner operand. Make the deref relation robust: also accept `deref.getOperand() = cast.getExpr()` co-located by start line.
- A test `.expected` contains only deprecation-warning lines and the test still passes green, hiding a query that returns zero results. Prevent this by using the non-deprecated `.new.*` local API (no warnings) and by committing a canonical `.expected` with the expected positive rows so a zero-result regression fails the contract instead of matching an empty/warnings-only learned file.

Read `query-review-checklist.md` before accepting or repairing any of these patterns.
