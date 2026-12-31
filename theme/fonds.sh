#!/bin/bash
# Rend les fonds d'écran SVG en PNG 4K, quatre à la fois. Usage : fonds.sh <dossier temporaire> [largeur=3840] [nom du fond]
cd "$(dirname "$0")"; export T=$1 L=${2:-3840}
rendre(){ b=$(basename "$1" .svg); id=${b%-*}; d=paquet/wallpapers/$id/contents/images; [ "${b##*-}" = sombre ] && d=${d}_dark; o=$PWD/$d/3840x2160.png; [ $L = 3840 ] || o=$T/$b.png; mkdir -p "$(dirname "$o")" "$T"
h=$((L*9/16)); echo "<!DOCTYPE html><style>body{margin:0}svg{display:block;width:${L}px;height:${h}px}</style>$(cat "$1")" > $T/$b.html
timeout 50 google-chrome-stable --headless --no-first-run --hide-scrollbars --user-data-dir=$T/p-$b --window-size=$L,$h --screenshot="$o" "file://$T/$b.html" >/dev/null 2>&1; rm -rf "$T/p-$b" $T/$b.html; }
export -f rendre; ls paquet/source/fonds/${3:-}*.svg | xargs -P4 -I{} bash -c 'rendre {}'
