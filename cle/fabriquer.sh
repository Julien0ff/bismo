#!/bin/bash
# Fabrique la clé USB de Bismo dans la machine d'essai (rien n'est installé sur ce PC). Version et date d'Arch : version.json. Usage : fabriquer.sh paquet [-R : sans recompiler] | iso [niveau de compression] | prendre
d="$(cd "$(dirname "$0")" && pwd)"; s="$d/../vm/ssh.sh"
v=$(sed -n 's/.*"version": *"\([0-9.]*\)".*/\1/p' "$d/version.json"); date=$(sed -n 's/.*"date": *"\([0-9/]*\)".*/\1/p' "$d/version.json"); [ -n "$v" ] && [ -n "$date" ] || { echo "version.json illisible"; exit 1; }
case "$1" in
  paquet) # le paquet bismo, et le dépôt local qui le contient avec Explore
    tar -C "$d/.." --exclude='theme/*/b' --exclude=theme/sons --exclude=theme/apercus --exclude=theme/paquet/source --exclude=theme/polices/source -cf - theme | "$s" 'mkdir -p ~/cle/paquet ~/cle/depot; cat > ~/cle/paquet/bismo.tar'
    tar -C "$d/paquet" -cf - . | "$s" 'tar -xf - -C ~/cle/paquet'
    "$s" "cd ~/cle/paquet; sed -i 's/^pkgver=.*/pkgver=$v/' PKGBUILD; o='-f $2'"'; rm -rf src/theme; [ -d src ] && tar -xf bismo.tar -C src; LC_ALL=C.UTF-8 MAKEFLAGS=-j4 makepkg $o --nodeps --noprogressbar > ~/cle/paquet.log 2>&1; r=$?; tail -4 ~/cle/paquet.log; [ $r = 0 ] || exit 1; rm -f ~/cle/depot/bismo-*.pkg.tar.zst; cp bismo-'$v'-*.pkg.tar.zst ~/cle/depot/; cd ~/cle/depot; rm -f bismo.db* bismo.files*; repo-add -q bismo.db.tar.gz *.pkg.tar.zst; ls -la' ;;
  iso)
    tar -C "$d" -cf - profil | "$s" 'rm -rf ~/cle/profil; tar -xf - -C ~/cle; mkdir -p ~/cle/profil/airootfs/etc/bismo; echo '"'{\"version\": \"$v\", \"date\": \"$date\"}'"' > ~/cle/profil/airootfs/etc/bismo/version.json; sed -i "s|^Include = /etc/pacman.d/mirrorlist|CacheServer = https://geo.mirror.pkgbuild.com/\$repo/os/\$arch\nServer = https://archive.archlinux.org/repos/'"$date"'/\$repo/os/\$arch|" ~/cle/profil/pacman.conf; sudo rm -rf /var/tmp/cle; sudo rm -rf ~/cle/sortie; sudo pacman -Scc --noconfirm >/dev/null 2>&1; cd ~/cle && sudo '"BISMO_NIVEAU=${2:-15}"' mkarchiso -v -r -w /var/tmp/cle -o ~/cle/sortie ~/cle/profil > ~/cle/iso.log 2>&1; r=$?; tail -5 ~/cle/iso.log; ls -la ~/cle/sortie; exit $r' ;;
  prendre) mkdir -p "$d/sortie"; "$s" 'cat ~/cle/sortie/*.iso' > "$d/sortie/bismo.iso" && ls -la "$d/sortie" ;;
  *) sed -n 2p "$0" ;;
esac
