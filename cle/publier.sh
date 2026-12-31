#!/bin/bash
# Prépare une version à mettre en ligne, dans cle/serveur (rien n'est envoyé sur Internet).
# Usage : publier.sh cle                         crée la clé de signature (une seule fois)
#         publier.sh AAAA.N AAAA/MM/JJ "nouveauté" "nouveauté"…    après : fabriquer.sh paquet
# Prend le paquet Bismo fabriqué et Explore dans la machine d'essai, les signe, et pose la fiche de version en dernier.
set -e
d="$(cd "$(dirname "$0")" && pwd)"; s="$d/../vm/ssh.sh"; export GNUPGHOME="${BISMO_CLES:-$HOME/.local/share/bismo-signature}"
if [ "$1" = cle ]; then
  [ -d "$GNUPGHOME" ] && { echo "La clé existe déjà : $GNUPGHOME"; exit 1; }
  mkdir -m 700 -p "$GNUPGHOME"; gpg --batch --passphrase '' --quick-generate-key 'Bismo (mises à jour)' ed25519 sign never
  e=$(gpg --list-keys --with-colons | awk -F: '/^fpr/{print $10; exit}'); mkdir -p "$d/../theme/maj/cles"
  gpg --export "$e" > "$d/../theme/maj/cles/bismo.gpg"; echo "$e:4:" > "$d/../theme/maj/cles/bismo-trusted"
  echo "Clé créée. À sauvegarder ailleurs que sur ce PC, et à ne jamais publier : $GNUPGHOME"; exit
fi
v=$1; date=$2; shift 2 || { sed -n 2,5p "$0"; exit 1; }
[[ $v =~ ^[0-9]{4}\.[0-9]+$ && $date =~ ^[0-9]{4}/[0-9]{2}/[0-9]{2}$ ]] || { sed -n 2,5p "$0"; exit 1; }
o="$d/serveur"; mkdir -p "$o/versions"; [ -e "$o/versions/$v" ] && { echo "La version $v existe déjà"; exit 1; }
# l'archive de ce jour existe, et la barre a été compilée pour ce Plasma-là
curl -sfL "https://archive.archlinux.org/repos/$date/extra/os/x86_64/extra.db" -o /tmp/bismo-extra.$$ || { echo "Pas d'archive d'Arch pour le $date"; exit 1; }
for p in plasma-workspace qt6-base kwin kdecoration; do
  a=$(bsdtar -tf /tmp/bismo-extra.$$ | grep -E "^$p-[0-9][^/]*/$" | tr -d / | sed "s/^$p-//;s/-[^-]*$//"); i=$("$s" "pacman -Q $p" | cut -d' ' -f2 | sed 's/-[^-]*$//')
  [ "$a" = "$i" ] || { echo "$p : $a dans l'archive, $i dans la machine d'essai. Compile avec la même version."; rm /tmp/bismo-extra.$$; exit 1; }
done; rm /tmp/bismo-extra.$$
t="$o/versions/.$v"; rm -rf "$t"; mkdir "$t"; "$s" "tar -C ~/cle/depot -cf - \$(cd ~/cle/depot; ls bismo-$v-*.pkg.tar.zst explore-bin-*.pkg.tar.zst)" | tar -xf - -C "$t"
for f in "$t"/*.pkg.tar.zst; do gpg --batch --detach-sign "$f"; done
repo-add -q -s "$t/bismo.db.tar.gz" "$t"/*.pkg.tar.zst; rm -f "$t"/*.old*
for f in bismo.db bismo.files; do rm -f "$t/$f" "$t/$f.sig"; mv "$t/$f.tar.gz" "$t/$f"; mv "$t/$f.tar.gz.sig" "$t/$f.sig"; done # de vrais fichiers : tous les hébergeurs n'aiment pas les liens
mkdir "$t/arch"; for r in core extra; do curl -sfL "https://archive.archlinux.org/repos/$date/$r/os/x86_64/$r.db" -o "$t/arch/$r.db"; done # la liste d'Arch de ce jour-là : on ne dépend des archives que pour un paquet rare
mv "$t" "$o/versions/$v"
python3 - "$v" "$date" "$@" > "$o/.version.json" <<'P'
import json, sys
print(json.dumps({"version": sys.argv[1], "date": sys.argv[2], "nouveautes": sys.argv[3:]}, ensure_ascii=False))
P
gpg --batch --yes --detach-sign -o "$o/.version.json.sig" "$o/.version.json"; mv "$o/.version.json.sig" "$o/version.json.sig"; mv "$o/.version.json" "$o/version.json"
du -sh "$o/versions/$v"; cat "$o/version.json"
