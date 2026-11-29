# Desktop Applications (Windows twin of brewfiles/Brewfile.apps)
# Fonts are Nerd Font release zips from github.com/ryanoasis/nerd-fonts, installed per user.
# Source = 'msstore' entries replace the Mac App Store (mas) items.
@{
    Fonts = @(
        'JetBrainsMono', 'NerdFontsSymbolsOnly', '0xProto', '3270', 'AdwaitaMono', 'Agave',
        'AnonymousPro', 'Arimo', 'AtkinsonHyperlegibleMono', 'AurulentSansMono', 'BigBlueTerminal',
        'BitstreamVeraSansMono', 'IBMPlexMono', 'CascadiaCode', 'CascadiaMono', 'CodeNewRoman',
        'ComicShannsMono', 'CommitMono', 'Cousine', 'D2Coding', 'DaddyTimeMono', 'DejaVuSansMono',
        'DepartureMono', 'DroidSansMono', 'EnvyCodeR', 'FantasqueSansMono', 'FiraCode', 'FiraMono',
        'GeistMono', 'Go-Mono', 'Gohu', 'Hack', 'Hasklig', 'HeavyData', 'Hermit', 'iA-Writer',
        'InconsolataGo', 'InconsolataLGC', 'Inconsolata', 'IntelOneMono', 'Iosevka', 'IosevkaTerm',
        'IosevkaTermSlab', 'Lekton', 'LiberationMono', 'Lilex', 'MPlus', 'MartianMono', 'Meslo',
        'Monaspace', 'Monofur', 'Monoid', 'Mononoki', 'Noto', 'OpenDyslexic',
        'Overpass', 'ProFont', 'ProggyClean', 'Recursive', 'RobotoMono', 'SourceCodePro',
        'ShareTechMono', 'SpaceMono', 'Terminus', 'Tinos', 'UbuntuMono', 'Ubuntu', 'UbuntuSans',
        'VictorMono', 'ZedMono'
    )
    # Not ported: font-sf-mono-nerd-font-ligaturized (Apple SF Mono is licensed for macOS only)
    # and font-monocraft-nerd-font (not part of the Nerd Fonts release; get it from github.com/IdreesInc/Monocraft)

    Packages = @(
        @{ Id = 'Docker.DockerDesktop';            Name = 'Docker Desktop' }
        @{ Id = 'Anaconda.Anaconda3';              Name = 'Anaconda' }
        # @{ Id = 'glzr-io.glazewm';               Name = 'GlazeWM (replaces AeroSpace)' }
        # @{ Id = 'glzr-io.zebar';                 Name = 'Zebar (replaces SketchyBar)' }
        @{ Id = 'Microsoft.VisualStudioCode';      Name = 'Visual Studio Code' }
        @{ Id = 'DBeaver.DBeaver.Community';       Name = 'DBeaver Community' }
        @{ Id = 'SublimeHQ.SublimeText.4';         Name = 'Sublime Text' }
        @{ Id = 'GitHub.GitHubDesktop';            Name = 'GitHub Desktop' }
        @{ Id = 'Microsoft.Azure.StorageExplorer'; Name = 'Azure Storage Explorer' }
        @{ Id = 'AntonyCourtney.Tad';              Name = 'Tad (Parquet/CSV/SQLite viewer)' }
        @{ Id = 'QL-Win.QuickLook';                Name = 'QuickLook (replaces qlstephen/quicklook-json)' }
        @{ Id = '9NTXR16HNW1T';                    Name = 'Power BI Desktop'; Source = 'msstore' }
        @{ Id = 'SlackTechnologies.Slack';         Name = 'Slack' }
        @{ Id = 'Microsoft.Teams';                 Name = 'Microsoft Teams' }
        @{ Id = 'Microsoft.OneDrive';              Name = 'Microsoft OneDrive' }
        @{ Id = 'Google.GoogleDrive';              Name = 'Google Drive' }
        @{ Id = '9PFXXSHC64H3';                    Name = 'Raycast'; Source = 'msstore' }
        @{ Id = 'Microsoft.PowerToys';             Name = 'PowerToys (replaces Karabiner, Amphetamine via Awake)' }
        @{ Id = 'Logitech.GHUB';                   Name = 'Logitech G Hub' }
        @{ Id = 'Logitech.OptionsPlus';            Name = 'Logi Options+ (replaces OpenLogi)' }
        @{ Id = 'Obsidian.Obsidian';               Name = 'Obsidian' }
        @{ Id = 'Telegram.TelegramDesktop';        Name = 'Telegram' }
        @{ Id = 'Gyan.FFmpeg';                     Name = 'FFmpeg' }
        # WSL is installed by Install-WSL in install.ps1 (wsl --install), not winget:
        # the Microsoft.WSL package fails to register until the required Windows features are on
        @{ Id = '9NKSQGP7F2NH';                    Name = 'WhatsApp'; Source = 'msstore' }
    )
}
