#!/bin/bash
# Pose l'app Stockage dans la machine d'essai.
d="$(cd "$(dirname "$0")" && pwd)"; t="$d/../theme"
tar -C "$t" -cf - stockage | "$d/ssh.sh" 'rm -rf /tmp/stk; mkdir -p /tmp/stk && tar -xf - -C /tmp/stk && cd /tmp/stk/stockage && sudo install -m755 bismo-stockage /usr/bin/ && sudo install -Dm644 menage.py -t /usr/lib/bismo/ && sudo mkdir -p /usr/share/bismo/stockage && sudo cp qml/* /usr/share/bismo/stockage/ 2>/dev/null; sudo install -Dm644 /tmp/stk/stockage/bismo-stockage.desktop -t /usr/share/applications/; rm -rf /tmp/stk'
