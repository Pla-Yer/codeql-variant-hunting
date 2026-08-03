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
