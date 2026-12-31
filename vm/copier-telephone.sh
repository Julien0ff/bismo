#!/bin/bash
# Pose l'app Téléphone et la liaison dans la machine d'essai, puis relance le service.
d="$(cd "$(dirname "$0")" && pwd)"; t="$d/../theme/telephone"
tar -C "$t" -cf - . | "$d/ssh.sh" 'mkdir -p /tmp/tel && tar -xf - -C /tmp/tel && cd /tmp/tel && sudo install -m755 bismo-lien /usr/bin/ && { [ ! -f bismo-telephone ] || sudo install -m755 bismo-telephone /usr/bin/; } && sudo install -Dm644 bismo-lien.service /usr/lib/systemd/user/bismo-lien.service && sudo mkdir -p /usr/share/bismo/telephone && sudo cp qml/* /usr/share/bismo/telephone/ 2>/dev/null; [ ! -f bismo-telephone.desktop ] || sudo install -Dm644 bismo-telephone.desktop /usr/share/applications/; sudo install -Dm644 kdeconnect.notifyrc -t /usr/local/share/knotifications6/; rm -r /tmp/tel
export XDG_RUNTIME_DIR=/run/user/1000; systemctl --user daemon-reload; systemctl --user enable bismo-lien 2>/dev/null; systemctl --user restart bismo-lien; sleep 2; systemctl --user --no-pager status bismo-lien | tail -8'
