#!/bin/bash
# Ouvre un terminal (ou lance une commande) dans la machine d'essai.
d="$(cd "$(dirname "$0")" && pwd)"
exec ssh -q -i "$d/cle/id" -p 2222 -o StrictHostKeyChecking=accept-new -o UserKnownHostsFile="$d/cle/hotes" -o ConnectTimeout=4 kubi@127.0.0.1 "$@"
