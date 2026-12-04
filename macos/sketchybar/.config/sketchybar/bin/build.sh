#!/usr/bin/env bash
# Compile l'overlay du menu d'alimentation.
# À relancer après toute modification de src/PowerMenu.swift.
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# -swift-version 5 est explicite : le mode Swift 6 active la vérification
# stricte de concurrence, incompatible avec les patterns NSApplication.
# -parse-as-library : sans ce flag, swiftc traite un fichier unique comme du
# code de premier niveau, ce qui interdit l'attribut @main.
swiftc -O -swift-version 5 -parse-as-library \
  -framework AppKit \
  -o "$DIR/bin/powermenu" \
  "$DIR/src/PowerMenu.swift"

echo "compilé -> $DIR/bin/powermenu"
