#!/usr/bin/env bash
# socket-path.sh — print Podman Desktop machine socket path for DOCKER_HOST (macOS)
set -euo pipefail

SOCK="$HOME/.local/share/containers/podman/machine/podman-machine-default/podman.sock"

if [ -S "$SOCK" ]; then
    echo "unix://$SOCK"
else
    echo "ERROR: Podman Desktop socket not found at: $SOCK"
    echo "Start Podman Desktop and ensure a machine is running."
    exit 1
fi
