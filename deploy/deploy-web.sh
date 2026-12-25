#!/usr/bin/env bash
# Builds the Flutter *web* target for Telugu Panchangam and ships it straight
# to the Raspberry Pi, served at https://lahari.org/panchangam/
#
# USAGE
#   deploy/deploy-web.sh [--skip-checks] [user@host]
#
# Defaults to lipi@192.168.1.13 (LAN address of rpi).
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${PROJECT_ROOT}"

log() { echo "[$(date '+%H:%M:%S')] $*"; }

SKIP_CHECKS=false
PI_HOST="lipi@192.168.1.13"
for arg in "$@"; do
  case "$arg" in
    --skip-checks) SKIP_CHECKS=true ;;
    -*) echo "Usage: $0 [--skip-checks] [user@host]" >&2; exit 1 ;;
    *) PI_HOST="$arg" ;;
  esac
done

REMOTE_DOCROOT="/var/www/panchangam"
STAGING="/var/lib/panchangam-deploy"

if [[ ! -f "web/sqlite3.wasm" ]]; then
  echo "Error: web/sqlite3.wasm is missing." >&2
  exit 1
fi

log "Verifying web/sqlite3.wasm ABI compatibility against resolved package:sqlite3..."
node tools/verify_sqlite3_wasm.mjs

log "Compiling Drift Web Worker (web/drift_worker.js)..."
dart compile js -O4 tools/drift_worker.dart -o web/drift_worker.js
rm -f web/drift_worker.js.deps web/drift_worker.js.map

if ! $SKIP_CHECKS; then
  log "Running pre-deploy checks (dart analyze + flutter test)..."
  dart analyze
  flutter test
fi

log "Building Flutter Web release (flutter build web --release --base-href /panchangam/)..."
flutter build web --release --base-href /panchangam/
find build/web -name '.DS_Store' -delete
find build/web -name '*.map' -delete
log "Build complete: build/web"

if ! ssh -o BatchMode=yes -o ConnectTimeout=5 -- "${PI_HOST}" true 2>/dev/null; then
  log "Verifying SSH reachability to ${PI_HOST}..."
  ssh -o ConnectTimeout=10 -- "${PI_HOST}" true
fi

if ssh -- "${PI_HOST}" "test -w ${STAGING} && sudo -n -l /usr/local/sbin/panchangam-install-web >/dev/null 2>&1"; then
  log "Uploading build/web to ${PI_HOST}:${STAGING}/web..."
  ssh -- "${PI_HOST}" "rm -rf ${STAGING}/web && mkdir -p ${STAGING}/web"
  scp -rq build/web/. "${PI_HOST}:${STAGING}/web/"
  log "Installing via panchangam-install-web..."
  ssh -- "${PI_HOST}" "sudo -n /usr/local/sbin/panchangam-install-web"
else
  log "Installing atomically into ${PI_HOST}:${REMOTE_DOCROOT} via sudo..."
  REMOTE_TMP=$(ssh -- "${PI_HOST}" "mktemp -d /tmp/panchangam-web.XXXXXX")
  scp -rq build/web/. "${PI_HOST}:${REMOTE_TMP}/"
  ssh -- "${PI_HOST}" "
    sudo rm -rf ${REMOTE_DOCROOT}.new &&
    sudo mv '${REMOTE_TMP}' ${REMOTE_DOCROOT}.new &&
    sudo find ${REMOTE_DOCROOT}.new -name '.DS_Store' -delete &&
    sudo chown -R www-data:www-data ${REMOTE_DOCROOT}.new &&
    sudo find ${REMOTE_DOCROOT}.new -type d -exec chmod 0755 {} + &&
    sudo find ${REMOTE_DOCROOT}.new -type f -exec chmod 0644 {} + &&
    sudo rm -rf ${REMOTE_DOCROOT}.prev &&
    ([ -d ${REMOTE_DOCROOT} ] && sudo mv ${REMOTE_DOCROOT} ${REMOTE_DOCROOT}.prev || true) &&
    sudo mv ${REMOTE_DOCROOT}.new ${REMOTE_DOCROOT} &&
    sudo rm -rf ${REMOTE_DOCROOT}.prev
  "
fi

log "Verifying https://lahari.org/panchangam/ ..."
if curl -fsS --max-time 15 https://lahari.org/panchangam/index.html | grep -q 'base href="/panchangam/"'; then
  log "Deployed and verified live: https://lahari.org/panchangam/"
else
  log "Warning: post-deploy HTTPS check for https://lahari.org/panchangam/ failed."
  exit 1
fi
