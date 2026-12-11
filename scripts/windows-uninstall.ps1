#Requires -RunAsAdministrator
param(
    [switch]$Silent,
    [switch]$RemoveConfig
)

<#
.SYNOPSIS
    Removes the tunnel-client Windows service and optionally its files.
#>

$ErrorActionPreference = 'Stop'

$InstallDir  = "$env:ProgramFiles\clientproxy\tunnel-client"
$ConfigDir   = "$env:ProgramData\clientproxy\tunnel-client"
$ServiceName = 'tunnel-client'

Write-Host "=== clientproxy.io Tunnel Client Uninstaller ===" -ForegroundColor Cyan

$svc = "$InstallDir\tunnel-client-svc.exe"

if (Get-Service $ServiceName -ErrorAction SilentlyContinue) {
    Write-Host "Stopping and removing service..."
    & $svc stop      | Out-Null
    & $svc uninstall
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to remove the $ServiceName service (exit code $LASTEXITCODE)."
    }
    Write-Host "Service removed." -ForegroundColor Green
} else {
    Write-Host "Service not found — nothing to remove."
}

# Remove machine-level env vars
[System.Environment]::SetEnvironmentVariable('TUNNEL_API_URL', $null, 'Machine')
[System.Environment]::SetEnvironmentVariable('TUNNEL_ID',      $null, 'Machine')
[System.Environment]::SetEnvironmentVariable('TUNNEL_API_KEY', $null, 'Machine')

if ($RemoveConfig) {
    Remove-Item -Recurse -Force $ConfigDir -ErrorAction SilentlyContinue
    Write-Host "Configuration removed." -ForegroundColor Green
}

if (-not $Silent) {
    $removeFiles = Read-Host "Remove program files from $InstallDir? [y/N]"
    if ($removeFiles -eq 'y' -or $removeFiles -eq 'Y') {
        Remove-Item -Recurse -Force $InstallDir -ErrorAction SilentlyContinue
        Write-Host "Program files removed." -ForegroundColor Green
        if (-not $RemoveConfig) {
            Write-Host "Note: config in $ConfigDir was kept."
        }
    }
}
