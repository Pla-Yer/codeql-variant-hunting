---
name: forge-variant-hunting
description: Use when finding sibling or variant vulnerabilities from one or more confirmed C/C++ vulnerabilities (CVE, internal bug, or fix commit), or when triaging CodeQL, codebadger, or grep matches into evidence-backed variants. A confirmed issue must exist as the semantic seed. Use solo mode for one seed and batch mode for at least two independent seeds in the same codebase.
---

# FORGE Variant Hunting

## Operating contract

A variant preserves the seed's root safety invariant while differing in source, sink, guard, path, or boundary. Search all five dimensions, verify all relevant paths, cross-check with an independent method, and keep claims below the available evidence ceiling.

Use cheap tools to map the code, structural tools to verify relationships, and runtime tools to prove effects. Do not treat any single tool as authoritative for every dimension.

Forge the toolchain before beginning the hunt. Learn what every FORGE tool can contribute, probe its actual interface, backend, coverage, and limitations in the current environment, then route capabilities from observed facts. A guide describes potential capability; only a successful probe establishes present capability.

The first bug, guard, safe implementation, or matching sink is never a stopping condition. Exhaust every in-scope result set and every related file/audit unit, assign a disposition to every item, expand newly discovered aliases and families, and continue until a full pass yields no new items. A search is incomplete while any result is truncated, unreviewed, or undisposed.

Invoking a tool, producing an inventory, or passing `validate.py` never discharges an unanswered capability. Complete the planned relationship, coverage, reachability, and semantic checks or record an explicit bounded fallback; do not advance by treating activity as evidence of completion.

Do not use this skill without a confirmed vulnerability seed. Use a general security review for seedless auditing.

## Load references on demand

Read a reference completely immediately before the stage or tool that needs it. Do not load unrelated references.

| Trigger | Read | Sole responsibility |
|---|---|---|
| At Step 0 before probing or choosing tools | `references/routing-principles.md` | Tool reconnaissance, observed capability, selection, escalation, and fallback |
| Before an `rg`/grep audit | `references/rg-guide.md` | Text-audit units, anchors, contrasts, closure, and amplifier patterns |
| At Step 0 before the capability plan or any CodeQL action | `references/codeql-guide.md` | Mandatory shared QL API rules, CodeQL capability probes, query lifecycle, result diagnosis, and common execution constraints |
| After choosing a build DB | `references/codeql-build-guide.md` | Build-DB behavior and build-specific query patterns |
| After choosing a no-build DB | `references/codeql-nobuild-guide.md` | No-build limitations, probes, bounded conclusions, and definition-side patterns |
| After `codeql-guide.md`, before the preferred ql-mcp path | `references/ql-mcp-playbook.md` | MCP tool catalog, current compatibility status, MCP-specific operation, and documented CLI fallbacks |
| At Step 0 before the capability plan, whether or not codebadger is later selected | `references/codebadger-guide.md` | Current CPG capability probes, workflow, coverage contract, CPGQL patterns, and workarounds |
| When planning expensive queries | `references/budget-rules.md` | Health thresholds, query budgets, timeouts, and stop conditions |
| Before writing formal hunt artifacts | `references/artifact-contracts.md`, `references/evidence-levels.md`, `references/state-rules.md` | Artifact shapes, evidence classification, and candidate/hypothesis states |
| Before runtime confirmation | `references/runtime-guide.md` | L5 evidence and replay provenance |
| Before final review | `references/acceptance-checklist.md` | Mechanical and semantic acceptance gates |
| Before producing deliverables | `references/output-format.md` | Normative CSV/Markdown format and counting rules |
| Only in batch mode | `references/batch-orchestration.md` | Worker isolation, dispatch, validation, deduplication, and merged output |

`schemas.py` is normative for artifact fields. `validate.py` is normative for mechanically enforced conditions. If prose and code disagree, follow the code and correct the prose before continuing.

## Mode selection

- Use **solo mode** for one confirmed seed. Execute Steps 0–6 once.
- Use **batch mode** for at least two independent confirmed seeds in the same codebase. Follow `references/batch-orchestration.md`; every worker still executes the full solo workflow. Do not batch across repositories.

## Solo workflow

### Step 0: Forge the toolchain and plan

1. Resolve the seed against the checked-out revision before planning searches. Do the minimum source read needed to identify its source, sink, guard, and boundary endpoint files/symbols for coverage probes; full semantic generalization remains Step 1. Record the supplied location and the resolved file, symbol, and revision when they differ.
2. Declare the authorized roots, in-scope modules/directories, exclusions, and delivery scope. Keep hunt scope separate from CodeQL DB, CPG, or individual query coverage; tool coverage may bound a claim but may not silently shrink the hunt or delivery scope.
3. Read `references/routing-principles.md`, `references/codeql-guide.md`, and `references/codebadger-guide.md` completely **before** creating the capability plan. This ordering is mandatory: do not decide that a tool is unnecessary before learning and probing its capabilities.
4. Inventory the actual interfaces exposed in the current session, then run the minimum real probe for each canonical tool family: `rg`, `source-review`, `codeql`, `codebadger`, and `runtime`. Save every raw probe result as a hashed hunt artifact. A tool is not `available` merely because its guide exists or its name appears in a tool list.
5. For CodeQL, enumerate available DBs and probe the resolved seed source, sink, guard, and boundary files/symbols against candidate DB coverage before choosing a DB. Prefer ql-mcp for supported operations; when ql-mcp is exposed, read `references/ql-mcp-playbook.md` before the probe. Use CLI only for a documented MCP fallback. Select the healthiest fitting build DB; use no-build only with bounded capabilities, then read the selected DB guide.
6. For codebadger, probe the callable interface and backend status before planning, including current capacity and reusable CPG state. Availability is not coverage: after a CPG is ready, separately probe every target file in that module as required by `references/codebadger-guide.md`.
7. Create `runs/search-registry.yaml` only after the probes. Give all five tool families exactly one explicit disposition: `use`, `not_applicable`, or `unavailable`. Bind every `use` decision to activation triggers and capabilities; bind every exit to a concrete reason, raw probe, and fallback when unavailable. Do not omit a tool by leaving it out of the plan.
8. Declare each capability's relation scope (`local`, `cross_function`, `cross_module`, or `cross_repository`), define its required proof mechanisms—text recall, semantic review, structural inventory, structural relation, or runtime effect—and bind each mechanism to an assigned tool. `rg` and source review are both textual mechanisms; they cannot satisfy a structural-relation obligation merely by being two tools.
9. Treat CodeQL coverage gaps, cross-module/repository paths, unresolved calls, reverse-caller questions, negative call signals, and unknown-family exploration as codebadger activation triggers. When any applies, codebadger must be `use` or `unavailable`, never `not_applicable`. Pure source review is a bounded fallback, not an equivalent structural replacement.
10. After routing, start `scripts/warm_db.sh <db-path>` for the selected DB and start one codebadger CPG for every relevant module selected by the triggers. Run independent CPG builds in parallel up to backend capacity, queue the remainder, and continue text/source work while they load. Do not begin Step 1 until all probe artifacts and tool dispositions exist; warm-up and CPG builds may continue in the background.

### Step 1: Model the seed and project

Extract:

```text
V_seed = (Source, Sink, Guard, Path)
```

- **Source:** the attacker-controlled field or object entry, not merely its reader function.
- **Sink:** the security-sensitive effect on that data.
- **Guard:** the constraint that must hold before the effect and the control-flow action that enforces failure.
- **Path:** the concrete route from source to sink.

Write `case.yaml` with the seed, shared invariant, positive anchors, and an explicit `safe_contrasts` disposition. Use `provided` with evidence or `unavailable` with reason and search evidence; never leave it empty.

Read project documentation and representative code before generalizing names. Discover equivalent source readers, guard functions, sink families, wrappers, aliases, IPC boundaries, and lifecycle patterns. The seed identifies the safety semantics; it does not limit the search to its file, class, or path.

### Step 2: Search all five dimensions

For every dimension, record the scope, tool, query or pattern, result count, coverage boundary, and follow-up action:

1. **Sink:** enumerate same-semantic effects, including mutators and getters as separate families, indirect/virtual or wrapper forms, and every effect family named during seed modeling.
2. **Source:** enumerate all equivalent attacker-controlled field/object entry points.
3. **Guard:** compare complete audit units and verify that failure actually blocks the effect.
4. **Path:** trace source-to-sink relationships and alternative entry paths.
5. **Boundary:** enumerate every relevant stub, handler, parser, unmarshalling helper, callback, and wrapper; for each entry, trace its access verifier, permission gate, caller class, and default authorization behavior.

Apply every discovered guard/source/sink family across all relevant boundaries. Do not stop at names known from the seed.

For every result-producing search used for discovery, coverage, or a safe/non-variant judgment, enforce the exhaustion gate:

1. Preserve the complete raw result set. Page or write large output to an artifact; a truncated view is not reviewable evidence.
2. Enumerate every matching file and logical audit unit, not only matching lines. Review all results even after finding a bug or an effective guard.
3. Give every item one disposition with a reason: `candidate`, `safe`, `not_applicable`, `duplicate`, `out_of_scope`, or `blocked`.
4. Feed newly discovered aliases, wrappers, sibling units, source/sink/guard families, and boundaries back into the searches. Repeat until a full pass adds no new in-scope item.
5. Record `enumerated_count`, `reviewed_count`, disposition counts, `pending_count`, and the review-ledger artifact. Close the search only when `reviewed_count == enumerated_count`, disposition counts sum to that total, `pending_count == 0`, no item remains `blocked`, and semantic review confirms the fixed point was reached.

Treat a timeout or failed query as `result_count: "unknown"`, never `0`. Diagnose a true zero result according to `references/codeql-guide.md` before using it as bounded negative evidence.

Register each raw result set and its closure-expanded audit units under one `search_id`. The ledger counts must describe that exact normalized set; do not reuse a CodeQL row count for a larger ledger or leave `rg`, CPG, source-navigation, or newly discovered module results outside the registry.

Complete every planned capability after recall. An AST inventory can satisfy inventory only; it cannot satisfy Path, dataflow, guard-control, access-control, or AMP coverage obligations. Run the planned relationship query/check, or record why it is impossible and complete the registered fallback over the required scope.

A capability may become `answered` only when every declared `required_mechanism` has completion evidence from its bound tool. If a required structural mechanism is unavailable and only textual closure remains, use `fallback_answered` with the exact uncovered relation and scope.

### Step 3: Prove path completeness

For every sink, examine these five path types where applicable:

| Path type | Required check |
|---|---|
| Write/release | Boundary input reaches a mutator and the guard controls it |
| Read/callback | Callback or getter paths do not bypass the write-path guard |
| Command | Deserialized command processing enforces the same invariant |
| Destructor/lifecycle | Cleanup or destruction cannot reach the sink under weaker identity/state assumptions |
| Getter/external read | Read-side entry points enforce the invariant independently of mutators |

Trace deferred enforcement too. A boundary without a local guard may pass authenticated identity to an agent layer; verify that the downstream layer compares the same value used by the sink and blocks on mismatch.

### Step 4: Close blind spots and cross-validate

Use `references/acceptance-checklist.md` as the completion gate.

At minimum:

- Treat every first finding as the start of closure, not its end. Finish the complete result ledger and scan every matching file's complete relevant units, same-file siblings, same family, same boundary family, aliases/wrappers, and shared implementations.
- Search systematic amplifiers: permissive/no-op defaults, missing validation at a common source, log-only/assert-only checks, post-effect checks, alternate-path bypasses, lifecycle asymmetry, and swallowed errors.
- Treat an amplifier covering at least two bad locations as `AMP-N`. It is a grouping key and key fix point, not a finding row. Prove that every member necessarily reaches the same key fix point and that the fix blocks execution before that member's effect; otherwise remove the member, split the AMP, or give the location an independent fix. AMP grouping never replaces per-member evidence or explanation.
- Validate each candidate through an independent method that answers a different dimension. A structural sink match does not prove reachability; a textually missing guard does not prove attacker influence.
- Recheck every “safe” or “not a variant” judgment across all applicable paths.

### Step 5: Record evidence and validate

Record raw evidence while Steps 1–4 run. Finalize one falsifiable `hypothesis-*.yaml` per search direction and create `candidate-*.yaml` files after the capability registry has no `planned` or `running` item and every completed search ledger has reached its fixed point. A `fallback_answered` capability remains bounded and must expose its limitation. Preserve candidates affected by a `blocked` capability at the evidence-supported state, but mark the hunt incomplete rather than bypassing the missing capability.

- Keep `falsified_if` observable and non-placeholder.
- For every result set governed by the exhaustion gate, register its hashed raw artifact and review ledger in `runs/search-registry.yaml`, then append exactly one matching `search_review_completion` EvidenceRecord as defined in `references/artifact-contracts.md`.
- Declare facts through `evidence_refs`; never hand-write `evidence_profile`, `highest_level`, or confidence scores.
- Mark coverage limitations on evidence and candidates.
- Use L4 semantic review to justify derived variants. Reserve `confirmed` for L5 runtime evidence with complete `runtime_provenance`.

Run:

```bash
python validate.py <hunt-dir>
```

Fix every validation error before including a candidate in deliverables. A passing validator proves structural consistency only; complete the semantic Key B review separately.

### Step 6: Produce the two deliverables

Read `references/output-format.md` and create:

1. `<repo>_<seed>-安全扫描汇总问题清单.csv`
2. `<repo>_<seed>-安全扫描报告-zh.md`

Use one CSV row per bad location that requires a fix anywhere in the delivery scope declared at preflight: the still-vulnerable seed, if present, plus every variant. A module missing from a selected DB/CPG is a coverage limitation, not a reason to omit its reviewed bad locations. Never create rows for safe contrasts or amplification factors. Locations covered by an amplifier remain separate CSV rows and full Markdown findings linked by `AMP-N`. Each member retains its own dataflow, attack path, problem and context code, impact, evidence, access boundary, severity rationale, and fix applicability; the AMP block adds only the shared root cause, mandatory coverage proof, and merged repair.

Write for the developer who must implement and review the fix. Put the action summary, evidence-supported impact, conditions, preferred fix points, and repair order before methodology. For every finding, explain the violated invariant and actual behavior, show the decisive call chain across trust/module boundaries, separate evidence-supported impact from conditions and unproven effects, and provide an implementable repair contract with fail-closed semantics, compatibility/regression considerations, and observable acceptance cases. Label proposed code as an untested patch sketch unless build/test evidence exists. Keep tool logs, coverage, cross-validation, and blind-spot accounting in the audit appendix; they support the finding but do not replace its causal explanation.

## Completion conditions

The hunt is complete only when:

- all five dimensions and applicable path types have recorded dispositions;
- the supplied seed location is resolved, the hunt and delivery scopes are explicit, and no tool-coverage boundary has been substituted for them;
- every capability in the search registry is `answered`, `fallback_answered`, or `not_applicable`, and every fallback limitation is visible;
- all five tool families have hashed real probes and explicit dispositions; every selected tool has registered completed searches, and every unavailable tool exposes its fallback and limitations;
- every in-scope search result and matching file/audit unit has a recorded disposition, all review ledgers have `pending_count: 0` and no `blocked` item, and semantic review confirms every closure search reached a fixed point;
- same-file, family, boundary, alias, and amplifier closure are complete; every AMP member has a full individual finding and a proven necessary path through the shared key fix point before its effect;
- every reported boundary has an attacker-reachability and access-verifier disposition that supports its severity;
- each reported candidate has independent cross-validation and an honest evidence state;
- safe contrasts are explicitly disposed;
- `validate.py` passes for every included solo hunt;
- the CSV and Markdown counts agree with `references/output-format.md`;
- both deliverables satisfy the developer-facing causal explanation, repair contract, patch-status labeling, and observable acceptance requirements in `references/output-format.md`;
- limitations, unknown results, failed batch seeds, and bounded negatives are visible in the final report.
