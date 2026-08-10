#!/usr/bin/env bash
# setup-ql-mcp.sh — One-shot setup for the patched codeql-development-mcp-server
#
# Does everything: verify node -> install server -> apply schema patch -> verify.
# Idempotent: safe to re-run after `npm update` overwrites the dist file.
#
# Usage:
#   ./scripts/setup-ql-mcp.sh            # full setup (install if missing + patch)
#   ./scripts/setup-ql-mcp.sh --check   # status only, no changes
#   ./scripts/setup-ql-mcp.sh --repatch  # re-apply patch only (skip install)
#
# Environment overrides:
#   QL_MCP_DIST=/path/to/server.js   # override dist file location
#   NODE_BIN=/path/to/node            # override node binary
#   NPM_BIN=/path/to/npm              # override npm binary
#
# See ./ql-mcp-playbook.md for the full tool reference + use cases.
# See ./INSTALL.md for the full install guide.

set -euo pipefail

PACKAGE_NAME="codeql-development-mcp-server"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PATCH_SCRIPT="$SCRIPT_DIR/patch-ql-mcp-schema.sh"
NODE_MIN_MAJOR=24   # package.json engines: ^24.15.0 || >=26.0.0

# --- Helpers ---
log()  { printf '[setup] %s\n' "$*"; }
warn() { printf '[setup] WARN: %s\n' "$*" >&2; }
die()  { printf '[setup] ERROR: %s\n' "$*" >&2; exit 1; }

# --- Resolve node/npm (env override > PATH) ---
NODE_BIN="${NODE_BIN:-$(command -v node 2>/dev/null || true)}"
NPM_BIN="${NPM_BIN:-$(command -v npm 2>/dev/null || true)}"

check_node() {
  [[ -n "$NODE_BIN" && -x "$NODE_BIN" ]] || die "node not found. Set NODE_BIN or install Node v${NODE_MIN_MAJOR}+."
  local ver
  ver="$("$NODE_BIN" --version 2>/dev/null | sed 's/^v//')"
  local major="${ver%%.*}"
  if [[ "$major" -lt "$NODE_MIN_MAJOR" ]]; then
    warn "node v$ver < v${NODE_MIN_MAJOR} (package.json engines). The server may fail."
    warn "  This machine has a newer node the MCP config can point to:"
    warn "  /opt/node-v25.9.0-linux-x64/bin/node (if present)"
  else
    log "node v$ver ($NODE_BIN)"
  fi
}

check_npm() {
  [[ -n "$NPM_BIN" && -x "$NPM_BIN" ]] || die "npm not found. Set NPM_BIN or install npm >=11.6.2."
  log "npm $($NPM_BIN --version) ($NPM_BIN)"
}

check_codeql_cli() {
  if command -v codeql >/dev/null 2>&1; then
    log "codeql CLI $(codeql version 2>/dev/null | head -1)"
  else
    warn "codeql CLI not on PATH. The server needs it for most tools."
    warn "  Install from: https://github.com/github/codeql-cli-binaries/releases"
  fi
}

is_installed() {
  "$NPM_BIN" ls -g --depth=0 "$PACKAGE_NAME" >/dev/null 2>&1
}

install_server() {
  if is_installed; then
    local v
    v="$("$NPM_BIN" ls -g --depth=0 "$PACKAGE_NAME" 2>/dev/null | grep "$PACKAGE_NAME" | sed 's/.*@//')"
    log "$PACKAGE_NAME@$v already installed (global)"
    return 0
  fi
  log "installing $PACKAGE_NAME globally..."
  "$NPM_BIN" install -g "$PACKAGE_NAME" || die "npm install -g failed"
  log "installed $PACKAGE_NAME@$("$NPM_BIN" ls -g --depth=0 "$PACKAGE_NAME" 2>/dev/null | grep "$PACKAGE_NAME" | sed 's/.*@//')"
}

apply_patch() {
  [[ -x "$PATCH_SCRIPT" ]] || die "patch script not found at $PATCH_SCRIPT"
  log "applying schema patch..."
  bash "$PATCH_SCRIPT" || true   # "already patched" exits 0; real errors exit 1
}

verify_patch() {
  bash "$PATCH_SCRIPT" --check >/dev/null 2>&1 && log "patch verified: PATCHED" || die "patch verification failed — run $PATCH_SCRIPT manually"
}

print_status() {
  echo ""
  echo "========================================================"
  echo " ql-mcp setup status"
  echo "========================================================"
  if bash "$PATCH_SCRIPT" --check >/dev/null 2>&1; then
    echo "  patch:      PATCHED (24 empty-schema tools fixed)"
  else
    echo "  patch:      NOT PATCHED (run: $PATCH_SCRIPT)"
  fi
  echo "  dist file:  $(bash "$PATCH_SCRIPT" --where 2>/dev/null || echo '?')"
  echo ""
  echo "  opencode MCP config (opencode.json):"
  echo '    "ql-mcp": {'
  echo '      "type": "local",'
  echo '      "command": ["node", "npx-cli.js", "-y", "codeql-development-mcp-server"],'
  echo '      "enabled": true'
  echo '    }'
  echo "  (npx -y resolves to the global patched install — verified working)"
  echo ""
  echo "  Recommended env vars for full tool coverage:"
  echo "    export CODEQL_DATABASES_BASE_DIRS=<dir>     # for list_codeql_databases"
  echo "    export CODEQL_QUERY_RUN_RESULTS_DIRS=<dir>   # for list_query_run_results"
  echo ""
  echo "  Full tool reference: ./ql-mcp-playbook.md"
  echo "  Install guide: ./INSTALL.md"
  echo "  Re-patch after npm update: ./patch-ql-mcp-schema.sh"
  echo "========================================================"
}

# --- Main ---
case "${1:-setup}" in
  --check)
    check_node; check_npm; check_codeql_cli
    is_installed && log "$PACKAGE_NAME installed" || warn "$PACKAGE_NAME NOT installed"
    bash "$PATCH_SCRIPT" --check || true
    print_status
    ;;
  --repatch)
    check_node; check_npm
    is_installed || die "$PACKAGE_NAME not installed — run setup first"
    apply_patch; verify_patch; print_status
    ;;
  setup|"")
    check_node; check_npm; check_codeql_cli
    install_server
    apply_patch
    verify_patch
    print_status
    ;;
  *)
    echo "Usage: $0 [--check|--repatch|setup]" >&2
    exit 1
    ;;
esac
