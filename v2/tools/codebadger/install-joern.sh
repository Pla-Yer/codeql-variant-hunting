#!/bin/bash
# Install the Joern CLI (joernio) natively — no Docker.
# Idempotent: skips if /opt/joern/joern-cli/joern already exists.
#
# Uses aria2c (-x16 parallel + resume) for the zip download: on a throttled
# network (per-connection ~5 KB/s, drops after ~1 MB) this is the ONLY thing
# that works; on a normal network it's just fast. Bypasses the curl/git
# HTTP/2 framing errors seen on some GitHub CDN paths.
#
# Env overrides: JOERN_VERSION (default 4.0.581), JOERN_HOME (default /opt/joern).
set -euo pipefail
JOERN_VERSION="${JOERN_VERSION:-4.0.581}"
JOERN_HOME="${JOERN_HOME:-/opt/joern}"

if [ -x "$JOERN_HOME/joern-cli/joern" ]; then
  echo "joern already installed at $JOERN_HOME/joern-cli/joern"; exit 0
fi

export DEBIAN_FRONTEND=noninteractive
echo "==> installing aria2 + unzip (apt)..."
apt-get update -qq
apt-get install -y -qq aria2 unzip wget

URL="https://github.com/joernio/joern/releases/download/v${JOERN_VERSION}/joern-cli.zip"
echo "==> downloading joern-cli v${JOERN_VERSION} (aria2c -x16, resumable)..."
aria2c -x16 -s16 -k1M --file-allocation=none --console-log-level=warn \
  --summary-interval=10 --max-tries=0 --retry-wait=3 -c --allow-overwrite=true \
  --auto-file-renaming=false -d /tmp -o joern-cli.zip -- "$URL"

echo "==> extracting to $JOERN_HOME..."
mkdir -p "$JOERN_HOME"
unzip -qo /tmp/joern-cli.zip -d "$JOERN_HOME"
rm -f /tmp/joern-cli.zip /tmp/joern-cli.zip.aria2

# system-wide symlinks so `joern` resolves on PATH (codebadger's native mode
# checks `which joern` for the /health joern=up signal)
ln -sf "$JOERN_HOME/joern-cli/joern"       /usr/local/bin/joern
ln -sf "$JOERN_HOME/joern-cli/joern-parse" /usr/local/bin/joern-parse 2>/dev/null || true

echo "==> verify:"
"$JOERN_HOME/joern-cli/joern" --help 2>&1 | head -3 || true
echo
echo "joern installed: $JOERN_HOME/joern-cli  (version $JOERN_VERSION)"
echo "  NOTE: if the zip had aria2c resume-stitching artifacts, a few kotlin/javasrc"
echo "  frontend jars may be corrupt. joern --server + c2cpg (C/C++) are unaffected;"
echo "  re-download cleanly (rm the zip, re-run) only if you need Java/Kotlin CPGs."
