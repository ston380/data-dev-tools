# CLAUDE.md

## Project: data-dev-tools

macOS and Windows setup automation for data engineering tools. Installs CLI tools, desktop apps, and cloud platform CLIs via a single script per platform: `install.sh` (macOS, Homebrew) and `install.ps1` (Windows, winget).

## Setup

```bash
./install.sh                      # Install + config everything
./install.sh cloud data           # Install + config specific groups
./install.sh cloud --install      # Only install cloud tools
./install.sh cloud --config       # Only run config for cloud
./install.sh --list               # Show available groups
```

Windows (Windows PowerShell 5.1 or PowerShell 7):

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1               # Install + config everything
powershell -ExecutionPolicy Bypass -File .\install.ps1 cloud data    # Specific groups
powershell -ExecutionPolicy Bypass -File .\install.ps1 apps --install
powershell -ExecutionPolicy Bypass -File .\install.ps1 --list
```

## Groups

`cloud`, `data`, `terminal`, `apps`, `ai`, `vscode`, `config`

## Project Structure

- `install.sh` - Main install script with group-based modularity
- `Brewfile` - Aggregate Brewfile (sources all group files)
- `brewfiles/Brewfile.<group>` - Per-group Homebrew formulae and casks
- `aerospace.toml` - AeroSpace tiling window manager config
- `dotfiles/starship.toml` - Starship prompt config
- `dotfiles/ghostty/config` - Ghostty/cmux terminal config
- `dotfiles/fastfetch/` - fastfetch config, ASCII logo and image logo (installed by `config_terminal()`)
- `dotfiles/.zshrc` - Zsh shell config
- `install.ps1` - Windows twin of `install.sh` (same groups and flags; `Install-<Group>` / `Set-<Group>Config` functions)
- `winget/<group>.psd1` - Per-group winget package lists (`Packages`; `apps.psd1` also has `Fonts` = Nerd Fonts release zip names)
- `dotfiles/powershell/profile.ps1`, `dotfiles/wezterm/`, `dotfiles/windows-terminal/`, `dotfiles/claude/statusline-command.ps1`, `dotfiles/glazewm/` - Windows-only configs
- `CLAUDE.md` - Project context for Claude Code

## How it works

1. Parses CLI args: group names + `--install`/`--config` flags
2. Installs Xcode Command Line Tools and Homebrew (always, as prerequisites)
3. Runs `brew trust --formula` for each entry in `TRUSTED_FORMULAE` (Homebrew 6+ ignores untrusted third-party taps) — add new tap-qualified formulae there
4. For each selected group, runs `install_<group>()` and/or `config_<group>()`
5. Each install function runs `brew bundle` with its group Brewfile + any non-Homebrew installs
6. The `config` group handles macOS preferences, AeroSpace, Starship, Ghostty, and zsh configs

## How it works (Windows, install.ps1)

1. Parses the same CLI args as `install.sh` (`--install`, `--config`, `--list`, `--help`; single-dash forms also work)
2. Warns when not elevated (each machine-wide installer then shows a UAC prompt), checks winget, and installs Git, Python 3.13 and Node.js LTS
3. For each selected group, runs `Install-<Group>` and/or `Set-<Group>Config`
4. `Install-WingetGroup` installs every entry in `winget/<group>.psd1`, skipping packages `winget list` already reports
5. Non-winget installs run in the group function: pipx (oci-cli, sqlfluff, pgcli, parquet-tools, playwright), npm (Marp, server-filesystem), uv tools (MCP servers), native installers (Claude Code, Cortex Code), the dbt Cloud CLI GitHub release, Nerd Fonts release zips, and WSL via `wsl --install`
6. The `config` group sets HKCU registry preferences and restarts Explorer

## Windows pitfalls (learned the hard way)

- Silent installs of Node.js and Cortex Code do not update PATH: the script adds `%ProgramFiles%\nodejs` and `%LOCALAPPDATA%\cortex\bin` itself. Check PATH for any new installer and call `Add-UserPath` if needed
- Call `Update-SessionPath` after installs so later steps in the same run find new commands
- winget exit code `-1978335189` means "already up to date" and counts as success
- On Windows PowerShell 5.1 with `$ErrorActionPreference = 'Stop'`, native stderr redirected with `2>`/`*>` becomes a terminating error: functions that run native commands set `$ErrorActionPreference = 'Continue'` locally
- `wsl --status` exits 0 even when WSL cannot start; detect problems from its output (`enablevirtualization`, `--install --no-distribution`), and do not install WSL through winget (`Microsoft.WSL` fails with 0x80073D28 until the features are on)
- `uv tool list` shows normalized names (`awslabs.aws-api-mcp-server` → `awslabs-aws-api-mcp-server`): compare normalized names
- Nerd Fonts register as `<Name> NF` on Windows (not `<Name> Nerd Font`): use that name in Windows configs. Font names in `apps.psd1` must match a zip in the latest ryanoasis/nerd-fonts release
- `Confirm-Overwrite` uses `Read-Host`; without an interactive console it reads an empty answer, so files are kept
- Verify package names before adding them: winget IDs with `winget show --id <id> --exact`, npm with `npm view <pkg>`, PyPI with `https://pypi.org/pypi/<pkg>/json`, VS Code extensions in the marketplace. Many MCP servers are hosted (Slack, Snowflake, Databricks) or Python packages, not npm

## Conventions

- Homebrew-installable tools go in `brewfiles/Brewfile.<group>`
- Non-Homebrew installs go in `install_<group>()` functions in `install.sh`
- Each install checks if already installed before attempting
- Install vs config logic is separated into `install_<group>()` and `config_<group>()` functions
- Script uses `set -euo pipefail` for safety
- Windows: winget-installable tools go in `winget/<group>.psd1` (`Source = 'msstore'` for Microsoft Store IDs); other installs go in `Install-<Group>` in `install.ps1`
- Keep the macOS and Windows group lists in step: when adding a tool to one platform, add it (or its documented replacement in README.md) to the other
- Windows OS tweaks that copy Mac behavior (hot corners, and more to come) live in the separate repo https://github.com/ston380/stone-windows-enhancements, not here; point to it instead of reimplementing them in `Set-ConfigConfig`
- `install.ps1` must stay compatible with Windows PowerShell 5.1 (no `&&`, ternary or `??`), and the file is saved as UTF-8 with BOM for the icons
