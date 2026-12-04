#!/usr/bin/env bash
source "$HOME/.config/sketchybar/colors.sh"
source "$HOME/.config/sketchybar/icon_map.sh"

AEROSPACE=/opt/homebrew/bin/aerospace

# $INFO n'est renseigné que par l'event front_app_switched ; au démarrage
# on demande l'app focus à AeroSpace.
APP="${INFO:-$("$AEROSPACE" list-windows --focused --format '%{app-name}' 2>/dev/null | head -1)}"
[ -z "$APP" ] && exit 0

__icon_map "$APP"

sketchybar --set "$NAME" icon="$icon_result" label="$APP"
