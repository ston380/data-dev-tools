# Terminal & Productivity (Windows twin of brewfiles/Brewfile.terminal)
# Not ported: tty-clock, cmatrix (no maintained Windows builds).
# Ghostty, kitty and cmux are macOS/Linux only: Windows Terminal + WezTerm replace them.
@{
    Packages = @(
        @{ Id = 'Microsoft.PowerShell';       Name = 'PowerShell 7 (replaces zsh)' }
        @{ Id = 'GitHub.cli';                 Name = 'GitHub CLI' }
        @{ Id = 'JesseDuffield.lazygit';      Name = 'lazygit' }
        @{ Id = 'eza-community.eza';          Name = 'eza' }
        @{ Id = 'Starship.Starship';          Name = 'Starship' }
        @{ Id = 'Atuinsh.Atuin';              Name = 'Atuin' }
        @{ Id = 'ajeetdsouza.zoxide';         Name = 'zoxide' }
        @{ Id = 'aristocratos.btop4win';      Name = 'btop4win (btop)' }
        @{ Id = 'astral-sh.uv';               Name = 'uv (runs uv-based MCP servers)' }
        @{ Id = 'Yarn.Yarn';                  Name = 'Yarn' }
        @{ Id = 'CoreyButler.NVMforWindows';  Name = 'nvm-windows (nvm)' }
        @{ Id = 'AlexsJones.llmfit';          Name = 'llmfit' }
        @{ Id = 'Fastfetch-cli.Fastfetch';    Name = 'fastfetch' }
        @{ Id = 'Neovim.Neovim';              Name = 'Neovim' }
        @{ Id = 'Microsoft.WindowsTerminal';  Name = 'Windows Terminal' }
        @{ Id = 'wez.wezterm';                Name = 'WezTerm (replaces Ghostty/kitty/cmux)' }
    )
}
