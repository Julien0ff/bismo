#!/bin/bash
# Ouvre une appli sur le bureau de la machine d'essai. Usage : lancer.sh dolphin
"$(dirname "$0")/ssh.sh" "export LANG=fr_FR.UTF-8 XDG_RUNTIME_DIR=/run/user/1000 DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus; eval \$(tr '\0' '\n' < /proc/\$(pgrep -o plasmashell)/environ | grep -E '^(WAYLAND_DISPLAY|DBUS_SESSION_BUS_ADDRESS|XDG_CURRENT_DESKTOP|XDG_SESSION_TYPE|QT_QPA_PLATFORM|XDG_CONFIG_DIRS|KDE_FULL_SESSION|KDE_SESSION_VERSION)=' | sed 's/^/export /;s/=/=\"/;s/\$/\"/'); nohup $* >/tmp/appli.log 2>&1 & sleep .3"
