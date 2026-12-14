#!/usr/bin/env bash
# Régénère les captures des stores : écrans de l'appli (Flutter), puis mise
# en page (Node + Playwright). Usage : store/tools/generate.sh
set -euo pipefail
cd "$(dirname "$0")/../.."
R=store/tools/raw
mkdir -p "$R"

# Fuseau où il est 22:26 au lancement : les écrans montrent une soirée.
utcmin=$(( $(date -u +%s) / 60 % 1440 ))
off=$(( (22 * 60 + 26 - utcmin + 1440) % 1440 ))
sign=-
if [ "$off" -gt 720 ]; then off=$(( 1440 - off )); sign=+; fi
export TZ=$(printf 'XXX%s%d:%02d' "$sign" $(( off / 60 )) $(( off % 60 )))
echo "TZ=$TZ ($(date +%H:%M))"

scene() { SCENE=$1 OUT="$R/$1.png" flutter test store/tools/store_screens_test.dart; }
scene home
scene chart
scene adjust
scene profile
scene home_dark
# Soirée sans repas, juste après le retour sous 0,5 g/L.
SCENE=notif SHIFT=55 NOMEAL=1 OUT="$R/notif.png" \
  flutter test store/tools/store_screens_test.dart

node store/tools/compose.js
