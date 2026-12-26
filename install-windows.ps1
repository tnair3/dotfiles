# Links the Windows configs in this repo to the places programs look for them.
# Needs an administrator PowerShell, or Developer Mode turned on. Safe to run again.
# Anything already in the way is renamed to <name>.bak-<date>, never deleted.
param(
    [string]$HomeDir = $HOME,
    [string]$Documents = [Environment]::GetFolderPath('MyDocuments')
)
$ErrorActionPreference = 'Stop'

# Location the program reads -> real file or folder in this repo
$links = [ordered]@{
    "$HomeDir\.config\starship.toml"    = "$PSScriptRoot\starship\starship.windows.toml"
    "$HomeDir\.config\fastfetch"        = "$PSScriptRoot\fastfetch"
    "$Documents\PowerShell\profile.ps1" = "$PSScriptRoot\powershell\profile.ps1"
}

# Check that links can be created before touching anything
$probe = Join-Path ([IO.Path]::GetTempPath()) "dotfiles-link-test-$PID"
try {
    New-Item -ItemType SymbolicLink -Path $probe -Target "$PSScriptRoot\install.ps1" | Out-Null
    [IO.File]::Delete($probe)
} catch {
    Write-Host "Can't create links, so nothing was changed: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host 'Run this from an administrator PowerShell, or turn on Developer Mode.'
    exit 1
}

$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
foreach ($path in $links.Keys) {
    $source = $links[$path]
    if (-not (Test-Path -LiteralPath $source)) { throw "Missing from the repo: $source" }

    $existing = Get-Item -LiteralPath $path -Force -ErrorAction SilentlyContinue
    if ($existing -and $existing.LinkType -and $existing.Target -contains $source) {
        Write-Host "Already linked: $path"
        continue
    }

    $backup = $null
    if ($existing) {
        $backup = "$path.bak-$stamp"
        Move-Item -LiteralPath $path -Destination $backup
        Write-Host "Backed up: $backup"
    }
    New-Item -ItemType Directory -Force -Path (Split-Path $path) | Out-Null
    try {
        New-Item -ItemType SymbolicLink -Path $path -Target $source | Out-Null
    } catch {
        if ($backup) { Move-Item -LiteralPath $backup -Destination $path }
        throw
    }
    Write-Host "Linked: $path -> $source"
}
