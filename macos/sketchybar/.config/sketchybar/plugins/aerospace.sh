#!/usr/bin/env bash
#
# Met à jour TOUS les items space.* en une seule passe.
#
# Appelé par l'item sentinelle « spaces_watcher » (invisible), et non par
# chaque workspace : on interroge AeroSpace 3 fois au total au lieu d'une
# fois par workspace, et l'affichage se met à jour de façon atomique —
# plus de scintillement où les chiffres changent d'état l'un après l'autre.

source "$HOME/.config/sketchybar/colors.sh"
source "$HOME/.config/sketchybar/icon_map.sh"

AEROSPACE=/opt/homebrew/bin/aerospace
FONT="JetBrainsMono Nerd Font"
APP_FONT="sketchybar-app-font"

# La liste est passée en argument depuis sketchybarrc, qui reste la
# source unique de vérité pour les workspaces affichés.
WORKSPACES="${*:-1 2 3 4 5 6 7}"

# Au-delà, les icônes sont tronquées sans indicateur : la police d'icônes
# d'apps ne contient ni chiffres ni ellipse, et un workspace dépasse
# rarement 5 applications distinctes.
MAX_ICONS=5

command -v "$AEROSPACE" >/dev/null 2>&1 || exit 0

# ── État global, récupéré une seule fois ─────────────────────────────
FOCUSED=${FOCUSED_WORKSPACE:-$("$AEROSPACE" list-workspaces --focused 2>/dev/null)}
VISIBLE=$("$AEROSPACE" list-workspaces --monitor all --visible 2>/dev/null)
WINDOWS=$("$AEROSPACE" list-windows --all --format '%{workspace}|%{app-name}' 2>/dev/null)

args=()

for sid in $WORKSPACES; do
  # Applications présentes sur ce workspace, dédupliquées dans l'ordre
  # d'apparition (deux fenêtres Chrome -> une seule icône).
  apps=$(awk -F'|' -v w="$sid" '$1 == w { print $2 }' <<<"$WINDOWS" | awk '!seen[$0]++')

  icons=""
  n=0
  while IFS= read -r app; do
    [ -z "$app" ] && continue
    n=$((n + 1))
    [ "$n" -gt "$MAX_ICONS" ] && break
    __icon_map "$app"
    icons+="${icons:+ }$icon_result"
  done <<<"$apps"

  # ── États visuels ──────────────────────────────────────────────────
  if [ "$sid" = "$FOCUSED" ]; then
    # Focus : accent + gras + soulignement
    icon_color=$ACCENT
    icon_weight=Bold
    label_color=$FG
    underline=on
  elif grep -qx "$sid" <<<"$VISIBLE"; then
    # Visible sur un autre écran : lisible, mais sans accent
    icon_color=$FG
    icon_weight=Medium
    label_color=$FG_SOFT
    underline=off
  elif [ -n "$icons" ]; then
    # Occupé, en arrière-plan
    icon_color=$FG_SOFT
    icon_weight=Regular
    label_color=$DIM
    underline=off
  else
    # Vide : réduit au chiffre, en retrait
    icon_color=$DIM_SOFT
    icon_weight=Regular
    label_color=$DIM_SOFT
    underline=off
  fi

  [ -n "$icons" ] && label_drawing=on || label_drawing=off

  args+=(--set "space.$sid"
         icon.color="$icon_color"
         icon.font="$FONT:$icon_weight:13.0"
         label="$icons"
         label.font="$APP_FONT:Regular:15.0"
         label.color="$label_color"
         label.drawing="$label_drawing"
         background.drawing="$underline")
done

# Une seule invocation, animée : les couleurs et les largeurs
# s'interpolent au lieu de sauter.
sketchybar --animate sin 12 "${args[@]}"
