#!/bin/bash
# Met Kubi au démarrage de la machine d'essai (Plymouth). À relancer après chaque changement dans theme/amorcage.
d="$(cd "$(dirname "$0")" && pwd)"; t="$d/../theme"; "$t/amorcage/images.sh" >/dev/null
tar -C "$t/paquet/plymouth" -cf - bismo | "$d/ssh.sh" 'sudo tar --no-same-owner -xf - -C /usr/share/plymouth/themes'
"$d/ssh.sh" 'sudo bash -s' <<'E2'
grep -q "systemd plymouth" /etc/mkinitcpio.conf || sed -i 's/^HOOKS=(base systemd /HOOKS=(base systemd plymouth /' /etc/mkinitcpio.conf
# la console série de la machine d'essai ferait passer Plymouth en mode texte, d'où ignore-serial-consoles
grep -q splash /etc/default/grub || sed -i 's/^GRUB_CMDLINE_LINUX_DEFAULT="/&quiet splash loglevel=3 systemd.show_status=auto vt.global_cursor_default=0 plymouth.ignore-serial-consoles /' /etc/default/grub
sed -i 's/^GRUB_TIMEOUT_STYLE=.*/GRUB_TIMEOUT_STYLE=hidden/' /etc/default/grub
# la dernière image reste affichée jusqu'à ce que la session dessine la sienne : pas de trou noir
mkdir -p /etc/systemd/system/plymouth-quit.service.d
printf '[Service]\nExecStart=\nExecStart=-/usr/bin/plymouth quit --retain-splash\n' > /etc/systemd/system/plymouth-quit.service.d/bismo.conf
plymouth-set-default-theme bismo
mkinitcpio -p linux 2>&1 | grep -iE "error|warn|successful"
grub-mkconfig -o /boot/grub/grub.cfg 2>&1 | tail -1
grep -m1 "linux.*splash" /boot/grub/grub.cfg
lsinitcpio /boot/initramfs-linux.img | grep -E "plymouth.*(bismo|script|label)|\.ttf|fonts" | head -20
E2
