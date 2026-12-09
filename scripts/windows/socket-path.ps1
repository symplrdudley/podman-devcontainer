#Requires -Version 5.1
<#
.SYNOPSIS
    Print the Podman Desktop Docker compat pipe path for DOCKER_HOST.
.DESCRIPTION
    Outputs the DOCKER_HOST value for Podman Desktop's Docker compatibility
    named pipe, with setup instructions.
    Called by Taskfile_windows.yaml socket-path task.
#>

Write-Host 'npipe:////./pipe/docker_engine'
Write-Host ''
Write-Host 'To enable this pipe, open Podman Desktop:'
Write-Host '  Settings -> Docker Compatibility -> Enable'
Write-Host ''
Write-Host 'Then set in your shell:'
Write-Host '  $env:DOCKER_HOST = "npipe:////./pipe/docker_engine"'
Write-Host ''
Write-Host 'Or add to .env:'
Write-Host '  DOCKER_HOST=npipe:////./pipe/docker_engine'
