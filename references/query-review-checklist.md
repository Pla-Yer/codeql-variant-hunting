# CodeQL query review checklist

Use this checklist when a query exists already. Review its claim, executable semantics, and evidence separately.

## 1. Pack and environment

- Record `codeql version` and `codeql resolve qlpacks`.
- Require a scoped pack name such as `organization/variant-queries`.
- Resolve `codeql/cpp-all` with the installed CLI.
- Regenerate `codeql-pack.lock.yml`; reject an empty lock when `qlpack.yml` declares dependencies — UNLESS queries run inside the CodeQL CLI bundle, where the bundle search path auto-satisfies `codeql/cpp-all` (and other bundled libs) at compile/run time. In that environment a lock with `dependencies: {}` is normal and compile-check still passes; the failure mode to reject is a bare `.ql` file run OUTSIDE any qlpack, which cannot resolve `codeql/cpp-all`. [src: recipe §2, §12.8; Module 2 smoke pack — `codeql-pack.lock.yml` has `dependencies: {}` yet all smoke queries compile-check PASS]
- Do not infer API compatibility from a blog's version label.
- For local taint/flow, import `semmle.code.cpp.dataflow.new.*` (IR-based, non-deprecated). Reject the legacy `semmle.code.cpp.dataflow.*`: its deprecation warnings are captured into test `.expected` files and can let a zero-result query pass green.
- Treat a regression test's `.expected` as a result contract: it must contain the expected positive rows and no warning lines. Reject a warnings-only or empty `.expected`; require a committed canonical `.expected` so a zero-result regression fails instead of matching a learned empty file.

## 2. Query-to-claim consistency

Check every noun and verb in the query description:

| Claimed evidence | Minimum executable relation |
|---|---|
| dangerous cast | cast class and required use are constrained |
| dereferenced cast | a dereference is bound to that exact cast |
| same function | source and sink share an enclosing function |
| direct flow | sink operand is the source expression |
| local flow | `localFlow` or `localTaint` joins source and sink nodes |
| global reachability | a configured global path joins narrow source and sink models |
| missing guard | modeled safety proof does not hold at the sink |

Fail the review if a class or predicate is declared but never participates in the final relation.

## 3. Source modeling

- Separate read, write, marshal, and unmarshal roles.
- Use qualified names or declaring types when a short name is ambiguous.
- Inspect unresolved calls instead of silently treating them as non-sources.
- Model a return value, out parameter, receiver, or argument according to the real API contract.
- **Reference-output vs return-value sources use different DataFlow nodes.** For a call that writes an argument by non-const reference (e.g. `ReadUint64(uint64_t& v)`), use `n.asDefiningArgument() = fc.getArgument(i)` (tracks the WRITTEN output value). For a call returning the value (e.g. raw-byte read returning a pointer), use `DataFlow::exprNode(fc)`. Using `asExpr()` for a reference-output call joins the pre-call INPUT (stale) value — it matches the same pair on direct transmission (count is identical) but tracks the wrong value. [src: recipe §4, §12.4]
- **Switch-case scope must use `SwitchCase.getAStmt+()`.** Do NOT use `Stmt.getEnclosingStmt+()` to reach a `SwitchCase` — `getEnclosingStmt()` is a self-loop on the base `Stmt` class (only `Initializer` overrides it), and `SwitchCase` is a sibling label, not a hierarchical parent. The `getEnclosingStmt*` prescription returns 0 on ALL DBs; `getAStmt+` returns 12 (rosen) / 749 (build). [src: recipe §8, §12.1]
- Treat name similarity as a Q5 enumeration signal, not equivalent semantics.

## 4. Sink modeling

- Bind the exact dangerous use: dereference, index, copy-length argument, allocation size, or pointer/count consumer.
- Account for overloaded operators and wrappers when relevant.
- Keep syntax-only sinks separate from semantic sinks.
- Return the sink object, controller/index/length, accessed object, and enclosing function as evidence columns.

## 5. Flow modeling

- Do not call one manually matched assignment “data flow.”
- Cover declaration initializers, multiple assignments, aliases, casts, fields, and relevant arithmetic with the installed data-flow API.
- Require source-only and sink-only diagnostics before debugging a joined query.
- Use partial flow before adding unconstrained extra steps.
- Test unrelated source and sink expressions in the same function as a negative case.

## 6. Guards

- Prove dominance or branch control.
- Relate the checked value to the final index or length.
- Relate the checked object to the accessed object.
- Check sign, unit, strictness, overflow, and off-by-one behavior.
- Check mutations between validation and use.
- Prove every term of joint invariants.

Never suppress a result because any `size()`, `empty()`, assertion, or validator appears nearby.

## 7. Location and template risks

- Use file/line anchors only for Q0 coverage.
- Prefer semantic anchors before generalization.
- Distinguish uninstantiated template syntax from concrete instantiations.
- Use `Type.toString()` for diagnostics when `getName()` can be empty or unqualified.
- Treat “no pointer member observed” as unresolved when the class definition or external headers were not extracted.
- Do not label a type exploitable from field shape alone.
- A `*reinterpret_cast` deref relation is build-mode-fragile: `PointerDereferenceExpr.getOperand() = cast` holds on build-mode=none extractions but fails on real compiled builds where the cast is elided and the deref operand is the cast’s inner operand. Accept the co-located `getOperand() = cast.getExpr()` form too (same start line).

## 8. Result contract

Return stable evidence columns, not only a prose message:

```text
sink location
enclosing function
source/controller location and kind
transformation or flow kind
sink kind and target type/object
guard status
query stage and revision
```

Build result identity from source revision, normalized path, start line, sink kind, and root invariant. Record result deltas in the hunt ledger.
