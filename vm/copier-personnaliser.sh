#!/bin/bash
# Pose la fenêtre « Personnaliser la barre » et les petits modules de la barre dans la machine d'essai.
d="$(cd "$(dirname "$0")" && pwd)"; t="$d/../theme"
tar -C "$t" -cf - personnaliser modules | "$d/ssh.sh" 'rm -rf /tmp/perso; mkdir -p /tmp/perso && tar -xf - -C /tmp/perso && cd /tmp/perso && sudo install -m755 personnaliser/bismo-barre /usr/bin/ && sudo install -Dm644 personnaliser/qml/*.qml -t /usr/share/bismo/personnaliser/ && sudo install -Dm644 personnaliser/bismo-barre.desktop -t /usr/share/applications/ && sudo cp -r modules/* /usr/share/plasma/plasmoids/; rm -rf ~/.cache/plasmashell/qmlcache /tmp/perso'
