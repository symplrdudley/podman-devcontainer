#!/usr/bin/env bash
# socket-path.sh — print Podman socket path for DOCKER_HOST (Linux / WSL)
set -euo pipefail

SOCK="unix:///run/user/$(id --user)/podman/podman.sock"
echo "$SOCK"
