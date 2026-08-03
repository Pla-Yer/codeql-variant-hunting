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
