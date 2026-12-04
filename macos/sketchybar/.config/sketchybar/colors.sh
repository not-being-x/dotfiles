#!/usr/bin/env bash
# Everforest Dark Hard — format sketchybar 0xAARRGGBB
#
# Principe : la couleur signale, elle ne décore pas.
#   chrome (icônes au repos, séparateurs)  -> DIM / *_SOFT
#   information (valeurs, heure, noms)     -> FG
#   état actif / focus                     -> ACCENT
#   seuil franchi                          -> WARN puis CRIT

# ── Surfaces ─────────────────────────────────────────────────────────
export BAR=0xf02b3339          # fond de la barre (bg0, ~94 % d'opacité)
export BAR_BORDER=0x33d3c6aa   # liseré chaud discret sur le contour
export ITEM_BG=0xff2e383c      # bg1 — fond d'item (non utilisé en style plat)
export BG=0xff272e33           # bg dim — fond des popups
export POPUP_BORDER=0x44d3c6aa # contour de popup, plus sobre que l'accent

# ── Hiérarchie de texte ──────────────────────────────────────────────
export FG=0xffd3c6aa           # information
export FG_SOFT=0xbbd3c6aa      # information secondaire (~73 %)
export DIM=0xff859289          # chrome, icônes au repos
export DIM_SOFT=0x99859289     # séparateurs, workspaces vides (~60 %)

# ── Palette Everforest ───────────────────────────────────────────────
export GREEN=0xffa7c080
export AQUA=0xff83c092
export BLUE=0xff7fbbb3
export YELLOW=0xffdbbc7f
export ORANGE=0xffe69875
export RED=0xffe67e80
export PURPLE=0xffd699b6

# ── Alias sémantiques ────────────────────────────────────────────────
# Vert = seule couleur d'accent permanente, accordée à JankyBorders
# (active_color = 0xffa7c080) et à l'icône Ghostty.
export ACCENT=$GREEN
export WARN=$YELLOW
export CRIT=$RED
