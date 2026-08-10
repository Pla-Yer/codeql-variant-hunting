#!/bin/bash
# Install codebadger (native, no-Docker) end-to-end on a fresh Ubuntu host.
# Clones YOUR fork (native patches already in it — no patch step) and wires up
# Postgres + Redis + Joern + venv + opencode registration + start.
#
# Idempotent: re-runnable; skips steps already done.
# Env overrides:
#   CB_REPO  (default https://github.com/Pla-Yer/codebadger)
#   CB_DIR   (default /srv/workspace/codebadger)
#   JOERN_VERSION (default 4.0.581, passed to install-joern.sh)
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
CB_REPO="${CB_REPO:-https://github.com/Pla-Yer/codebadger}"
CB_DIR="${CB_DIR:-/srv/workspace/codebadger}"
export DEBIAN_FRONTEND=noninteractive

echo "============================================================"
echo " codebadger native install"
echo "   repo : $CB_REPO"
echo "   dir  : $CB_DIR"
echo "============================================================"

# 1. system deps (postgresql + redis + python venv module + aria2)
echo "==> [1/7] apt: postgresql redis-server python3-venv aria2 unzip git curl"
apt-get update -qq
apt-get install -y -qq postgresql redis-server python3-venv python3-dev aria2 unzip git curl

# 2. backing services
echo "==> [2/7] start Postgres + Redis, create codebadger DB/user"
service postgresql start 2>/dev/null || pg_ctlcluster 15 main start 2>/dev/null || true
service redis-server start 2>/dev/null || true
sleep 1
pg_isready -h localhost -p 5432 >/dev/null 2>&1 || { echo "FAIL: postgres not up"; exit 1; }
sudo -u postgres psql -tc "SELECT 1 FROM pg_roles WHERE rolname='codebadger'" | grep -q 1 \
  || sudo -u postgres psql -c "CREATE USER codebadger WITH PASSWORD 'codebadger';" >/dev/null
sudo -u postgres psql -tc "SELECT 1 FROM pg_database WHERE datname='codebadger'" | grep -q 1 \
  || sudo -u postgres psql -c "CREATE DATABASE codebadger OWNER codebadger;" >/dev/null
sudo -u postgres psql -c "GRANT ALL PRIVILEGES ON DATABASE codebadger TO codebadger;" >/dev/null 2>&1 || true
redis-cli -h localhost -p 6379 ping 2>/dev/null | grep -q PONG || { echo "FAIL: redis not up"; exit 1; }

# 3. Joern CLI (skip if present; delegate to install-joern.sh)
echo "==> [3/7] Joern CLI"
if [ ! -x /opt/joern/joern-cli/joern ]; then
  bash "$HERE/install-joern.sh"
fi
[ -x /opt/joern/joern-cli/joern ] || { echo "FAIL: joern install failed"; exit 1; }

# 4. clone the fork (native patches already in it — NO patch step)
echo "==> [4/7] clone $CB_REPO -> $CB_DIR"
if [ -d "$CB_DIR/.git" ]; then
  echo "   $CB_DIR already a clone; fetching..."
  git -C "$CB_DIR" remote set-url origin "$CB_REPO" 2>/dev/null || true
  git -C "$CB_DIR" pull -q --rebase=false 2>/dev/null || echo "   (pull skipped)"
else
  git clone --depth 1 "$CB_REPO" "$CB_DIR"
fi
[ -f "$CB_DIR/main.py" ] || { echo "FAIL: $CB_DIR/main.py missing (bad clone?)"; exit 1; }

# 5. venv + deps (try uv directly; fall back to fetch-wheels.py on throttle)
echo "==> [5/7] venv + Python deps"
if [ ! -x "$CB_DIR/venv/bin/python" ]; then
  python3 -m venv "$CB_DIR/venv"
fi
UV=/tmp/uv-x86_64-unknown-linux-gnu/uv
[ -x "$UV" ] || {
  echo "   fetching uv (aria2c)..."
  aria2c -x16 -s16 -k1M --file-allocation=none --console-log-level=error -c \
    --allow-overwrite=true -d /tmp -o uv.tar.gz -- \
    "https://github.com/astral-sh/uv/releases/latest/download/uv-x86_64-unknown-linux-gnu.tar.gz" 2>/dev/null
  tar -xzf /tmp/uv.tar.gz -C /tmp
}
echo "   uv pip install (robust retries)..."
if ! UV_HTTP_TIMEOUT=300 UV_NUM_CONCURRENT_DOWNLOADS=4 "$UV" pip install \
     --python "$CB_DIR/venv/bin/python" -r "$CB_DIR/requirements-runtime.txt" 2>/dev/null; then
  echo "   direct install failed (throttled network?) -> fetch-wheels.py (aria2c resolver)"
  "$CB_DIR/venv/bin/python" "$HERE/fetch-wheels.py" "$CB_DIR" "$CB_DIR/venv/bin/python"
fi
"$CB_DIR/venv/bin/python" -c "import fastmcp,psycopg,redis,docker,pydantic,uvicorn,aiohttp" \
  || { echo "FAIL: venv deps incomplete"; exit 1; }

# 6. /playground symlink + opencode MCP registration
echo "==> [6/7] /playground symlink + opencode MCP registration"
mkdir -p "$CB_DIR/playground/codebases" "$CB_DIR/playground/cpgs"
ln -sfn "$CB_DIR/playground" /playground
OC=~/.config/opencode/opencode.json
mkdir -p "$(dirname "$OC")"
python3 - "$OC" <<'PY'
import json, os, sys
p = sys.argv[1]
try: cfg = json.load(open(p)) if os.path.exists(p) else {}
except Exception: cfg = {}
mcp = cfg.setdefault("mcp", {})
if "codebadger" not in mcp:
    mcp["codebadger"] = {"type": "remote", "url": "http://127.0.0.1:4242/mcp", "enabled": True}
    json.dump(cfg, open(p, "w"), indent=2)
    print("  registered mcp.codebadger in", p)
else:
    print("  mcp.codebadger already registered in", p)
PY

# 7. start + verify
echo "==> [7/7] start (run-mcp.sh) + verify /health + smoke test"
"$CB_DIR/run-mcp.sh" start
echo "  smoke test:"
"$CB_DIR/venv/bin/python" "$CB_DIR/scripts/smoke_test.py" || echo "  (smoke test failed — check $CB_DIR/logs/mcp.log)"

echo
echo "============================================================"
echo " DONE. codebadger MCP:"
echo "   endpoint : http://127.0.0.1:4242/mcp   (health: /health)"
echo "   manage   : $CB_DIR/run-mcp.sh {start|stop|status|restart|log|preflight}"
echo "   call tool: $CB_DIR/venv/bin/python $CB_DIR/scripts/cb_call.py <tool> '<json>'"
echo "   full doc : $CB_DIR/docs/native-mode.md"
echo "   opencode  : restart opencode to load the codebadger MCP tools"
echo "============================================================"
