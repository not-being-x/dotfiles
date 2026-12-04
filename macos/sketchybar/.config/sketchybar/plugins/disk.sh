#!/usr/bin/env bash
source "$HOME/.config/sketchybar/colors.sh"
USED=$(df -H /System/Volumes/Data | awk 'NR==2 {gsub("%","",$5); print $5}')
[ -z "$USED" ] && exit 0

ICON_COLOR=$DIM
LABEL_COLOR=$FG_SOFT   # valeur quasi statique : information d'arrière-plan
if [ "$USED" -ge 95 ]; then
  ICON_COLOR=$CRIT; LABEL_COLOR=$CRIT
elif [ "$USED" -ge 85 ]; then
  ICON_COLOR=$WARN; LABEL_COLOR=$WARN
fi

sketchybar --set "$NAME" label="${USED}%" \
                         icon.color=$ICON_COLOR label.color=$LABEL_COLOR
