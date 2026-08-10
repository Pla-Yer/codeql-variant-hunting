# Install: Joern (joernio) + codebadger MCP — native, no Docker

A portable install kit for **codebadger** (the Joern-backed MCP server for CPG
analysis) running in **native mode** — no Docker daemon, no docker-in-docker.
Joern CLI + query servers run as host subprocesses; Postgres + Redis run as
apt services. Use this when you can't (or won't) run Docker, e.g. inside a
container.

> **The native patches live in the fork** at
> [`https://github.com/Pla-Yer/codebadger`](https://github.com/Pla-Yer/codebadger)
> behind the `JOERN_EXECUTION_BACKEND=native` flag. Cloning that fork is enough
> — **no patch step**. (The patch is also saved as
> `patches/native-mode.patch` in the repo, for re-applying after an upstream
> `git pull`.)

## What you get
| Component | Where | How installed |
|---|---|---|
| codebadger MCP | `/srv/workspace/codebadger` | `git clone Pla-Yer/codebadger` (native patches in) |
| Joern CLI v4.0.581 | `/opt/joern/joern-cli` (`joern` on PATH) | `install-joern.sh` (aria2c download) |
| Postgres 14 | apt service, DB `codebadger` | `install-codebadger.sh` step 2 |
| Redis | apt service, `localhost:6379` | `install-codebadger.sh` step 2 |
| Python venv | `…/codebadger/venv` | `install-codebadger.sh` step 5 (uv; aria2c fallback) |
| opencode registration | `~/.config/opencode/opencode.json` | `install-codebadger.sh` step 6 |
| MCP endpoint | `http://127.0.0.1:4242/mcp` (health `/health`) | `run-mcp.sh start` |

## Prerequisites
- **Ubuntu 22.04** (tested; other Debian-likes should work with minor tweaks).
- **root / sudo** (installs apt packages, creates `/opt/joern`, `/playground` symlink, edits `~/.config/opencode/`).
- **~3 GB disk** (Joern zip is 2.1 GB) + RAM for Joern JVMs (≥ 16 GB for medium C/C++ trees; 94 GB host handles graphic_2d sub-modules).
- **Java 17+** for Joern (the host already has OpenJDK 21 in the reference env).
- Internet to GitHub + PyPI (see **Network note** below — this environment is throttled).

## One-command install
```bash
cd /srv/workspace/G2D-Sec/codeql-variant-hunting/v2/tools/codebadger
./install-codebadger.sh            # does everything: postgres+redis, joern, clone, venv, register, start, smoke test
```
Env overrides (optional): `CB_REPO=<your-fork-url>`, `CB_DIR=<install-path>`,
`JOERN_VERSION=4.0.581`.

When it finishes you should see `SMOKE TEST PASSED` and `/health` reporting
`status: up` with `joern/postgres/redis/docker/cpg_queue` all `up`.

## Manual step-by-step (if the one-liner fails or you want control)
```bash
cd /srv/workspace/G2D-Sec/codeql-variant-hunting/v2/tools/codebadger

# 1. Joern CLI (skip if /opt/joern/joern-cli/joern exists)
./install-joern.sh

# 2. Postgres + Redis + DB
apt install -y postgresql redis-server
service postgresql start && service redis-server start
sudo -u postgres psql -c "CREATE USER codebadger WITH PASSWORD 'codebadger';"
sudo -u postgres psql -c "CREATE DATABASE codebadger OWNER codebadger;"
sudo -u postgres psql -c "GRANT ALL PRIVILEGES ON DATABASE codebadger TO codebadger;"

# 3. clone the fork (native patches already in it)
git clone --depth 1 https://github.com/Pla-Yer/codebadger /srv/workspace/codebadger

# 4. venv + deps — try uv first (robust retries)
python3 -m venv /srv/workspace/codebadger/venv
# fetch uv (aria2c)
aria2c -x16 -s16 -k1M --file-allocation=none -c --allow-overwrite=true -d /tmp -o uv.tar.gz -- \
  https://github.com/astral-sh/uv/releases/latest/download/uv-x86_64-unknown-linux-gnu.tar.gz
tar -xzf /tmp/uv.tar.gz -C /tmp
UV_HTTP_TIMEOUT=300 /tmp/uv-x86_64-unknown-linux-gnu/uv pip install \
  --python /srv/workspace/codebadger/venv/bin/python -r /srv/workspace/codebadger/requirements-runtime.txt
# ↑ if this FAILS (throttled net, >1 MB wheels drop), use the aria2c resolver instead:
#   /srv/workspace/codebadger/venv/bin/python ./fetch-wheels.py /srv/workspace/codebadger /srv/workspace/codebadger/venv/bin/python

# 5. /playground symlink + start
mkdir -p /srv/workspace/codebadger/playground/{codebases,cpgs}
ln -sfn /srv/workspace/codebadger/playground /playground
/srv/workspace/codebadger/run-mcp.sh start

# 6. register the MCP in opencode (idempotent) — install-codebadger.sh step 6 does this;
#    or manually add to ~/.config/opencode/opencode.json:
#      "mcp": { "codebadger": { "type":"remote", "url":"http://127.0.0.1:4242/mcp", "enabled":true } }

# 7. verify
/srv/workspace/codebadger/run-mcp.sh status
/srv/workspace/codebadger/venv/bin/python /srv/workspace/codebadger/scripts/smoke_test.py
```

## Network note (important — why aria2c/uv everywhere)
This environment's network to GitHub + PyPI is **severely throttled per
connection** (~5 KB/s, drops the transfer ~1 MB in). `pip`/`curl`/`wget`/`git`
over HTTP/2 all fail on anything >1 MB. The kit works around it by using
**`aria2c`** (`-x16` = 16 parallel connections + resume) for every large
download — it got the 2.1 GB Joern zip and all wheels reliably where pip alone
timed out. On a normal (un-throttled) network the same scripts just run faster;
no special handling needed. `uv` is used for Python deps because it retries
robustly; the `fetch-wheels.py` aria2c resolver is the fallback when even uv
can't pull a >1 MB wheel (it resolves the exact locked versions with
`uv pip compile`, aria2c-fetches each cp310 wheel, then offline-installs).

## Verify + first use
```bash
# service up + health
/srv/workspace/codebadger/run-mcp.sh status
curl -s http://127.0.0.1:4242/health | python3 -m json.tool

# build a CPG from a C/C++ tree, then query
CB=/srv/workspace/codebadger
$CB/venv/bin/python $CB/scripts/cb_call.py generate_cpg \
  '{"source_type":"local","source_path":"/abs/path/to/cpp/src","language":"cpp"}'
HASH=<the codebase_hash returned>
$CB/venv/bin/python $CB/scripts/cb_call.py get_cpg_status "{\"codebase_hash\":\"$HASH\"}"   # poll until ready
$CB/venv/bin/python $CB/scripts/cb_call.py find_use_after_free "{\"codebase_hash\":\"$HASH\"}"
$CB/venv/bin/python $CB/scripts/cb_call.py run_cpgql_query "{\"codebase_hash\":\"$HASH\",\"query\":\"cpg.method.size\"}"
```
Or restart **opencode** — the `codebadger` MCP tools (`generate_cpg`, `find_*`,
`run_cpgql_query`, …) are then available to the agent directly.

## Day-to-day
```bash
/srv/workspace/codebadger/run-mcp.sh start      # preflight (postgres/redis/joern/venv) + boot, waits for health=up
/srv/workspace/codebadger/run-mcp.sh status     # PID + /health
/srv/workspace/codebadger/run-mcp.sh stop       # stops server + spawned joern --server procs
/srv/workspace/codebadger/run-mcp.sh log        # tail mcp.log
/srv/workspace/codebadger/run-mcp.sh preflight  # check prerequisites without starting
```

## Troubleshooting
| Symptom | Fix |
|---|---|
| `joern` zip download stalls/fails | `install-joern.sh` uses aria2c `-x16`; if it still stalls, kill + re-run (resumes via `.aria2` control file). |
| `generate_cpg` → `failed: Error while fetching server API version` | a docker call site wasn't patched — your clone is missing the native patches. `git -C /srv/workspace/codebadger log --oneline -1` should show the `feat: native` commit; if not, the fork isn't updated — re-clone from Pla-Yer/codebadger or `git apply patches/native-mode.patch`. |
| `/health` `postgres=down` | `service postgresql start`; recreate DB: see manual step 2. |
| `/health` `redis=down` | `service redis-server start`. |
| `/health` `joern=down` | `/opt/joern/joern-cli/joern` missing → `./install-joern.sh`. |
| venv deps fail (throttled) | run `fetch-wheels.py` (aria2c resolver): see manual step 4 comment. |
| CPG built but target class missing | c2cpg fuzzy-parse coverage blind spot — scope `generate_cpg` to a narrower sub-dir containing the target; verify with `cb_call.py run_cpgql_query '{...,"query":"cpg.file.name(\".*targetfile.*\").name.l"}'`. |

## Reference (in the cloned repo)
- **`/srv/workspace/codebadger/docs/native-mode.md`** — the full native-mode reference (component layout, the patch, rebuild venv, known limitations incl. c2cpg coverage, `get_call_graph` on c2cpg, taint for C++ IPC).
- **`/srv/workspace/codebadger/docs/native_variant_hunt_example.md`** — a worked variant-hunt report (RSImageCache) showing the codebadger-MCP methodology + honest limits.
- **`/srv/workspace/codebadger/docs/available-tools.md`** — every MCP tool.

## Files in this kit
| File | Purpose |
|---|---|
| `INSTALL.md` | this doc |
| `install-codebadger.sh` | one-command full install (calls install-joern.sh) |
| `install-joern.sh` | Joern CLI install (aria2c, idempotent) |
| `fetch-wheels.py` | aria2c wheel resolver for throttled-network venv install |
