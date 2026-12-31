#!/bin/bash
# Relie un téléphone simulé (émulateur Android, port 5580) à la machine d'essai, chacun derrière son réseau à lui.
#   essai-telephone.sh allumer    démarre le téléphone simulé (à laisser tourner)
#   essai-telephone.sh ponts      ouvre les passages (à laisser tourner)
#   essai-telephone.sh lier       demande un code au PC simulé et l'ouvre dans l'app
#   essai-telephone.sh photo F    capture l'écran du téléphone
#   essai-telephone.sh adb …      commande adb
d="$(cd "$(dirname "$0")" && pwd)"; adb() { "${ANDROID_HOME:-$HOME/Android/Sdk}/platform-tools/adb" -s emulator-5580 "$@"; }
case $1 in
  allumer) ANDROID_AVD_HOME="$d/avd" exec "${ANDROID_HOME:-$HOME/Android/Sdk}/emulator/emulator" -avd bismo35 -no-window -no-audio -no-boot-anim -no-snapshot -gpu swiftshader_indirect -cores 4 -port 5580 -camera-back "imagefile:$d/avd/camera.png" ;;
  ponts) L=(); for p in 1714 1716 $(seq 1742 1746); do L+=(-L 127.0.0.1:$p:127.0.0.1:$p); done
    # fichiers : le téléphone ouvre 1739 et suivants ; le PC, lui, ouvre les mêmes numéros → on décale ceux du PC
    for p in $(seq 1739 1741); do adb forward tcp:$p tcp:$p >/dev/null; L+=(-R 127.0.0.1:$p:127.0.0.1:$p); done
    exec ssh -N -q -i "$d/cle/id" -p 2222 -o ExitOnForwardFailure=yes -o UserKnownHostsFile="$d/cle/hotes" "${L[@]}" kubi@127.0.0.1 ;;
  lier) u=$("$d/ssh.sh" 'export XDG_RUNTIME_DIR=/run/user/1000 DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus; bismo-lien code' | python3 -c 'import json,sys,re; print(re.sub(r"a=[^&]*","a=10.0.2.2",json.load(sys.stdin)["lien"]))')
    adb shell "am start -a android.intent.action.VIEW -d '$u' me.thefoxy.bismo" ;;
  viser) # met devant la caméra une photo de travers de l’écran du PC, avec un vrai code
    "$d/ssh.sh" "export XDG_RUNTIME_DIR=/run/user/1000 DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus; bismo-lien code" | python3 -c "import json,sys,re; print(re.sub(r\"a=[^&]*\",\"a=10.0.2.2\",json.load(sys.stdin)[\"lien\"]),end=\"\")" | "$d/ssh.sh" "qrencode -s 12 -m 4 -l M -o -" > "$d/avd/qr.png"
    magick -size 1280x960 xc:"#ff9ccf" \( "$d/avd/qr.png" -resize 430x430 \) -gravity center -composite -virtual-pixel edge -distort Perspective "0,0 60,30 1280,0 1240,0 1280,960 1200,930 0,960 0,960" -rotate 6 -gravity center -extent 1280x960 -roll -190+0 -blur 0x.7 "$d/avd/camera.png" ;;
  photo) adb exec-out screencap -p > "$2" ;;
  adb) shift; adb "$@" ;;
esac
