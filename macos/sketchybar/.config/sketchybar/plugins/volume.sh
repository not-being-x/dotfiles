#!/usr/bin/env bash
source "$HOME/.config/sketchybar/colors.sh"
source "$HOME/.config/sketchybar/icons.sh"
VOL="${INFO:-$(osascript -e 'output volume of (get volume settings)')}"
MUTED=$(osascript -e 'output muted of (get volume settings)')

if [ "$MUTED" = "true" ] || [ "$VOL" -eq 0 ]; then
  sketchybar --set "$NAME" icon="$ICON_VOL_MUTE" label="muet" \
                           icon.color=$DIM_SOFT label.color=$DIM_SOFT
elif [ "$VOL" -lt 50 ]; then
  sketchybar --set "$NAME" icon="$ICON_VOL_LOW" label="${VOL}%" \
                           icon.color=$DIM label.color=$FG
else
  sketchybar --set "$NAME" icon="$ICON_VOL_HIGH" label="${VOL}%" \
                           icon.color=$DIM label.color=$FG
fi
