# Batch Orchestration — solo FORGE × N seeds + location-level dedup

> Read only after [`../SKILL.md`](../SKILL.md) selects batch mode. This document defines the worker contract, `batch-manifest.yaml` / `batch-summary.yaml`, location-level deduplication, and merged output.
>
> **All YAML shapes here are documented, NOT schema-enforced** — consistent with the lightweight batch scope (no changes to `schemas.py` / `validate.py`). Each per-seed sub-hunt is a normal solo hunt and is validated by the unchanged solo `validate.py`. Batch only ADDS a merge layer on top; it never modifies sub-hunt internals.

## 目录

- [Worker contract](#1-subagent-contract-prompt-template)
- [Load-aware dispatch](#2-load-aware-dispatch)
- [Batch manifest](#3-batch-manifestyaml-shape-documented-not-enforced)
- [Batch summary](#4-batch-summaryyaml-shape-documented-not-enforced)
- [Location-level dedup](#5-dedup-decision-tree-location-level)
- [Merged output](#6-merged-output-structure)
- [Scope boundary](#7-what-batch-does-not-change)
- [Worked example](#8-worked-example-2-seeds-1-overlap)

## §1 Subagent contract & prompt template

Each subagent runs **full solo FORGE Step 0→6** on one seed. The orchestrator hands it:

- The seed (location + function + root_safety_semantic, optionally safe_contrasts hints).
- The authorized roots, in-scope modules, exclusions, and delivery scope shared by the batch.
- The shared resources to reuse read-only (CodeQL DB path and a module→codebadger CPG registry) — or "build the missing module CPGs" if none are shared.
- Its isolated hunt directory: `hunts/<batch-id>/<seed_id>/`.

The subagent performs the current solo Steps 0→6 exactly as defined in `SKILL.md`, including seed resolution, scope declaration, project modeling, capability fulfillment, closure, validation, and both deliverables inside its hunt subdir.

**Isolation contract (mandatory — state explicitly in the prompt):**

- WRITE only to `hunts/<batch-id>/<seed_id>/`.
- READ the repo source, the shared CodeQL DB, and the shared per-module codebadger CPGs.
- Tool-managed read caches may live in their configured cache directories; hunt artifacts and reports must remain in the isolated subdir.
- DO NOT write outside your hunt subdir.
- DO NOT modify `tool-forge/SKILL.md`, `schemas.py`, `validate.py`, or any reference doc.
- DO NOT touch other sub-hunts' directories.
- Read `tool-forge/SKILL.md` + the relevant `references/*.md` BEFORE writing any query (same rule as solo).

**Prompt template (orchestrator fills `<...>`):**

```text
You are running FORGE variant hunting in SOLO mode on ONE seed, as
part of a batch. Read tool-forge/SKILL.md first — it is your process
authority (Step 0 → Step 6).

Seed:
  seed_id: <seed_id>
  location: <db-relative source path>
  function: <function containing the seed>
  root_safety_semantic: <human-readable root safety semantics>
  safe_contrasts_hint: <optional list; you may discover your own>

Shared resources (reuse read-only; build only missing module CPGs):
  codeql_db: <path or "build your own">
  codebadger_cpgs:
    <module>: <hash or "build this module CPG">
  repo_path: <absolute path to the codebase>

Scope:
  authorized_roots: <roots>
  in_scope_modules: <modules>
  exclusions: <predeclared exclusions + reasons>
  delivery_scope: <modules/directories included in deliverables>

Your isolated hunt directory (write ALL your output here, nowhere else):
  hunts/<batch-id>/<seed_id>/

Isolation contract:
  - WRITE only to hunts/<batch-id>/<seed_id>/.
  - Tool-managed caches may use their configured cache directories; do not put
    another seed's hunt artifacts there.
  - DO NOT modify SKILL.md, schemas.py, validate.py, or any reference.
  - DO NOT touch other sub-hunts.
  - Read the relevant references/*.md before any tool use.

Execute Step 0 → Step 6. Produce the two required deliverables (CSV +
Markdown report) inside your hunt dir. Run `python validate.py
<path-to-your-hunt-dir>` at Step 5; if it fails, fix and rerun.

Return: a one-paragraph summary — seed_id, # candidates found,
# paths checked, solo validate.py result (pass/fail), and the names of
your two deliverable files.
```

## §2 Load-aware dispatch

1. `codebadger_get_backend_status` → read `recommended_max_concurrent_builds`, `memory.utilization_pct`, `in_flight`.
2. If `in_flight ≥ recommended_max_concurrent_builds` → WAIT (poll `get_cpg_status` of in-flight builds) before dispatching.
3. Concurrency `c = min(N_seeds, recommended_max_concurrent_builds, user_cap_default_3)`.
   - Shared per-module CPGs: `c` may reach `recommended_max` for CPG reads. Missing module CPGs are built independently and in parallel only up to the backend recommendation.
   - Shared CodeQL DB: worker source/grep/CPG work may run concurrently, but all `codeql query run` operations on that DB remain strictly serialized because of the IMB lock.
   - No shared resources: cap `c` lower (≤ 2 if memory utilization high); avoid independent full CPG/DB builds when one shared build can be prepared safely.
4. Start `c` independent workers in one wave through the available delegation mechanism. Wait for the wave before dispatching the next `c`. Repeat until all `N` finish.
5. Never dispatch all `N` at once without checking backend status — large `N` starves the backend and contends on shared per-module CPGs and CodeQL DBs.

## §3 `batch-manifest.yaml` shape (documented, not enforced)

```yaml
batch_id: graphic_2d-multi-cve-2026
repo_path: /path/to/graphic_2d          # single codebase for ALL seeds
scope:
  authorized_roots: [/path/to/graphic_2d]
  in_scope_modules: [module_a, module_b]
  exclusions: []
  delivery_scope: [module_a, module_b]
codeql_db: /path/to/codeql-db            # OPTIONAL shared DB
codebadger_cpgs:                          # OPTIONAL shared per-module CPG registry
  module_a: <hash>
  module_b: <hash>
seeds:
  - seed_id: CVE-2024-12345              # stable id; used as subdir name
    seed_ref:
      location: src/ipc/stub.cpp
      function: HandleRelease
      line_from_db: 120
      root_safety_semantic: |
        Cross-process resource IDs must be bound to the authenticated
        caller before release.
    safe_contrasts_hint: []              # optional; subagent may discover
    hunt_subdir: CVE-2024-12345          # → hunts/<batch-id>/CVE-2024-12345/
  - seed_id: CVE-2024-99999
    ...
```

Rules:

- `repo_path` is single — batch is within ONE codebase.
- `scope` is fixed before dispatch and inherited by every worker; a worker may record a tool coverage gap but may not shrink the merged delivery scope.
- `seed_id` must be stable and filesystem-safe (becomes a subdir name). Prefer CVE ID (readable); without a CVE, use a short readable description.
- `codeql_db` / `codebadger_cpgs` are optional. Prepare and share each needed module CPG when possible; build missing module CPGs separately within the backend limit instead of asking every seed worker to duplicate them.
- `safe_contrasts_hint` is optional — the subagent still must dispose `safe_contrasts` per solo rules (`provided` with items + evidence, or `unavailable` with reason + search evidence). Empty `safe_contrasts` is rejected by the solo schema.

## §4 `batch-summary.yaml` shape (documented, not enforced)

```yaml
batch_id: graphic_2d-multi-cve-2026
repo_path: /path/to/graphic_2d
seed_runs:
  - seed_id: CVE-2024-12345
    hunt_dir: CVE-2024-12345
    solo_validate: pass                  # pass | fail | incomplete
    candidates_found: 3
    deliverables:
      - CVE-2024-12345/<repo>_CVE-2024-12345-安全扫描汇总问题清单.csv
      - CVE-2024-12345/<repo>_CVE-2024-12345-安全扫描报告-zh.md
  - seed_id: CVE-2024-99999
    hunt_dir: CVE-2024-99999
    solo_validate: fail
    failure_summary: "2 errors: evidence_ref EV-H1-009 not found; ..."
merged_candidates:
  - merged_id: MC-001
    location: src/ipc/stub.cpp:88
    seed_origins: [CVE-2024-12345, CVE-2024-99999]
    source_candidates:                  # per-seed candidate IDs
      - "CVE-2024-12345:C-001"
      - "CVE-2024-99999:C-002"
    evidence_refs:                       # NAMESPACED to avoid collision
      - "CVE-2024-12345:EV-H1-001"
      - "CVE-2024-99999:EV-H1-014"
    severity: HIGH                       # max across origins
    primary_classification: CVE-2024-12345   # highest-severity seed
merged_deliverables:
  csv: <repo>_<batch_id>-安全扫描汇总问题清单.csv
  report: <repo>_<batch_id>-安全扫描报告-zh.md
```

Rules:

- `solo_validate: fail` / `incomplete` seeds are listed in `seed_runs` but their candidates are NOT in `merged_candidates`.
- `evidence_refs` and `source_candidates` are **namespaced** as `<seed_id>:<id>` — record_id and candidate_id namespaces differ per sub-hunt; namespacing prevents cross-hunt collision.

## §5 Dedup decision tree (location-level)

Goal: candidates from different seeds that point at the SAME code location are ONE variant, discovered by multiple seeds — merge, don't duplicate.

```text
For each pair of candidates (cA from seedA, cB from seedB):
  1. Same file path (normalized, repo-relative)?
       no  → different candidates, keep both
       yes → 2. Line ranges overlap (intersect)?
              no  → different candidates, keep both
              yes → DUPLICATE → merge into one
```

Merge rules for a duplicate group:

- `merged_id`: new sequential `MC-<N>`.
- `location`: union of the line ranges (e.g. `1303-1312` ∪ `1300-1312` → `1300-1312`); keep the broadest. If exact same, keep as-is.
- `seed_origins`: all seeds that found it, ordered by severity desc (primary = highest severity).
- `source_candidates`: list of `<seed_id>:<candidate_id>` from each origin sub-hunt.
- `evidence_refs`: union of `<seed_id>:<record_id>` from all origins.
- `severity`: max across origins (CRITICAL > HIGH > MEDIUM > LOW).
- `primary_classification` (rule name / category): from the highest-severity origin. If origins disagree on category, list all in the merged report's description but use the primary's classification as the row's category.
- `问题描述`: primary's description, prefixed with `【变体狩猎·多源】【发现来源: <seed_ids>】`.

**What is NOT a duplicate:**

- Same file, different non-overlapping lines → two candidates.
- Same sink function but different file → two candidates (location is the dedup key, not function).
- Same vulnerability pattern across different locations → keep separate; the merged report MAY cross-reference them in a "Related variants (same pattern)" note, but does NOT merge.

## §6 Merged output structure

### Merged CSV

`<repo>_<batch_id>-安全扫描汇总问题清单.csv` at the batch root.

- One row per **merged** candidate (deduped).
- Same columns as solo CSV (see `output-format.md`) PLUS a `发现来源` column = comma-joined `seed_origins` (e.g. `CVE-2024-12345, CVE-2024-99999`).
- `序号` re-numbered 1..M across merged candidates.
- **Row-counting + AMP grouping follow the unified rule in `output-format.md`**: each merged bad location is a row (seed-if-in-scope + variants) and a full Markdown finding; amplification factors are a grouping key (never a row), linked via the `放大因子组=AMP-N` column with the required per-member coverage proof and a shared combined 修复建议; safe contrasts are never rows. Cross-seed amplification factors may be merged into one `AMP-N` only when every member is proven to necessarily pass through the same key fix point and the fix blocks before each member's effect.

### Merged Markdown report

`<repo>_<batch_id>-安全扫描报告-zh.md` at the batch root.

The merged report uses the **exact solo Markdown order and full per-finding template in [`output-format.md`](output-format.md)**. This file defines only the following batch deltas; it does not maintain a second finding template:

1. Change the title to `# 安全扫描报告 (Batch — <batch_id>)`.
2. Add `Batch ID`、`种子数` and `发现问题总数: M (merged; <N_raw> raw, <N_dup> deduplicated)` to the metadata.
3. Add `发现来源` to the developer action-summary table, rule statistics, and every finding's basic-information table. Link every origin's solo sub-report.
4. Insert the following `Per-seed results` table in the audit appendix; failed/incomplete seeds remain visible but contribute no merged candidates:

   | seed_id | solo validate | candidates | deliverables / failure |
   |---------|---------------|------------|------------------------|
   | CVE-2024-12345 | pass | 3 | csv, md |
   | CVE-2024-99999 | fail | — | 2 validation errors: ... |

5. Insert the following deduplication table in the audit appendix:

   | merged_id | location | seed_origins | source_candidates |
   |-----------|----------|--------------|-------------------|
   | MC-001 | src/ipc/stub.cpp:88 | CVE-2024-12345, CVE-2024-99999 | CVE-2024-12345:C-001, CVE-2024-99999:C-002 |

6. Aggregate scan-method, coverage, cross-validation, blind-spot, safe-contrast, and unresolved-limit tables per seed without hiding a failed or bounded origin.

The primary origin supplies the merged classification label, but it does **not** suppress evidence from other origins. If origins reach the same location through materially different boundaries, call chains, preconditions, effects, or safe contrasts, the merged finding must enumerate each distinct case and reconcile any disagreement. Every merged finding remains self-contained for a developer; links to sub-reports provide provenance, not missing explanation.

**Amplification-factor grouping follows the unified rule in `output-format.md`**: candidates covered by the same cross-seed `AMP-N` retain full per-candidate blocks. Add one shared `放大因子修复` block for the common root cause, mandatory member-to-key-fix-point proof, repair contract, and member-level acceptance table; never use that block to suppress member causal explanation or verification.

## §7 What batch does NOT change

- `schemas.py`, `validate.py` — unchanged. Each sub-hunt is validated by the unchanged solo `validate.py`.
- Solo Steps 0→6 — unchanged. Batch wraps, never shortens, solo.
- Solo deliverable format (`output-format.md`) — unchanged; the merged CSV/MD extends it with a `发现来源` column + per-seed results section + dedup record table.

## §8 Worked example (2 seeds, 1 overlap)

Two CVEs in `graphic_2d`:

- Seed A (`CVE-2024-12345`): RSImageCache PID-binding. Subagent finds 3 candidates → solo `validate.py` passes.
- Seed B (`CVE-2024-99999`): RSUifirstManager PID-binding. Subagent finds 2 candidates → solo `validate.py` passes.

`B3` dedup:

- A's `C-002` (location `rs_stub.cpp:1303-1312`) and B's `C-001` (location `rs_stub.cpp:1300-1312`) — same file, overlapping ranges → **duplicate** → merge into `MC-001`.
- Merged: `seed_origins=[CVE-2024-12345, CVE-2024-99999]`, `severity=max(HIGH, MEDIUM)=HIGH`, `evidence_refs=[CVE-2024-12345:EV-H1-002, CVE-2024-99999:EV-H1-005]`.
- A's `C-001` and `C-003` have no B counterpart → kept as `MC-002`, `MC-003` with `seed_origins=[CVE-2024-12345]`.
- B's `C-002` has no A counterpart → kept as `MC-004` with `seed_origins=[CVE-2024-99999]`.

Merged deliverables: `graphic_2d_graphic_2d-multi-cve-2026-安全扫描汇总问题清单.csv` (4 rows) + `...-安全扫描报告-zh.md` (4 variants + per-seed results + dedup record). Per-seed sub-reports stay at `hunts/<batch-id>/CVE-2024-12345/` and `.../CVE-2024-99999/`.
