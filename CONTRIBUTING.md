# Contributing

## Setup

Clone the repo and copy the env file:

```bash
cp .env.example .env
# Edit .env and fill in your values — see .env.example for per-OS examples
```

### Installing devcontainer-cli

The package is `@devcontainers/cli` — note the `s`. `@devcontainer/cli` (without the `s`) does not exist.

On Linux / WSL, `npm install -g` writes to `/usr/local/lib/node_modules` which requires root. Use a user-local prefix instead:

```bash
npm config set prefix ~/.local
npm install -g @devcontainers/cli
```

Make sure `~/.local/bin` is on PATH:

```bash
echo $PATH | grep --fixed-strings ~/.local/bin

# Add if missing
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc.d/local-bin.sh
source ~/.bashrc.d/local-bin.sh
```

### Verify everything before first run

```bash
task platform:pre-check   # tools on PATH
task ssh-check            # SSH agent socket reachable
```

## Workflow

```bash
task build   # build the image after any Containerfile change
task up      # start the devcontainer
task exec    # open a bash shell inside
task down    # stop and remove the container
```

## Adding tools to the container

Edit `.devcontainer/Containerfile`. The commented-out `apt-get install` block is the placeholder:

```dockerfile
RUN apt-get update && apt-get install --yes --no-install-recommends \
    ca-certificates \
    your-tool-here \
    && rm --recursive --force /var/lib/apt/lists/*
```

Rules:
- `ca-certificates` must be first — the slim image strips it and HTTPS fails without it.
- Always use `--no-install-recommends`.
- Always clean up `apt/lists` in the same `RUN` layer.
- Run `task build` after any Containerfile change, then `task up` to test.

## Updating the base image

```bash
# List available Debian Trixie slim tags
skopeo list-tags docker://docker.io/library/debian | grep trixie.*slim

# Pick the latest dated tag, then update Containerfile:
# FROM debian:trixie-YYYYMMDD-slim

task build
```

When Trixie becomes Debian 13 stable, swap to the stable release tag.

## Adding or changing Taskfile tasks

Shared tasks go in `Taskfile.dist.yaml`. OS-specific tasks go in the appropriate `Taskfile_<os>.yaml` under the `platform:` namespace.

Conventions:
- Use long flag names (`--docker-path`, not `-d`).
- Tasks that shell out to platform-specific commands belong in the OS taskfile, not the shared one.
- Windows tasks must use `powershell -NoProfile -NonInteractive -Command` explicitly — Task does not default to PowerShell on Windows.

## Changing mounts or runArgs

All host paths in `devcontainer.json` must use `${localEnv:VARIABLE}` — never a hardcoded path. Hardcoded paths break the container for every other developer.

The following `runArgs` entries are required and must not be removed:

| Flag | Reason |
|---|---|
| `--userns=keep-id` | Maps host uid into container — prevents EACCES on file writes |
| `--security-opt=label=disable` | Disables SELinux mount labeling — required on Fedora/RHEL hosts |

Do not add `USER` to `Containerfile` or `remoteUser` / `containerUser` to `devcontainer.json` — Podman injects an extra intermediate container for uid remapping when these are set and VS Code loses the connection.

## Commit style

Use [Conventional Commits](https://www.conventionalcommits.org/):

```
feat: add ripgrep and fd to Containerfile
fix: correct Podman socket path in Taskfile_darwin.yaml
docs: add macOS Podman Desktop setup to README
chore: bump base image to trixie-20261201-slim
```

## File ownership

| File | Shared with team? |
|---|---|
| `.devcontainer/Containerfile` | Yes — commit |
| `.devcontainer/devcontainer.json` | Yes — commit |
| `Taskfile.dist.yaml` | Yes — commit |
| `Taskfile_*.yaml` | Yes — commit |
| `README.md` | Yes — commit |
| `AGENTS.md` | Yes — commit |
| `CONTRIBUTING.md` | Yes — commit |
| Personal env vars (`OBSIDIAN_VAULT_PATH`, etc.) | No — shell profile only, never committed |
