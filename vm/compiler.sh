#!/bin/bash
# Compile et installe une partie de Bismo dans la machine d'essai. Usage : compiler.sh fenetres | barre | style | reglages-app | accueil
d="$(cd "$(dirname "$0")" && pwd)"; n="$1"
tar -C "$d/../theme" -cf - "$n" | "$d/ssh.sh" "mkdir -p ~/src && tar -xf - -C ~/src; cd ~/src/$n && { [ -f b/CMakeCache.txt ] || cmake -B b -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=$([ $n = reglages-app ] && echo /usr/local || echo /usr) >/tmp/cmake-$n.log 2>&1 || tail -25 /tmp/cmake-$n.log; } && cmake --build b -j4 2>&1 | grep -E 'error|\*\*\*|Built target' | grep -v autogen | head -40; [ \${PIPESTATUS[0]} = 0 ] && sudo cmake --install b >/dev/null && echo installé || { echo 'ÉCHEC : rien installé'; exit 1; }"
