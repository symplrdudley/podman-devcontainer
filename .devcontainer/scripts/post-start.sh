#!/usr/bin/env bash
# post-start.sh — runs on every container start (including after rebuild).
# Triggered by postStartCommand in devcontainer.json.
# Use this for services that must be running during the dev session.
set -euo pipefail

echo "==> post-start: starting"

# --- KiroCrew gateway ---------------------------------------------------------
# Start the KiroCrew gateway in the background.
# Dashboard is available at http://localhost:5476 once it finishes starting.
# Logs: /home/kirocrew/.kiro/crew/gateway.log
mkdir -p /home/kirocrew/.kiro/crew
if pgrep -f "kirocrew gateway" > /dev/null 2>&1; then
    echo "==> post-start: KiroCrew gateway already running"
else
    echo "==> post-start: starting KiroCrew gateway"
    nohup kirocrew gateway > /home/kirocrew/.kiro/crew/gateway.log 2>&1 &
    echo "==> post-start: gateway started (pid $!)"
    echo "==> post-start: dashboard at http://localhost:5476"
    echo "==> post-start: first run? authenticate with: kiro-cli login"
fi

echo "==> post-start: done"
