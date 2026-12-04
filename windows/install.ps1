# Met en place les configs Windows (copie, avec sauvegarde .bak de l'existant).
# Installs the Windows configs (copies them, backing up existing files as .bak).

$ErrorActionPreference = 'Stop'
$Root = $PSScriptRoot

$Targets = @(
    @{ From = 'glazewm\config.yaml';   To = "$HOME\.glzr\glazewm\config.yaml" },
    @{ From = 'yasb\config.yaml';      To = "$HOME\.config\yasb\config.yaml" },
    @{ From = 'yasb\styles.css';       To = "$HOME\.config\yasb\styles.css" },
    @{ From = 'zed\settings.json';     To = "$env:APPDATA\Zed\settings.json" },
    @{ From = 'terminal\settings.json'; To = "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json" }
)

foreach ($t in $Targets) {
    $src = Join-Path $Root $t.From
    New-Item -ItemType Directory -Force -Path (Split-Path $t.To) | Out-Null
    if (Test-Path $t.To) { Copy-Item $t.To "$($t.To).bak" -Force }
    Copy-Item $src $t.To -Force
    Write-Host "OK  $($t.From) -> $($t.To)"
}
