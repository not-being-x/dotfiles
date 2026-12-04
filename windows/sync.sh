#!/usr/bin/env bash
# Copie les configs Windows actuelles dans le dépôt (à lancer depuis WSL).
# Copies the current Windows configs into the repo (run from WSL).
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WIN_HOME="$(wslpath "$(cmd.exe /c 'echo %USERPROFILE%' 2>/dev/null | tr -d '\r')")"

cp "$WIN_HOME/.glzr/glazewm/config.yaml" "$DIR/glazewm/"
cp "$WIN_HOME/.config/yasb/config.yaml" "$WIN_HOME/.config/yasb/styles.css" "$DIR/yasb/"
cp "$WIN_HOME/AppData/Roaming/Zed/settings.json" "$DIR/zed/"
cp "$WIN_HOME/AppData/Local/Packages/Microsoft.WindowsTerminal_8wekyb3d8bbwe/LocalState/settings.json" "$DIR/terminal/"

echo "Configs Windows copiées dans $DIR — vérifie avec git diff."
