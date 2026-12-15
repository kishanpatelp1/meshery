#!/usr/bin/env bash
# Runs once, when the codespace is first created (or rebuilt).
# With Codespaces prebuilds enabled, this runs during the prebuild instead,
# so a new codespace starts with dependencies already installed.
set -euo pipefail

cd "$(dirname "$0")/.."

echo "[devcontainer] Installing C toolchain (CGO sqlite3 for the server build)"
sudo apt-get update
sudo apt-get install -y --no-install-recommends build-essential ca-certificates curl git

echo "[devcontainer] Installing Meshery UI dependencies"
npm ci --prefix ui

echo "[devcontainer] Downloading Go modules"
go mod download

echo "[devcontainer] Building mesheryctl"
go build -o mesheryctl/bin/mesheryctl ./mesheryctl/cmd/mesheryctl

echo "[devcontainer] Building meshery server"
go build -o main ./server/cmd/main.go ./server/cmd/error.go ./server/cmd/instance_id.go

echo "[devcontainer] Provisioning complete"
