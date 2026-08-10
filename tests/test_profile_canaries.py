# tests/test_profile_canaries.py
import yaml
from pathlib import Path

PROFILE = Path("patterns/ipc-ownership-guard/profile.yaml")

# Emitted-artifact selector columns only (residual #2: §5.3 forbids
# receiver_variable and any other non-emitted column in canary selectors).
_ALLOWED_SELECTOR_COLS = {
    "role",
    "api_qualified_name",
    "relative_file_pattern",
    "start_line",
    "shape_id",
}


def test_profile_has_sibling_discovery_block():
    p = yaml.safe_load(PROFILE.read_text())
    sd = p["sibling_discovery"]
    assert sd["enabled"] is True
    assert sd["scope"]["include"]
    assert sd["challenge_scope"]["include"]
    assert sd["queries"]["inventory"] == "s1a-sibling-shape-inventory.ql"
    assert sd["queries"]["classify"] == "s1b-sibling-classify.ql"


def test_reply_canary_is_fixture_only():
    p = yaml.safe_load(PROFILE.read_text())
    cans = p["sibling_discovery"]["known_canaries"]
    reply = [c for c in cans if c["id"] == "reply-negative"][0]
    assert reply.get("fixture_only") is True
    # no receiver_variable field
    assert "receiver_variable" not in reply["selector"]


def test_canary_selectors_use_only_emitted_columns():
    """Residual #2: every canary selector must use ONLY emitted-artifact columns.
    receiver_variable and any other non-emitted field are forbidden (§5.3)."""
    p = yaml.safe_load(PROFILE.read_text())
    cans = p["sibling_discovery"]["known_canaries"]
    assert len(cans) >= 4
    for c in cans:
        sel = c["selector"]
        extra = set(sel.keys()) - _ALLOWED_SELECTOR_COLS
        assert not extra, f"canary {c['id']!r} has non-emitted selector cols: {extra}"
