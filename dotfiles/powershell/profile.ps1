# PowerShell 7 profile (Windows twin of dotfiles/.zshrc)
# Installed to Documents\PowerShell\Microsoft.PowerShell_profile.ps1 by install.ps1

# Autocompletion (zsh menu-select equivalent)
if (Get-Module -ListAvailable PSReadLine) {
    Set-PSReadLineOption -PredictionSource HistoryAndPlugin -PredictionViewStyle ListView
    Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete
}

# Conda (Anaconda installs to ~\anaconda3 for per-user installs)
$condaExe = Join-Path $HOME 'anaconda3\Scripts\conda.exe'
if (Test-Path $condaExe) {
    (& $condaExe 'shell.powershell' 'hook') | Out-String | Where-Object { $_ } | Invoke-Expression
}

# PATH
foreach ($dir in @(
        "$HOME\.local\bin"
        "$HOME\.cargo\bin"
        "$HOME\.lmstudio\bin"
        "$HOME\.duckdb\cli\latest"
        "$env:LOCALAPPDATA\Programs\dbt")) {
    if ((Test-Path $dir) -and ($env:Path -split ';') -notcontains $dir) { $env:Path = "$dir;$env:Path" }
}

# API keys (from ~/.env, KEY=value lines)
$envFile = Join-Path $HOME '.env'
if (Test-Path $envFile) {
    foreach ($line in Get-Content $envFile) {
        if ($line -match '^\s*(?:export\s+)?([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*)$') {
            Set-Item "env:$($Matches[1])" ($Matches[2].Trim('"', "'"))
        }
    }
}

# Tool inits
if (Get-Command starship -ErrorAction SilentlyContinue) { Invoke-Expression (&starship init powershell) }
if (Get-Command zoxide -ErrorAction SilentlyContinue) { Invoke-Expression (& { (zoxide init powershell | Out-String) }) }
if (Get-Command atuin -ErrorAction SilentlyContinue) { atuin init powershell | Out-String | Invoke-Expression }

# Aliases (PowerShell aliases cannot take arguments, so these are functions)
if (Get-Command eza -ErrorAction SilentlyContinue) {
    Remove-Item Alias:ls -Force -ErrorAction SilentlyContinue
    function ls { eza @args }
    function ll { eza -l @args }
    function la { eza -la @args }
    function lt { eza --tree @args }
}
function skitty {
    $env:NVIM_APPNAME = 'linkarzu/dotfiles-latest/neovim/neobean'
    try { nvim @args } finally { Remove-Item Env:NVIM_APPNAME -ErrorAction SilentlyContinue }
}
