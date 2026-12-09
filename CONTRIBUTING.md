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
task build         # build the image after any Containerfile change
task up            # start the devcontainer (gateway auto-starts via post-start.sh)
task exec          # open a bash shell inside
task down          # stop and remove the container
```

After `task up`, the KiroCrew gateway starts automatically at `http://localhost:5476`. On first run, sign in with `kiro-cli login` inside the container.

## Adding tools to the container

Edit `.devcontainer/Containerfile`. Add packages to the existing `apt-get install` block:

```dockerfile
RUN apt-get update && apt-get install --yes --no-install-recommends \
    ca-certificates \
    git \
    curl \
    wget \
    build-essential \
    neovim \
    your-tool-here \
    && rm --recursive --force /var/lib/apt/lists/*
```

Rules:
- `ca-certificates` must be present — do not remove it.
- Always use `--no-install-recommends`.
- Always clean up `apt/lists` in the same `RUN` layer.
- Do NOT add the Python DevContainer feature — Python 3.12 is already in the base image.
- Run `task build` after any Containerfile change, then `task up` to test.

## Updating the base image

The base is `ghcr.io/kirodotdev/kirocrew:stable`. Check for new releases:

```bash
# Inspect the current image version
skopeo inspect docker://ghcr.io/kirodotdev/kirocrew:stable \
  | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['Labels'].get('org.opencontainers.image.version',''))"

# Pin to a specific version for reproducibility (optional)
# FROM ghcr.io/kirodotdev/kirocrew:0.14.3
```

After changing the FROM tag, run `task rebuild` to pick up the new base.

## Lifecycle scripts

Scripts live in `.devcontainer/scripts/`:

| Script | Trigger | Purpose |
|---|---|---|
| `post-create.sh` | First container creation only | Clone Neovim config |
| `post-start.sh` | Every container start | Start KiroCrew gateway in background |

**`post-start.sh` rule:** the gateway must be backgrounded (`nohup kirocrew gateway ... &`). Running it in the foreground blocks VS Code from connecting to the container.

## Adding or changing Taskfile tasks

Shared tasks go in `Taskfile.dist.yaml`. OS-specific tasks go in the appropriate `Taskfile_<os>.yaml` under the `platform:` namespace. KiroCrew standalone container tasks live in the `kirocrew:` namespace in `Taskfile.dist.yaml`.

Conventions:
- Use long flag names (`--docker-path`, not `-d`).
- Tasks that shell out to platform-specific commands belong in the OS taskfile, not the shared one.
- Windows tasks call `.ps1` scripts via `powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File`.

## Changing mounts or runArgs

All host paths in `devcontainer.json` must use `${localEnv:VARIABLE}` — never a hardcoded path.

The following `runArgs` entries are required and must not be removed:

| Flag | Reason |
|---|---|
| `--userns=keep-id` | Maps host uid into container — prevents EACCES on file writes |
| `--security-opt=label=disable` | Disables SELinux mount labeling — required on Fedora/RHEL hosts |
| `--env=KIROCREW_ALLOW_UNSANDBOXED=1` | Re-enables agent execution under Podman's seccomp policy |

Do not add `USER` to `Containerfile` or `remoteUser` / `containerUser` to `devcontainer.json` — Podman injects an extra intermediate container and VS Code loses the connection.

## Commit style

Use [Conventional Commits](https://www.conventionalcommits.org/):

```
feat: add ripgrep and fd to Containerfile
fix: correct Podman socket path in Taskfile_darwin.yaml
docs: add macOS Podman Desktop setup to README
chore: bump base image to ghcr.io/kirodotdev/kirocrew:0.15.0
```

## File ownership

| File | Shared with team? |
|---|---|
| `.devcontainer/Containerfile` | Yes — commit |
| `.devcontainer/devcontainer.json` | Yes — commit |
| `.devcontainer/scripts/post-create.sh` | Yes — commit |
| `.devcontainer/scripts/post-start.sh` | Yes — commit |
| `Taskfile.dist.yaml` | Yes — commit |
| `Taskfile_*.yaml` | Yes — commit |
| `README.md` | Yes — commit |
| `AGENTS.md` | Yes — commit |
| `CONTRIBUTING.md` | Yes — commit |
| Personal env vars (`OBSIDIAN_VAULT_PATH`, etc.) | No — shell profile only, never committed |
