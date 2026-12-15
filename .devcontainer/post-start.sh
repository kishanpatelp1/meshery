#!/usr/bin/env bash
# Runs on every codespace start (after a stop, not after a rebuild).
# Starts the Meshery server (:9081) and the UI dev server (:3000) if they
# are not already running. Both are forwarded automatically by Codespaces.
set -euo pipefail

cd "$(dirname "$0")/.."

BUILD="$(git describe --tags "$(git rev-list --tags --max-count=1)" 2>/dev/null || echo dev)"
PROVIDERS="$(awk '!/^[[:space:]]*#/ && /=/ { sub(/^[^=]*=/, ""); print }' install/providers.env | paste -sd, -)"

start_server() {
  if pgrep -x main >/dev/null 2>&1; then
    echo "[devcontainer] Meshery server already running"
    return 0
  fi
  echo "[devcontainer] Starting Meshery server on :9081"
  (
    cd server/cmd
    BUILD="$BUILD" \
    PROVIDER_BASE_URLS="$PROVIDERS" \
    PORT=9081 \
    DEBUG=true \
    APP_PATH=./apps.json \
    KEYS_PATH=../../server/permissions/keys.csv \
    nohup ../../main > /tmp/meshery-server.log 2>&1 &
  )
}

start_ui() {
  if pgrep -f ui_dev_server.js >/dev/null 2>&1; then
    echo "[devcontainer] Meshery UI already running"
    return 0
  fi
  echo "[devcontainer] Starting Meshery UI on :3000"
  (
    cd ui
    # The first `next dev` may exit once to show a security advisory reminder;
    # a retry continues the original task.
    for attempt in 1 2 3; do
      nohup node ui_dev_server.js >> /tmp/meshery-ui.log 2>&1 &
      pid=$!
      sleep 15
      if kill -0 "$pid" >/dev/null 2>&1; then
        return 0
      fi
      echo "[devcontainer] UI exited on attempt $attempt, retrying"
    done
  )
}

start_server
start_ui

echo "[devcontainer] Meshery ready: UI on :3000, API on :9081"
echo "[devcontainer] Logs: /tmp/meshery-server.log and /tmp/meshery-ui.log"
