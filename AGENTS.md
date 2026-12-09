# AGENTS.md

Guidance for AI agents working in this repository.

## Repository purpose

Podman-backed DevContainer for team use. Provides a reproducible, portable development environment via `devcontainer-cli`. The `.devcontainer/` folder is the shareable artifact; personal credential and vault mounts are configured per-developer via `localEnv` refs.

## File structure

```
.devcontainer/
  Containerfile       — base image, user creation, commented tool install block
  devcontainer.json   — JSONC (comments allowed), runArgs, mounts, features
Taskfile.dist.yaml    — shared tasks, includes Taskfile_{{OS}}.yaml as "platform" namespace
Taskfile_linux.yaml   — Linux/WSL platform tasks
Taskfile_darwin.yaml  — macOS platform tasks
Taskfile_windows.yaml — Windows PowerShell platform tasks
README.md             — human setup guide
CONTRIBUTING.md       — how to make changes
AGENTS.md             — this file
```

## Hard rules — do not violate

- **Do not remove `--userns=keep-id` or `--security-opt=label=disable`** from `runArgs` in `devcontainer.json`. Both are required for Podman rootless operation. Removing either breaks file ownership or volume mounts.
- **Do not add `USER` to `Containerfile`** or `remoteUser` / `containerUser` to `devcontainer.json`. Podman injects an extra intermediate container for uid remapping when these are set, and VS Code Dev Containers loses the connection.
- **Do not strip comments from `devcontainer.json`**. It is JSONC (JSON with comments). The comments explain non-obvious decisions and are load-bearing for teammates reading the file.
- **Do not change the base image tag** (`debian:trixie-20261123-slim`) without an explicit instruction to do so. The tag is intentionally pinned for reproducibility.
- **Do not uncomment or populate the tool install block** in `Containerfile` unless explicitly asked. It is a placeholder for the developer to fill in.
- **Do not hardcode paths** in `devcontainer.json`. All host paths must use `${localEnv:VARIABLE}` refs.

## Conventions

- **Long flag names** in all shell commands and Taskfile tasks — `--docker-path` not `-d`, `--yes` not `-y`.
- **`--no-install-recommends`** on every `apt-get install`.
- **`rm --recursive --force /var/lib/apt/lists/*`** at the end of every `RUN apt-get` block to clear the package cache.
- Taskfile OS-specific tasks live in the `platform:` namespace (e.g., `platform:ssh-check`).
- PowerShell tasks in `Taskfile_windows.yaml` use `powershell -NoProfile -NonInteractive -Command`.

## Key design decisions (read before changing)

- **Why Debian Trixie slim?** Bookworm (stable) has older packages. Trixie (testing) ships the team's required versions. For a dev container, testing-channel risk is acceptable. The `-slim` variant removes man pages, docs, and locale data permanently via a dpkg config.
- **Why uid 1000?** `--userns=keep-id` maps the host uid into the container at the same value. uid 1000 is standard for the first user on Linux. Teammates with a different host uid need to rebuild with their uid.
- **Why SSH agent forwarding instead of `~/.ssh` mount?** Keys never enter the container. The socket is forwarded; signing happens on the host.
- **Why `~/.aws` read-write?** AWS SSO re-auth writes to `~/.aws/sso/cache/`. Read-only breaks `aws sso login`.
- **Why no `workspaceMount` default?** `~/dev` is explicitly mounted as `/home/dev/projects` so all repos are accessible inside the container at a known path.
