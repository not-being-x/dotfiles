#!/usr/bin/env bash
source "$HOME/.config/sketchybar/colors.sh"
FREE=$(memory_pressure | awk -F: '/free percentage/ {gsub(/[ %]/,"",$2); print $2}')
[ -z "$FREE" ] && exit 0
USED=$((100 - FREE))

ICON_COLOR=$DIM
LABEL_COLOR=$FG
if [ "$USED" -ge 90 ]; then
  ICON_COLOR=$CRIT; LABEL_COLOR=$CRIT
elif [ "$USED" -ge 75 ]; then
  ICON_COLOR=$WARN; LABEL_COLOR=$WARN
fi

sketchybar --set "$NAME" label="${USED}%" \
                         icon.color=$ICON_COLOR label.color=$LABEL_COLOR
