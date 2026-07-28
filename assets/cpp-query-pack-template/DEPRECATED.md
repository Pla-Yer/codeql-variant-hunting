# DEPRECATED

This directory is deprecated as of skill v1.6.

Pattern-specific query packs have moved to `patterns/<pattern>/`:
- NinePatch/raw-byte-dereference queries → `patterns/raw-byte-dereference/`
- IPC ownership-guard queries → `patterns/ipc-ownership-guard/`

Use `scripts/init_hunt.py --pattern <pattern>` to initialize a new hunt workspace.
Do not use `scripts/init_cpp_hunt.py` — it is also deprecated.
