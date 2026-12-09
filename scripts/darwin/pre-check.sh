#!/usr/bin/env bash
# pre-check.sh — verify required tools are on PATH (macOS)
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
    echo "  podman        - https://podman-desktop.io  OR  brew install podman"
    echo "  task          - https://taskfile.dev  OR  brew install go-task"
    exit 1
fi

echo "All required tools found."
