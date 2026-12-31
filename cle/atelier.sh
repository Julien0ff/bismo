#!/bin/bash
# Fabrique le paquet et la clé USB dans un Arch neuf et jetable : c'est ce que lance GitHub à chaque version.
# À lancer en root dans un conteneur archlinux privilégié, le projet monté dans /projet. Résultat : /projet/cle/sortie
#   docker run --rm --privileged -v "$PWD:/projet" archlinux:base-devel /projet/cle/atelier.sh [niveau de compression]
# Pour ne pas tout retélécharger la fois d'après : ajouter -v bismo-paquets:/var/cache/pacman/pkg
# Ne jamais le lancer directement sur un PC : il aligne tout le système sur la date de version.json.
set -euo pipefail
[ -f /.dockerenv ] || [ -f /run/.containerenv ] || { echo "Seulement dans un conteneur jetable."; exit 1; }
p="$(cd "$(dirname "$0")/.." && pwd)"; t=/atelier; depot=$t/depot; mkdir -p $t $depot
v=$(sed -n 's/.*"version": *"\([0-9.]*\)".*/\1/p' "$p/cle/version.json"); date=$(sed -n 's/.*"date": *"\([0-9/]*\)".*/\1/p' "$p/cle/version.json")
[[ $v =~ ^[0-9]{4}\.[0-9]+$ && $date =~ ^[0-9]{4}/[0-9]{2}/[0-9]{2}$ ]] || { echo "version.json illisible"; exit 1; }
etape() { echo; echo "=== $*"; }
tenace() { local n; for n in 1 2 3 4 5; do "$@" && return; echo "Téléchargement raté, essai $n"; sleep 10; done; return 1; } # un trou de réseau ne doit pas tout refaire

etape "Arch du $date"
archive="CacheServer = https://geo.mirror.pkgbuild.com/\$repo/os/\$arch\nServer = https://archive.archlinux.org/repos/$date/\$repo/os/\$arch"
printf "$archive\n" > /etc/pacman.d/mirrorlist
tenace pacman -Syyuu --noconfirm --noprogressbar >/dev/null
tenace pacman -S --noconfirm --needed --noprogressbar base-devel archiso cmake extra-cmake-modules >/dev/null
useradd -m atelier 2>/dev/null || true

etape "Explore"
cp -r "$p/theme/paquets/explore" $t/explore; chown -R atelier $t/explore $depot
(cd $t/explore && sudo -u atelier env PKGDEST=$depot makepkg -f --nodeps --noprogressbar)

etape "Bismo $v"
mkdir $t/bismo; cp "$p"/cle/paquet/* $t/bismo/
tar -C "$p" --exclude='theme/*/b' --exclude=theme/sons --exclude=theme/apercus --exclude=theme/paquet/source --exclude=theme/polices/source -cf $t/bismo/bismo.tar theme
sed -i "s/^pkgver=.*/pkgver=$v/" $t/bismo/PKGBUILD; chown -R atelier $t/bismo
# tout ce dont le paquet dépend, sauf Explore qu'on vient de faire
besoins=$(. $t/bismo/PKGBUILD; printf '%s\n' "${depends[@]}" "${makedepends[@]}" | grep -v '^explore-bin$')
tenace pacman -S --noconfirm --needed --asdeps --noprogressbar $besoins >/dev/null
(cd $t/bismo && sudo -u atelier env LC_ALL=C.UTF-8 PKGDEST=$depot MAKEFLAGS=-j$(nproc) makepkg -f --nodeps --noprogressbar)
(cd $depot && repo-add -q bismo.db.tar.gz ./*.pkg.tar.zst)

etape "La clé"
cp -r "$p/cle/profil" $t/profil; mkdir -p $t/profil/airootfs/etc/bismo; cp "$p/cle/version.json" $t/profil/airootfs/etc/bismo/version.json
sed -i "s|file:///home/kubi/cle/depot|file://$depot|; s|^Include = /etc/pacman.d/mirrorlist|$archive|" $t/profil/pacman.conf
# tout télécharger d'abord, avec le droit de réessayer : mkarchiso, lui, abandonne au premier raté
mkdir -p $t/liste; tenace pacman --config $t/profil/pacman.conf --dbpath $t/liste -Syw --noconfirm --noprogressbar $(grep -v '^#' $t/profil/packages.x86_64) >/dev/null
BISMO_NIVEAU=${1:-15} mkarchiso -v -r -w $t/travail -o $t/iso $t/profil > $t/iso.log 2>&1 || { tail -40 $t/iso.log; exit 1; }
sortie="$p/cle/sortie"; mkdir -p "$sortie"; mv $t/iso/*.iso "$sortie/bismo-$v.iso"; cp $depot/bismo-"$v"-*.pkg.tar.zst $depot/explore-bin-*.pkg.tar.zst "$sortie/"
(cd "$sortie" && sha256sum "bismo-$v.iso" > "bismo-$v.iso.sha256")
[ -z "${PROPRIETAIRE:-}" ] || chown "$PROPRIETAIRE" "$sortie" "$sortie"/bismo-"$v"* "$sortie"/explore-bin-*
taille=$(stat -c %s "$sortie/bismo-$v.iso"); echo "bismo-$v.iso : $((taille / 1000000)) Mo"
[ "$taille" -lt 2147483648 ] || { echo "Trop gros : GitHub refuse les fichiers de 2 Gio et plus."; exit 1; }
