#!/usr/bin/env bash
source "$HOME/.config/sketchybar/colors.sh"
source "$HOME/.config/sketchybar/icons.sh"
BATT=$(pmset -g batt)
PERCENT=$(echo "$BATT" | grep -Eo '[0-9]+%' | cut -d% -f1)
[ -z "$PERCENT" ] && exit 0
CHARGING=$(echo "$BATT" | grep 'AC Power')

# Le glyphe indique déjà le niveau : la couleur est réservée à ce qui
# demande une action (batterie faible) ou à un état actif (charge).
if [ "$PERCENT" -ge 80 ]; then
  ICON=$ICON_BAT_FULL
elif [ "$PERCENT" -ge 60 ]; then
  ICON=$ICON_BAT_75
elif [ "$PERCENT" -ge 40 ]; then
  ICON=$ICON_BAT_50
elif [ "$PERCENT" -ge 20 ]; then
  ICON=$ICON_BAT_25
else
  ICON=$ICON_BAT_EMPTY
fi

ICON_COLOR=$DIM
LABEL_COLOR=$FG
if [ -n "$CHARGING" ]; then
  ICON=$ICON_CHARGING
  ICON_COLOR=$ACCENT
elif [ "$PERCENT" -le 10 ]; then
  ICON_COLOR=$CRIT; LABEL_COLOR=$CRIT
elif [ "$PERCENT" -le 20 ]; then
  ICON_COLOR=$WARN; LABEL_COLOR=$WARN
fi

sketchybar --set "$NAME" icon="$ICON" label="${PERCENT}%" \
                         icon.color=$ICON_COLOR label.color=$LABEL_COLOR
