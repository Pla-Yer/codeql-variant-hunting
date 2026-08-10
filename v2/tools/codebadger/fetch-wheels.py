#!/usr/bin/env python3
"""Fetch codebadger's Python wheels on a THROTTLED network, then offline-install.

pip/uv alone fail on >1 MB wheels here (per-connection throttle drops the
transfer ~1 MB in; pip can't resume). aria2c (parallel + resumable) bypasses
it. This script:

  1. resolves the exact dep set with `uv pip compile` (uv resolves correctly
     from PyPI metadata);
  2. for each locked pkg==ver NOT already in wheelhouse/, aria2c-fetches the
     version-specific PyPI JSON (resumable) and the cp310 wheel;
  3. offline-installs the whole set from wheelhouse/ with uv.

Run AFTER cloning the repo + creating the venv:
    python3 fetch-wheels.py /srv/workspace/codebadger /srv/workspace/codebadger/venv/bin/python

On a normal (un-throttled) network you do NOT need this — just run:
    /srv/workspace/codebadger/venv/bin/pip install -r requirements-runtime.txt
"""
import json, os, re, subprocess, sys, time, glob, hashlib

REPO   = sys.argv[1] if len(sys.argv) > 1 else "/srv/workspace/codebadger"
PYBIN  = sys.argv[2] if len(sys.argv) > 2 else f"{REPO}/venv/bin/python"
WHEELS = f"{REPO}/wheelhouse"
JSOND  = "/tmp/cb-json"
os.makedirs(WHEELS, exist_ok=True); os.makedirs(JSOND, exist_ok=True)
REQS   = f"{REPO}/requirements-runtime.txt"
LOCKED = "/tmp/cb-locked.txt"

def sh(cmd, **kw):
    return subprocess.run(cmd, capture_output=True, text=True, **kw)

def aria(url, dest, tries=25, maxt=240):
    for _ in range(tries):
        try:
            r = subprocess.run(["aria2c", "-x8", "-s8", "-k1M", "--timeout=15",
                "--connect-timeout=8", "--file-allocation=none", "--console-log-level=error",
                "--summary-interval=0", "--max-tries=1", "-c", "--allow-overwrite=true",
                "--auto-file-renaming=false", "-d", os.path.dirname(dest),
                "-o", os.path.basename(dest), url], timeout=maxt)
        except subprocess.TimeoutExpired:
            time.sleep(2); continue
        if r.returncode == 0 and os.path.exists(dest) and os.path.getsize(dest) > 0:
            return True
        time.sleep(2)
    return False

def get_json(url):
    h = hashlib.md5(url.encode()).hexdigest()[:16]
    d = f"{JSOND}/{h}.json"
    if os.path.exists(d) and os.path.getsize(d) > 0:
        try: return json.load(open(d))
        except Exception: pass
    if not aria(url, d): return None
    try: return json.load(open(d))
    except Exception: return None

def pick_wheel(urls):
    """cp310-cp310 > cp39-abi3 (works on 3.10) > cp38-abi3 > py3-none-any.
    NEVER cp311-abi3 (needs 3.11+). Skip pypy/mac/win/other-arch."""
    bad = ("pp3", "macos", "win", "aarch64", "armv7", "ppc64", "s390", "riscv", "_i686", "musllinux")
    def ok(u):
        fn = u["filename"]
        if not fn.endswith(".whl"): return False
        if any(b in fn for b in bad): return False
        if "none-any" in fn: return True
        if "manylinux" in fn and "x86_64" in fn:
            if "cp310-cp310" in fn: return True
            m = re.search(r"cp(\d)(\d)-abi3", fn)
            if m and int(m.group(1)+m.group(2)) <= 310: return True   # cp39-abi3 works on 3.10
        return False
    def score(u):
        fn = u["filename"]; s = 0
        if "cp310-cp310" in fn: s += 100
        elif "abi3" in fn: s += 80
        if "none-any" in fn: s += 40
        return s
    c = sorted([u for u in urls if ok(u)], key=score, reverse=True)
    return c[0] if c else None

def ensure_uv():
    uv = "/tmp/uv-x86_64-unknown-linux-gnu/uv"
    if os.path.exists(uv) and os.access(uv, os.X_OK): return uv
    print("==> fetching uv (aria2c)...")
    aria("https://github.com/astral-sh/uv/releases/latest/download/uv-x86_64-unknown-linux-gnu.tar.gz",
         "/tmp/uv.tar.gz")
    subprocess.run(["tar", "-xzf", "/tmp/uv.tar.gz", "-C", "/tmp"], check=True)
    return uv

# 1. resolve with uv pip compile
uv = ensure_uv()
print("==> uv pip compile (resolve exact versions)...")
sh([uv, "pip", "compile", "--python", PYBIN, REQS, "-o", LOCKED], cwd=REPO, timeout=600)
print(f"   locked: {sum(1 for l in open(LOCKED) if '==' in l)} packages")

# 2. fetch missing wheels via aria2c
local = {}
for f in glob.glob(f"{WHEELS}/*.whl"):
    m = re.match(r"^([A-Za-z0-9_.-]+)-(\d[^-]*)-", os.path.basename(f))
    if m: local[m.group(1).lower().replace("_","-")] = m.group(2)

todo = []
for line in open(LOCKED):
    line = line.strip()
    if not line or line.startswith("#"): continue
    m = re.match(r"^([A-Za-z0-9_.-]+)==([^;]+)", line)
    if not m: continue
    name, ver = m.group(1).lower().replace("_","-"), m.group(2)
    if local.get(name) == ver: continue
    todo.append((name, ver))
print(f"==> {len(todo)} wheels to fetch (version mismatch/missing):")

urls = []
for name, ver in todo:
    pj = get_json(f"https://pypi.org/pypi/{name}/{ver}/json")
    if not pj: print(f"   FAIL json {name}=={ver}"); continue
    w = pick_wheel(pj.get("urls", [])) or pick_wheel(pj.get("releases", {}).get(ver, []))
    if not w: print(f"   FAIL nowheel {name}=={ver}"); continue
    urls.append((w["url"], w["filename"])); print(f"   {name}=={ver} -> {w['filename']}")

inp = "/tmp/cb-aria2-input.txt"
with open(inp, "w") as f:
    for url, fn in urls:
        f.write(f"{url}\n  out={fn}\n  dir={WHEELS}\n")
if urls:
    print(f"==> aria2c {len(urls)} wheels...")
    subprocess.run(["aria2c", "-x8", "-s8", "-k1M", "-j4", "--timeout=15", "--connect-timeout=8",
        "--file-allocation=none", "--console-log-level=warn", "--summary-interval=10",
        "--max-tries=20", "--retry-wait=2", "-c", "--allow-overwrite=true",
        "--auto-file-renaming=false", "-i", inp])

# 3. offline install
print("==> offline install from wheelhouse/...")
r = sh([uv, "pip", "install", "--python", PYBIN, "--no-index", "--find-links", WHEELS, "-r", LOCKED])
print(r.stdout[-800:] or r.stderr[-800:])
sys.exit(0 if r.returncode == 0 else 1)
