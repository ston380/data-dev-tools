# ============================================================
# data-dev-tools - Windows installer (twin of install.sh)
# Runs on Windows PowerShell 5.1 or PowerShell 7+.
#
#   .\install.ps1                      # Install + config everything
#   .\install.ps1 cloud data           # Install + config specific groups
#   .\install.ps1 cloud --install      # Only install cloud tools
#   .\install.ps1 cloud --config       # Only run config for cloud
#   .\install.ps1 --list               # Show available groups
#
# Single-dash forms (-Install, -Config, -List, -Help) work too.
# ============================================================
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'   # Invoke-WebRequest is very slow with the progress bar
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$ScriptDir = $PSScriptRoot
$AvailableGroups = @('cloud', 'data', 'terminal', 'apps', 'ai', 'vscode', 'config')

# ------------------------------------------------------------
# Helpers
# ------------------------------------------------------------
$esc = [char]27
function Write-Info([string]$Msg) { Write-Host "`n$esc[1;34m  $Msg$esc[0m" }
function Write-Ok([string]$Msg)   { Write-Host "$esc[1;32m   $Msg$esc[0m" }
function Write-Warn([string]$Msg) { Write-Host "$esc[1;33m   $Msg$esc[0m" }
function Write-Fail([string]$Msg) { Write-Host "$esc[1;31m   $Msg$esc[0m" }

function Test-Command([string]$Name) { [bool](Get-Command $Name -ErrorAction SilentlyContinue) }

# Returns $true (overwrite) or $false (skip)
function Confirm-Overwrite([string]$Dest) {
    Write-Warn "$Dest already exists."
    $reply = Read-Host '   Overwrite? [y/N]'
    return ($reply -match '^[Yy]$')
}

# Copy a file, asking before replacing an existing one
function Copy-Dotfile([string]$Source, [string]$Dest, [string]$Label) {
    $dir = Split-Path $Dest -Parent
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    if ((Test-Path $Dest) -and -not (Confirm-Overwrite $Label)) { return $false }
    Copy-Item $Source $Dest -Force
    Write-Ok "Copied $(Split-Path $Source -Leaf) to $Label"
    return $true
}

# Reload PATH from the registry so tools installed earlier in this run are found
function Update-SessionPath {
    $machine = [Environment]::GetEnvironmentVariable('Path', 'Machine')
    $user = [Environment]::GetEnvironmentVariable('Path', 'User')
    $env:Path = "$machine;$user"
    $links = Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Links'
    if ($env:Path -notlike "*$links*") { $env:Path += ";$links" }
}

function Add-UserPath([string]$Dir) {
    $user = [Environment]::GetEnvironmentVariable('Path', 'User')
    if (($user -split ';') -notcontains $Dir) {
        [Environment]::SetEnvironmentVariable('Path', "$user;$Dir".TrimStart(';'), 'User')
        Write-Ok "Added $Dir to user PATH"
    }
    Update-SessionPath
}

function Test-WingetInstalled([string]$Id, [string]$Source) {
    $ErrorActionPreference = 'Continue'   # native stderr must not be fatal on Windows PowerShell 5.1
    $listArgs = @('list', '--id', $Id, '--exact', '--accept-source-agreements', '--disable-interactivity')
    if ($Source) { $listArgs += @('--source', $Source) }
    $out = & winget @listArgs 2>$null | Out-String
    return ($LASTEXITCODE -eq 0 -and $out -match [regex]::Escape($Id))
}

function Install-WingetPackage([hashtable]$Pkg) {
    $ErrorActionPreference = 'Continue'   # native stderr must not be fatal on Windows PowerShell 5.1
    $source = if ($Pkg.Source) { $Pkg.Source } else { 'winget' }
    if (Test-WingetInstalled $Pkg.Id $source) { return 'already installed' }
    $installArgs = @('install', '--id', $Pkg.Id, '--exact', '--source', $source,
        '--accept-package-agreements', '--accept-source-agreements', '--disable-interactivity')
    if ($source -eq 'winget') { $installArgs += '--silent' }
    if ($Pkg.Override) { $installArgs += @('--override', $Pkg.Override) }
    & winget @installArgs *> $null
    # -1978335189 = APPINSTALLER_CLI_ERROR_UPDATE_NOT_APPLICABLE (already up to date)
    if ($LASTEXITCODE -eq 0 -or $LASTEXITCODE -eq -1978335189) { return 'installed' }
    return "failed (winget exit $LASTEXITCODE)"
}

# Install every package listed in winget/<group>.psd1 with [n/total] progress
function Install-WingetGroup([string]$Group) {
    $file = Join-Path $ScriptDir "winget\$Group.psd1"
    $packages = @((Import-PowerShellDataFile $file).Packages)
    $i = 0
    foreach ($pkg in $packages) {
        $i++
        Write-Host ("  [{0}/{1}] {2} ... " -f $i, $packages.Count, $pkg.Name) -NoNewline
        $result = Install-WingetPackage $pkg
        if ($result -like 'failed*') { Write-Warn $result } else { Write-Ok $result }
    }
    Update-SessionPath
}

function Install-Pipx([string]$Package, [string]$Command) {
    Write-Info "  Checking $Package"
    if (Test-Command $Command) { Write-Ok 'Already installed'; return }
    if (-not (Test-Command 'pipx')) {
        Write-Fail "pipx not found - run the terminal group first, then: pipx install $Package"
        return
    }
    Write-Info "  Installing $Package via pipx..."
    pipx install $Package
    if ($LASTEXITCODE -ne 0) { Write-Warn "Failed to install $Package" }
    Update-SessionPath
}

function Install-NpmGlobal([string[]]$Packages, [string]$What) {
    $ErrorActionPreference = 'Continue'   # native stderr must not be fatal on Windows PowerShell 5.1
    if (-not (Test-Command 'npm')) {
        Write-Fail "npm not found - install Node.js first, then re-run to install $What"
        return
    }
    foreach ($pkg in $Packages) {
        npm list -g $pkg *> $null
        if ($LASTEXITCODE -eq 0) { Write-Ok "$pkg already installed"; continue }
        Write-Info "  Installing $pkg..."
        npm install -g $pkg
        if ($LASTEXITCODE -ne 0) { Write-Warn "Failed to install $pkg" }
    }
}

function Install-UvTool([string[]]$Tools) {
    $ErrorActionPreference = 'Continue'   # native stderr must not be fatal on Windows PowerShell 5.1
    if (-not (Test-Command 'uv')) {
        Write-Fail 'uv not found - install the terminal group first, then re-run to install MCP servers'
        return
    }
    # uv lists tools under their normalized names (awslabs.aws-api-mcp-server -> awslabs-aws-api-mcp-server)
    $installed = (uv tool list 2>$null) | ForEach-Object { ($_ -split ' ')[0] }
    foreach ($tool in $Tools) {
        $normalized = ($tool.ToLower() -replace '[._]+', '-')
        if ($installed -contains $normalized) { Write-Ok "$tool already installed"; continue }
        Write-Info "  Installing $tool..."
        uv tool install $tool
        if ($LASTEXITCODE -ne 0) { Write-Warn "Failed to install $tool" }
    }
    Update-SessionPath
}

function Install-VSCodeExtensions([string[]]$Extensions) {
    $ErrorActionPreference = 'Continue'   # native stderr must not be fatal on Windows PowerShell 5.1
    if (-not (Test-Command 'code')) {
        Write-Warn 'VS Code CLI not found - install extensions manually from VS Code marketplace'
        return
    }
    $installed = (code --list-extensions 2>$null) | ForEach-Object { $_.ToLower() }
    foreach ($ext in $Extensions) {
        if ($installed -contains $ext.ToLower()) { Write-Ok "$ext already installed"; continue }
        Write-Info "  Installing $ext..."
        code --install-extension $ext
        if ($LASTEXITCODE -ne 0) { Write-Warn "Failed to install $ext" }
    }
}

function Show-Usage {
    Write-Host '  Usage: .\install.ps1 [groups...] [--install|--config] [--list] [--help]'
    Write-Host ''
    Write-Host 'Options:'
    Write-Host '  (no args)     Install and configure everything'
    Write-Host '  --install     Only install (skip configuration)'
    Write-Host '  --config      Only configure (skip installation)'
    Write-Host '  --list        Show available groups'
    Write-Host '  --help        Show this help message'
    Write-Host ''
    Write-Host "Groups: $($AvailableGroups -join ' ')"
    Write-Host ''
    Write-Host 'Examples:'
    Write-Host '  .\install.ps1                      # Install + config everything'
    Write-Host '  .\install.ps1 cloud data           # Install + config specific groups'
    Write-Host '  .\install.ps1 cloud --install      # Only install cloud tools'
    Write-Host '  .\install.ps1 cloud --config       # Only run config for cloud'
}

# ------------------------------------------------------------
# Argument parsing
# ------------------------------------------------------------
$DoInstall = $true
$DoConfig = $true
$SelectedGroups = @()

foreach ($arg in $args) {
    switch -Regex ($arg) {
        '^--?install$' { $DoInstall = $true; $DoConfig = $false; continue }
        '^--?config$'  { $DoInstall = $false; $DoConfig = $true; continue }
        '^--?list$' {
            $icons = @{ cloud = '󰅟'; data = '󰆼'; terminal = ''; apps = ''; ai = '󰧑'; vscode = '󰨞'; config = '' }
            Write-Host 'Available groups:'
            foreach ($g in $AvailableGroups) { Write-Host "  $($icons[$g])  $g" }
            exit 0
        }
        '^(--?help|-h)$' { Show-Usage; exit 0 }
        '^-' { Write-Fail "Unknown option: $arg"; Show-Usage; exit 1 }
        default {
            if ($AvailableGroups -contains $arg.ToLower()) {
                $SelectedGroups += $arg.ToLower()
            } else {
                Write-Fail "Unknown group: $arg"
                Write-Host "Available groups: $($AvailableGroups -join ' ')"
                exit 1
            }
        }
    }
}

# No groups specified = all groups
if ($SelectedGroups.Count -eq 0) { $SelectedGroups = $AvailableGroups }

# ------------------------------------------------------------
# Pre-flight: administrator note
# ------------------------------------------------------------
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Info '  Not running as administrator'
    Write-Warn 'Machine-wide installers will show UAC prompts. Run from an elevated terminal to avoid them.'
}

# ------------------------------------------------------------
# Pre-flight: winget, Git, Python, Node.js
# ------------------------------------------------------------
Write-Info '󰏗 Checking winget'
if (Test-Command 'winget') {
    Write-Ok 'Already installed'
} else {
    Write-Fail 'winget not found. Install or update "App Installer" from the Microsoft Store, then re-run.'
    Start-Process 'ms-windows-store://pdp/?ProductId=9NBLGGH4NNS1'
    exit 1
}

Write-Info '󰏗 Checking prerequisites (Git, Python, Node.js)'
foreach ($pkg in @(
        @{ Id = 'Git.Git';            Name = 'Git' }
        @{ Id = 'Python.Python.3.13'; Name = 'Python 3.13' }
        @{ Id = 'OpenJS.NodeJS.LTS';  Name = 'Node.js LTS' })) {
    Write-Host "  $($pkg.Name) ... " -NoNewline
    $result = Install-WingetPackage $pkg
    if ($result -like 'failed*') { Write-Warn $result } else { Write-Ok $result }
}
Update-SessionPath

# The Node.js MSI does not always add itself to PATH when installed silently
$nodeDir = Join-Path $env:ProgramFiles 'nodejs'
if (-not (Test-Command 'npm') -and (Test-Path (Join-Path $nodeDir 'npm.cmd'))) { Add-UserPath $nodeDir }

# ============================================================
# Install / config functions
# ============================================================

function Install-Cloud {
    $ErrorActionPreference = 'Continue'   # native stderr must not be fatal on Windows PowerShell 5.1
    Write-Info '󰅟 Installing cloud tools'
    Install-WingetGroup 'cloud'

    # Oracle Cloud CLI
    Install-Pipx 'oci-cli' 'oci'

    # dbt Cloud CLI (no winget package: install the release binary)
    Write-Info '󰅟 Checking dbt Cloud CLI'
    if (Test-Command 'dbt') {
        Write-Ok 'Already installed'
    } else {
        Write-Info '  Installing dbt Cloud CLI from GitHub release...'
        try {
            $arch = if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'arm64' } else { 'amd64' }
            $release = Invoke-RestMethod 'https://api.github.com/repos/dbt-labs/dbt-cli/releases/latest'
            $asset = $release.assets | Where-Object { $_.name -like "*_windows_$arch.tar.gz" } | Select-Object -First 1
            $dest = Join-Path $env:LOCALAPPDATA 'Programs\dbt'
            New-Item -ItemType Directory -Path $dest -Force | Out-Null
            $archive = Join-Path $env:TEMP $asset.name
            Invoke-WebRequest $asset.browser_download_url -OutFile $archive
            tar -xzf $archive -C $dest
            Remove-Item $archive
            Add-UserPath $dest
            Write-Ok "Installed dbt Cloud CLI $($release.tag_name)"
        } catch {
            Write-Warn "dbt Cloud CLI install failed - download it from https://github.com/dbt-labs/dbt-cli/releases"
        }
    }

    # Azure DevOps CLI extension
    Write-Info '󰅟 Checking Azure DevOps CLI extension'
    if (-not (Test-Command 'az')) {
        Write-Warn 'az not found - open a new terminal and re-run the cloud group'
    } else {
        az extension show --name azure-devops *> $null
        if ($LASTEXITCODE -eq 0) {
            Write-Ok 'Already installed'
        } else {
            Write-Info '  Installing Azure DevOps extension for az CLI...'
            az extension add --name azure-devops
        }
    }
}

function Set-CloudConfig {
    Write-Info '󰅟 Cloud tools post-install steps'
    Write-Host '    - Sign in to Azure CLI:       az login'
    Write-Host '    - Sign in to AWS CLI:         aws configure'
    Write-Host '    - Sign in to Snowflake CLI:   snow connection add'
    Write-Host '    - Sign in to Databricks CLI:  databricks configure'
    Write-Host '    - Sign in to OCI CLI:         oci setup config'
    Write-Host '    - Sign in to dbt Cloud:       dbt cloud login'
}

function Install-Data {
    Write-Info '󰆼 Installing data tools'
    Install-WingetGroup 'data'

    # PostgreSQL client tools are not added to PATH by the EDB installer
    $pgBin = Get-ChildItem "$env:ProgramFiles\PostgreSQL\*\bin" -Directory -ErrorAction SilentlyContinue |
        Sort-Object FullName -Descending | Select-Object -First 1
    if ($pgBin) { Add-UserPath $pgBin.FullName }

    # Python CLI tools (pgcli and parquet-tools are Homebrew formulae on macOS)
    Install-Pipx 'sqlfluff' 'sqlfluff'
    Install-Pipx 'pgcli' 'pgcli'
    Install-Pipx 'parquet-tools' 'parquet-tools'
    Install-Pipx 'playwright' 'playwright'

    if (Test-Command 'playwright') {
        Write-Info '󰆼 Installing Playwright browsers'
        playwright install
        Write-Ok 'Playwright browsers installed'
    }

    # bcp is not part of go-sqlcmd
    Write-Info '󰆼 Checking bcp'
    if (Test-Command 'bcp') {
        Write-Ok 'Already installed'
    } else {
        Write-Warn 'bcp not found (sqlcmd is installed via winget)'
        Write-Host '    For bulk copy, install "Microsoft Command Line Utilities 15 for SQL Server":'
        Write-Host '    https://learn.microsoft.com/sql/tools/bcp-utility#download-the-latest-version-of-the-bcp-utility'
    }

    # Oracle Instant Client
    Write-Info '󰆼 Checking Oracle Instant Client'
    $oracleDirs = @("$env:SystemDrive\oracle\instantclient*", "$env:ProgramFiles\Oracle\instantclient*", "$HOME\instantclient*")
    $ociDll = $env:Path -split ';' | Where-Object { $_ -and (Test-Path (Join-Path $_ 'oci.dll')) }
    if ((Get-Item $oracleDirs -ErrorAction SilentlyContinue) -or $ociDll) {
        Write-Ok 'Already installed'
    } else {
        Write-Warn 'Oracle Instant Client not found'
        Write-Host '    Download from: https://www.oracle.com/database/technologies/instant-client/winx64-64-downloads.html'
        Write-Host '    Unzip the Basic and SQL*Plus packages (e.g. to C:\oracle\instantclient_23), then configure DBeaver:'
        Write-Host '      DBeaver -> Database -> Driver Manager -> Oracle -> Libraries -> Add Folder -> select instantclient path'
    }

    # Marp (Markdown presentation ecosystem)
    Write-Info '󰆼 Checking Marp packages'
    Install-NpmGlobal @('@marp-team/marpit', '@marp-team/marp-core', '@marp-team/marp-cli') 'Marp packages'
}

function Set-DataConfig { }

function Install-Terminal {
    Write-Info ' Installing terminal tools'
    Install-WingetGroup 'terminal'

    # pipx (a Homebrew formula on macOS)
    Write-Info ' Checking pipx'
    if (Test-Command 'pipx') {
        Write-Ok 'Already installed'
    } elseif (Test-Command 'python') {
        Write-Info '  Installing pipx via pip...'
        python -m pip install --user pipx
        python -m pipx ensurepath
        Update-SessionPath
        # pip --user scripts dir, so pipx works in this session
        $userScripts = python -c "import sysconfig; print(sysconfig.get_path('scripts', 'nt_user'))"
        if ($userScripts -and $env:Path -notlike "*$userScripts*") { $env:Path += ";$userScripts" }
    } else {
        Write-Fail 'python not found - open a new terminal and re-run the terminal group'
    }
}

function Set-TerminalConfig {
    $dot = Join-Path $ScriptDir 'dotfiles'
    $cfg = Join-Path $HOME '.config'

    # btop4win reads btop.conf from its own folder
    Write-Info ' Installing btop config'
    $btop = Get-Command 'btop4win', 'btop' -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($btop) {
        $exe = Get-Item $btop.Source
        if ($exe.LinkType -and $exe.Target) { $exe = Get-Item ($exe.Target | Select-Object -First 1) }
        Copy-Dotfile "$dot\btop\btop.conf" (Join-Path $exe.DirectoryName 'btop.conf') "$($exe.DirectoryName)\btop.conf" | Out-Null
    } else {
        Write-Warn 'btop4win not found - install the terminal group first'
    }

    # fastfetch config (Westport Horizon ASCII logo + styled info)
    Write-Info ' Installing fastfetch config'
    $ffDest = Join-Path $cfg 'fastfetch'
    if (Copy-Dotfile "$dot\fastfetch\config.jsonc" "$ffDest\config.jsonc" '~\.config\fastfetch\config.jsonc') {
        Copy-Item "$dot\fastfetch\logo.txt", "$dot\fastfetch\logo.png" $ffDest -Force
        # The disk module points at "/" on macOS; use the system drive on Windows
        $json = Get-Content "$ffDest\config.jsonc" -Raw
        $json = $json.Replace('"folders": "/"', ('"folders": "' + $env:SystemDrive + '\\"'))
        Set-Content "$ffDest\config.jsonc" $json -NoNewline -Encoding UTF8
        Write-Ok 'Copied fastfetch logos to ~\.config\fastfetch\'
    }

    # Skitty-notes (Neovim sticky notes via linkarzu/dotfiles-latest).
    # Neovim on Windows resolves NVIM_APPNAME under %LOCALAPPDATA%.
    Write-Info ' Installing skitty-notes (neobean Neovim config)'
    $skitty = Join-Path $env:LOCALAPPDATA 'linkarzu\dotfiles-latest'
    $clone = $true
    if (Test-Path $skitty) {
        $clone = Confirm-Overwrite "$skitty"
        if ($clone) { Remove-Item $skitty -Recurse -Force }
    }
    if ($clone) {
        git clone https://github.com/linkarzu/dotfiles-latest.git $skitty
        Write-Ok 'Cloned linkarzu/dotfiles-latest for skitty-notes'
    }

    # Starship config
    Write-Info ' Installing Starship config'
    Copy-Dotfile "$dot\starship.toml" "$cfg\starship.toml" '~\.config\starship.toml' | Out-Null

    # WezTerm config (Windows stand-in for Ghostty/cmux)
    Write-Info ' Installing WezTerm config'
    Copy-Dotfile "$dot\wezterm\wezterm.lua" "$cfg\wezterm\wezterm.lua" '~\.config\wezterm\wezterm.lua' | Out-Null

    # Windows Terminal fragment (adds profile settings without touching settings.json)
    Write-Info ' Installing Windows Terminal fragment'
    $frag = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows Terminal\Fragments\data-dev-tools\data-dev-tools.json'
    Copy-Dotfile "$dot\windows-terminal\settings-fragment.json" $frag 'Windows Terminal fragment' | Out-Null
    Write-Host '    Tip: Windows Terminal -> Settings -> Startup -> Default profile -> "PowerShell"'

    # PowerShell 7 profile (Windows twin of .zshrc)
    Write-Info ' Installing PowerShell profile'
    $docs = [Environment]::GetFolderPath('MyDocuments')
    $pwshProfile = Join-Path $docs 'PowerShell\Microsoft.PowerShell_profile.ps1'
    Copy-Dotfile "$dot\powershell\profile.ps1" $pwshProfile $pwshProfile | Out-Null
}

function Install-Apps {
    Write-Info ' Installing desktop applications'
    $data = Import-PowerShellDataFile (Join-Path $ScriptDir 'winget\apps.psd1')

    # Nerd Fonts: per-user install from the release zips (no admin needed)
    $fonts = @($data.Fonts)
    Write-Info " Fonts ($($fonts.Count) items)"
    $fontDir = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts'
    $markerDir = Join-Path $env:LOCALAPPDATA 'data-dev-tools\fonts'
    $fontReg = 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts'
    New-Item -ItemType Directory -Path $fontDir, $markerDir -Force | Out-Null
    if (-not (Test-Path $fontReg)) { New-Item -Path $fontReg -Force | Out-Null }
    $i = 0
    foreach ($font in $fonts) {
        $i++
        Write-Host ("  [{0}/{1}] {2} Nerd Font ... " -f $i, $fonts.Count, $font) -NoNewline
        $marker = Join-Path $markerDir "$font.installed"
        if (Test-Path $marker) { Write-Ok 'already installed'; continue }
        $zip = Join-Path $env:TEMP "nerdfont-$font.zip"
        $extract = Join-Path $env:TEMP "nerdfont-$font"
        try {
            Invoke-WebRequest "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/$font.zip" -OutFile $zip
            Expand-Archive $zip -DestinationPath $extract -Force
            $files = @(Get-ChildItem $extract -Recurse -Include *.ttf)
            if ($files.Count -eq 0) { $files = @(Get-ChildItem $extract -Recurse -Include *.otf) }
            foreach ($f in $files) {
                $target = Join-Path $fontDir $f.Name
                Copy-Item $f.FullName $target -Force
                $kind = if ($f.Extension -eq '.otf') { 'OpenType' } else { 'TrueType' }
                Set-ItemProperty -Path $fontReg -Name "$($f.BaseName) ($kind)" -Value $target
            }
            New-Item -ItemType File -Path $marker -Force | Out-Null
            Write-Ok "installed ($($files.Count) files)"
        } catch {
            Write-Warn "failed ($($_.Exception.Message))"
        } finally {
            Remove-Item $zip, $extract -Recurse -Force -ErrorAction SilentlyContinue
        }
    }

    Write-Info " Applications ($(@($data.Packages).Count) items)"
    Install-WingetGroup 'apps'

    Install-WSL
}

# WSL (Linux tooling; replaces the VMware Fusion note). Not installed through winget:
# the Microsoft.WSL package fails to register until the Windows features it needs are on,
# and only `wsl --install` turns those on.
function Install-WSL {
    $ErrorActionPreference = 'Continue'   # native stderr must not be fatal on Windows PowerShell 5.1
    Write-Info ' Checking WSL'
    $appx = Get-AppxPackage -Name 'MicrosoftCorporationII.WindowsSubsystemForLinux' -ErrorAction SilentlyContinue
    # InstallState 1 = enabled
    $features = @(Get-CimInstance Win32_OptionalFeature -Filter "Name='VirtualMachinePlatform' OR Name='Microsoft-Windows-Subsystem-Linux'" -ErrorAction SilentlyContinue)
    $featuresOn = ($features.Count -eq 2) -and -not ($features | Where-Object { $_.InstallState -ne 1 })

    if (-not ($appx -and $featuresOn)) {
        if (-not $isAdmin) {
            Write-Warn 'WSL is not installed. From an elevated terminal, run: wsl --install --no-distribution'
            Write-Host '    Then restart Windows. Docker Desktop needs WSL to start.'
            return
        }
        Write-Info '  Installing WSL (no Linux distribution)...'
        wsl.exe --install --no-distribution
        if ($LASTEXITCODE -ne 0) { Write-Warn "wsl --install failed (exit $LASTEXITCODE) - see https://aka.ms/wslinstall"; return }
        Write-Warn 'WSL installed - restart Windows before using WSL or Docker Desktop'
        return
    }

    # Installed, but WSL2 may still be unable to start (restart pending, or virtualization off in
    # firmware). `wsl --status` always exits 0, so look for the command and link it prints in that
    # case: they are the same in every Windows language.
    $env:WSL_UTF8 = '1'
    $status = (wsl.exe --status 2>&1 | Out-String)
    Remove-Item Env:WSL_UTF8 -ErrorAction SilentlyContinue
    if ($status -match 'enablevirtualization|--install --no-distribution') {
        Write-Warn 'WSL is installed but cannot start yet.'
        Write-Host '    Restart Windows first. If WSL still cannot start, turn on CPU virtualization'
        Write-Host '    (Intel VT-x / AMD-V, often called SVM) in your UEFI/BIOS settings.'
        return
    }
    Write-Ok 'Already installed'
    Write-Host '    Add a Linux distribution with: wsl --install -d Ubuntu'
}

function Set-AppsConfig {
    # GlazeWM config (disabled, like AeroSpace on macOS)
    # Write-Info ' Installing GlazeWM config'
    # Copy-Dotfile (Join-Path $ScriptDir 'dotfiles\glazewm\config.yaml') "$HOME\.glzr\glazewm\config.yaml" '~\.glzr\glazewm\config.yaml' | Out-Null

    # Nothing to configure while GlazeWM and Zebar are disabled
}

function Install-AI {
    Write-Info '󰧑 Installing AI tools'
    Install-WingetGroup 'ai'

    # Cortex Code CLI (Snowflake's native installer; installs to %LOCALAPPDATA%\cortex)
    Write-Info '󰧑 Checking Cortex Code CLI'
    if (Test-Command 'cortex') {
        Write-Ok 'Already installed'
    } else {
        Write-Info '  Installing Cortex Code CLI via native installer...'
        powershell -NoProfile -ExecutionPolicy Bypass -Command 'irm https://ai.snowflake.com/static/cc-scripts/install.ps1 | iex'
        if ($LASTEXITCODE -ne 0) {
            Write-Warn 'Cortex Code CLI install failed - run manually: irm https://ai.snowflake.com/static/cc-scripts/install.ps1 | iex'
        }
        # The installer skips the PATH update when run non-interactively
        $cortexBin = Join-Path $env:LOCALAPPDATA 'cortex\bin'
        if (Test-Path $cortexBin) { Add-UserPath $cortexBin }
    }

    # Claude Code (native installer)
    Write-Info '󰧑 Checking Claude Code'
    if (Test-Command 'claude') {
        Write-Ok 'Already installed'
    } else {
        Write-Info '  Installing Claude Code via native installer...'
        powershell -NoProfile -ExecutionPolicy Bypass -Command 'irm https://claude.ai/install.ps1 | iex'
        if ($LASTEXITCODE -ne 0) {
            Write-Warn 'Claude Code install failed - run manually: irm https://claude.ai/install.ps1 | iex'
        }
        Update-SessionPath
    }

    # MCP servers (npm). The GitHub MCP server is a winget package in winget/ai.psd1.
    Write-Info '󰧑 Checking MCP servers (npm)'
    Install-NpmGlobal @('@modelcontextprotocol/server-filesystem') 'MCP servers'

    # MCP servers (Python, installed as uv tools)
    Write-Info '󰧑 Checking MCP servers (uv)'
    Install-UvTool @(
        'mcp-server-motherduck'        # DuckDB / MotherDuck
        'dbt-mcp'                      # dbt
        'awslabs.aws-api-mcp-server'   # AWS
    )

    # AI-related VS Code extensions (Copilot Chat is built into VS Code)
    Write-Info '󰧑 Installing AI VS Code extensions'
    Install-VSCodeExtensions @(
        'snowflake.snowflake-vsc'      # Snowflake extension, includes Cortex Code (CoCo) chat
        'saoudrizwan.claude-dev'
        'continue.continue'
    )
}

function Set-AIConfig {
    # Hosted MCP servers (no local install)
    Write-Info '󰧑 Hosted MCP servers - connect them in your AI client'
    Write-Host '    - Slack:      claude mcp add --transport http slack https://mcp.slack.com/mcp'
    Write-Host '    - Snowflake:  Snowflake-managed MCP server, created in your account:'
    Write-Host '                  https://docs.snowflake.com/user-guide/snowflake-cortex/cortex-agents-mcp'
    Write-Host '    - Databricks: managed MCP servers in your workspace (Agents > MCP Servers):'
    Write-Host '                  https://docs.databricks.com/aws/generative-ai/mcp/managed-mcp'

    # Claude Code statusline (PowerShell version of statusline-command.sh)
    Write-Info '󰧑 Installing Claude Code statusline config'
    $claudeDir = Join-Path $HOME '.claude'
    $dest = Join-Path $claudeDir 'statusline-command.ps1'
    Copy-Dotfile (Join-Path $ScriptDir 'dotfiles\claude\statusline-command.ps1') $dest '~\.claude\statusline-command.ps1' | Out-Null

    # Register it in ~/.claude/settings.json unless a statusLine is already set
    $settingsFile = Join-Path $claudeDir 'settings.json'
    $settings = if (Test-Path $settingsFile) { Get-Content $settingsFile -Raw | ConvertFrom-Json } else { [pscustomobject]@{} }
    if ($settings.PSObject.Properties.Name -contains 'statusLine') {
        Write-Ok 'statusLine already set in ~\.claude\settings.json - left unchanged'
    } else {
        if (Test-Path $settingsFile) { Copy-Item $settingsFile "$settingsFile.bak" -Force }
        $command = 'pwsh -NoProfile -File "' + ($dest -replace '\\', '/') + '"'
        $settings | Add-Member -NotePropertyName 'statusLine' -NotePropertyValue ([pscustomobject]@{ type = 'command'; command = $command })
        $settings | ConvertTo-Json -Depth 32 | Set-Content $settingsFile -Encoding UTF8
        Write-Ok 'Registered statusline in ~\.claude\settings.json (backup: settings.json.bak)'
    }
}

function Install-VSCode {
    Write-Info '󰨞 Installing VS Code extensions'
    Install-VSCodeExtensions @(
        # Python / Data Science
        'ms-python.python'
        'ms-python.vscode-pylance'
        'ms-python.black-formatter'
        'ms-python.debugpy'
        'ms-python.vscode-python-envs'
        'ms-toolsai.jupyter'
        'ms-toolsai.jupyter-keymap'
        'ms-toolsai.jupyter-renderers'
        'ms-toolsai.vscode-jupyter-cell-tags'
        'ms-toolsai.vscode-jupyter-slideshow'

        # SQL / Data
        'mtxr.sqltools'
        'randomfractalsinc.duckdb-sql-tools'
        'dorzey.vscode-sqlfluff'
        'mechatroner.rainbow-csv'
        'mohsen1.prettify-json'
        'redhat.vscode-yaml'
        'innoverio.vscode-dbt-power-user'

        # Cloud / Containers
        'ms-azuretools.vscode-docker'
        'ms-azuretools.vscode-containers'
        'ms-vscode-remote.remote-containers'
        'ms-kubernetes-tools.vscode-kubernetes-tools'
        'ms-vscode.azure-account'
        'amazonwebservices.aws-toolkit-vscode'

        # SQL Server / MSSQL
        'ms-mssql.mssql'
        'ms-mssql.data-workspace-vscode'
        'ms-mssql.sql-bindings-vscode'
        'ms-mssql.sql-database-projects-vscode'

        # Git
        'github.vscode-pull-request-github'
        'eamodio.gitlens'

        # General Development
        'esbenp.prettier-vscode'
        'oderwat.indent-rainbow'
        'ms-vscode.powershell'
        'visualstudioexptteam.vscodeintellicode'
        'visualstudioexptteam.intellicode-api-usage-examples'

        # Qlik
        'gimly81.qlik'
        'q-masters.vscode-qlik'
        'vinzent.qlikanswers'

        # Presentations
        'marp-team.marp-vscode'

        # Themes
        'github.github-vscode-theme'
        'hyzeta.vscode-theme-github-light'
        'rokoroku.vscode-theme-darcula'
        'gerane.theme-solarized-light'
        'jamiewest.theme-light-vs-mac'
        'crazyfluff.bettermaterialthemedarkerhighcontrast'
        'PKief.material-icon-theme'
        'catppuccin.catppuccin-vsc'
    )
}

function Set-VSCodeConfig { }

function Install-Config { }

function Set-RegistryValue([string]$Path, [string]$Name, $Value, [string]$Type = 'DWord') {
    if (-not (Test-Path $Path)) { New-Item -Path $Path -Force | Out-Null }
    New-ItemProperty -Path $Path -Name $Name -Value $Value -PropertyType $Type -Force | Out-Null
}

function Set-ConfigConfig {
    Write-Info ' Configuring Windows preferences'

    # Taskbar auto-hide (byte 8 of StuckRects3: 3 = auto-hide, 2 = always show)
    $stuck = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StuckRects3'
    if (Test-Path $stuck) {
        $bytes = (Get-ItemProperty $stuck).Settings
        $bytes[8] = 3
        Set-ItemProperty $stuck -Name Settings -Value $bytes
        Write-Ok 'Taskbar: auto-hide on'
    }

    # Appearance
    $personalize = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'
    Set-RegistryValue $personalize 'AppsUseLightTheme' 0
    Set-RegistryValue $personalize 'SystemUsesLightTheme' 0
    Write-Ok 'Appearance: dark mode for apps and system'

    # File Explorer
    $advanced = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'
    Set-RegistryValue $advanced 'HideFileExt' 0
    Set-RegistryValue $advanced 'ShowStatusBar' 1
    Set-RegistryValue 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\CabinetState' 'FullPath' 1
    Write-Ok 'Explorer: show extensions, status bar, full path in title bar'

    # Text input (touch keyboard / text suggestions)
    $tablet = 'HKCU:\Software\Microsoft\TabletTip\1.7'
    Set-RegistryValue $tablet 'EnableAutocorrection' 0
    Set-RegistryValue $tablet 'EnableAutoShiftEngage' 0
    Set-RegistryValue $tablet 'EnableDoubleTapSpace' 0
    Write-Ok 'Text input: auto-correct, auto-capitalize, and period substitution off'

    # Screenshots (Win+PrtScn) folder
    $shots = Join-Path $HOME 'Pictures\Screenshots'
    New-Item -ItemType Directory -Path $shots -Force | Out-Null
    Set-RegistryValue 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders' `
        '{B7BEDE81-DF94-4682-A7D8-57A52620B86F}' '%USERPROFILE%\Pictures\Screenshots' 'ExpandString'
    Write-Ok 'Screenshots: saved to ~\Pictures\Screenshots'

    # Hot corners and other Mac-like behavior: see https://github.com/ston380/stone-windows-enhancements
    # Mission Control has no Windows equivalent and is skipped

    # Apply changes
    Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 2
    if (-not (Get-Process explorer -ErrorAction SilentlyContinue)) { Start-Process explorer }
    Write-Ok 'Windows preferences applied'
    Write-Host '    Hot corners and other Mac-like tweaks: https://github.com/ston380/stone-windows-enhancements'
}

# ============================================================
# Main dispatcher
# ============================================================
$functionNames = @{
    cloud    = @('Install-Cloud', 'Set-CloudConfig')
    data     = @('Install-Data', 'Set-DataConfig')
    terminal = @('Install-Terminal', 'Set-TerminalConfig')
    apps     = @('Install-Apps', 'Set-AppsConfig')
    ai       = @('Install-AI', 'Set-AIConfig')
    vscode   = @('Install-VSCode', 'Set-VSCodeConfig')
    config   = @('Install-Config', 'Set-ConfigConfig')
}

Write-Info " Selected groups: $($SelectedGroups -join ' ')"
if ($DoInstall) { Write-Info ' Mode: install' }
if ($DoConfig) { Write-Info ' Mode: config' }

foreach ($group in $SelectedGroups) {
    if ($DoInstall) { & $functionNames[$group][0] }
    if ($DoConfig) { & $functionNames[$group][1] }
}

# ------------------------------------------------------------
# Summary
# ------------------------------------------------------------
Write-Info ' Done! Review any warnings above. Open a new terminal so PATH changes take effect.'
Write-Host ''
