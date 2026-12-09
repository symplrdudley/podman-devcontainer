#Requires -Version 5.1
<#
.SYNOPSIS
    Check SSH_AUTH_SOCK for Windows / WSL bridge setup.
.DESCRIPTION
    Verifies SSH_AUTH_SOCK is set. On Windows, SSH agent forwarding into a
    Podman container requires bridging the Windows OpenSSH agent named pipe
    to a Unix socket that Podman can mount.
    Called by Taskfile_windows.yaml ssh-check task.
#>

if (-not $env:SSH_AUTH_SOCK) {
    Write-Warning 'SSH_AUTH_SOCK is not set.'
    Write-Host ''
    Write-Host 'SSH agent forwarding into a Podman container on Windows requires a bridge'
    Write-Host 'from the Windows OpenSSH agent pipe to a socket Podman can mount.'
    Write-Host ''
    Write-Host 'Options:'
    Write-Host '  wsl2-ssh-pageant : https://github.com/BlackReloaded/wsl2-ssh-pageant'
    Write-Host '  npiperelay       : https://github.com/jstarks/npiperelay'
    Write-Host ''
    Write-Host 'Enable the Windows OpenSSH Authentication Agent (run as Administrator):'
    Write-Host '  Set-Service -Name ssh-agent -StartupType Automatic'
    Write-Host '  Start-Service ssh-agent'
    Write-Host '  ssh-add $env:USERPROFILE\.ssh\id_ed25519'
    Write-Host ''
    Write-Host 'See README.md -> SSH Agent Forwarding -> Windows for full setup steps.'
    exit 1
}

Write-Host "SSH_AUTH_SOCK is set: $env:SSH_AUTH_SOCK"
Write-Host 'NOTE: Verify this socket is reachable from inside a Podman container.'
