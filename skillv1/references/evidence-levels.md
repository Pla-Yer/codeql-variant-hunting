# Evidence Levels (E0-E5)

## Definition

Evidence levels track what each CANDIDATE has proven, not what each stage executed. Stage execution is in `stage-*.yaml`; per-candidate evidence is in `candidates/*.yaml` under `evidence_chain`.

| Level | Meaning | Achieved by stage | Method examples |
|-------|---------|-------------------|-----------------|
| E0 | Text match (grep/rg found the pattern) | R0 | grep, rg, glob |
| E1 | AST confirmed (CodeQL found the source/sink/location) | Q0, Q1 | FunctionCall.getTarget(), name match |
| E2 | Source→sink local flow proven | Q2 | DataFlow::localFlow, localTaint |
| E3 | No effective guard found (or guard proven safe) | Q3 | IRGuards, GuardCondition, dominance |
| E4a | Untrusted boundary and entry confirmed | Q4a | AST in IPC stub, call-slice |
| E4b | CodeQL path or equivalent deterministic path | Q4b | Global+PathGraph+flowPath, @kind path-problem |
| E5 | Runtime reproduction / sanitizer | G2D-Sec | PoC, ASan, faultlog |

## Evidence chain format

In each `candidates/*.yaml`:

```yaml
evidence_chain:
  E0: {stage: R0, method: grep}        # achieved
  E1: {stage: Q1, method: AST-name-match}  # achieved
  E2: null                               # NOT achieved — see evidence_limitations
  E3: null
  E4a: {stage: Q4a, method: IPC-stub-AST}
  E4b: null
  E5: null
evidence_limitations:
  - level: E2
    reason: "getTarget() did not resolve function in this DB (build-mode limitation)"
  - level: E3
    reason: "Q3 used line-proximity heuristic, not IRGuards"
```

Each level is either `null` (not achieved) or `{stage, method}` (achieved by that stage using that method). Unachieved levels (except E5 and E4b which are optional) must have a corresponding entry in `evidence_limitations` with a reason.

## Confidence taxonomy

Evidence methods map to confidence levels that cap the classification:

| Confidence | Methods | Max classification |
|------------|---------|-------------------|
| heuristic | line_proximity | static_candidate |
| bounded | variable_access | static_candidate |
| proof | localFlow, localTaint, IRGuards_dominance, path_query_actual | high_confidence_static |
| confirmed | runtime_PoC | confirmed |

A candidate with E3 via line-proximity is at most `static_candidate`,
NOT `high_confidence_static`, regardless of E2/E4a status.

## Classification enforcement rules

The confidence taxonomy is enforced by `validate_hunt.py`. A candidate's
classification must not exceed the cap set by its lowest-confidence evidence method:

| E2 method | E3 method | Max classification |
|-----------|-----------|-------------------|
| localFlow/localTaint (proof) | IRGuards/Dominance (proof) | high_confidence_static |
| localFlow/localTaint (proof) | line_proximity (heuristic) | static_candidate |
| variable_access (bounded) | IRGuards/Dominance (proof) | static_candidate |
| variable_access (bounded) | line_proximity (heuristic) | static_candidate |

A candidate with E2=variable_access CANNOT be high_confidence_static regardless
of E3 status, because E2 itself is bounded (not proof).

A candidate with E3=line_proximity CANNOT be high_confidence_static regardless
of E2 status, because E3 is heuristic (not proof).

### Disposition enforcement

| Disposition | Required evidence | Required confidence |
|-------------|-------------------|---------------------|
| promoted | E2 + E3 + E4a all achieved | E2 and E3 must be proof-level |
| unresolved | any (partial evidence) | any |
| excluded_with_proof | E3 achieved, guard proven safe | E3 must be proof-level |
| unsupported_by_database | capability unavailable | any |

The validator checks:
1. `promoted` requires E2, E3, E4a all non-null AND E2/E3 methods are proof-level
2. `excluded_with_proof` requires E3 non-null AND E3 method is proof-level
3. If classification exceeds confidence cap → error

## Disposition tracking

Each candidate has a final disposition:

| Disposition | Requirement |
|-------------|-------------|
| promoted | E2(proof) + E3(proof) + E4a all achieved |
| unresolved | Partial evidence, needs runtime validation |
| excluded_with_proof | E3 achieved AND guard proven safe |
| unsupported_by_database | Capability unavailable |

## Dependency rules

- **E4b requires E2 and E3** — cannot have a path without local flow and guard assessment.
- **E5 requires E4b** — runtime reproduction needs a confirmed path.
- E4a is independent (can be achieved without E2/E3).

## Track mapping

| Track | Minimum evidence | Purpose |
|-------|-----------------|---------|
| Exploratory | E1 | Broad recall, triage |
| High-confidence | E2 + E3 + E4a | Regression, CI, handoff |
| Path-confirmed | E4b (on top of HC) | Highest static confidence |
| Confirmed | E5 | Runtime proof (G2D-Sec responsibility) |

## Classification mapping

| Classification | Minimum evidence |
|---------------|-----------------|
| inventory_only | E0 |
| exploratory | E1 |
| static_candidate | E2 |
| supported_static | E2 + E3 |
| high_confidence_static | E2 + E3 + E4a |
| path_confirmed | E4b |
| confirmed | E5 |

## Degraded analysis

A hunt may complete with degraded stages (e.g., Q2 using variable-access instead of localFlow). In this case:
- Candidates that matched get E2 with `method: variable-access-tracing`
- Candidates that didn't match (due to field access, cast, unresolved calls) have E2=null with a limitation reason
- The hunt is labeled `analysis_maturity: degraded` — not "complete high-confidence analysis"
- The validator allows degraded completion but enforces that limitations are recorded for every unachieved level
