# data-dev-tools

> **Platforms: macOS** (Apple Silicon and Intel) via `install.sh` and **Windows 10/11** via `install.ps1` (see [Windows](#windows))

One-command setup for a data engineering Mac. Installs CLI tools, desktop applications, cloud platform CLIs, MCP servers, and configures macOS preferences — everything a data developer needs on a fresh Mac.

## Quick Start

```bash
git clone https://github.com/ston380/data-dev-tools.git
cd data-dev-tools
./install.sh
```

The script is idempotent — it skips anything already installed, so it's safe to re-run.

### Selective Installation

Install specific groups, and optionally only install or only configure:

```bash
./install.sh cloud data           # Install + config specific groups
./install.sh cloud --install      # Only install cloud tools (no config)
./install.sh cloud --config       # Only run config for cloud
./install.sh --list               # Show available groups
./install.sh --help               # Show usage
```

**Groups:** `cloud`, `data`, `terminal`, `apps`, `ai`, `vscode`, `config`

## What Gets Installed

### Prerequisites

Installed automatically if missing:

| Tool | Description |
|------|-------------|
| Xcode Command Line Tools | Apple developer tools required by Homebrew and other build tools |
| Homebrew | The macOS package manager used to install everything else |

### Cloud Platform CLIs

| Tool | Command | Description |
|------|---------|-------------|
| Snowflake CLI | `snow` | Manage Snowflake resources, run queries, and deploy applications |
| SnowSQL | `snowsql` | Snowflake command-line SQL client for queries and data loading/unloading |
| Databricks CLI | `databricks` | Interact with Databricks workspaces, jobs, clusters, and notebooks |
| Azure CLI | `az` | Manage Azure cloud resources and services |
| AWS CLI | `aws` | Manage Amazon Web Services resources and services |
| Terraform | `terraform` | Define and provision cloud infrastructure as code |
| Oracle Cloud CLI | `oci` | Manage Oracle Cloud Infrastructure resources |
| Azure DevOps extension | `az devops` | Azure CLI extension for managing DevOps pipelines, repos, and boards |

### Data Tools

| Tool | Command | Description |
|------|---------|-------------|
| libpq | `psql` | PostgreSQL native client library and CLI |
| mysql-client | `mysql` | MySQL native client library and CLI |
| Oracle Instant Client | — | Oracle database driver — required by DBeaver for Oracle connections (manual download) |
| unixODBC | `odbcinst` | ODBC driver manager — required for Dataverse and SQL Server connections |
| Microsoft ODBC Driver 18 | — | ODBC driver for SQL Server and Dataverse TDS endpoint |
| mssql-tools18 | `sqlcmd`, `bcp` | SQL Server command-line tools for queries and bulk data operations |
| DuckDB | `duckdb` | In-process analytical SQL database for fast local querying |
| dbt Cloud CLI | `dbt` | Build, test, and manage dbt data transformation projects |
| jq | `jq` | Lightweight command-line JSON processor |
| yq | `yq` | Command-line YAML/JSON/XML processor |
| parquet-tools | `parquet-tools` | Inspect and explore Parquet files without loading into a database |
| pgcli | `pgcli` | Postgres CLI with autocomplete and syntax highlighting |
| rclone | `rclone` | Sync files to and from S3, Azure Blob, GCS, and 40+ cloud storage providers |
| SQLFluff | `sqlfluff` | SQL linter and formatter with dbt integration |

### Terminal & Productivity

| Tool | Command | Description |
|------|---------|-------------|
| gh | `gh` | GitHub CLI for managing PRs, issues, and Actions from the terminal |
| lazygit | `lazygit` | Terminal UI for Git — stage, commit, branch, and merge visually |
| eza | `eza` | Modern `ls` replacement with Git status integration and color output |
| Starship | `starship` | Customizable shell prompt with context for Git, Python, cloud, and more |
| Atuin | `atuin` | Searchable, synced shell history with context (directory, exit code, duration) |
| zoxide | `z` | Smarter `cd` that learns your most-used directories |
| btop | `btop` | System resource monitor for CPU, memory, disks, network, and processes |
| llmfit | `llmfit` | Find LLM models that fit your hardware specs |

### Package Managers

| Tool | Command | Description |
|------|---------|-------------|
| nvm | `nvm` | Node.js version manager — install and switch between Node versions |
| pipx | `pipx` | Install Python CLI tools in isolated environments |
| uv | `uv` | Python package and tool manager — runs the Python-based MCP servers |
| yarn | `yarn` | Fast, reliable JavaScript package manager |
| mas | `mas` | Install Mac App Store apps from the command line |

### Desktop Applications

| App | Description |
|-----|-------------|
| JetBrains Mono | Monospaced font designed for code — ligatures, clear distinction between similar characters |
| Docker Desktop | Run containers locally for databases, dbt, pipelines, and development environments |
| Anaconda | Python 3 distribution with pre-installed data science packages (NumPy, pandas, scikit-learn, Jupyter, etc.) |
| SketchyBar | Highly customizable macOS menu bar replacement |
| AeroSpace | i3-like tiling window manager for macOS |
| Ghostty | Fast, native terminal emulator |
| cmux | Ghostty-based terminal multiplexer app |
| Visual Studio Code | Code editor with extensions and integrated terminal |
| DBeaver Community | Universal database tool — connect to Snowflake, Databricks, Postgres, and more |
| Sublime Text | Lightweight, fast text editor |
| LM Studio | Run local LLMs on your Mac |
| GitHub Desktop | Visual Git client for managing repositories, branches, and pull requests |
| Azure Storage Explorer | Browse and manage Azure Blob, Queue, Table, and File storage |
| Tad | Desktop viewer for Parquet, CSV, and SQLite files |
| JSON Crack | Visual graph-based JSON viewer and explorer |
| qlstephen | Quicklook plugin — preview any plain text file in Finder with spacebar |
| quicklook-json | Quicklook plugin — formatted JSON preview in Finder with spacebar |
| Slack | Team messaging and communication |
| Microsoft Teams | Microsoft collaboration and video conferencing |
| Raycast | Spotlight replacement — launcher, snippets, clipboard history, and extensions |
| Microsoft OneDrive | Cloud file storage and sync for Microsoft 365 |
| Google Drive | Cloud file storage and sync for Google Workspace |
| Logitech G Hub | Configuration software for Logitech peripherals |
| OpenLogi | Local-first alternative to Logitech Options+ for HID++ devices |
| Claude Desktop | Anthropic's Claude AI assistant |

### Mac App Store

| App | Description |
|-----|-------------|
| Amphetamine | Keep your Mac awake during long-running jobs |
| WhatsApp Messenger | WhatsApp messaging client |

### VS Code Extensions

**AI Assistants:**

| Extension | Description |
|-----------|-------------|
| Snowflake | Snowflake extension, includes Cortex Code (CoCo) chat |
| Cline (claude-dev) | Autonomous AI coding agent in VS Code |
| Continue | Open-source AI assistant — works with local LLMs from LM Studio |

**Python / Data Science:**

| Extension | Description |
|-----------|-------------|
| Python | Language support, IntelliSense, and debugging |
| Pylance | Fast Python language server |
| Black Formatter | Python code formatter |
| Debugpy | Python debugger |
| Python Environments | Manage Python environments |
| Jupyter | Jupyter notebook support |
| Jupyter Keymap | Jupyter keyboard shortcuts |
| Jupyter Renderers | Additional Jupyter output renderers |
| Jupyter Cell Tags | Cell tag support for notebooks |
| Jupyter Slideshow | Slideshow support for notebooks |

**SQL / Data:**

| Extension | Description |
|-----------|-------------|
| SQLTools | Database management and query runner |
| DuckDB SQL Tools | DuckDB support for SQLTools |
| SQLFluff | SQL linter and formatter |
| Rainbow CSV | Colorize CSV/TSV columns |
| Prettify JSON | JSON formatting |
| YAML | YAML language support |
| dbt Power User | dbt navigation, lineage, and autocomplete |

**Cloud / Containers:**

| Extension | Description |
|-----------|-------------|
| Docker | Docker container management |
| Azure Containers | Azure container tools |
| Remote - Containers | Develop inside containers |
| Kubernetes Tools | Kubernetes cluster management |
| Azure Account | Azure account management |
| AWS Toolkit | AWS resource management |

**SQL Server / MSSQL:**

| Extension | Description |
|-----------|-------------|
| MSSQL | SQL Server connection and query |
| Data Workspace | SQL data workspace |
| SQL Bindings | Azure SQL bindings |
| SQL Database Projects | SQL project management |

**Git:**

| Extension | Description |
|-----------|-------------|
| GitHub Pull Requests | Manage PRs and issues from VS Code |
| GitLens | Git blame, history, and annotations |

**General Development:**

| Extension | Description |
|-----------|-------------|
| Prettier | Code formatter for JS, TS, CSS, HTML, JSON, and more |
| Indent Rainbow | Colorize indentation levels |
| PowerShell | PowerShell language support |
| IntelliCode | AI-assisted code completions |

**Qlik:**

| Extension | Description |
|-----------|-------------|
| Qlik | Qlik Sense extension development |
| Qlik (Q-Masters) | Qlik development tools |
| Qlik Answers | Qlik Answers integration |

**Themes:**

| Extension | Description |
|-----------|-------------|
| GitHub Theme | Official GitHub color themes |
| GitHub Light Theme | Light theme inspired by GitHub |
| Darcula Theme | JetBrains Darcula theme |
| Solarized Light | Solarized Light color theme |
| Light VS Mac | Light theme for macOS |
| Better Material Theme Darker | Material darker high-contrast theme |
| Material Icon Theme | Material Design file icons |
| Catppuccin | Soothing pastel color theme |

### AI Tools

| Tool | Command | Description |
|------|---------|-------------|
| Cortex Code CLI | `cortex` | Snowflake Cortex AI coding assistant for the terminal (native installer) |
| Claude Code | `claude` | Anthropic's AI coding assistant for the terminal |

### MCP Servers

[Model Context Protocol](https://modelcontextprotocol.io/) servers that let AI tools like Claude work with external services. Local servers are installed by the `ai` group. Hosted servers need no install: the `ai` config step prints how to connect them.

| Server | Installed via | Description |
|--------|---------------|-------------|
| github-mcp-server | Homebrew / winget | GitHub's official server: repositories, issues, and pull requests |
| server-filesystem | npm | Securely access and manage local files |
| mcp-server-motherduck | `uv tool` | Query DuckDB (local files or in-memory) and MotherDuck |
| dbt-mcp | `uv tool` | dbt Labs' official server for dbt Core, Fusion, and the dbt platform |
| awslabs.aws-api-mcp-server | `uv tool` | AWS Labs' server for managing AWS resources |
| Slack | Hosted (`https://mcp.slack.com/mcp`) | Slack's official server, signed in with OAuth |
| Snowflake | Hosted (in your account) | [Snowflake-managed MCP server](https://docs.snowflake.com/user-guide/snowflake-cortex/cortex-agents-mcp) |
| Databricks | Hosted (in your workspace) | [Databricks managed MCP servers](https://docs.databricks.com/aws/generative-ai/mcp/managed-mcp) |

## Windows

`install.ps1` is the Windows twin of `install.sh`: same groups, same flags, winget instead of Homebrew. It runs in Windows PowerShell 5.1 or PowerShell 7.

```powershell
git clone https://github.com/ston380/data-dev-tools.git
cd data-dev-tools
powershell -ExecutionPolicy Bypass -File .\install.ps1            # everything
powershell -ExecutionPolicy Bypass -File .\install.ps1 cloud data # selected groups
powershell -ExecutionPolicy Bypass -File .\install.ps1 apps --install
powershell -ExecutionPolicy Bypass -File .\install.ps1 --list
```

Run it from an elevated terminal to avoid a UAC prompt per machine-wide installer. Package IDs live in `winget/<group>.psd1`, the Windows equivalent of `brewfiles/`.

**Prerequisites:** winget (App Installer), then Git, Python 3.13 and Node.js LTS are installed automatically.

**Windows only:** Power BI Desktop (Microsoft Store ID `9NTXR16HNW1T`, which updates itself) in the `apps` group.

**Mac-like behavior:** hot corners (and other Mac-style tweaks) live in a separate repo, [stone-windows-enhancements](https://github.com/ston380/stone-windows-enhancements). Set that up after running `install.ps1`.

### Same tool, different package manager

Everything not listed in the next table installs the same tool from winget (or pipx/npm, as on macOS). Raycast, WhatsApp and Power BI Desktop come from the Microsoft Store via winget's `msstore` source.

### Replacements

| macOS | Windows | Why |
|-------|---------|-----|
| Ghostty, kitty, cmux | Windows Terminal + WezTerm | No Windows builds; WezTerm multiplexes like cmux (leader `Ctrl+a`) |
| zsh + `.zshrc` | PowerShell 7 + `dotfiles/powershell/profile.ps1` | Same starship, zoxide, atuin and eza aliases |
| btop | btop4win | Official Windows port |
| nvm | nvm-windows | nvm is POSIX only |
| libpq (`psql`) | PostgreSQL 17 installer, command line tools only | No standalone client package |
| mysql-client | MySQL Shell (`mysqlsh`) | Lightweight client with SQL mode |
| mssql-tools18 | go-sqlcmd (`sqlcmd`); `bcp` is a manual download | |
| unixODBC, libiodbc | — | Windows has a built-in ODBC driver manager |
| dbt Cloud CLI (brew tap) | Release binary from GitHub into `%LOCALAPPDATA%\Programs\dbt` | No winget package |
| qlstephen, quicklook-json | QuickLook | Spacebar preview in Explorer |
| Karabiner-Elements, Amphetamine | PowerToys (Keyboard Manager, Awake) | |
| OpenLogi | Logi Options+ | OpenLogi is macOS only |
| AeroSpace, SketchyBar | GlazeWM, Zebar (commented out, config in `dotfiles/glazewm/`) | Disabled on macOS too |
| Nerd Font casks | Nerd Fonts release zips, installed per user | Not on winget; Monocraft and SF Mono Ligaturized are skipped |
| Mac App Store (`mas`) | winget `msstore` source | |
| VMware Fusion note | WSL, via `wsl --install --no-distribution` (needs admin and a restart) | Linux tooling on Windows; Docker Desktop needs it |
| tty-clock, cmatrix | — | No maintained Windows ports |
| macOS `defaults` (config group) | HKCU registry: dark mode, file extensions, taskbar auto-hide, text input, screenshots folder | Mission Control has no equivalent |
| Hot corners | [stone-windows-enhancements](https://github.com/ston380/stone-windows-enhancements) | Not built into Windows; set up in that separate repo |

### After running install.ps1

- **Open a new terminal.** Several installers only update PATH for new sessions (Node.js, the PostgreSQL tools, dbt, Cortex Code, pipx and uv tools).
- **Restart Windows** after the `apps` group if WSL was just installed, then run `wsl --status`. Docker Desktop needs WSL to start. Add a distribution with `wsl --install -d Ubuntu`.
- **Set the terminal font and profile.** In Windows Terminal, go to Settings → Startup → Default profile and pick "PowerShell" (PowerShell 7). The installed fragment already gives that profile the Nerd Font. Restart Windows Terminal and WezTerm after the fonts install.
- **Sign in** to the cloud CLIs (`az login`, `aws configure`, `snow connection add`, `databricks configure`, `oci setup config`, `dbt cloud login`) and to Claude Desktop, LM Studio, Slack, Teams, OneDrive and Google Drive.
- **Connect the hosted MCP servers** (Slack, Snowflake, Databricks). The `ai` config step prints how; for Slack: `claude mcp add --transport http slack https://mcp.slack.com/mcp`.
- **Manual downloads:** `bcp` ([Microsoft Command Line Utilities for SQL Server](https://learn.microsoft.com/sql/tools/bcp-utility#download-the-latest-version-of-the-bcp-utility)) and [Oracle Instant Client](https://www.oracle.com/database/technologies/instant-client/winx64-64-downloads.html) (unzip to e.g. `C:\oracle\instantclient_23`, then add the folder in DBeaver → Driver Manager → Oracle → Libraries).

### Windows troubleshooting

| Symptom | Cause and fix |
|---------|---------------|
| A UAC prompt per installer, or the run looks stuck | Machine-wide installers ask for admin rights. Check for a hidden UAC prompt, or run the script from an elevated terminal. |
| `npm`, `cortex` or `psql` not found right after installing | Their installers skip the PATH update in silent installs, so `install.ps1` adds the folders to your user PATH itself. Open a new terminal. |
| WSL says virtualization is not enabled | Restart Windows to finish enabling the WSL features. If it persists, turn on CPU virtualization (Intel VT-x / AMD-V, often called SVM) in UEFI/BIOS. |
| Fonts don't show up as "JetBrainsMono Nerd Font" | On Windows, Nerd Fonts register under short family names such as `JetBrainsMono NF` (also `NFM` for mono and `NFP` for proportional). The repo's terminal configs already use these. Fonts install per user in `%LOCALAPPDATA%\Microsoft\Windows\Fonts`. |
| Fonts are skipped as "already installed" but missing | The script records each installed font in `%LOCALAPPDATA%\data-dev-tools\fonts\<Name>.installed`. Delete the marker to reinstall that font. |
| An app shows `failed (winget exit ...)` | Re-run the group: installs are idempotent. Tad's installer, for example, can crash on a first silent install and succeed on retry. winget logs are in `%LOCALAPPDATA%\Packages\Microsoft.DesktopAppInstaller_8wekyb3d8bbwe\LocalState\DiagOutputDir`. |
| Existing config files were not replaced | The script asks before overwriting. When it runs without an interactive prompt (for example from an AI agent), the answer defaults to "no" and the file is kept. btop4win ships its own `btop.conf` next to `btop4win.exe`, so expect that one to be kept. |
| GitHub Copilot extensions fail to install | Copilot Chat is built into current VS Code, so the scripts no longer install it. |
## Post-Install Setup

After running the script, complete these configuration steps:

```bash
# Cloud platforms
az login                    # Azure
aws configure               # AWS
snow connection add         # Snowflake
databricks configure        # Databricks
oci setup config            # Oracle Cloud
dbt cloud login             # dbt Cloud

# Terminal tools (add these lines to ~/.zshrc)
atuin login                 # Sync shell history
eval "$(zoxide init zsh)"   # Smart cd
eval "$(starship init zsh)" # Shell prompt

# Desktop apps
# Sign in to Claude Desktop, LM Studio
```

## Project Structure

```
data-dev-tools/
├── install.sh                # Main install script with group-based modularity (macOS)
├── install.ps1               # Windows twin of install.sh (winget)
├── winget/                   # Per-group winget package lists (<group>.psd1)
├── Brewfile                  # Aggregate Brewfile (sources all group files)
├── brewfiles/
│   ├── Brewfile.ai           # AI tools (Claude Desktop, LM Studio)
│   ├── Brewfile.apps         # Desktop applications and Mac App Store
│   ├── Brewfile.cloud        # Cloud platform CLIs
│   ├── Brewfile.data         # Data tools and database drivers
│   └── Brewfile.terminal     # Terminal and productivity tools
├── dotfiles/
│   ├── .zshrc                # Zsh shell config
│   ├── powershell/profile.ps1 # PowerShell 7 profile (Windows)
│   ├── wezterm/wezterm.lua   # WezTerm config (Windows)
│   ├── windows-terminal/     # Windows Terminal fragment (Windows)
│   ├── glazewm/config.yaml   # GlazeWM config, disabled (Windows)
│   ├── claude/               # Claude Code statusline (.sh for macOS, .ps1 for Windows)
│   ├── starship.toml         # Starship prompt config
│   ├── fastfetch/
│   │   ├── config.jsonc      # fastfetch layout and colors
│   │   ├── logo.txt          # Colored ASCII logo (default)
│   │   └── logo.png          # Image logo (optional fallback)
│   └── ghostty/
│       └── config            # Ghostty/cmux terminal config
├── aerospace.toml            # AeroSpace tiling window manager config
├── CLAUDE.md                 # Project context for Claude Code
└── README.md                 # This file
```

## How It Works

1. Parses CLI arguments: group names and `--install`/`--config` flags
2. Installs **Xcode Command Line Tools** and **Homebrew** (always, as prerequisites)
3. Trusts the third-party tap formulae this repo installs (`brew trust`) — Homebrew 6+ ignores untrusted taps
4. For each selected group, runs the install and/or config function
5. Each install function runs `brew bundle` with its group Brewfile, plus any non-Homebrew installs
6. The `config` group handles **macOS preferences**, **AeroSpace**, **Starship**, **Ghostty**, and **zsh** configs

## Requirements

- macOS (Apple Silicon or Intel), or Windows 10/11 with winget
- Internet connection
- Apple ID (for Mac App Store apps) or a Microsoft account (for Microsoft Store apps)
