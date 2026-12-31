#!/bin/bash
# Fabrique un faux PC Windows (disque GPT de 80 Go : démarrage EFI, réservée, NTFS avec des fichiers témoins, récupération)
# Usage : faux-windows.sh → vm/disque-cle/windows.qcow2   (la machine bismo-essai doit être allumée)
cd "$(dirname "$0")"; D=$PWD/disque-cle; mkdir -p "$D"
./ssh.sh 'sudo bash -es' <<'V' || exit 1
command -v mkntfs >/dev/null || pacman -S --noconfirm --needed ntfsprogs ntfs-3g </dev/null >/dev/null
f=/var/tmp/windows.raw; rm -f $f; truncate -s 80G $f
sfdisk -q $f <<< $'label: gpt\nsize=100MiB, type=C12A7328-F81F-11D2-BA4B-00A0C93EC93B, name="EFI system partition"\nsize=16MiB, type=E3C9E316-0B5C-4DB8-817D-F92DF00215AE\nsize=78GiB, type=EBD0A0A2-B9E5-4433-87C0-68B6B72699C7, name="Basic data partition"\ntype=DE94BBA4-06D1-4D40-A16A-BFD50179D6AC'
l=$(losetup -fP --show $f); m=$(mktemp -d); trap "umount $m 2>/dev/null || :; losetup -d $l" EXIT
udevadm settle
mkfs.fat -F32 ${l}p1 >/dev/null; mkntfs -Q -L Windows ${l}p3 >/dev/null 2>&1; mkntfs -Q -L Recovery ${l}p4 >/dev/null 2>&1
mount ${l}p1 $m; mkdir -p $m/EFI/Microsoft/Boot $m/EFI/Boot; head -c 1M /dev/urandom > $m/EFI/Microsoft/Boot/bootmgfw.efi; cp $m/EFI/Microsoft/Boot/bootmgfw.efi $m/EFI/Boot/bootx64.efi; sha256sum $m/EFI/Microsoft/Boot/bootmgfw.efi; umount $m
mount -t ntfs-3g ${l}p3 $m; mkdir -p $m/Windows/System32 "$m/Users/Zoé/Documents"; head -c 300M /dev/urandom > "$m/Users/Zoé/Documents/photos.zip"; echo bonjour > $m/Windows/System32/ntoskrnl.exe; (cd $m; sha256sum "Users/Zoé/Documents/photos.zip"); umount $m
V
./ssh.sh 'cd /var/tmp && sudo tar -Scf - windows.raw && sudo rm windows.raw' | tar -C "$D" -Sxf - && docker run --rm --user "$(id -u):$(id -g)" -v "$D":/vm bismo-vm-cle qemu-img convert -O qcow2 /vm/windows.raw /vm/windows.qcow2 && rm "$D/windows.raw" && ls -la "$D"
