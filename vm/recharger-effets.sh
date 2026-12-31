#!/bin/bash
# Recharge les animations de fenêtres et de menus sans rouvrir la session.
"$(dirname "$0")/ssh.sh" 'export XDG_RUNTIME_DIR=/run/user/1000 DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus; q="qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects"; for e in scale squash fadingpopups bismo_fenetres bismo_menus; do $q.unloadEffect $e; done; for e in bismo_fenetres bismo_menus; do $q.loadEffect $e; done; $q.loadedEffects | tr "\n" " "; journalctl --user -b --no-pager | grep -iE "bismo_(fen|men)" | tail -5'
