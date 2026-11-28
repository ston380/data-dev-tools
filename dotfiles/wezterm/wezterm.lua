-- WezTerm config (Windows stand-in for dotfiles/ghostty/config and cmux)
-- Installed to ~/.config/wezterm/wezterm.lua by install.ps1
local wezterm = require 'wezterm'
local act = wezterm.action
local config = wezterm.config_builder()

-- Matches dotfiles/ghostty/config. On Windows, Nerd Fonts register the short
-- family name "JetBrainsMono NF", so list both names.
config.font = wezterm.font_with_fallback { 'JetBrainsMono Nerd Font', 'JetBrainsMono NF' }
config.font_size = 13
config.bold_brightens_ansi_colors = 'BrightAndBold'

-- Shell: PowerShell 7
config.default_prog = { 'pwsh.exe', '-NoLogo' }

-- Multiplexer keys (cmux-style splits and tabs), leader = Ctrl+a
config.leader = { key = 'a', mods = 'CTRL', timeout_milliseconds = 1000 }
config.keys = {
  { key = '|', mods = 'LEADER|SHIFT', action = act.SplitHorizontal { domain = 'CurrentPaneDomain' } },
  { key = '-', mods = 'LEADER',       action = act.SplitVertical { domain = 'CurrentPaneDomain' } },
  { key = 'h', mods = 'LEADER',       action = act.ActivatePaneDirection 'Left' },
  { key = 'j', mods = 'LEADER',       action = act.ActivatePaneDirection 'Down' },
  { key = 'k', mods = 'LEADER',       action = act.ActivatePaneDirection 'Up' },
  { key = 'l', mods = 'LEADER',       action = act.ActivatePaneDirection 'Right' },
  { key = 'c', mods = 'LEADER',       action = act.SpawnTab 'CurrentPaneDomain' },
  { key = 'x', mods = 'LEADER',       action = act.CloseCurrentPane { confirm = true } },
  { key = 'z', mods = 'LEADER',       action = act.TogglePaneZoomState },
}

return config
