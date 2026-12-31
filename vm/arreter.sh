#!/bin/bash
# Éteint proprement la machine d'essai.
"$(dirname "$0")/ssh.sh" sudo systemctl poweroff
