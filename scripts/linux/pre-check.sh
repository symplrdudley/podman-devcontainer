#!/usr/bin/env bash
# pre-check.sh — verify required tools are on PATH (Linux / WSL)
set -euo pipefail

missing=()
for tool in devcontainer podman task; do
    if ! command -v "$tool" > /dev/null 2>&1; then
        missing+=("$tool")
    fi
done

if [ ${#missing[@]} -gt 0 ]; then
    echo "ERROR: missing tools: ${missing[*]}"
    echo ""
    echo "Install missing tools:"
    echo "  devcontainer  - npm install -g @devcontainers/cli"
    echo "  podman        - https://podman.io or your distro package manager"
    echo "  task          - https://taskfile.dev"
    echo ""
    echo "On WSL, tools must be installed inside the WSL distro, not just"
    echo "on the Windows host."
    exit 1
fi

echo "All required tools found."
