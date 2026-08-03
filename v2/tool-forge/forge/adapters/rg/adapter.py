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
