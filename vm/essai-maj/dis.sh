#!/bin/bash
# dis.sh "commande" : la lance en root dans le PC simulé, rend sa sortie
S="$(cd "$(dirname "$0")" && pwd)"; n=$(cat $S/recu/n 2>/dev/null || echo 1); echo $((n+1)) > $S/recu/n; rm -f $S/recu/r$n; printf '%s\n' "$1" > $S/recu/s/.c$n; mv $S/recu/s/.c$n $S/recu/s/c$n
for i in $(seq ${2:-100}); do [ -f $S/recu/r$n ] && { sleep .2; cat $S/recu/r$n; exit; }; sleep .5; done; echo "(pas de réponse)"
