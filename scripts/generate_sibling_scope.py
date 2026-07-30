# scripts/generate_sibling_scope.py
"""L0: generate SiblingScope.qll from a profile's sibling_discovery.scope block."""
from __future__ import annotations
from pathlib import Path

def _check(patterns: list[str], label: str) -> None:
    if not patterns:
        raise ValueError(f"{label}: empty include list")
    for p in patterns:
        if p.startswith("/"):
            raise ValueError(f"{label}: leading slash forbidden: pattern must not begin with '/': {p}")

def _clauses(patterns: list[str]) -> str:
    # CodeQL string.matches: % = any seq, _ = one char. Escape backslash/quote.
    def esc(s: str) -> str:
        return s.replace("\\", "\\\\").replace('"', '\\"')
    return "\n    or ".join(
        f'fc.getLocation().getFile().getRelativePath().matches("{esc(p)}")'
        for p in patterns
    )

def _excludes(patterns: list[str]) -> str:
    def esc(s: str) -> str:
        return s.replace("\\", "\\\\").replace('"', '\\"')
    return "\n  and ".join(
        f'not fc.getLocation().getFile().getRelativePath().matches("{esc(p)}")'
        for p in patterns
    )

def generate_sibling_scope(profile_sibling: dict, out_path: Path) -> None:
    scope = profile_sibling["scope"]
    challenge = profile_sibling["challenge_scope"]
    _check(scope["include"], "scope")
    _check(challenge["include"], "challenge_scope")
    scope_excl = f"\n  and\n  {_excludes(scope['exclude'])}" if scope["exclude"] else ""
    challenge_excl = f"\n  and\n  {_excludes(challenge['exclude'])}" if challenge["exclude"] else ""
    text = f'''import cpp

predicate isSiblingDiscoveryScope(FunctionCall fc) {{
  (
    {_clauses(scope["include"])}
  ){scope_excl}
}}

predicate isSiblingDiscoveryChallengeScope(FunctionCall fc) {{
  (
    {_clauses(challenge["include"])}
  ){challenge_excl}
}}
'''
    out_path.write_text(text, encoding="utf-8")

if __name__ == "__main__":
    import sys, yaml
    prof = yaml.safe_load(Path(sys.argv[1]).read_text())["sibling_discovery"]
    generate_sibling_scope(prof, Path(sys.argv[2]))
