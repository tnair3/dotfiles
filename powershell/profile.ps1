# PowerShell 7 profile: UTF-8 everywhere, Fastfetch in interactive console sessions
try {
    [Console]::InputEncoding  = [System.Text.Encoding]::UTF8
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
    $OutputEncoding = [System.Text.UTF8Encoding]::new($false)
    chcp 65001 > $null
} catch {}

# Skip the banner for scripts and one-off commands (any launch argument except -NoLogo, unless -NoExit is used)
$launchArgs = @([Environment]::GetCommandLineArgs() | Select-Object -Skip 1 | Where-Object { $_ -ne '-NoLogo' })
$interactive = $launchArgs.Count -eq 0 -or $launchArgs -contains '-NoExit'

# Do not check WT_SESSION here: it is missing when PowerShell is opened directly and handed to Windows Terminal
if ($interactive -and $Host.Name -eq 'ConsoleHost' -and $env:TERM_PROGRAM -ne 'vscode') {
    # Opened from the taskbar, the tab would otherwise be titled with the path to pwsh.exe
    $Host.UI.RawUI.WindowTitle = 'PowerShell'
    Clear-Host
    if (Get-Command fastfetch -ErrorAction SilentlyContinue) {
        # Explicit path so Fastfetch always uses this config
        fastfetch -c "$HOME/.config/fastfetch/config.jsonc"
    }
}
# Starship prompt, including in VS Code. Config: ~/.config/starship.toml
if ($interactive -and (Get-Command starship -ErrorAction SilentlyContinue)) {
    Invoke-Expression (&starship init powershell)
}
Remove-Variable launchArgs, interactive
