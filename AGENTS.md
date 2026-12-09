# AGENTS.md

Guidance for AI agents working in this repository.

## Repository purpose

Podman-backed DevContainer for team use. Provides a reproducible, portable development environment via `devcontainer-cli`. The base image is `ghcr.io/kirodotdev/kirocrew:stable` — the KiroCrew gateway + kiro-cli + Python 3.12, with dev tools added on top. The `.devcontainer/` folder is the shareable artifact; personal credential and vault mounts are configured per-developer via `localEnv` refs.

## File structure

```
.devcontainer/
  Containerfile           — FROM kirocrew:stable, adds dev tools
  devcontainer.json       — JSONC (comments allowed), runArgs, mounts, features
  scripts/
    post-create.sh        — runs once on first create (clone nvim config)
    post-start.sh         — runs on every start (start kirocrew gateway)
Taskfile.dist.yaml        — shared tasks including kirocrew: namespace
Taskfile_linux.yaml       — Linux/WSL platform tasks
Taskfile_darwin.yaml      — macOS platform tasks
Taskfile_windows.yaml     — Windows PowerShell platform tasks
README.md                 — human setup guide
CONTRIBUTING.md           — how to make changes
AGENTS.md                 — this file
```

## Hard rules — do not violate

- **Do not remove `--userns=keep-id` or `--security-opt=label=disable`** from `runArgs` in `devcontainer.json`. Both are required for Podman rootless operation. Removing either breaks file ownership or volume mounts.
- **Do not add `USER` to `Containerfile` as the final directive** or `remoteUser` / `containerUser` to `devcontainer.json`. Podman injects an extra intermediate container for uid remapping when these are set at runtime, and VS Code Dev Containers loses the connection. Exception: `USER root` during build layers (e.g. for `apt-get install`) is required and fine — just restore `USER kirocrew` after each such block.
- **Do not strip comments from `devcontainer.json`**. It is JSONC (JSON with comments). The comments explain non-obvious decisions and are load-bearing for teammates reading the file.
- **Do not change the base image** (`ghcr.io/kirodotdev/kirocrew:stable`) without an explicit instruction to do so. The base ships kiro-cli, kirocrew, and Python 3.12 — changing it may break the gateway startup.
- **Do not add a Python DevContainer feature**. Python 3.12 is already in the base image. Adding the feature is redundant and may conflict.
- **Do not hardcode paths** in `devcontainer.json`. All host paths must use `${localEnv:VARIABLE}` refs.
- **Do not modify `post-start.sh`** to run the gateway in the foreground — it must stay backgrounded (`nohup ... &`). A foreground gateway blocks VS Code from connecting.

## Conventions

- **Long flag names** in all shell commands and Taskfile tasks — `--docker-path` not `-d`, `--yes` not `-y`.
- **`--no-install-recommends`** on every `apt-get install`.
- **`rm --recursive --force /var/lib/apt/lists/*`** at the end of every `RUN apt-get` block to clear the package cache.
- Taskfile OS-specific tasks live in the `platform:` namespace (e.g., `platform:ssh-check`).
- KiroCrew standalone container tasks live in the `kirocrew:` namespace in `Taskfile.dist.yaml`.
- PowerShell tasks in `Taskfile_windows.yaml` call `.ps1` scripts via `powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File`.

## Key design decisions (read before changing)

- **Why KiroCrew as base?** The base image ships kiro-cli (bundled), the KiroCrew gateway, and Python 3.12 — building on top gives a single container with the full AI agent stack plus dev tools. No cross-container networking needed.
- **Why Debian Bookworm (not Trixie)?** The KiroCrew base uses the official `python:3.12` Docker image, which is Debian Bookworm. Package versions are older than Trixie but DevContainer features (Go, gh, aws-cli, az-cli) install from their own sources and are not affected.
- **Why no uid 1000 user creation?** The `kirocrew` user comes from the base image. `--userns=keep-id` maps the host uid into the container at the same value. File ownership in bind mounts is correct as long as the host uid matches the kirocrew uid.
- **Why SSH agent forwarding instead of `~/.ssh` mount?** Keys never enter the container. The socket is forwarded; signing happens on the host.
- **Why `~/.aws` read-write?** AWS SSO re-auth writes to `~/.aws/sso/cache/`. kiro-cli inside the container authenticates via this mount. When tokens expire, `aws sso login` on the host refreshes them — the container sees the update immediately.
- **Why `post-start.sh` for the gateway?** devcontainer overrides the base image's CMD/ENTRYPOINT to keep the container alive. The gateway must be started explicitly on each container start. `postStartCommand` calls the script; the script backgrounds the gateway so VS Code can connect.
- **Why `KIROCREW_ALLOW_UNSANDBOXED=1`?** KiroCrew probes for a Linux user-namespace sandbox at startup. Under Podman's seccomp policy the probe fails and agents are disabled (fail-closed). This env var re-enables agent execution without the inner sandbox.
