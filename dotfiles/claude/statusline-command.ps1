# Claude Code statusline for Windows (PowerShell twin of statusline-command.sh)
# Registered in ~/.claude/settings.json by install.ps1:
#   "statusLine": { "type": "command", "command": "pwsh -NoProfile -File \"C:/Users/<you>/.claude/statusline-command.ps1\"" }
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$e = [char]27
function C([int]$n) { "$e[38;5;${n}m" }
$r = "$e[0m"

$data = [Console]::In.ReadToEnd() | ConvertFrom-Json

$dir = $data.workspace.current_dir
$hostname = $env:COMPUTERNAME.ToLower()
$cw = $data.context_window
$usedPct = $cw.used_percentage
$maxTokens = $cw.context_window_size
$modelDisplay = $data.model.display_name
$modelId = $data.model.id

# Line 1: directory@hostname with battery
$status = "$e[2m$dir$r$(C 208)@$hostname$r"
$batt = Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue | Select-Object -First 1
if ($batt) {
    $pct = [int]$batt.EstimatedChargeRemaining
    $battColor = if ($pct -le 20) { C 196 } elseif ($pct -le 50) { C 214 } else { C 34 }
    # BatteryStatus 2 = on AC power
    $battIcon = if ($batt.BatteryStatus -eq 2) { ' ' } else { '⚡' }
    $status += " $battColor$battIcon$pct%$r"
}

# Model tag (used on the progress bar line)
$modelTag = ''
if ($modelDisplay) {
    $version = if ($modelDisplay -match '\d+\.\d+') { " $($Matches[0])" } else { '' }
    $short = switch -Regex ($modelDisplay) {
        'opus'   { "$(C 99)Opus$version$r"; break }
        'sonnet' { "$(C 75)Sonnet$version$r"; break }
        'haiku'  { "$(C 114)Haiku$version$r"; break }
        default  { '' }
    }
    if ($modelId -match 'fast') { $short += " $(C 226)⚡$r" }
    if ($short) { $modelTag = "[$short] " }
}

# Line 2: git info
if ($dir -and (git -C $dir rev-parse --git-dir 2>$null)) {
    $repoName = Split-Path (git -C $dir rev-parse --show-toplevel 2>$null) -Leaf
    $branch = git -C $dir --no-optional-locks branch --show-current 2>$null
    if (-not $branch) {
        $branch = git -C $dir --no-optional-locks describe --tags --exact-match 2>$null
        if (-not $branch) { $branch = 'detached' }
    }
    $gitInfo = "$(C 105)$repoName${r}:$(C 141)$branch$r"

    git -C $dir --no-optional-locks diff --quiet 2>$null; $unstaged = $LASTEXITCODE -ne 0
    git -C $dir --no-optional-locks diff --cached --quiet 2>$null; $staged = $LASTEXITCODE -ne 0
    if ($unstaged) { $sym = "$(C 196)✗$r" }
    elseif ($staged) { $sym = "$(C 214)±$r" }
    elseif (git -C $dir --no-optional-locks ls-files --others --exclude-standard 2>$null) { $sym = "$(C 214)?$r" }
    else { $sym = "$(C 34)✓$r" }
    $gitInfo += " $sym"

    $upstream = git -C $dir --no-optional-locks rev-parse --abbrev-ref '@{upstream}' 2>$null
    if ($upstream) {
        $ahead = [int](git -C $dir --no-optional-locks rev-list --count '@{upstream}..HEAD' 2>$null)
        $behind = [int](git -C $dir --no-optional-locks rev-list --count 'HEAD..@{upstream}' 2>$null)
        if ($ahead -gt 0) { $gitInfo += " $(C 34)↑$ahead$r" }
        if ($behind -gt 0) { $gitInfo += " $(C 196)↓$behind$r" }
    }
    $status += "`n$gitInfo"
}

# Line 3: context window progress bar
if ($null -ne $usedPct) {
    $width = 20
    $filled = [math]::Min($width, [math]::Round([double]$usedPct * $width / 100))
    $color = if ($usedPct -ge 90) { C 196 } elseif ($usedPct -ge 70) { C 214 } else { C 34 }
    $bar = ('▓' * $filled) + ('░' * ($width - $filled))
    $ctx = if ($maxTokens) { " [$([math]::Floor($maxTokens / 1000))K]" } else { '' }
    $status += "`n$modelTag$color$bar $([math]::Round([double]$usedPct))%$ctx$r"
}

# Line 4: session token usage and cache efficiency
if ($null -ne $cw.total_input_tokens -and $null -ne $cw.total_output_tokens) {
    $inv = [cultureinfo]::InvariantCulture
    $inK = ($cw.total_input_tokens / 1000).ToString('0.0', $inv)
    $outK = ($cw.total_output_tokens / 1000).ToString('0.0', $inv)
    $line = "$(C 243)Tokens: ↑${inK}K ↓${outK}K$r"
    $cacheRead = $cw.current_usage.cache_read_input_tokens
    $curInput = $cw.current_usage.input_tokens
    if ($null -ne $cacheRead -and $curInput) {
        $cachePct = $cacheRead / $curInput * 100
        $cacheColor = if ($cachePct -ge 50) { C 34 } elseif ($cachePct -ge 20) { C 214 } else { C 243 }
        $line += " ${cacheColor}Cache: $([math]::Round($cachePct))%$r"
    }
    $status += "`n$line"
}

Write-Output $status
