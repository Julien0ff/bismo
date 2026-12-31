#!/bin/bash
# Relance le bureau de la machine d'essai. Avec « neuf », repart des réglages d'origine de Bismo.
d="$(dirname "$0")"
[ "$1" = neuf ] && "$d/ssh.sh" 'sudo systemctl stop sddm; sleep 1; rm -rf ~/.config/k* ~/.config/plasma* ~/.cache/*; sudo systemctl start sddm' || "$d/ssh.sh" 'sudo systemctl restart sddm'
for i in $(seq 15); do "$d/ssh.sh" pgrep plasmashell >/dev/null && break; sleep 1; done
