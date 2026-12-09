#!/usr/bin/env bash
# post-create.sh — runs once after the container is first created.
# Triggered by postCreateCommand in devcontainer.json.
# Does NOT re-run on task restart or task rebuild — only on first create.
# Put things that must run on every start in post-start.sh instead.
set -euo pipefail

echo "==> post-create: starting"

# --- Neovim config ------------------------------------------------------------
# Clone kickstart.nvim if not already present.
# lazy.nvim bootstraps itself and pulls tree-sitter parsers on first nvim launch.
echo "==> post-create: setting up Neovim config"
mkdir -p /home/dev/.config
if [ ! -d /home/dev/.config/nvim ]; then
    git clone https://github.com/symplrdudley/kickstart.nvim /home/dev/.config/nvim
    echo "==> post-create: kickstart.nvim cloned"
else
    echo "==> post-create: ~/.config/nvim already exists, skipping clone"
fi

# --- Kiro CLI -----------------------------------------------------------------
# Install kiro-cli via the official install script.
# ~/.kiro is mounted from the host so auth carries over immediately.
# The install script places the binary at ~/.local/bin/kiro-cli.
echo "==> post-create: installing kiro-cli"
if command -v kiro-cli > /dev/null 2>&1; then
    echo "==> post-create: kiro-cli already installed ($(kiro-cli --version)), skipping"
else
    curl -fsSL https://cli.kiro.dev/install | bash
    echo "==> post-create: kiro-cli installed"
fi

echo "==> post-create: done"
