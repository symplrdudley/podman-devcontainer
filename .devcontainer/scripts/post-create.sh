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
mkdir -p /home/kirocrew/.config
if [ ! -d /home/kirocrew/.config/nvim ]; then
    git clone https://github.com/symplrdudley/kickstart.nvim /home/kirocrew/.config/nvim
    echo "==> post-create: kickstart.nvim cloned"
else
    echo "==> post-create: ~/.config/nvim already exists, skipping clone"
fi

# Note: kiro-cli is bundled in the KiroCrew base image — no install needed here.
# Run `task kirocrew:login` or `kiro-cli login` after first start to authenticate.

echo "==> post-create: done"
