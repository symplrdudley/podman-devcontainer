#Requires -Version 5.1
<#
.SYNOPSIS
    Verify required tools are on PATH.
.DESCRIPTION
    Checks that devcontainer, podman, and task are all available on PATH.
    Called by Taskfile_windows.yaml pre-check task.
#>

$missing = @()
foreach ($tool in @('devcontainer', 'podman', 'task')) {
    if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) {
        $missing += $tool
    }
}

if ($missing.Count -gt 0) {
    Write-Error "Missing tools: $($missing -join ', '). Install them before running 'task up'."
    Write-Host ''
    Write-Host 'Install missing tools:'
    Write-Host '  devcontainer  - npm install -g @devcontainers/cli'
    Write-Host '  podman        - https://podman-desktop.io'
    Write-Host '  task          - scoop install task  OR  https://taskfile.dev'
    exit 1
}

Write-Host 'All required tools found.'
