#!/usr/bin/env bash
source "$HOME/.config/sketchybar/colors.sh"
STATE="/tmp/sketchybar_net_state"
IFACE=$(route -n get default 2>/dev/null | awk '/interface:/ {print $2}')

if [ -z "$IFACE" ]; then
  # Perte de connexion : c'est le seul cas où le réseau mérite une couleur.
  sketchybar --set "$NAME" label="hors ligne" \
                           icon.color=$CRIT label.color=$CRIT
  exit 0
fi

read -r RX TX <<< "$(netstat -ibn | awk -v i="$IFACE" '$1==i && $3 ~ /Link/ {print $7, $10; exit}')"
NOW=$(date +%s)
if [ -f "$STATE" ]; then
  read -r PRX PTX PNOW < "$STATE"
  DT=$((NOW - PNOW)); [ "$DT" -le 0 ] && DT=1
  DOWN=$(( (RX - PRX) / DT / 1024 )); [ "$DOWN" -lt 0 ] && DOWN=0
  UP=$(( (TX - PTX) / DT / 1024 ));   [ "$UP" -lt 0 ] && UP=0
  # Débit = information d'arrière-plan permanente, donc en retrait.
  sketchybar --set "$NAME" label="${DOWN}↓ ${UP}↑" \
                           icon.color=$DIM label.color=$FG_SOFT
fi
echo "$RX $TX $NOW" > "$STATE"
