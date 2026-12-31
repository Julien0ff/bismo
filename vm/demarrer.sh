#!/bin/bash
# Démarre la machine d'essai de Bismo dans un conteneur, joignable seulement depuis ce PC.
cd "$(dirname "$0")"
docker network inspect bismo >/dev/null 2>&1 || docker network create bismo >/dev/null
docker run -d --rm --name bismo-essai --network bismo --user "$(id -u):$(id -g)" --device /dev/kvm \
  --memory 4g --cpus 4 -p 127.0.0.1:2222:2222 -p 127.0.0.1:5901:5901 -v "$PWD/disque":/vm bismo-vm \
  qemu-system-x86_64 -name bismo -enable-kvm -cpu host -smp 4 -m 3072 \
  -drive file=/vm/bismo.qcow2,if=virtio,discard=unmap -drive file=/vm/graine.iso,media=cdrom,readonly=on \
  -device virtio-vga,xres=1920,yres=1080 -device virtio-tablet-pci -device virtio-keyboard-pci \
  -nic user,model=virtio-net-pci,hostfwd=tcp::2222-:22 -vnc 0.0.0.0:1 \
  -qmp unix:/vm/qmp.sock,server,nowait -serial file:/tmp/serie.log -display none
