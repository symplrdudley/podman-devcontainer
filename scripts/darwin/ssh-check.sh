#!/usr/bin/env bash
# ssh-check.sh — verify SSH agent socket is set and reachable (macOS)
set -euo pipefail

if [ -z "${SSH_AUTH_SOCK:-}" ]; then
    echo "ERROR: SSH_AUTH_SOCK is not set."
    echo ""
    echo "macOS sets SSH_AUTH_SOCK automatically at login via launchd."
    echo "If it is missing, your key may not be loaded. Run:"
    echo "  ssh-add --apple-use-keychain ~/.ssh/id_ed25519"
    echo ""
    echo "If SSH_AUTH_SOCK is still unset, verify your terminal is a login"
    echo "shell — the launchd ssh-agent may not propagate to all terminal types."
    exit 1
fi

if [ ! -S "$SSH_AUTH_SOCK" ]; then
    echo "ERROR: SSH_AUTH_SOCK is set but socket not found: $SSH_AUTH_SOCK"
    exit 1
fi

echo "SSH agent socket OK: $SSH_AUTH_SOCK"
