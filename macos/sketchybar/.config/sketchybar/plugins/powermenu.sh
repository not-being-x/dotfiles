#!/usr/bin/env bash
# Ouvre l'overlay du menu d'alimentation.
#
# colors.sh reste la source unique de vérité pour la palette : elle est
# transmise au binaire par variables d'environnement plutôt que dupliquée
# dans le code Swift.

CONFIG_DIR="$HOME/.config/sketchybar"
source "$CONFIG_DIR/colors.sh"

BIN="$CONFIG_DIR/bin/powermenu"
if [ ! -x "$BIN" ]; then
  echo "powermenu absent — lancer $CONFIG_DIR/bin/build.sh" >&2
  exit 1
fi

# Deuxième clic sur la pomme : referme le menu au lieu d'en empiler un.
if pgrep -x powermenu >/dev/null 2>&1; then
  pkill -x powermenu
  exit 0
fi

# Le panneau reprend BG à ~55 % d'opacité : c'est une teinte posée sur le
# verre dépoli, pas un fond. Plus opaque, il masquerait le blur.
export PM_BG=0x8c272e33
export PM_CARD=$ITEM_BG
export PM_FG=$FG
export PM_DIM=$DIM
export PM_ACCENT=$ACCENT
export PM_CRIT=$CRIT
export PM_BORDER=$BAR_BORDER

# Détaché : sketchybar ne doit pas attendre la fermeture du menu.
"$BIN" >/dev/null 2>&1 &
disown
