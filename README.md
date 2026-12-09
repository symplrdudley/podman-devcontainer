# Podman DevContainer — Team Dev Environment

A reproducible, portable dev environment using `devcontainer-cli` backed by Podman. Works anywhere devcontainer-cli and Podman are installed — Podman Desktop is optional, not required.

**Goal:** reproducibility and portability, not a security boundary.

---

## Architecture

Two containers run side by side on the same Podman host.

```mermaid
flowchart TB
    subgraph windows["Windows / macOS / Linux (your machine)"]
        browser["Browser"]
        vscode["VS Code + Dev Containers"]
    end

    subgraph host["WSL / Podman host"]
        ssh["SSH agent socket"]

        subgraph kc["KiroCrew Container  :5476"]
            gateway["Gateway dashboard"]
            kc_cli["kiro-cli  →  Kiro LLM"]
        end

        subgraph dc["Dev Container  debian:trixie-slim"]
            tools["Go · Python · Node\ngh · aws-cli · az-cli\nNeovim · kiro-cli"]
        end

        subgraph mounts["Host bind mounts"]
            dev["~/dev/"]
            aws["~/.aws  (rw — SSO cache)"]
            kiro["~/.kiro  (rw)"]
            vault["Obsidian vault  (rw)"]
        end

        kc_vol[("kirocrew-home\nPodman volume")]
    end

    browser   -->|"localhost:5476"| gateway
    vscode    -->|"devcontainer exec"| tools
    gateway  ---  kc_vol
    tools    ---  dev
    tools    ---  aws
    tools    ---  kiro
    tools    ---  vault
    ssh      -.->|"socket forward"| tools
```

**KiroCrew container** — always-on gateway. State lives in a named Podman volume (`kirocrew-home`). Start with `task kirocrew:up`, sign in once with `task kirocrew:login`, access the dashboard at `http://localhost:5476`.

**Dev container** — your toolchain. All repos accessible at `/home/dev/projects`. Credentials and vault come in as bind mounts. SSH keys never enter the container — forwarded via agent socket.

---

## Prerequisites

| Tool | Install |
|---|---|
| `devcontainer-cli` | `npm install -g @devcontainers/cli` |
| `podman` | [podman.io](https://podman.io) or Podman Desktop |
| `task` | [taskfile.dev](https://taskfile.dev) |

### Installing devcontainer-cli on Linux / WSL

`npm install -g` writes to `/usr/local/lib/node_modules` by default, which requires root. Set npm's prefix to your user directory instead:

```bash
npm config set prefix ~/.local
npm install -g @devcontainers/cli
```

Then make sure `~/.local/bin` is on your PATH. Add it to your shell drop-in if it isn't:

```bash
# Check first
echo $PATH | grep --fixed-strings ~/.local/bin

# Add if missing (adjust path to match your shell's drop-in directory)
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc.d/local-bin.sh
source ~/.bashrc.d/local-bin.sh
```

Verify:

```bash
devcontainer --version
```

> **Package name:** the package is `@devcontainers/cli` — note the `s`. `@devcontainer/cli` (without the `s`) does not exist and returns a 404.

---

## Environment variables

Set these in your shell profile before running any task.

```bash
# Absolute path to your Obsidian vault directory
export OBSIDIAN_VAULT_PATH="/path/to/your/vault"

# SSH agent socket — usually already set; verify with: echo $SSH_AUTH_SOCK
# If not set, see SSH Agent Forwarding below.
```

Verify SSH agent socket is ready before starting:

```bash
task ssh-check
```

---

## Quick start

```bash
# Start the devcontainer
task up

# Open a shell inside the running container
task exec

# Stop and remove the container
task down

# Rebuild the image (after editing Containerfile)
task build
```

---

## uid 1000 assumption

The Containerfile creates a `dev` user at **uid 1000 / gid 1000**. The `--userns=keep-id` flag in `runArgs` maps your host uid into the container at the same value.

This works correctly when your host uid is 1000. Check yours:

```bash
id --user
```

**If your uid is not 1000:** update the `groupadd` and `useradd` lines in `.devcontainer/Containerfile` to match, then rebuild with `task build`.

---

## SSH agent forwarding

SSH keys are forwarded via the agent socket — they never enter the container. This is safer than mounting `~/.ssh`.

### Linux (native)

If `SSH_AUTH_SOCK` is not set:

```bash
eval $(ssh-agent -s)
ssh-add ~/.ssh/id_ed25519
```

### Linux (WSL)

The Windows OpenSSH agent runs as a named pipe (`\\.\pipe\openssh-ssh-agent`). It is not directly accessible from a Podman container. A bridge is required.

**Option 1 — wsl2-ssh-pageant:**
```bash
# https://github.com/BlackReloaded/wsl2-ssh-pageant
# Follow the install instructions; it bridges the Windows pipe to a Unix socket.
```

**Option 2 — npiperelay:**
```bash
# https://github.com/jstarks/npiperelay
# Pairs with socat to expose the Windows pipe as SSH_AUTH_SOCK.
```

Add the bridge startup to your `~/.bashrc` or `~/.zshrc` and export `SSH_AUTH_SOCK` to the socket path the bridge creates.

> **Fallback:** if the bridge is not set up, you can mount `~/.ssh` read-only instead. Remove the SSH socket `runArgs` lines from `devcontainer.json` and add `"source=${localEnv:HOME}/.ssh,target=/home/dev/.ssh,type=bind,readonly"` to `mounts`.

### macOS

macOS sets `SSH_AUTH_SOCK` automatically at login. If your key is not loaded:

```bash
ssh-add --apple-use-keychain ~/.ssh/id_ed25519
```

### Windows (Podman Desktop)

SSH agent forwarding into a Podman container on Windows requires bridging the Windows OpenSSH agent pipe to a Unix socket. See the WSL section above — the same tools work from a Windows PowerShell context if you are running devcontainer-cli from WSL.

If running purely from PowerShell (not WSL), use the `~/.ssh` read-only mount fallback described above.

---

## VS Code integration

Open this folder in VS Code and choose **Reopen in Container** when prompted. VS Code uses the Dev Containers extension.

**Configure VS Code to use Podman:**

```json
// .vscode/settings.json
{
  "dev.containers.dockerPath": "podman"
}
```

This is already set in `devcontainer.json` under `customizations.vscode.settings`.

**Podman Desktop:** enable Docker compatibility mode so the Dev Containers extension can find Podman without manual configuration:
*Settings → Docker Compatibility → Enable*

---

## Adding tools

The Containerfile has a commented-out `apt-get install` block. To add tools:

1. Uncomment and edit the block.
2. `ca-certificates` must be first — the slim image strips it and HTTPS fails without it.
3. Always use `--no-install-recommends` to avoid pulling in packages you didn't ask for.
4. Run `task build` to rebuild, then `task up` to start the updated container.

---

## Updating the base image

The Containerfile pins a specific Debian Trixie dated tag for reproducibility. To update:

1. Check available tags: `skopeo list-tags docker://docker.io/library/debian`
2. Pick the latest `trixie-YYYYMMDD-slim` tag.
3. Update the `FROM` line in `.devcontainer/Containerfile`.
4. Rebuild: `task build`.

When Trixie becomes Debian 13 stable, swap the tag to the stable release name.

---

## Troubleshooting

**`EACCES: permission denied` on file writes**
Add `--userns=keep-id` to `runArgs` in `devcontainer.json`. It should already be there — verify it was not accidentally removed.

**"Extra container" / VS Code can't connect**
Remove `USER` from `Containerfile` and `remoteUser` / `containerUser` from `devcontainer.json`. Use `--userns=keep-id` instead.

**`SSH_AUTH_SOCK` not reachable inside container**
Run `task ssh-check` on the host first. If the socket exists on the host but not inside the container, the volume mount path may differ — check `SSH_AUTH_SOCK` value and verify Podman can bind that socket type.

**AWS SSO token expired**
Run `aws sso login` inside the container. `~/.aws` is mounted read-write so the cache write succeeds. If the SSO redirect needs a browser and port forwarding is not configured, pre-authenticate on the host before `task up`.
