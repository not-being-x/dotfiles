#!/usr/bin/env bash
source "$HOME/.config/sketchybar/colors.sh"
CORES=$(sysctl -n hw.logicalcpu)
LOAD=$(ps -A -o %cpu | awk -v c="$CORES" '{s+=$1} END {printf "%.0f", s/c}')

# Au repos l'icône reste du chrome : la couleur n'apparaît qu'au seuil.
ICON_COLOR=$DIM
LABEL_COLOR=$FG
if [ "$LOAD" -ge 85 ]; then
  ICON_COLOR=$CRIT; LABEL_COLOR=$CRIT
elif [ "$LOAD" -ge 60 ]; then
  ICON_COLOR=$WARN; LABEL_COLOR=$WARN
fi

sketchybar --set "$NAME" label="${LOAD}%" \
                         icon.color=$ICON_COLOR label.color=$LABEL_COLOR
