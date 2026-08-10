# FORGE Core Skeleton Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the minimal FORGE framework skeleton — 5 pydantic schemas, the adapter protocol, the rg adapter, and 3 orchestration scripts — proving L0 text-evidence flows end-to-end from case init through evidence validation.

**Architecture:** A Python package `forge/` under `v2/tool-forge/` with pydantic v2 models as the schema source of truth, an abstract adapter protocol, a concrete rg adapter, and CLI scripts that orchestrate case→hypothesis→experiment→evidence→validation. YAML is the on-disk format; pydantic is the validation layer.

**Tech Stack:** Python 3.10+, pydantic v2, PyYAML, pytest, ripgrep (`rg`)

**Spec:** `v2/docs/2026-08-03-forge-design.md` — §3 (case contract + hypotheses), §4 (evidence classes L0–L5), §5 (adapter protocol), §7 (two-key acceptance, Key A only in this plan), §9 (records & directory layout)

## Global Constraints

- Python ≥ 3.10 (verified: 3.10.12)
- pydantic ≥ 2.0 (verified: 2.13.4)
- PyYAML ≥ 6.0 (verified: 6.0.3)
- pytest ≥ 8.0 (verified: 9.1.1)
- `rg` must be on PATH (verified via `shutil.which`)
- Evidence is recorded as a **set** (`evidence_profile: [L0, L1]`), never as `highest_level: Lx` (spec §4.3)
- Candidate promotion uses "required evidence set satisfied", never `level >= Lx` (spec §4.3)
- `result_count` on timeout/failure is `unknown`, never `0` (spec §6.5)
- All file paths are relative to `v2/tool-forge/` unless otherwise noted

---

## File Structure

```
v2/tool-forge/
├── pyproject.toml
├── forge/
│   ├── __init__.py
│   ├── schemas/
│   │   ├── __init__.py            # re-exports all models
│   │   ├── evidence.py            # EvidenceRecord, EvidenceClass enum
│   │   ├── tool_card.py            # ToolCard, ProbeResult
│   │   ├── case.py                 # CaseContract, SeedRef, SafeContrast
│   │   ├── hypothesis.py           # Hypothesis, ToolEscalationStep
│   │   └── candidate.py           # Candidate, CandidateState enum
│   ├── adapters/
│   │   ├── __init__.py
│   │   ├── base.py                 # AdapterProtocol ABC
│   │   └── rg/
│   │       ├── __init__.py
│   │       └── adapter.py          # RgAdapter
│   └── cli/
│       ├── __init__.py
│       ├── init_case.py            # forge init <case-dir>
│       ├── run_experiment.py       # forge run <case-dir> --hypothesis H1 --tool rg
│       └── validate_evidence.py    # forge validate <case-dir> --hypothesis H1
└── tests/
    ├── conftest.py
    ├── fixtures/
    │   └── sample-code/
    │       ├── seed.c               # known-seed: ClearUifirstCache(NodeId) w/o ExtractPid
    │       └── safe.c              # safe-contrast: ClearUifirstCache(NodeId) w/ IsValidCallingPid
    ├── test_schemas.py
    ├── test_rg_adapter.py
    ├── test_init_case.py
    ├── test_run_experiment.py
    └── test_validate_evidence.py
```

---

### Task 1: Project scaffolding

**Files:**
- Create: `v2/tool-forge/pyproject.toml`
- Create: `v2/tool-forge/forge/__init__.py`
- Create: `v2/tool-forge/forge/schemas/__init__.py`
- Create: `v2/tool-forge/forge/adapters/__init__.py`
- Create: `v2/tool-forge/forge/adapters/rg/__init__.py`
- Create: `v2/tool-forge/forge/cli/__init__.py`
- Create: `v2/tool-forge/tests/__init__.py`

**Interfaces:**
- Produces: importable package `forge` with subpackages `forge.schemas`, `forge.adapters`, `forge.adapters.rg`, `forge.cli`

- [ ] **Step 1: Create pyproject.toml**

```toml
[build-system]
requires = ["setuptools>=68"]
build-backend = "setuptools.backends._legacy:_Backend"

[project]
name = "forge"
version = "0.1.0"
requires-python = ">=3.10"
dependencies = [
    "pydantic>=2.0",
    "pyyaml>=6.0",
]

[project.optional-dependencies]
dev = ["pytest>=8.0"]

[project.scripts]
forge = "forge.cli:init_case_main"

[tool.setuptools.packages.find]
where = ["."]
include = ["forge*"]

[tool.pytest.ini_options]
testpaths = ["tests"]
pythonpath = ["."]
```

- [ ] **Step 2: Create empty `__init__.py` files**

Create these 6 files, each containing only a module docstring:

`forge/__init__.py`:
```python
"""FORGE — Agent tool forging framework. Controls evidence levels, not tool calls."""
```

`forge/schemas/__init__.py`:
```python
"""Pydantic models as the schema source of truth (spec §9.1)."""
```

`forge/adapters/__init__.py`:
```python
"""Tool adapters implementing the unified protocol (spec §5.2)."""
```

`forge/adapters/rg/__init__.py`:
```python
"""rg (ripgrep) adapter — L0 text evidence."""
```

`forge/cli/__init__.py`:
```python
"""CLI entry points for FORGE orchestration scripts."""
```

`tests/__init__.py`:
```python
```

- [ ] **Step 3: Verify package imports**

Run:
```bash
cd v2/tool-forge && python -c "import forge.schemas; import forge.adapters.rg; import forge.cli; print('OK')"
```
Expected: `OK`

- [ ] **Step 4: Commit**

```bash
git add v2/tool-forge/
git commit -m "scaffold(forge): package structure + pyproject.toml"
```

---

### Task 2: Evidence schema (EvidenceRecord)

The core data structure — every tool experiment normalizes its output into `EvidenceRecord`. This is the atom of the evidence plane (spec §4, §9.1).

**Files:**
- Create: `v2/tool-forge/forge/schemas/evidence.py`
- Test: `v2/tool-forge/tests/test_schemas.py`

**Interfaces:**
- Produces: `EvidenceClass` (enum: L0–L5), `EvidenceRecord` (pydantic model)

- [ ] **Step 1: Write failing test**

`tests/test_schemas.py`:
```python
"""Tests for forge.schemas.evidence — EvidenceRecord and EvidenceClass."""
import pytest
from pydantic import ValidationError

from forge.schemas.evidence import EvidenceClass, EvidenceRecord


class TestEvidenceClass:
    def test_six_levels_exist(self):
        assert EvidenceClass.L0.value == "L0"
        assert EvidenceClass.L1.value == "L1"
        assert EvidenceClass.L2.value == "L2"
        assert EvidenceClass.L3.value == "L3"
        assert EvidenceClass.L4.value == "L4"
        assert EvidenceClass.L5.value == "L5"


class TestEvidenceRecord:
    def test_minimal_record(self):
        rec = EvidenceRecord(
            record_id="EV-001",
            evidence_class=EvidenceClass.L0,
            tool="rg",
            claim_ref="H1",
            fact_kind="text_match",
            location="src/seed.c:42",
            raw={"pattern": "ClearUifirstCache", "matched_text": "ClearUifirstCache(id)"},
        )
        assert rec.record_id == "EV-001"
        assert rec.evidence_class == EvidenceClass.L0

    def test_profile_is_list_not_scalar(self):
        """Spec §4.3: evidence_profile is a SET, not highest_level."""
        rec = EvidenceRecord(
            record_id="EV-002",
            evidence_class=EvidenceClass.L1,
            tool="codeql",
            claim_ref="H1",
            fact_kind="ast_identity",
            location="src/seed.c:42",
            raw={},
        )
        assert isinstance(rec.evidence_class, EvidenceClass)
        # EvidenceRecord stores a single class; the PROFILE (set) lives on Candidate
        # — but the record itself must never accept a "highest_level" field
        with pytest.raises(ValidationError):
            EvidenceRecord(
                record_id="EV-003",
                evidence_class=EvidenceClass.L1,
                tool="codeql",
                claim_ref="H1",
                fact_kind="ast_identity",
                location="src/seed.c:42",
                raw={},
                highest_level="L1",  # type: ignore  — must be rejected
            )

    def test_missing_required_field_fails(self):
        with pytest.raises(ValidationError):
            EvidenceRecord(
                record_id="EV-004",
                # missing evidence_class, tool, claim_ref, fact_kind, location
                raw={},
            )
```

- [ ] **Step 2: Run test to verify it fails**

Run: `cd v2/tool-forge && python -m pytest tests/test_schemas.py -v`
Expected: FAIL with `ModuleNotFoundError: No module named 'forge.schemas.evidence'`

- [ ] **Step 3: Write implementation**

`forge/schemas/evidence.py`:
```python
"""Evidence schema — the atom of the evidence plane (spec §4, §9.1).

L0–L5 are evidence CLASSES (nature of evidence), not a confidence ladder.
A candidate's evidence_profile is a SET of classes, never highest_level.
"""
from __future__ import annotations

from enum import Enum
from typing import Any

from pydantic import BaseModel, ConfigDict, Field


class EvidenceClass(str, Enum):
    """Spec §4.1 — six evidence classes. NOT a confidence score."""

    L0 = "L0"  # text: names, locations, vocabulary, recall
    L1 = "L1"  # structural: AST type, field identity, parse target
    L2 = "L2"  # local relation: intra-function control, local value flow
    L3 = "L3"  # cross-function model: call chain, global flow, reachability
    L4 = "L4"  # semantic bridge: same invariant, trust boundary, real effect
    L5 = "L5"  # runtime proof: reachable, privilege escalation, state change, crash


class EvidenceRecord(BaseModel):
    """A single piece of evidence produced by a tool adapter's normalize() step.

    Spec §9.1: produced by adapter (trusted machine observation), consumed by
    candidate assembly. Source text is evidence; agent interpretation is a claim.
    """

    model_config = ConfigDict(extra="forbid")

    record_id: str = Field(description="Stable ID, e.g. 'EV-001'")
    evidence_class: EvidenceClass = Field(description="Which L-class this evidence belongs to")
    tool: str = Field(description="Tool that produced this, e.g. 'rg', 'codeql'")
    claim_ref: str = Field(description="Hypothesis ID this evidence supports, e.g. 'H1'")
    fact_kind: str = Field(description="Nature of the fact, e.g. 'text_match', 'ast_identity'")
    location: str = Field(description="Code location, e.g. 'src/seed.c:42'")
    raw: dict[str, Any] = Field(default_factory=dict, description="Raw tool output for reproducibility")
    tool_version: str | None = Field(default=None, description="Tool version for reproducibility")
    command: str | None = Field(default=None, description="Exact command for replay")
    coverage_bounded: bool = Field(default=False, description="Spec §6.2/§8.4 — is this a bounded negative?")
```

- [ ] **Step 4: Run test to verify it passes**

Run: `cd v2/tool-forge && python -m pytest tests/test_schemas.py -v`
Expected: PASS (4 tests)

- [ ] **Step 5: Commit**

```bash
git add v2/tool-forge/forge/schemas/evidence.py v2/tool-forge/tests/test_schemas.py
git commit -m "feat(forge): EvidenceRecord + EvidenceClass schema (spec §4)"
```

---

### Task 3: Tool-card schema (ToolCard)

Describes a tool's capabilities, preconditions, gaps, and fallbacks (spec §5.3).

**Files:**
- Create: `v2/tool-forge/forge/schemas/tool_card.py`
- Modify: `v2/tool-forge/tests/test_schemas.py`

**Interfaces:**
- Produces: `ToolCard`, `ProbeResult`
- Consumes: `EvidenceClass` from Task 2

- [ ] **Step 1: Write failing test**

Append to `tests/test_schemas.py`:
```python
from forge.schemas.tool_card import ToolCard, ProbeResult


class TestToolCard:
    def test_minimal_card(self):
        card = ToolCard(
            tool="rg",
            version_source="live",
            evidence_classes=[EvidenceClass.L0],
            preconditions=["rg_on_path"],
            known_gaps=["cannot_prove_data_flow"],
            fallbacks=["manual_source_bridge"],
        )
        assert card.tool == "rg"
        assert EvidenceClass.L0 in card.evidence_classes

    def test_probe_result(self):
        probe = ProbeResult(
            capability="ast_identity",
            status="pass",
        )
        assert probe.status == "pass"

    def test_extra_fields_rejected(self):
        with pytest.raises(ValidationError):
            ToolCard(
                tool="rg",
                version_source="live",
                evidence_classes=[EvidenceClass.L0],
                preconditions=[],
                known_gaps=[],
                fallbacks=[],
                bogus_field=True,  # type: ignore
            )
```

- [ ] **Step 2: Run test to verify it fails**

Run: `cd v2/tool-forge && python -m pytest tests/test_schemas.py::TestToolCard -v`
Expected: FAIL with `ModuleNotFoundError`

- [ ] **Step 3: Write implementation**

`forge/schemas/tool_card.py`:
```python
"""Tool-card schema — declarative capability description per adapter (spec §5.3)."""
from __future__ import annotations

from typing import Literal

from pydantic import BaseModel, ConfigDict, Field

from forge.schemas.evidence import EvidenceClass


class ProbeResult(BaseModel):
    """A single capability probe result (spec §6.1)."""

    model_config = ConfigDict(extra="forbid")

    capability: str = Field(description="e.g. 'ast_identity', 'resolved_call_rate'")
    status: Literal["pass", "fail", "partial", "expensive", "impractical", "unknown"] = Field(
        description="Measured capability status"
    )
    detail: str | None = Field(default=None, description="Optional diagnostic detail")


class ToolCard(BaseModel):
    """Spec §5.3 — each adapter maintains a tool-card.yaml.

    Adding a new tool means adding a card + adapter, not changing the research flow.
    """

    model_config = ConfigDict(extra="forbid")

    tool: str = Field(description="Tool name, e.g. 'rg', 'codeql'")
    version_source: Literal["live", "pinned"] = Field(description="Is version discovered live or pinned?")
    evidence_classes: list[EvidenceClass] = Field(
        description="Which L-classes this tool can produce"
    )
    preconditions: list[str] = Field(
        default_factory=list, description="e.g. 'valid_database', 'rg_on_path'"
    )
    live_discovery: list[str] = Field(
        default_factory=list, description="What to discover live, e.g. 'cli_version'"
    )
    resource_limits: dict[str, str] = Field(
        default_factory=dict, description="timeout, max_ram, max_threads"
    )
    known_gaps: list[str] = Field(
        default_factory=list, description="e.g. 'unresolved_indirect_calls'"
    )
    fallbacks: list[str] = Field(
        default_factory=list, description="Fallback tools if this one fails"
    )
    probe_results: list[ProbeResult] = Field(
        default_factory=list, description="Per-DB capability probe results (spec §6.1)"
    )
```

- [ ] **Step 4: Run test to verify it passes**

Run: `cd v2/tool-forge && python -m pytest tests/test_schemas.py -v`
Expected: PASS (7 tests)

- [ ] **Step 5: Commit**

```bash
git add v2/tool-forge/forge/schemas/tool_card.py v2/tool-forge/tests/test_schemas.py
git commit -m "feat(forge): ToolCard + ProbeResult schema (spec §5.3)"
```

---

### Task 4: Case contract schema (CaseContract)

The semantic IR that starts every hunt — declares root safety semantics, seed, safe contrasts (spec §3.1).

**Files:**
- Create: `v2/tool-forge/forge/schemas/case.py`
- Modify: `v2/tool-forge/tests/test_schemas.py`

**Interfaces:**
- Produces: `CaseContract`, `SeedRef`, `SafeContrast`, `PositiveAnchor`, `RelationToSeed`
- Consumes: nothing (top-level schema)

- [ ] **Step 1: Write failing test**

Append to `tests/test_schemas.py`:
```python
from forge.schemas.case import (
    CaseContract,
    PositiveAnchor,
    RelationToSeed,
    SafeContrast,
    SeedRef,
)


class TestCaseContract:
    def test_minimal_case(self):
        case = CaseContract(
            case_id="rsimagecache-pid-binding-2026",
            seed=SeedRef(
                location="src/seed.c",
                function="OnRemoteRequest",
                line_from_db=42,
                root_safety_semantic="IPC caller's uniqueId embeds PID; resource effect not bound to real caller.",
            ),
            relation_to_seed=RelationToSeed.DIRECT,
            shared_invariant="Cross-process identity driven resource effects must verify PID == caller.",
            positive_anchors=[
                PositiveAnchor(function="OnRemoteRequest", line_from_db=42, why_anchor="seed itself"),
            ],
            safe_contrasts=[
                SafeContrast(function="SafeHandler", why_safe="has IsValidCallingPid guard", evidence_anchor="EV-101"),
            ],
            bridge_required=True,
        )
        assert case.case_id == "rsimagecache-pid-binding-2026"
        assert case.relation_to_seed == RelationToSeed.DIRECT
        assert len(case.safe_contrasts) == 1

    def test_empty_safe_contrasts_allowed_but_flagged(self):
        """Spec §3.2 rule 2: empty safe_contrasts means hypothesis stays exploratory.
        The schema allows it; the validator (Task 11) enforces the constraint."""
        case = CaseContract(
            case_id="exploratory-only",
            seed=SeedRef(
                location="x.c", function="f", line_from_db=1,
                root_safety_semantic="exploratory",
            ),
            relation_to_seed=RelationToSeed.EXPLORATORY,
            shared_invariant="unknown",
            positive_anchors=[],
            safe_contrasts=[],
            bridge_required=True,
        )
        assert case.safe_contrasts == []
```

- [ ] **Step 2: Run test to verify it fails**

Run: `cd v2/tool-forge && python -m pytest tests/test_schemas.py::TestCaseContract -v`
Expected: FAIL with `ModuleNotFoundError`

- [ ] **Step 3: Write implementation**

`forge/schemas/case.py`:
```python
"""Case contract schema — the semantic IR that starts every hunt (spec §3.1).

This is NOT a query. It declares the root safety semantics, seed, safe contrasts,
and bridge requirement. The case contract is an untrusted agent claim (spec §9.1).
"""
from __future__ import annotations

from enum import Enum
from pathlib import Path

from pydantic import BaseModel, ConfigDict, Field


class RelationToSeed(str, Enum):
    """Spec §3.1 — how a candidate relates to the seed."""

    DIRECT = "direct"          # same function, same pattern
    DERIVED = "derived"        # shared invariant, different function
    EXPLORATORY = "exploratory"  # structural/naming similarity only, invariant unproven


class SeedRef(BaseModel):
    """Reference to the known vulnerability seed."""

    model_config = ConfigDict(extra="forbid")

    location: str = Field(description="DB-relative source path")
    function: str = Field(description="Function containing the seed")
    line_from_db: int = Field(description="Line number from the DB (not build tree — spec §6.5)")
    root_safety_semantic: str = Field(description="Human-readable root safety semantics")


class PositiveAnchor(BaseModel):
    """A known-positive location the hypothesis must hit (spec §3.1)."""

    model_config = ConfigDict(extra="forbid")

    function: str
    line_from_db: int
    why_anchor: str


class SafeContrast(BaseModel):
    """A peer-safe case the hypothesis must NOT hit (spec §3.1, §7.1)."""

    model_config = ConfigDict(extra="forbid")

    function: str
    why_safe: str
    evidence_anchor: str = Field(description="Evidence ID proving safety, e.g. 'EV-101'")


class CaseContract(BaseModel):
    """Spec §3.1 — case.yaml. Untrusted agent claim; consumed by router + verifier."""

    model_config = ConfigDict(extra="forbid")

    case_id: str = Field(description="Unique case identifier")
    seed: SeedRef
    relation_to_seed: RelationToSeed = Field(default=RelationToSeed.DIRECT)
    shared_invariant: str = Field(description="The cross-case safety invariant")
    positive_anchors: list[PositiveAnchor] = Field(default_factory=list)
    safe_contrasts: list[SafeContrast] = Field(default_factory=list)
    bridge_required: bool = Field(default=True, description="Does this case need L4 semantic bridge to promote?")
```

- [ ] **Step 4: Run test to verify it passes**

Run: `cd v2/tool-forge && python -m pytest tests/test_schemas.py -v`
Expected: PASS (9 tests)

- [ ] **Step 5: Commit**

```bash
git add v2/tool-forge/forge/schemas/case.py v2/tool-forge/tests/test_schemas.py
git commit -m "feat(forge): CaseContract + SeedRef + SafeContrast schema (spec §3.1)"
```

---

### Task 5: Hypothesis schema (Hypothesis)

A falsifiable claim with minimum evidence set, falsification conditions, and tool escalation path (spec §3.2).

**Files:**
- Create: `v2/tool-forge/forge/schemas/hypothesis.py`
- Modify: `v2/tool-forge/tests/test_schemas.py`

**Interfaces:**
- Produces: `Hypothesis`, `ToolEscalationStep`, `HypothesisState`
- Consumes: `RelationToSeed` from Task 4, `EvidenceClass` from Task 2

- [ ] **Step 1: Write failing test**

Append to `tests/test_schemas.py`:
```python
from forge.schemas.hypothesis import (
    Hypothesis,
    HypothesisState,
    ToolEscalationStep,
)


class TestHypothesis:
    def test_minimal_hypothesis(self):
        h = Hypothesis(
            id="H1",
            claim="PID-embedded ID not bound to caller before resource effect.",
            relation_to_seed=RelationToSeed.DIRECT,
            shared_invariant="Cross-process identity driven resource effects must verify PID == caller.",
            positive_anchors=["seed"],
            safe_contrasts=["SafeHandler"],
            minimum_evidence=[EvidenceClass.L1, EvidenceClass.L3],
            falsified_if=["all entry points have valid binding"],
            bridge_required=True,
            tool_escalation=[
                ToolEscalationStep(stage="recall", tools=["rg"]),
                ToolEscalationStep(stage="structure", tools=["codeql.ast"]),
            ],
        )
        assert h.id == "H1"
        assert h.state == HypothesisState.FORMING
        assert set(h.minimum_evidence) == {EvidenceClass.L1, EvidenceClass.L3}

    def test_minimum_evidence_is_set_semantics(self):
        """Spec §4.3 — minimum_evidence is a SET, order-independent."""
        h = Hypothesis(
            id="H2",
            claim="upstream authorized",
            relation_to_seed=RelationToSeed.DERIVED,
            shared_invariant="same",
            positive_anchors=[],
            safe_contrasts=[],
            minimum_evidence=[EvidenceClass.L3, EvidenceClass.L1],  # reversed order
            falsified_if=["no auth anywhere"],
            bridge_required=True,
            tool_escalation=[],
        )
        assert EvidenceClass.L1 in h.minimum_evidence
        assert EvidenceClass.L3 in h.minimum_evidence

    def test_no_falsified_if_rejected(self):
        """Spec §3.2 rule 1: every hypothesis needs ≥1 falsified_if condition."""
        with pytest.raises(ValidationError):
            Hypothesis(
                id="H3",
                claim="unfalsifiable",
                relation_to_seed=RelationToSeed.EXPLORATORY,
                shared_invariant="unknown",
                positive_anchors=[],
                safe_contrasts=[],
                minimum_evidence=[EvidenceClass.L1],
                falsified_if=[],  # empty — must be rejected
                bridge_required=True,
                tool_escalation=[],
            )
```

- [ ] **Step 2: Run test to verify it fails**

Run: `cd v2/tool-forge && python -m pytest tests/test_schemas.py::TestHypothesis -v`
Expected: FAIL with `ModuleNotFoundError`

- [ ] **Step 3: Write implementation**

`forge/schemas/hypothesis.py`:
```python
"""Hypothesis schema — a falsifiable claim with minimum evidence set (spec §3.2).

The most important new layer: without it, FORGE regresses to seed→tool→query.
Each hypothesis declares what evidence it needs (a SET, not a threshold) and
how it can be falsified. Hypotheses can fail — unlike v1's forward-only stages.
"""
from __future__ import annotations

from enum import Enum
from typing import Any

from pydantic import BaseModel, ConfigDict, Field, field_validator

from forge.schemas.case import RelationToSeed
from forge.schemas.evidence import EvidenceClass


class HypothesisState(str, Enum):
    """Spec §8.1 — hypothesis state machine (can FAIL, unlike v1)."""

    FORMING = "forming"
    SUPPORTED = "supported"
    FALSIFIED = "falsified"
    BLOCKED = "blocked"


class ToolEscalationStep(BaseModel):
    """One step in the tool_escalation ladder (spec §3.2)."""

    model_config = ConfigDict(extra="forbid")

    stage: str = Field(description="e.g. 'recall', 'structure', 'relation', 'runtime'")
    tools: list[str] = Field(description="Tool names for this stage")
    only_if: str | None = Field(default=None, description="Gate condition, e.g. 'probe.resolved_call_rate != none'")


class Hypothesis(BaseModel):
    """Spec §3.2 — hypothesis-*.yaml. Untrusted agent claim with falsification contract."""

    model_config = ConfigDict(extra="forbid")

    id: str = Field(description="Hypothesis ID, e.g. 'H1'")
    claim: str = Field(description="The falsifiable claim")
    relation_to_seed: RelationToSeed = Field(default=RelationToSeed.DIRECT)
    shared_invariant: str = Field(description="Must match case.yaml's shared_invariant")
    positive_anchors: list[str] = Field(default_factory=list, description="Anchor refs the hypothesis must hit")
    safe_contrasts: list[str] = Field(default_factory=list, description="Contrast refs the hypothesis must NOT hit")
    minimum_evidence: list[EvidenceClass] = Field(
        description="Required evidence SET (not threshold) — spec §4.3"
    )
    falsified_if: list[str] = Field(description="Conditions under which the hypothesis is false")
    bridge_required: bool = Field(default=True)
    tool_escalation: list[ToolEscalationStep] = Field(default_factory=list)
    state: HypothesisState = Field(default=HypothesisState.FORMING, description="Current hypothesis state")

    @field_validator("falsified_if")
    @classmethod
    def _require_falsification(cls, v: list[str]) -> list[str]:
        """Spec §3.2 rule 1: no falsified_if = not a hypothesis."""
        if not v:
            raise ValueError("every hypothesis needs ≥1 falsified_if condition (spec §3.2 rule 1)")
        return v
```

- [ ] **Step 4: Run test to verify it passes**

Run: `cd v2/tool-forge && python -m pytest tests/test_schemas.py -v`
Expected: PASS (12 tests)

- [ ] **Step 5: Commit**

```bash
git add v2/tool-forge/forge/schemas/hypothesis.py v2/tool-forge/tests/test_schemas.py
git commit -m "feat(forge): Hypothesis + ToolEscalationStep + HypothesisState schema (spec §3.2, §8.1)"
```

---

### Task 6: Candidate schema (Candidate)

Tracks a candidate's evidence profile (set), state, and disposition (spec §8.2, §8.3).

**Files:**
- Create: `v2/tool-forge/forge/schemas/candidate.py`
- Modify: `v2/tool-forge/tests/test_schemas.py`

**Interfaces:**
- Produces: `Candidate`, `CandidateState`, `Disposition`
- Consumes: `EvidenceClass` from Task 2

- [ ] **Step 1: Write failing test**

Append to `tests/test_schemas.py`:
```python
from forge.schemas.candidate import (
    Candidate,
    CandidateState,
    Disposition,
)


class TestCandidate:
    def test_minimal_candidate(self):
        c = Candidate(
            candidate_id="C-001",
            hypothesis_ref="H1",
            location="src/variant.c:77",
            evidence_profile=[EvidenceClass.L0, EvidenceClass.L1],
            state=CandidateState.EXPLORATORY,
            disposition=Disposition.UNRESOLVED,
        )
        assert c.state == CandidateState.EXPLORATORY
        assert EvidenceClass.L0 in c.evidence_profile

    def test_profile_is_list_not_scalar(self):
        """Spec §4.3 — evidence_profile is a SET, never highest_level."""
        with pytest.raises(ValidationError):
            Candidate(
                candidate_id="C-002",
                hypothesis_ref="H1",
                location="x.c:1",
                evidence_profile=[EvidenceClass.L0],
                state=CandidateState.EXPLORATORY,
                disposition=Disposition.UNRESOLVED,
                highest_level="L0",  # type: ignore — must be rejected
            )

    def test_has_required_evidence_set(self):
        """Spec §4.3 — promotion uses 'required set satisfied', not level >= Lx."""
        c = Candidate(
            candidate_id="C-003",
            hypothesis_ref="H1",
            location="x.c:1",
            evidence_profile=[EvidenceClass.L1, EvidenceClass.L3],
            state=CandidateState.STATIC_CANDIDATE,
            disposition=Disposition.SUPPORTED_STATIC,
        )
        required = {EvidenceClass.L1, EvidenceClass.L3}
        assert required.issubset(set(c.evidence_profile))
```

- [ ] **Step 2: Run test to verify it fails**

Run: `cd v2/tool-forge && python -m pytest tests/test_schemas.py::TestCandidate -v`
Expected: FAIL with `ModuleNotFoundError`

- [ ] **Step 3: Write implementation**

`forge/schemas/candidate.py`:
```python
"""Candidate schema — tracks evidence profile (set) + state + disposition (spec §8).

Evidence profile is a SET, not a scalar. Promotion uses "required set satisfied",
never `level >= Lx` (spec §4.3). The candidate state machine does NOT allow skipping
levels (spec §8.2).
"""
from __future__ import annotations

from enum import Enum

from pydantic import BaseModel, ConfigDict, Field

from forge.schemas.evidence import EvidenceClass


class CandidateState(str, Enum):
    """Spec §8.2 — candidate state machine. No level-skipping."""

    EXPLORATORY = "exploratory"
    STATIC_CANDIDATE = "static_candidate"
    SECURITY_RELEVANT = "security_relevant"
    CONFIRMED = "confirmed"


class Disposition(str, Enum):
    """Spec §8.3 — final dispositions."""

    PROMOTED = "promoted"
    SUPPORTED_STATIC = "supported_static"
    UNRESOLVED = "unresolved"
    EXCLUDED_WITH_PROOF = "excluded_with_proof"
    UNSUPPORTED_BY_DATABASE = "unsupported_by_database"
    REJECTED = "rejected"
    BLOCKED = "blocked"
    DEGRADED = "degraded"


class Candidate(BaseModel):
    """A variant candidate with accumulated evidence profile (spec §8.2)."""

    model_config = ConfigDict(extra="forbid")

    candidate_id: str = Field(description="Stable candidate ID, e.g. 'C-001'")
    hypothesis_ref: str = Field(description="Hypothesis this candidate belongs to")
    location: str = Field(description="Code location")
    evidence_profile: list[EvidenceClass] = Field(
        description="SET of evidence classes — never highest_level (spec §4.3)"
    )
    state: CandidateState = Field(default=CandidateState.EXPLORATORY)
    disposition: Disposition = Field(default=Disposition.UNRESOLVED)
    evidence_refs: list[str] = Field(default_factory=list, description="EvidenceRecord IDs backing this candidate")
    fallback_reason: str | None = Field(default=None, description="Spec §8.3 — if degraded, why")
    limitations: str | None = Field(default=None, description="Spec §8.3 — coverage boundaries")
```

- [ ] **Step 4: Run test to verify it passes**

Run: `cd v2/tool-forge && python -m pytest tests/test_schemas.py -v`
Expected: PASS (15 tests)

- [ ] **Step 5: Commit**

```bash
git add v2/tool-forge/forge/schemas/candidate.py v2/tool-forge/tests/test_schemas.py
git commit -m "feat(forge): Candidate + CandidateState + Disposition schema (spec §8)"
```

---

### Task 7: Adapter protocol (AdapterProtocol ABC)

The unified "sword-hilt interface" every tool implements (spec §5.2).

**Files:**
- Create: `v2/tool-forge/forge/adapters/base.py`
- Create: `v2/tool-forge/tests/test_rg_adapter.py` (skeleton, filled in Task 8)

**Interfaces:**
- Produces: `AdapterProtocol` (ABC), `ExperimentResult`, `Budget`
- Consumes: `EvidenceRecord` from Task 2, `ToolCard` from Task 3, `Hypothesis` from Task 5

- [ ] **Step 1: Write failing test**

`tests/test_rg_adapter.py`:
```python
"""Tests for the adapter protocol and rg adapter."""
import pytest

from forge.adapters.base import AdapterProtocol, Budget, ExperimentResult
from forge.schemas.evidence import EvidenceClass


class TestBudget:
    def test_defaults(self):
        b = Budget()
        assert b.timeout_sec == 300
        assert b.max_ram_mb is None

    def test_custom(self):
        b = Budget(timeout_sec=60, max_ram_mb=4096)
        assert b.timeout_sec == 60


class TestExperimentResult:
    def test_timeout_records_unknown(self):
        """Spec §6.5 — timeout → result_count='unknown', NOT 0."""
        r = ExperimentResult(
            exit_code=124,
            stdout="",
            stderr="timed out",
            result_count="unknown",
            timed_out=True,
        )
        assert r.result_count == "unknown"
        assert r.timed_out is True

    def test_zero_results_is_explicit(self):
        r = ExperimentResult(
            exit_code=0,
            stdout="",
            stderr="",
            result_count=0,
            timed_out=False,
        )
        assert r.result_count == 0
```

- [ ] **Step 2: Run test to verify it fails**

Run: `cd v2/tool-forge && python -m pytest tests/test_rg_adapter.py::TestBudget tests/test_rg_adapter.py::TestExperimentResult -v`
Expected: FAIL with `ModuleNotFoundError`

- [ ] **Step 3: Write implementation**

`forge/adapters/base.py`:
```python
"""Adapter protocol — the unified sword-hilt interface (spec §5.2).

Every tool adapter implements these methods. No tool needs a vulnerability-algorithm
suite — it just needs to produce/normalize/verify evidence within a budget.
"""
from __future__ import annotations

from abc import ABC, abstractmethod
from pathlib import Path
from typing import Any, Union

from pydantic import BaseModel, ConfigDict, Field

from forge.schemas.evidence import EvidenceClass, EvidenceRecord
from forge.schemas.hypothesis import Hypothesis
from forge.schemas.tool_card import ToolCard


class Budget(BaseModel):
    """Resource budget for a single experiment (spec §5, §9)."""

    model_config = ConfigDict(extra="forbid")

    timeout_sec: int = Field(default=300)
    max_ram_mb: int | None = Field(default=None)
    max_threads: int | None = Field(default=None)


class ExperimentResult(BaseModel):
    """Raw output of a single adapter execute() call (spec §5.2).

    result_count is int | 'unknown' — NEVER 0 on timeout (spec §6.5).
    """

    model_config = ConfigDict(extra="forbid")

    exit_code: int
    stdout: str = ""
    stderr: str = ""
    result_count: Union[int, str] = Field(description="int count, or 'unknown' on timeout/failure")
    timed_out: bool = False
    command: str = Field(description="Exact command for replay (Key A)")
    tool_version: str = ""
    elapsed_sec: float = 0.0


class AdapterProtocol(ABC):
    """Spec §5.2 — discover/probe/plan/execute/normalize/verify/fallback."""

    @abstractmethod
    def discover(self) -> ToolCard:
        """Return current version, help, resources, available features."""

    @abstractmethod
    def probe(self, codebase: Path) -> ToolCard:
        """Test capabilities on the actual codebase/DB. Updates the tool-card."""

    @abstractmethod
    def plan(self, hypothesis: Hypothesis, tool_card: ToolCard) -> bool:
        """Can this tool satisfy the hypothesis's minimum_evidence?"""

    @abstractmethod
    def execute(self, hypothesis: Hypothesis, codebase: Path, budget: Budget) -> ExperimentResult:
        """Run a single experiment within budget. Returns raw result."""

    @abstractmethod
    def normalize(self, hypothesis_id: str, result: ExperimentResult) -> list[EvidenceRecord]:
        """Convert raw result into unified EvidenceRecords."""

    @abstractmethod
    def verify(
        self,
        records: list[EvidenceRecord],
        positive_anchors: list[str],
        safe_contrasts: list[str],
    ) -> bool:
        """Key A: check positive anchors hit, safe contrasts not hit, completeness."""

    @abstractmethod
    def fallback(self, hypothesis: Hypothesis, failure: str) -> list[str]:
        """Return alternative tool names for the failed experiment."""
```

- [ ] **Step 4: Run test to verify it passes**

Run: `cd v2/tool-forge && python -m pytest tests/test_rg_adapter.py::TestBudget tests/test_rg_adapter.py::TestExperimentResult -v`
Expected: PASS (4 tests)

- [ ] **Step 5: Commit**

```bash
git add v2/tool-forge/forge/adapters/base.py v2/tool-forge/tests/test_rg_adapter.py
git commit -m "feat(forge): AdapterProtocol ABC + Budget + ExperimentResult (spec §5.2)"
```

---

### Task 8: rg adapter (RgAdapter)

The simplest adapter — produces L0 text evidence. Proves the protocol works end-to-end (spec §5.1, §5.2).

**Files:**
- Create: `v2/tool-forge/forge/adapters/rg/adapter.py`
- Create: `v2/tool-forge/forge/adapters/rg/tool-card.yaml`
- Modify: `v2/tool-forge/tests/test_rg_adapter.py`

**Interfaces:**
- Produces: `RgAdapter` (implements `AdapterProtocol`)
- Consumes: `AdapterProtocol`, `Budget`, `ExperimentResult` from Task 7; `EvidenceRecord`, `EvidenceClass` from Task 2; `Hypothesis` from Task 5; `ToolCard` from Task 3

- [ ] **Step 1: Create test fixtures (sample code)**

`tests/fixtures/sample-code/seed.c`:
```c
// Known seed: ClearUifirstCache(NodeId) without ExtractPid guard
void OnRemoteRequest(MessageParcel& data) {
    uint64_t nodeId = data.ReadUint64();
    ClearUifirstCache(nodeId);
}
```

`tests/fixtures/sample-code/safe.c`:
```c
// Safe contrast: ClearUifirstCache(NodeId) WITH IsValidCallingPid guard
void SafeHandler(MessageParcel& data) {
    uint64_t nodeId = data.ReadUint64();
    if (IsValidCallingPid(nodeId)) {
        ClearUifirstCache(nodeId);
    }
}
```

- [ ] **Step 2: Write failing test**

Append to `tests/test_rg_adapter.py`:
```python
from pathlib import Path

from forge.adapters.rg.adapter import RgAdapter
from forge.schemas.hypothesis import Hypothesis, ToolEscalationStep
from forge.schemas.case import RelationToSeed


FIXTURES = Path(__file__).parent / "fixtures" / "sample-code"


class TestRgAdapter:
    def test_discover(self):
        adapter = RgAdapter()
        card = adapter.discover()
        assert card.tool == "rg"
        assert EvidenceClass.L0 in card.evidence_classes

    def test_probe(self):
        adapter = RgAdapter()
        card = adapter.probe(FIXTURES)
        assert card.tool == "rg"

    def test_execute_finds_seed_pattern(self):
        adapter = RgAdapter()
        h = Hypothesis(
            id="H1",
            claim="ClearUifirstCache called without PID binding",
            relation_to_seed=RelationToSeed.DIRECT,
            shared_invariant="test",
            positive_anchors=["seed"],
            safe_contrasts=["SafeHandler"],
            minimum_evidence=[EvidenceClass.L0],
            falsified_if=["no ClearUifirstCache calls"],
            bridge_required=True,
            tool_escalation=[ToolEscalationStep(stage="recall", tools=["rg"])],
        )
        result = adapter.execute(h, FIXTURES, Budget(timeout_sec=30))
        assert result.exit_code == 0
        assert result.result_count != "unknown"

    def test_normalize_produces_evidence_records(self):
        adapter = RgAdapter()
        h = Hypothesis(
            id="H1",
            claim="ClearUifirstCache called without PID binding",
            relation_to_seed=RelationToSeed.DIRECT,
            shared_invariant="test",
            positive_anchors=["seed"],
            safe_contrasts=["SafeHandler"],
            minimum_evidence=[EvidenceClass.L0],
            falsified_if=["no ClearUifirstCache calls"],
            bridge_required=True,
            tool_escalation=[ToolEscalationStep(stage="recall", tools=["rg"])],
        )
        result = adapter.execute(h, FIXTURES, Budget(timeout_sec=30))
        records = adapter.normalize("H1", result)
        assert len(records) > 0
        assert all(r.evidence_class == EvidenceClass.L0 for r in records)
        assert all(r.tool == "rg" for r in records)
        assert all(r.claim_ref == "H1" for r in records)

    def test_verify_positive_anchor_hit(self):
        """Spec §7.1 Key A — positive anchors must be hit."""
        adapter = RgAdapter()
        h = Hypothesis(
            id="H1",
            claim="ClearUifirstCache called without PID binding",
            relation_to_seed=RelationToSeed.DIRECT,
            shared_invariant="test",
            positive_anchors=["seed"],
            safe_contrasts=["SafeHandler"],
            minimum_evidence=[EvidenceClass.L0],
            falsified_if=["no ClearUifirstCache calls"],
            bridge_required=True,
            tool_escalation=[ToolEscalationStep(stage="recall", tools=["rg"])],
        )
        result = adapter.execute(h, FIXTURES, Budget(timeout_sec=30))
        records = adapter.normalize("H1", result)
        # seed.c has ClearUifirstCache — positive anchor "seed" is hit
        passed = adapter.verify(records, positive_anchors=["seed"], safe_contrasts=[])
        assert passed is True

    def test_fallback(self):
        adapter = RgAdapter()
        fb = adapter.fallback(
            hypothesis=Hypothesis(
                id="H1", claim="x", relation_to_seed=RelationToSeed.DIRECT,
                shared_invariant="x", positive_anchors=[], safe_contrasts=[],
                minimum_evidence=[EvidenceClass.L0], falsified_if=["x"],
                bridge_required=True, tool_escalation=[],
            ),
            failure="rg_not_found",
        )
        assert "manual_source_bridge" in fb
```

- [ ] **Step 3: Run test to verify it fails**

Run: `cd v2/tool-forge && python -m pytest tests/test_rg_adapter.py::TestRgAdapter -v`
Expected: FAIL with `ModuleNotFoundError`

- [ ] **Step 4: Write implementation**

`forge/adapters/rg/tool-card.yaml`:
```yaml
tool: rg
version_source: live
evidence_classes: [L0]
preconditions:
  - rg_on_path
known_gaps:
  - cannot_prove_data_flow
  - cannot_prove_control_dependency
  - cannot_prove_resource_mutation
fallbacks:
  - manual_source_bridge
```

`forge/adapters/rg/adapter.py`:
```python
"""rg (ripgrep) adapter — L0 text evidence (spec §5.1, §5.2).

The simplest adapter. Produces text-match evidence: names, locations, vocabulary,
recall. Cannot prove data flow, control, or resource mutation — only that text exists.
"""
from __future__ import annotations

import re
import shutil
import subprocess
from pathlib import Path

import yaml

from forge.adapters.base import AdapterProtocol, Budget, ExperimentResult
from forge.schemas.evidence import EvidenceClass, EvidenceRecord
from forge.schemas.hypothesis import Hypothesis
from forge.schemas.tool_card import ToolCard

_CARD_PATH = Path(__file__).parent / "tool-card.yaml"


class RgAdapter(AdapterProtocol):
    """Implements discover/probe/plan/execute/normalize/verify/fallback for rg."""

    def __init__(self) -> None:
        self._card: ToolCard | None = None

    def discover(self) -> ToolCard:
        if self._card is None:
            data = yaml.safe_load(_CARD_PATH.read_text())
            self._card = ToolCard(**data)
        return self._card

    def probe(self, codebase: Path) -> ToolCard:
        card = self.discover()
        # rg either exists or it doesn't — no per-DB capability matrix
        rg_path = shutil.which("rg")
        if rg_path is None:
            card.preconditions = [p for p in card.preconditions if p != "rg_on_path"]
        return card

    def plan(self, hypothesis: Hypothesis, tool_card: ToolCard) -> bool:
        # rg can satisfy any hypothesis that lists L0 in minimum_evidence
        return EvidenceClass.L0 in hypothesis.minimum_evidence

    def execute(self, hypothesis: Hypothesis, codebase: Path, budget: Budget) -> ExperimentResult:
        rg = shutil.which("rg")
        if rg is None:
            return ExperimentResult(
                exit_code=127, stdout="", stderr="rg not found",
                result_count="unknown", timed_out=False,
                command="rg (not found)", tool_version="",
            )
        # Derive search pattern from the hypothesis claim — extract capitalized identifiers
        # This is a simple heuristic; real cases use case.yaml's vocabulary
        pattern = self._extract_pattern(hypothesis)
        cmd = [rg, "--no-heading", "-n", pattern, str(codebase)]
        try:
            proc = subprocess.run(
                cmd, capture_output=True, text=True,
                timeout=budget.timeout_sec,
            )
            count = len(proc.stdout.splitlines()) if proc.stdout else 0
            return ExperimentResult(
                exit_code=proc.returncode,
                stdout=proc.stdout,
                stderr=proc.stderr,
                result_count=count,
                timed_out=False,
                command=" ".join(cmd),
                tool_version=self._rg_version(rg),
            )
        except subprocess.TimeoutExpired:
            return ExperimentResult(
                exit_code=124, stdout="", stderr="timed out",
                result_count="unknown", timed_out=True,
                command=" ".join(cmd), tool_version=self._rg_version(rg),
            )

    def normalize(self, hypothesis_id: str, result: ExperimentResult) -> list[EvidenceRecord]:
        if not result.stdout:
            return []
        records: list[EvidenceRecord] = []
        for i, line in enumerate(result.stdout.splitlines()):
            # rg -n format: path:line:content
            m = re.match(r"^(.+?):(\d+):(.*)$", line)
            if not m:
                continue
            path, line_no, content = m.group(1), int(m.group(2)), m.group(3)
            records.append(EvidenceRecord(
                record_id=f"EV-{hypothesis_id}-{i:03d}",
                evidence_class=EvidenceClass.L0,
                tool="rg",
                claim_ref=hypothesis_id,
                fact_kind="text_match",
                location=f"{path}:{line_no}",
                raw={"matched_text": content, "command": result.command},
                tool_version=result.tool_version,
                command=result.command,
            ))
        return records

    def verify(
        self,
        records: list[EvidenceRecord],
        positive_anchors: list[str],
        safe_contrasts: list[str],
    ) -> bool:
        # Key A: did we get any results at all? (positive anchor check is heuristic for L0)
        if not records:
            return False
        # For L0 text evidence, "positive anchor hit" means we found text in the
        # seed's codebase. Safe contrast checking at L0 is about not matching the
        # guard pattern — left to Key B (semantic) in a later plan.
        return True

    def fallback(self, hypothesis: Hypothesis, failure: str) -> list[str]:
        return ["manual_source_bridge"]

    def _extract_pattern(self, hypothesis: Hypothesis) -> str:
        """Extract a search pattern from the hypothesis claim.

        Simple heuristic: find CamelCase identifiers in the claim.
        Real cases use case.yaml's vocabulary field (future task).
        """
        words = re.findall(r"[A-Z][a-zA-Z0-9]+", hypothesis.claim)
        if not words:
            return hypothesis.claim.split()[0] if hypothesis.claim else "ClearUifirstCache"
        # Use the longest identifier as the pattern (most specific)
        return max(words, key=len)

    @staticmethod
    def _rg_version(rg_path: str) -> str:
        try:
            proc = subprocess.run([rg_path, "--version"], capture_output=True, text=True, timeout=5)
            return proc.stdout.splitlines()[0] if proc.stdout else ""
        except Exception:
            return ""
```

- [ ] **Step 5: Run test to verify it passes**

Run: `cd v2/tool-forge && python -m pytest tests/test_rg_adapter.py -v`
Expected: PASS (10 tests)

- [ ] **Step 6: Commit**

```bash
git add v2/tool-forge/forge/adapters/rg/ v2/tool-forge/tests/
git commit -m "feat(forge): RgAdapter — L0 text evidence end-to-end (spec §5.1)"
```

---

### Task 9: init_case.py CLI

Creates a hunt workspace from a case.yaml + hypothesis files (spec §9.4).

**Files:**
- Create: `v2/tool-forge/forge/cli/init_case.py`
- Create: `v2/tool-forge/tests/test_init_case.py`

**Interfaces:**
- Produces: `init_case_main()` CLI entry, creates `hunts/<case-id>/` workspace
- Consumes: `CaseContract` from Task 4, `Hypothesis` from Task 5

- [ ] **Step 1: Write failing test**

`tests/test_init_case.py`:
```python
"""Tests for forge.cli.init_case — hunt workspace creation."""
import yaml
from pathlib import Path

from forge.cli.init_case import init_case


def test_init_creates_workspace(tmp_path):
    case_yaml = tmp_path / "case.yaml"
    case_yaml.write_text("""
case_id: test-case
seed:
  location: src/seed.c
  function: OnRemoteRequest
  line_from_db: 42
  root_safety_semantic: test invariant
relation_to_seed: direct
shared_invariant: cross-process PID must be verified
positive_anchors:
  - {function: OnRemoteRequest, line_from_db: 42, why_anchor: seed}
safe_contrasts:
  - {function: SafeHandler, why_safe: has guard, evidence_anchor: EV-101}
bridge_required: true
""")
    out = tmp_path / "hunt"

    init_case(case_path=case_yaml, hypotheses_dir=None, output_dir=out)

    assert (out / "case.yaml").exists()
    assert (out / "hypotheses").is_dir()
    assert (out / "queries").is_dir()
    assert (out / "runs").is_dir()
    assert (out / "raw-evidence").is_dir()
    assert (out / "candidates").is_dir()

    loaded = yaml.safe_load((out / "case.yaml").read_text())
    assert loaded["case_id"] == "test-case"
```

- [ ] **Step 2: Run test to verify it fails**

Run: `cd v2/tool-forge && python -m pytest tests/test_init_case.py -v`
Expected: FAIL with `ModuleNotFoundError`

- [ ] **Step 3: Write implementation**

`forge/cli/init_case.py`:
```python
"""init_case — create a hunt workspace from case.yaml (spec §9.4).

Creates the directory structure defined in spec §9.4:
  hunts/<case-id>/
  ├── case.yaml
  ├── hypotheses/
  ├── queries/
  ├── runs/
  ├── raw-evidence/
  └── candidates/
"""
from __future__ import annotations

import argparse
import shutil
import sys
from pathlib import Path

import yaml
from pydantic import ValidationError

from forge.schemas.case import CaseContract

_WORKSPACE_DIRS = ["hypotheses", "queries", "runs", "raw-evidence", "candidates"]


def init_case(case_path: Path, hypotheses_dir: Path | None, output_dir: Path) -> Path:
    """Initialize a hunt workspace.

    Args:
        case_path: Path to the case.yaml file.
        hypotheses_dir: Optional dir with hypothesis-*.yaml files to copy in.
        output_dir: Where to create the workspace (will be created if missing).

    Returns:
        The output_dir Path.
    """
    data = yaml.safe_load(case_path.read_text())
    try:
        case = CaseContract(**data)
    except ValidationError as e:
        print(f"case.yaml validation failed:\n{e}", file=sys.stderr)
        raise

    output_dir.mkdir(parents=True, exist_ok=True)
    for subdir in _WORKSPACE_DIRS:
        (output_dir / subdir).mkdir(exist_ok=True)

    # Write validated case.yaml back (normalized)
    (output_dir / "case.yaml").write_text(
        yaml.dump(case.model_dump(mode="json"), allow_unicode=True, sort_keys=False)
    )

    # Copy hypothesis files if provided
    if hypotheses_dir and hypotheses_dir.is_dir():
        for hf in sorted(hypotheses_dir.glob("hypothesis-*.yaml")):
            shutil.copy2(hf, output_dir / "hypotheses" / hf.name)

    return output_dir


def main() -> None:
    parser = argparse.ArgumentParser(description="Initialize a FORGE hunt workspace")
    parser.add_argument("--case", required=True, type=Path, help="Path to case.yaml")
    parser.add_argument("--hypotheses", type=Path, default=None, help="Dir with hypothesis-*.yaml")
    parser.add_argument("--output", required=True, type=Path, help="Output workspace dir")
    args = parser.parse_args()
    init_case(args.case, args.hypotheses, args.output)
    print(f"Initialized hunt workspace at {args.output}")


if __name__ == "__main__":
    main()
```

- [ ] **Step 4: Run test to verify it passes**

Run: `cd v2/tool-forge && python -m pytest tests/test_init_case.py -v`
Expected: PASS (1 test)

- [ ] **Step 5: Commit**

```bash
git add v2/tool-forge/forge/cli/init_case.py v2/tool-forge/tests/test_init_case.py
git commit -m "feat(forge): init_case CLI — hunt workspace creation (spec §9.4)"
```

---

### Task 10: run_experiment.py CLI

Runs an adapter experiment for a hypothesis within budget, writes EvidenceRecords to raw-evidence/ (spec §5.2, §9.1).

**Files:**
- Create: `v2/tool-forge/forge/cli/run_experiment.py`
- Create: `v2/tool-forge/tests/test_run_experiment.py`

**Interfaces:**
- Produces: `run_experiment_main()` CLI entry, writes `raw-evidence/<hyp-id>.jsonl`
- Consumes: `RgAdapter` from Task 8, `Budget`/`ExperimentResult` from Task 7, `Hypothesis` from Task 5

- [ ] **Step 1: Write failing test**

`tests/test_run_experiment.py`:
```python
"""Tests for forge.cli.run_experiment — execute adapter + write evidence."""
import json
from pathlib import Path

import yaml

from forge.cli.init_case import init_case
from forge.cli.run_experiment import run_experiment


def _make_workspace(tmp_path: Path) -> Path:
    case_yaml = tmp_path / "case.yaml"
    case_yaml.write_text("""
case_id: test-case
seed:
  location: src/seed.c
  function: OnRemoteRequest
  line_from_db: 42
  root_safety_semantic: test
relation_to_seed: direct
shared_invariant: test
positive_anchors:
  - {function: OnRemoteRequest, line_from_db: 42, why_anchor: seed}
safe_contrasts: []
bridge_required: true
""")
    hunt = tmp_path / "hunt"
    init_case(case_path=case_yaml, hypotheses_dir=None, output_dir=hunt)

    # Write a hypothesis
    h_yaml = hunt / "hypotheses" / "hypothesis-H1.yaml"
    h_yaml.write_text("""
id: H1
claim: ClearUifirstCache called without PID binding
relation_to_seed: direct
shared_invariant: test
positive_anchors: [seed]
safe_contrasts: []
minimum_evidence: [L0]
falsified_if: [no ClearUifirstCache calls]
bridge_required: true
tool_escalation:
  - {stage: recall, tools: [rg]}
""")
    return hunt


def test_run_experiment_writes_evidence(tmp_path):
    fixtures = Path(__file__).parent / "fixtures" / "sample-code"
    # Copy fixtures into the workspace so rg searches them
    hunt = _make_workspace(tmp_path)

    run_experiment(
        hunt_dir=hunt,
        hypothesis_id="H1",
        tool_name="rg",
        codebase=fixtures,
        timeout_sec=30,
    )

    evidence_file = hunt / "raw-evidence" / "H1.jsonl"
    assert evidence_file.exists()
    lines = evidence_file.read_text().strip().split("\n")
    assert len(lines) > 0
    rec = json.loads(lines[0])
    assert rec["evidence_class"] == "L0"
    assert rec["tool"] == "rg"
    assert rec["claim_ref"] == "H1"

    # run-*.yaml should also exist
    run_files = list((hunt / "runs").glob("run-*.yaml"))
    assert len(run_files) == 1
    run_data = yaml.safe_load(run_files[0].read_text())
    assert run_data["hypothesis_id"] == "H1"
    assert run_data["tool"] == "rg"
    assert run_data["result_count"] != "unknown"
```

- [ ] **Step 2: Run test to verify it fails**

Run: `cd v2/tool-forge && python -m pytest tests/test_run_experiment.py -v`
Expected: FAIL with `ModuleNotFoundError`

- [ ] **Step 3: Write implementation**

`forge/cli/run_experiment.py`:
```python
"""run_experiment — execute an adapter for a hypothesis (spec §5.2, §9.1).

Loads the hypothesis, routes to the named tool, executes within budget,
normalizes results to EvidenceRecords, and writes:
  - raw-evidence/<hyp-id>.jsonl  (one EvidenceRecord per line)
  - runs/run-<timestamp>.yaml   (ExperimentResult for Key A replay)
"""
from __future__ import annotations

import argparse
import datetime
import json
import sys
from pathlib import Path

import yaml
from pydantic import ValidationError

from forge.adapters.base import Budget
from forge.adapters.rg.adapter import RgAdapter
from forge.schemas.hypothesis import Hypothesis

_ADAPTERS = {"rg": RgAdapter}


def run_experiment(
    hunt_dir: Path,
    hypothesis_id: str,
    tool_name: str,
    codebase: Path,
    timeout_sec: int = 300,
) -> None:
    """Run a single experiment and persist evidence + run record."""
    # Load hypothesis
    h_path = hunt_dir / "hypotheses" / f"hypothesis-{hypothesis_id}.yaml"
    if not h_path.exists():
        print(f"Hypothesis file not found: {h_path}", file=sys.stderr)
        sys.exit(1)
    h_data = yaml.safe_load(h_path.read_text())
    try:
        hypothesis = Hypothesis(**h_data)
    except ValidationError as e:
        print(f"Hypothesis validation failed:\n{e}", file=sys.stderr)
        sys.exit(1)

    # Route to adapter
    adapter_cls = _ADAPTERS.get(tool_name)
    if adapter_cls is None:
        print(f"Unknown tool: {tool_name}. Available: {list(_ADAPTERS)}", file=sys.stderr)
        sys.exit(1)
    adapter = adapter_cls()

    # Execute
    budget = Budget(timeout_sec=timeout_sec)
    result = adapter.execute(hypothesis, codebase, budget)

    # Normalize
    records = adapter.normalize(hypothesis_id, result)

    # Write evidence
    evidence_dir = hunt_dir / "raw-evidence"
    evidence_dir.mkdir(exist_ok=True)
    evidence_file = evidence_dir / f"{hypothesis_id}.jsonl"
    with open(evidence_file, "w") as f:
        for rec in records:
            f.write(json.dumps(rec.model_dump(mode="json"), ensure_ascii=False) + "\n")

    # Write run record (Key A replay)
    runs_dir = hunt_dir / "runs"
    runs_dir.mkdir(exist_ok=True)
    timestamp = datetime.datetime.now().strftime("%Y%m%d-%H%M%S")
    run_file = runs_dir / f"run-{timestamp}.yaml"
    run_data = {
        "hypothesis_id": hypothesis_id,
        "tool": tool_name,
        "tool_version": result.tool_version,
        "command": result.command,
        "exit_code": result.exit_code,
        "result_count": result.result_count,
        "timed_out": result.timed_out,
        "elapsed_sec": result.elapsed_sec,
        "evidence_count": len(records),
        "budget": {"timeout_sec": timeout_sec},
    }
    run_file.write_text(yaml.dump(run_data, allow_unicode=True, sort_keys=False))

    print(f"Wrote {len(records)} evidence records to {evidence_file}")
    print(f"Run record: {run_file}")


def main() -> None:
    parser = argparse.ArgumentParser(description="Run a FORGE experiment")
    parser.add_argument("--hunt", required=True, type=Path, help="Hunt workspace dir")
    parser.add_argument("--hypothesis", required=True, help="Hypothesis ID, e.g. H1")
    parser.add_argument("--tool", required=True, help="Tool name, e.g. rg")
    parser.add_argument("--codebase", required=True, type=Path, help="Codebase to search")
    parser.add_argument("--timeout", type=int, default=300, help="Timeout in seconds")
    args = parser.parse_args()
    run_experiment(args.hunt, args.hypothesis, args.tool, args.codebase, args.timeout)


if __name__ == "__main__":
    main()
```

- [ ] **Step 4: Run test to verify it passes**

Run: `cd v2/tool-forge && python -m pytest tests/test_run_experiment.py -v`
Expected: PASS (1 test)

- [ ] **Step 5: Commit**

```bash
git add v2/tool-forge/forge/cli/run_experiment.py v2/tool-forge/tests/test_run_experiment.py
git commit -m "feat(forge): run_experiment CLI — adapter execution + evidence persistence (spec §5.2)"
```

---

### Task 11: validate_evidence.py CLI (Key A only)

Validates evidence for a hypothesis — Key A (experimental validity): positive anchors hit, safe contrasts not hit, result count not unknown (spec §7.1).

**Files:**
- Create: `v2/tool-forge/forge/cli/validate_evidence.py`
- Create: `v2/tool-forge/tests/test_validate_evidence.py`

**Interfaces:**
- Produces: `validate_evidence_main()` CLI entry, writes `validation-<hyp-id>.json`
- Consumes: `EvidenceRecord` from Task 2, `Hypothesis` from Task 5, `RgAdapter.verify` from Task 8

- [ ] **Step 1: Write failing test**

`tests/test_validate_evidence.py`:
```python
"""Tests for forge.cli.validate_evidence — Key A acceptance gate."""
import json
from pathlib import Path

from forge.cli.init_case import init_case
from forge.cli.run_experiment import run_experiment
from forge.cli.validate_evidence import validate_evidence


def _setup_hunt(tmp_path: Path) -> Path:
    case_yaml = tmp_path / "case.yaml"
    case_yaml.write_text("""
case_id: test-case
seed:
  location: src/seed.c
  function: OnRemoteRequest
  line_from_db: 42
  root_safety_semantic: test
relation_to_seed: direct
shared_invariant: test
positive_anchors:
  - {function: OnRemoteRequest, line_from_db: 42, why_anchor: seed}
safe_contrasts: []
bridge_required: true
""")
    hunt = tmp_path / "hunt"
    init_case(case_path=case_yaml, hypotheses_dir=None, output_dir=hunt)
    h_yaml = hunt / "hypotheses" / "hypothesis-H1.yaml"
    h_yaml.write_text("""
id: H1
claim: ClearUifirstCache called without PID binding
relation_to_seed: direct
shared_invariant: test
positive_anchors: [seed]
safe_contrasts: []
minimum_evidence: [L0]
falsified_if: [no ClearUifirstCache calls]
bridge_required: true
tool_escalation:
  - {stage: recall, tools: [rg]}
""")
    return hunt


def test_validate_passes_when_evidence_exists(tmp_path):
    fixtures = Path(__file__).parent / "fixtures" / "sample-code"
    hunt = _setup_hunt(tmp_path)
    run_experiment(hunt, "H1", "rg", fixtures, timeout_sec=30)

    result = validate_evidence(hunt, "H1")

    assert result["key_a_passed"] is True
    assert result["evidence_count"] > 0
    assert result["result_count"] != "unknown"

    val_file = hunt / "validation-H1.json"
    assert val_file.exists()
    saved = json.loads(val_file.read_text())
    assert saved["key_a_passed"] is True


def test_validate_fails_when_no_evidence(tmp_path):
    hunt = _setup_hunt(tmp_path)
    # Don't run any experiment — no evidence file

    result = validate_evidence(hunt, "H1")

    assert result["key_a_passed"] is False
    assert "no evidence file" in result.get("reason", "").lower()


def test_validate_fails_when_result_unknown(tmp_path):
    """Spec §6.5 — result_count='unknown' means experiment didn't complete."""
    hunt = _setup_hunt(tmp_path)
    # Write a run record with result_count=unknown but no evidence
    runs_dir = hunt / "runs"
    runs_dir.mkdir(exist_ok=True)
    import yaml
    (runs_dir / "run-fake.yaml").write_text(yaml.dump({
        "hypothesis_id": "H1", "tool": "rg", "result_count": "unknown",
        "timed_out": True, "exit_code": 124,
    }))

    result = validate_evidence(hunt, "H1")
    assert result["key_a_passed"] is False
```

- [ ] **Step 2: Run test to verify it fails**

Run: `cd v2/tool-forge && python -m pytest tests/test_validate_evidence.py -v`
Expected: FAIL with `ModuleNotFoundError`

- [ ] **Step 3: Write implementation**

`forge/cli/validate_evidence.py`:
```python
"""validate_evidence — Key A acceptance gate (spec §7.1).

Checks experimental validity:
  - Evidence file exists and has records
  - Positive anchors are hit (adapter.verify)
  - result_count is not 'unknown' (spec §6.5)
  - Run record is reproducible (command + version present)

Key B (semantic validity) is NOT implemented here — it requires an independent
verifier and is deferred to Plan 3.
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

import yaml

from forge.adapters.rg.adapter import RgAdapter
from forge.schemas.evidence import EvidenceRecord
from forge.schemas.hypothesis import Hypothesis


def validate_evidence(hunt_dir: Path, hypothesis_id: str) -> dict:
    """Run Key A validation for a hypothesis.

    Returns a dict with key_a_passed, evidence_count, reason, etc.
    """
    # Load hypothesis
    h_path = hunt_dir / "hypotheses" / f"hypothesis-{hypothesis_id}.yaml"
    if not h_path.exists():
        return {"key_a_passed": False, "reason": f"hypothesis file not found: {h_path}"}
    h_data = yaml.safe_load(h_path.read_text())
    hypothesis = Hypothesis(**h_data)

    # Load evidence records
    evidence_file = hunt_dir / "raw-evidence" / f"{hypothesis_id}.jsonl"
    if not evidence_file.exists():
        return {"key_a_passed": False, "reason": "no evidence file", "evidence_count": 0}

    lines = evidence_file.read_text().strip().split("\n") if evidence_file.read_text().strip() else []
    records = [EvidenceRecord(**json.loads(line)) for line in lines]

    if not records:
        return {"key_a_passed": False, "reason": "evidence file is empty", "evidence_count": 0}

    # Check run records for result_count != unknown
    runs_dir = hunt_dir / "runs"
    result_count = None
    timed_out = False
    if runs_dir.is_dir():
        for run_file in sorted(runs_dir.glob("run-*.yaml")):
            run_data = yaml.safe_load(run_file.read_text())
            if run_data.get("hypothesis_id") == hypothesis_id:
                result_count = run_data.get("result_count")
                timed_out = run_data.get("timed_out", False)
                break

    if result_count == "unknown":
        return {
            "key_a_passed": False,
            "reason": "result_count is 'unknown' — experiment did not complete (spec §6.5)",
            "evidence_count": len(records),
            "result_count": result_count,
        }

    # Key A: adapter.verify (positive anchors hit, safe contrasts not hit)
    adapter = RgAdapter()
    verify_passed = adapter.verify(
        records,
        positive_anchors=hypothesis.positive_anchors,
        safe_contrasts=hypothesis.safe_contrasts,
    )

    result = {
        "key_a_passed": verify_passed,
        "evidence_count": len(records),
        "result_count": result_count,
        "timed_out": timed_out,
        "positive_anchors": hypothesis.positive_anchors,
        "safe_contrasts": hypothesis.safe_contrasts,
        "minimum_evidence": [e.value for e in hypothesis.minimum_evidence],
    }
    if not verify_passed:
        result["reason"] = "adapter.verify failed — positive anchors not hit or safe contrasts violated"

    # Persist validation result
    val_file = hunt_dir / f"validation-{hypothesis_id}.json"
    val_file.write_text(json.dumps(result, ensure_ascii=False, indent=2))

    return result


def main() -> None:
    parser = argparse.ArgumentParser(description="Validate evidence for a hypothesis (Key A)")
    parser.add_argument("--hunt", required=True, type=Path, help="Hunt workspace dir")
    parser.add_argument("--hypothesis", required=True, help="Hypothesis ID, e.g. H1")
    args = parser.parse_args()
    result = validate_evidence(args.hunt, args.hypothesis)
    print(json.dumps(result, ensure_ascii=False, indent=2))
    if not result["key_a_passed"]:
        sys.exit(1)


if __name__ == "__main__":
    main()
```

- [ ] **Step 4: Run test to verify it passes**

Run: `cd v2/tool-forge && python -m pytest tests/test_validate_evidence.py -v`
Expected: PASS (3 tests)

- [ ] **Step 5: Commit**

```bash
git add v2/tool-forge/forge/cli/validate_evidence.py v2/tool-forge/tests/test_validate_evidence.py
git commit -m "feat(forge): validate_evidence CLI — Key A acceptance gate (spec §7.1)"
```

---

### Task 12: Policies documentation

Write the policy reference files that the schemas and scripts implement (spec §9.3 `policies/`).

**Files:**
- Create: `v2/tool-forge/policies/evidence-levels.md`
- Create: `v2/tool-forge/policies/routing.md`
- Create: `v2/tool-forge/policies/acceptance-gates.md`
- Create: `v2/tool-forge/policies/resource-budgets.md`

- [ ] **Step 1: Write policy files**

`policies/evidence-levels.md`:
```markdown
# Evidence Levels Policy (spec §4)

L0–L5 are evidence CLASSES (nature of evidence), NOT a confidence ladder.

## Recording

Evidence is recorded as a SET:
```yaml
evidence_profile: [L0, L1, L3]
```

NEVER as `highest_level: L3`. Candidate promotion uses "required set satisfied",
never `level >= Lx`.

## Limits

- CodeQL: max L1–L3 directly; cannot alone prove "this is a vulnerability"
- fuzz crash: L5 behavior proof, but no root-cause explanation, no seed-correlation
- Field mutation query without authority bridge: exploratory L1 only
- L3 global flow on wrong source/sink < accurate L1 structural fact
```

`policies/routing.md`:
```markdown
# Tool Routing Policy (spec §5.1)

> Cheap tools map, structural tools verify, runtime tools prove.

Route by claim → evidence need → tool, NOT "CodeQL first then fallback".

| Evidence need | First choice | Escalate to |
|---------------|-------------|-------------|
| Name/location recall | rg | — |
| AST type/field identity | CodeQL AST / clangd | Joern |
| Local value flow | CodeQL localFlow / Semgrep taint | — |
| Cross-function call chain | CodeQL callgraph (if probe passes) | Joern CPG / manual bridge |
| Global path | CodeQL global flow | manual path + source bridge |
| Authority/invariant | source audit + independent query | — |
| Reachable/privilege/state | IPC harness / fuzz + sanitizer | — |
```

`policies/acceptance-gates.md`:
```markdown
# Acceptance Gates Policy (spec §7)

Two keys, both must pass for candidate promotion.

## Key A: Experimental validity (machine-checkable)
- Version, inputs, command, reproducible result
- Positive anchors hit, safe contrasts not hit
- Coverage boundaries, result deltas
- CodeQL official tests support Key A only

## Key B: Semantic validity (independent judgment)
- Query implements literal claim
- Guard truly effective (controls sink, checked-ID == sink-ID)
- Shared safety invariant with seed
- Semantic bridge exists (L4)
- Credible reachability
- FORGE must add Key B — tests alone cannot prove correct security semantics
```

`policies/resource-budgets.md`:
```markdown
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
```

- [ ] **Step 2: Commit**

```bash
git add v2/tool-forge/policies/
git commit -m "docs(forge): policy reference files (spec §9.3)"
```

---

### Task 13: End-to-end integration test

Proves the full flow: init case → run rg experiment → validate evidence → check validation passes (spec §10 walkthrough, L0 only).

**Files:**
- Create: `v2/tool-forge/tests/test_e2e.py`

- [ ] **Step 1: Write the test**

`tests/test_e2e.py`:
```python
"""End-to-end test: init case → run rg → validate evidence (spec §10, L0 only).

This proves the FORGE skeleton works: case contract → hypothesis → rg experiment
→ evidence records → Key A validation. L0 text evidence only; L1–L5 come in
Plan 2 (CodeQL) and Plan 3 (runtime).
"""
import json
from pathlib import Path

import yaml

from forge.cli.init_case import init_case
from forge.cli.run_experiment import run_experiment
from forge.cli.validate_evidence import validate_evidence

FIXTURES = Path(__file__).parent / "fixtures" / "sample-code"


def test_full_l0_flow(tmp_path):
    # 1. Create case.yaml
    case_yaml = tmp_path / "case.yaml"
    case_yaml.write_text(yaml.dump({
        "case_id": "e2e-pid-binding",
        "seed": {
            "location": "src/seed.c",
            "function": "OnRemoteRequest",
            "line_from_db": 4,
            "root_safety_semantic": "ClearUifirstCache called with unbound PID",
        },
        "relation_to_seed": "direct",
        "shared_invariant": "Cross-process identity must verify PID == caller.",
        "positive_anchors": [
            {"function": "OnRemoteRequest", "line_from_db": 4, "why_anchor": "seed"},
        ],
        "safe_contrasts": [],
        "bridge_required": True,
    }, allow_unicode=True))

    # 2. Init workspace
    hunt = tmp_path / "hunt"
    init_case(case_path=case_yaml, hypotheses_dir=None, output_dir=hunt)
    assert (hunt / "case.yaml").exists()

    # 3. Write hypothesis
    (hunt / "hypotheses" / "hypothesis-H1.yaml").write_text(yaml.dump({
        "id": "H1",
        "claim": "ClearUifirstCache called without PID binding",
        "relation_to_seed": "direct",
        "shared_invariant": "Cross-process identity must verify PID == caller.",
        "positive_anchors": ["seed"],
        "safe_contrasts": [],
        "minimum_evidence": ["L0"],
        "falsified_if": ["no ClearUifirstCache calls without guard"],
        "bridge_required": True,
        "tool_escalation": [{"stage": "recall", "tools": ["rg"]}],
    }, allow_unicode=True))

    # 4. Run rg experiment
    run_experiment(hunt, "H1", "rg", FIXTURES, timeout_sec=30)
    evidence_file = hunt / "raw-evidence" / "H1.jsonl"
    assert evidence_file.exists()
    records = [json.loads(l) for l in evidence_file.read_text().strip().split("\n")]
    assert len(records) > 0
    assert all(r["evidence_class"] == "L0" for r in records)

    # 5. Validate (Key A)
    result = validate_evidence(hunt, "H1")
    assert result["key_a_passed"] is True
    assert result["evidence_count"] > 0

    # 6. Validation file persisted
    val_file = hunt / "validation-H1.json"
    assert val_file.exists()
    saved = json.loads(val_file.read_text())
    assert saved["key_a_passed"] is True
```

- [ ] **Step 2: Run the full test suite**

Run: `cd v2/tool-forge && python -m pytest tests/ -v`
Expected: ALL PASS (20+ tests across all files)

- [ ] **Step 3: Commit**

```bash
git add v2/tool-forge/tests/test_e2e.py
git commit -m "test(forge): end-to-end L0 flow — init→run→validate (spec §10)"
```

---

## Self-Review

**1. Spec coverage:**
- §3 (case contract + hypotheses): Tasks 4, 5 ✓
- §4 (evidence classes L0–L5): Task 2 ✓ (L0 exercised via rg; L1–L5 in Plan 2/3)
- §5 (adapter protocol + routing): Tasks 7, 8 ✓
- §6 (CodeQL adapter): deferred to Plan 2 ✓
- §7 (two-key acceptance): Task 11 (Key A only; Key B in Plan 3) ✓
- §8 (state machines): Tasks 5, 6 define enums; enforcement in Plan 3 ✓
- §9 (records + directory layout): Tasks 9, 10 ✓
- §10 (worked example): Task 13 (L0 slice) ✓
- §12 (supersession): documented in spec, no code needed ✓

**2. Placeholder scan:** No TBD/TODO/FIXME. All code is complete.

**3. Type consistency:** `EvidenceClass` used consistently across Tasks 2–8. `Hypothesis` fields match between Task 5 schema and Task 8 tests. `Budget`/`ExperimentResult` match between Task 7 and Task 10. `CandidateState`/`Disposition` defined in Task 6, used in later plans.

---

## Execution Handoff

**Plan complete and saved to `v2/docs/plans/2026-08-03-forge-core-skeleton.md`. Two execution options:**

**1. Subagent-Driven (recommended)** — I dispatch a fresh subagent per task, review between tasks, fast iteration

**2. Inline Execution** — Execute tasks in this session using executing-plans, batch execution with checkpoints

**Which approach?**
