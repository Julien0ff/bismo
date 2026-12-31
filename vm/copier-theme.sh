#!/bin/bash
# Copie le thème et la police dans la machine d'essai, puis vide les caches de Plasma.
d="$(cd "$(dirname "$0")" && pwd)"; t="$d/../theme"
tar -C "$t/paquet" -cf - color-schemes wallpapers icons desktoptheme look-and-feel plasmoids shells konsole sounds | "$d/ssh.sh" 'mkdir -p /tmp/bt && tar -xf - -C /tmp/bt && sudo mkdir -p /usr/share/plasma /usr/share/color-schemes /usr/share/wallpapers /usr/share/icons && sudo cp -r /tmp/bt/desktoptheme /tmp/bt/look-and-feel /tmp/bt/plasmoids /tmp/bt/shells /usr/share/plasma/ && sudo cp -r /tmp/bt/color-schemes /tmp/bt/wallpapers /tmp/bt/icons /tmp/bt/konsole /usr/share/ && sudo rm -rf /usr/share/sounds/bismo && sudo cp -r /tmp/bt/sounds /usr/share/ && printf "[Desktop Entry]\nDefaultProfile=Bismo.profile\n" | sudo tee /etc/xdg/konsolerc >/dev/null && rm -r /tmp/bt; rm -f ~/.cache/icon-cache.kcache ~/.cache/plasma_theme_*.kcache ~/.cache/ksvg-elements*; rm -rf ~/.cache/plasmashell/qmlcache'
tar -C "$t/polices" -cf - $(cd "$t/polices"; ls BismoSans-*.ttf) OFL.txt | "$d/ssh.sh" 'sudo rm -rf /usr/share/fonts/bismo; sudo mkdir -p /usr/share/fonts/bismo; sudo tar --no-same-owner -xf - -C /usr/share/fonts/bismo; fc-cache -f; fc-list "Bismo Sans" style | sort'
"$d/ssh.sh" "sudo tee /usr/bin/bismo-theme >/dev/null; sudo chmod 755 /usr/bin/bismo-theme" < "$t/outils/bismo-theme"
# l'écran de verrouillage est lancé par KWin : lui seul prend notre paquet, le bureau garde celui de Plasma
"$d/ssh.sh" 'sudo mkdir -p /etc/systemd/user/plasma-kwin_wayland.service.d && printf "[Service]\nEnvironment=PLASMA_DEFAULT_SHELL=org.bismo.verrou\n" | sudo tee /etc/systemd/user/plasma-kwin_wayland.service.d/bismo.conf >/dev/null'
# photos de profil : les nôtres à la place de celles de KDE, qu'une mise à jour ne remettra pas ; Kubi par défaut pour un nouveau compte
tar -C "$t/paquet" -cf - avatars | "$d/ssh.sh" 'sudo rm -rf /usr/share/plasma/avatars; sudo tar --no-same-owner -xf - -C /usr/share/plasma; sudo cp "/usr/share/plasma/avatars/01 Kubi.png" /etc/skel/.face; sudo ln -sf .face /etc/skel/.face.icon; grep -q "plasma/avatars" /etc/pacman.conf || sudo sed -i "s#^\[options\]#[options]\nNoExtract = usr/share/plasma/avatars/*#" /etc/pacman.conf; grep -n avatars /etc/pacman.conf'
# vignettes, musique et notes de l'accueil (fabriquées par theme/accueil/ressources.sh)
tar -C "$t/paquet" -cf - bismo | "$d/ssh.sh" 'sudo tar --no-same-owner -xf - -C /usr/share'
# quels événements ont un son
tar -C "$t/reglages" -cf - $(cd "$t/reglages"; ls *.notifyrc kwinrulesrc kwinrc klaunchrc kcminputrc mimeapps.list) | "$d/ssh.sh" 'sudo tar --no-same-owner -xf - -C /etc/xdg'
# Fichiers : réglages de départ, barre d'outils courte, nombre d'éléments sous les dossiers
tar -C "$t/reglages" -cf - dolphin | "$d/ssh.sh" 'tar -xf - -C /tmp && cd /tmp/dolphin && sudo install -Dm644 dolphinrc /etc/xdg/dolphinrc && sudo install -Dm644 dolphinui.rc /usr/local/share/kxmlgui5/dolphin/dolphinui.rc && sudo install -Dm644 directory /etc/skel/.local/share/dolphin/view_properties/global/.directory && install -Dm644 directory ~/.local/share/dolphin/view_properties/global/.directory; rm -r /tmp/dolphin'
# animations des fenêtres et des menus
tar -C "$t/effets" -cf - bismo_fenetres bismo_menus | "$d/ssh.sh" 'sudo mkdir -p /usr/share/kwin/effects; sudo tar --no-same-owner -xf - -C /usr/share/kwin/effects'
# animations forcées ici seulement : sans carte graphique, KWin les coupe toutes
"$d/ssh.sh" 'printf "[Service]\nEnvironment=KWIN_EFFECTS_FORCE_ANIMATIONS=1\n" | sudo tee /etc/systemd/user/plasma-kwin_wayland.service.d/essai-animations.conf >/dev/null'
# écran de connexion
tar -C "$t/paquet" -cf - sddm | "$d/ssh.sh" 'sudo tar --no-same-owner -xf - -C /usr/share; printf "[Theme]\nCurrent=bismo\nFont=Bismo Sans\nCursorTheme=BismoCurseurSombre\n" | sudo tee /etc/sddm.conf.d/20-bismo-theme.conf >/dev/null'
