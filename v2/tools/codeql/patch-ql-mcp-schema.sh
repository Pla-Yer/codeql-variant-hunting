#!/usr/bin/env bash
# patch-ql-mcp-schema.sh — Fix the 24 empty-schema MCP tools
#
# Root cause: buildEnhancedToolSchema() wraps the raw Zod shape in
# ZodEffects (.passthrough().transform()), which zod-to-json-schema
# cannot unwrap → produces {properties:{}, additionalProperties:false}.
# The tool handlers DO have proper schemas (e.g. codeql_bqrs_info has
# file: z.string()), they just can't be exposed to MCP clients.
#
# Fix: bypass buildEnhancedToolSchema, pass the raw shape directly.
# This lets getZodSchemaObject() create a standard z.object(shape) that
# zod-to-json-schema correctly converts to JSON Schema with properties.
#
# Trade-off: loses property-name typo correction (suggestPropertyName),
# but MCP clients should use exact property names from the schema anyway.
#
# Usage:
#   ./scripts/patch-ql-mcp-schema.sh          # apply patch
#   ./scripts/patch-ql-mcp-schema.sh --check   # check if patched
#   ./scripts/patch-ql-mcp-schema.sh --revert  # revert to original
#   ./scripts/patch-ql-mcp-schema.sh --where   # print detected dist path
#
# The dist file path is auto-detected via `npm root -g`. Override with:
#   QL_MCP_DIST=/path/to/codeql-development-mcp-server.js ./scripts/patch-ql-mcp-schema.sh
#
# Re-apply after npm install/update: codeql-development-mcp-server.

set -euo pipefail

PACKAGE_NAME="codeql-development-mcp-server"
DIST_ENTRY="dist/codeql-development-mcp-server.js"
OLD_LINE='  const enhancedSchema = buildEnhancedToolSchema(inputSchema);'
NEW_LINE='  const enhancedSchema = inputSchema;'

# --- Resolve the dist file path (portable, not hardcoded) ---
resolve_dist() {
  # 1) Explicit override wins
  if [[ -n "${QL_MCP_DIST:-}" ]]; then
    echo "$QL_MCP_DIST"
    return 0
  fi
  # 2) Auto-detect via the npm that owns this shell's `node`/`npm`
  local npm_root
  npm_root="$(npm root -g 2>/dev/null || true)"
  if [[ -n "$npm_root" && -f "$npm_root/$PACKAGE_NAME/$DIST_ENTRY" ]]; then
    echo "$npm_root/$PACKAGE_NAME/$DIST_ENTRY"
    return 0
  fi
  # 3) Fallback to the historical install location
  local fallback="/root/.local/lib/node_modules/$PACKAGE_NAME/$DIST_ENTRY"
  if [[ -f "$fallback" ]]; then
    echo "$fallback"
    return 0
  fi
  return 1
}

if ! DIST="$(resolve_dist)"; then
  echo "ERROR: Cannot find $PACKAGE_NAME/$DIST_ENTRY" >&2
  echo "  Tried: \$(npm root -g)/$PACKAGE_NAME/$DIST_ENTRY" >&2
  echo "  Tried: /root/.local/lib/node_modules/$PACKAGE_NAME/$DIST_ENTRY" >&2
  echo "  Override: QL_MCP_DIST=/path/to/file.js $0" >&2
  echo "  Or install first: npm install -g $PACKAGE_NAME" >&2
  exit 1
fi
BACKUP="${DIST}.bak"

case "${1:-apply}" in
  --where)
    echo "$DIST"
    exit 0
    ;;
  --check)
    if grep -qF "$NEW_LINE" "$DIST"; then
      echo "PATCHED (fix applied)"
      exit 0
    elif grep -qF "$OLD_LINE" "$DIST"; then
      echo "UNPATCHED (original, 24 tools broken)"
      exit 1
    else
      echo "UNKNOWN (line not found — server version may have changed)"
      exit 2
    fi
    ;;
  --revert)
    if [[ ! -f "$BACKUP" ]]; then
      echo "ERROR: No backup at $BACKUP" >&2
      exit 1
    fi
    cp "$BACKUP" "$DIST"
    echo "REVERTED to original (24 tools will have empty schemas again)"
    exit 0
    ;;
  apply|"")
    # Check if already patched
    if grep -qF "$NEW_LINE" "$DIST" 2>/dev/null; then
      echo "Already patched. Use --revert to restore original."
      exit 0
    fi
    # Check if the old line exists (server version compatible)
    if ! grep -qF "$OLD_LINE" "$DIST" 2>/dev/null; then
      echo "ERROR: Target line not found. Server version may have changed." >&2
      echo "Expected: $OLD_LINE" >&2
      exit 1
    fi
    # Backup and patch
    cp "$DIST" "$BACKUP"
    # Use sed for in-place replacement (portable)
    sed -i "s|${OLD_LINE}|${NEW_LINE}|" "$DIST"
    # Verify
    if grep -qF "$NEW_LINE" "$DIST"; then
      echo "PATCHED successfully. Restart opencode session to take effect."
      echo "Backup: $BACKUP"
      echo ""
      echo "Fixed 24 tools: codeql_bqrs_info, codeql_bqrs_decode, codeql_bqrs_interpret,"
      echo "  codeql_query_compile, codeql_query_run, codeql_query_format,"
      echo "  codeql_database_analyze, codeql_database_create,"
      echo "  codeql_resolve_database, codeql_resolve_files, codeql_resolve_metadata,"
      echo "  codeql_resolve_library-path, codeql_resolve_packs, codeql_resolve_qlref,"
      echo "  codeql_resolve_tests, codeql_pack_install, codeql_pack_ls,"
      echo "  codeql_test_run, codeql_test_accept, codeql_test_extract,"
      echo "  codeql_generate_log-summary, codeql_generate_query-help"
      echo ""
      echo "Note: npm update will overwrite this patch. Re-run this script after updating."
    else
      echo "ERROR: Patch verification failed" >&2
      cp "$BACKUP" "$DIST"
      exit 1
    fi
    ;;
  *)
    echo "Usage: $0 [--check|--revert|--where|apply]" >&2
    exit 1
    ;;
esac
