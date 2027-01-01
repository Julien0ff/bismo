#!/bin/bash
# Un PC vierge simulé, pour essayer la clé. Usage : essai-cle.sh cle [neuf] | disque | stop
#   cle     démarre sur la clé (cle/sortie/bismo.iso) ; « neuf » remet un disque vide de 40 Go
#   disque  démarre sur le disque installé, sans la clé
#   BISMO_PC=windows devant : le PC au faux Windows (./faux-windows.sh) ; « neuf » repart de l'original, jamais modifié
#   BISMO_MEMOIRE=2048 devant : un PC avec moins de mémoire (en Mo)
# Piloter : BISMO_DISQUE=disque-cle ./piloter.js photo x.png     Écran : 127.0.0.1:5902
cd "$(dirname "$0")"; D=$PWD/disque-cle; mkdir -p "$D"; u="$(id -u):$(id -g)"
dans() { docker run --rm --user "$u" -v "$D":/vm bismo-vm-cle "$@"; }
[ "$1" = stop ] && { docker stop -t 3 bismo-essai-cle; exit; }
pc=pc; [ "$BISMO_PC" = windows ] && pc=pc-windows
[ "$2" = neuf ] && rm -f "$D/$pc.qcow2" "$D/vars.fd"
[ -f "$D/$pc.qcow2" ] || if [ $pc = pc ]; then dans qemu-img create -q -f qcow2 /vm/pc.qcow2 40G; else dans qemu-img create -q -f qcow2 -b windows.qcow2 -F qcow2 /vm/$pc.qcow2; fi
[ -f "$D/vars.fd" ] || dans cp /usr/share/edk2/x64/OVMF_VARS.4m.fd /vm/vars.fd
c=(); [ "$1" = cle ] && c=(-drive file=/cle/bismo.iso,if=none,id=cle,format=raw,readonly=on -device qemu-xhci -device usb-storage,drive=cle,removable=on,bootindex=0)
docker run -d --rm --name bismo-essai-cle --user "$u" --device /dev/kvm --memory 4g --cpus 4 -p 127.0.0.1:5902:5901 -v "$D":/vm -v "$PWD/../cle/sortie":/cle:ro bismo-vm-cle \
  qemu-system-x86_64 -name bismo-cle -machine q35 -enable-kvm -cpu host -smp 4 -m "${BISMO_MEMOIRE:-3072}" \
  -drive if=pflash,format=raw,readonly=on,file=/usr/share/edk2/x64/OVMF_CODE.4m.fd -drive if=pflash,format=raw,file=/vm/vars.fd \
  -drive file=/vm/$pc.qcow2,if=none,id=pc,discard=unmap -device virtio-blk-pci,drive=pc,bootindex=1 "${c[@]}" \
  -device virtio-vga,xres=1920,yres=1080 -device virtio-tablet-pci -device virtio-keyboard-pci -nic user,model=virtio-net-pci \
  -vnc 0.0.0.0:1 -qmp unix:/vm/qmp.sock,server,nowait -serial file:/vm/serie.log -display none
