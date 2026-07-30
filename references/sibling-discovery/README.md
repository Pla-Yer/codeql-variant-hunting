# Sibling Discovery L0 Library

L0 generic, profile-independent identity helpers, smoke/probe queries, and the
qlpack that lets them compile in place. **Residual #3 (SiblingIdentity source
location) is resolved here**: the canonical source of `SiblingIdentity.qll` lives
in this directory (L0), and `scripts/init_hunt.py` copies it into every hunt
workspace.

## Files

| File | Purpose |
|------|---------|
| `SiblingIdentity.qll` | L0 total identity helpers. NO profile/domain vocabulary. Every helper is TOTAL — returns a sentinel (`""`, `0`) when the underlying entity is absent, so a select column never drops a row. Helpers: `callsiteRelativeFile`, `declarationKind`, `namespaceQualifiedName`, `declaringTypeQualifiedName`, `orderedParameterTypes`, `memberThisType`, `refQualifier`, `declarationRelativeFile`, `declarationStartLine`, `declarationStartColumn`. |
| `qlpack.yml` | Declares the `g2d-sec/sibling-discovery-identity` qlpack (`extractor: cpp`, `dependencies: codeql/cpp-all: "*"`) so the smoke/probe/test queries in this directory compile in place — no workspace needed. |
| `codeql-pack.lock.yml` | Lock file for the qlpack above; lets queries here resolve `codeql/cpp-all` without a separate `codeql resolve packs` step. |
| `smoke_spec_apis.ql` | Spec-API compile gate. Exercises every CodeQL API call the identity helpers depend on (location, parameters, namespace, declaring type, `MemberFunction` this-type/ref-qualifier). Compile-gate + positive-row gate. Run directly from this directory. |
| `scope_path_format_probe.ql` | L0 P0 probe. Emits every file's raw `File.getRelativePath()`; the Python runner asserts non-empty, no leading `/`, at least one path matches a configured include. NO profile imports. |
| `identity-helpers-test.ql` | Test query for the identity helpers. Selects the helper columns for the `ReadUint64` function to verify each helper returns a sane value. |

## Workspace copy

`scripts/init_hunt.py` is the sole copier of the L0 library into a hunt
workspace:

- **`SiblingIdentity.qll`** — ALWAYS copied to `<hunt>/queries/SiblingIdentity.qll`
  (init_hunt.py lines 186–188). This is the residual-#3 contract: the L0
  identity source lives here and init materializes it per-hunt.
- **`SiblingModel.qll` stub** — NOT committed here. Init copies the
  pattern-shipped `SiblingModel.qll` if the profile provides one, else
  synthesizes a `none()` stub in place (init_hunt.py lines 191–200). The stub
  is the L0/L2 boundary: a profile's S1b materialization replaces it with the
  discovered model.
- `qlpack.yml` / `codeql-pack.lock.yml` here are NOT copied into the workspace;
  init copies the **pattern's** qlpack and lock (`patterns/<pattern>/qlpack.yml`,
  `patterns/<pattern>/codeql-pack.lock.yml`) so the workspace qlpack resolves
  against the pattern's dependencies.
- `smoke_spec_apis.ql`, `scope_path_format_probe.ql`, and
  `identity-helpers-test.ql` are development-time queries run directly from this
  directory; they are not part of a hunt workspace.

## Layering

This directory is **L0**: generic, profile-independent. It must not import or
reference any `patterns/<pattern>/` (L1) or workspace (L2) vocabulary. The L1
layer (`patterns/<pattern>/SiblingShapes.qll`, `SiblingScope.qll`) imports
`SiblingIdentity` and adds profile-specific shape/scope predicates; the L2
layer (a hunt workspace) adds the materialized `SiblingModel.qll`.
