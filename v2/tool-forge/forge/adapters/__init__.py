"""Shared adapter registry — single source of truth for tool routing."""
from forge.adapters.rg.adapter import RgAdapter

_ADAPTERS = {"rg": RgAdapter}


def get_adapter(tool_name: str):
    """Look up an adapter by tool name. Raises KeyError if unknown."""
    cls = _ADAPTERS.get(tool_name)
    if cls is None:
        raise KeyError(f"Unknown tool: {tool_name}. Available: {list(_ADAPTERS)}")
    return cls()
