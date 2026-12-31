#!/bin/bash
# Relance la fenêtre « Téléphone » du PC simulé et la photographie. Usage : voir-telephone.sh FICHIER.png
d="$(cd "$(dirname "$0")" && pwd)"; "$d/copier-telephone.sh" >/dev/null; "$d/ssh.sh" 'pkill bismo-accueil; pkill -f "bismo-lien suivre"'; "$d/lancer.sh" 'env QT_FORCE_STDERR_LOGGING=1 bismo-telephone'; sleep 3.5
"$d/piloter.js" photo "$1"; "$d/ssh.sh" 'grep -v -i locale /tmp/appli.log'
