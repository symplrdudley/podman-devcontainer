#!/usr/bin/env bash
# ssh-check.sh — verify SSH agent socket is set and reachable (Linux / WSL)
set -euo pipefail

if [ -z "${SSH_AUTH_SOCK:-}" ]; then
    echo "ERROR: SSH_AUTH_SOCK is not set."
    echo ""
    echo "On native Linux:"
    echo "  eval \$(ssh-agent -s)"
    echo "  ssh-add ~/.ssh/id_ed25519"
    echo ""
    echo "On WSL with Windows OpenSSH agent:"
    echo "  Install wsl2-ssh-pageant or npiperelay to bridge the Windows pipe."
    echo "  wsl2-ssh-pageant : https://github.com/BlackReloaded/wsl2-ssh-pageant"
    echo "  npiperelay       : https://github.com/jstarks/npiperelay"
    echo ""
    echo "  After setup, set SSH_AUTH_SOCK in .env to the socket path the bridge creates."
    echo "  See README.md -> SSH Agent Forwarding -> WSL."
    exit 1
fi

if [ ! -S "$SSH_AUTH_SOCK" ]; then
    echo "ERROR: SSH_AUTH_SOCK is set but socket not found: $SSH_AUTH_SOCK"
    echo ""
    echo "On WSL the Windows agent pipe may not be bridged yet."
    echo "See README.md -> SSH Agent Forwarding -> WSL."
    exit 1
fi

echo "SSH agent socket OK: $SSH_AUTH_SOCK"
