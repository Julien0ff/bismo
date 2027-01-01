#!/bin/bash
# Signe et met en ligne une version que GitHub vient de fabriquer. Les clés de signature ne quittent jamais ce PC.
# Usage : publier.sh cle                   crée la clé de signature (une seule fois)
#         publier.sh preparer "nouveauté"…  prend les paquets fabriqués par GitHub pour cette version, et les signe dans cle/serveur
#         publier.sh envoyer               ajoute les deux apps signées, met la version en ligne, puis l'annonce aux PC déjà installés
# La version et la date d'Arch viennent de version.json. Avant : pousser l'étiquette v<version> et attendre la fin du workflow « Version ».
set -euo pipefail
d="$(cd "$(dirname "$0")" && pwd)"; o="$d/serveur"; depot=Julien0ff/bismo; export GNUPGHOME="${BISMO_CLES:-$HOME/.local/share/bismo-signature}"
v=$(jq -r .version "$d/version.json"); date=$(jq -r .date "$d/version.json"); m="$o/maj-$v"
[[ $v =~ ^[0-9]{4}\.[0-9]+$ && $date =~ ^[0-9]{4}/[0-9]{2}/[0-9]{2}$ ]] || { echo "version.json illisible"; exit 1; }
case "${1:-}" in
  cle)
    [ -d "$GNUPGHOME" ] && { echo "La clé existe déjà : $GNUPGHOME"; exit 1; }
    mkdir -m 700 -p "$GNUPGHOME"; gpg --batch --passphrase '' --quick-generate-key 'Bismo (mises à jour)' ed25519 sign never
    e=$(gpg --list-keys --with-colons | awk -F: '/^fpr/{print $10; exit}'); mkdir -p "$d/../theme/maj/cles"
    gpg --export "$e" > "$d/../theme/maj/cles/bismo.gpg"; echo "$e:4:" > "$d/../theme/maj/cles/bismo-trusted"
    echo "Clé créée. À sauvegarder ailleurs que sur ce PC, et à ne jamais publier : $GNUPGHOME" ;;
  preparer)
    shift; [ $# -gt 0 ] || { echo "Il manque les nouveautés"; exit 1; }
    [ -e "$m" ] && { echo "La version $v est déjà préparée : $m"; exit 1; }
    t="$o/.maj-$v"; rm -rf "$t"; mkdir -p "$t" "$o/maj"
    fab=$(gh run list -R $depot -w Version -b "v$v" -s success -L 1 --json databaseId --jq '.[0].databaseId // empty'); [ -n "$fab" ] || { echo "GitHub n'a pas fini de fabriquer v$v"; exit 1; }
    gh run download "$fab" -R $depot -n paquets -D "$t"
    for f in "$t"/bismo-"$v"-*.pkg.tar.zst "$t"/explore-bin-*.pkg.tar.zst; do gpg --batch --detach-sign "$f"; done
    repo-add -q -s "$t/bismo.db.tar.gz" "$t"/*.pkg.tar.zst; rm -f "$t"/*.old*
    for f in bismo.db bismo.files; do rm -f "$t/$f" "$t/$f.sig"; mv "$t/$f.tar.gz" "$t/$f"; mv "$t/$f.tar.gz.sig" "$t/$f.sig"; done # de vrais fichiers : GitHub ne garde pas les liens
    for r in core extra; do curl -sfL "https://archive.archlinux.org/repos/$date/$r/os/x86_64/$r.db" -o "$t/$r.db"; done # la liste d'Arch de ce jour-là : on ne dépend des archives que pour un paquet rare
    jq -cn --arg v "$v" --arg d "$date" '{version: $v, date: $d, nouveautes: $ARGS.positional}' --args "$@" > "$o/maj/version.json"
    gpg --batch --yes --detach-sign -o "$o/maj/version.json.sig" "$o/maj/version.json"
    mv "$t" "$m"; ls -la "$m"; cat "$o/maj/version.json" ;;
  envoyer)
    app="$d/../telephone/sortie/bismo-connect-$v.apk"; complet="$d/../telephone/sortie/bismo-connect-complet-$v.apk" # complet : avec les notifications, posé par le câble depuis le PC
    for f in "$m/bismo.db.sig" "$app" "$complet"; do [ -f "$f" ] || { echo "Il manque $f"; exit 1; }; done
    [ "$(jq -r .version "$o/maj/version.json")" = "$v" ] || { echo "maj/version.json ne parle pas de $v"; exit 1; }
    gh release view "v$v" -R $depot --json assets --jq '.assets[].name' | grep -qx "bismo-$v.iso" || { echo "La clé n'est pas encore dans le brouillon v$v"; exit 1; }
    code=$(sed -n 's/.*versionCode = \([0-9]*\).*/\1/p' "$d/../telephone/app/build.gradle.kts")
    jq -cn --argjson c "$code" --arg s "$(sha256sum "$complet" | cut -d' ' -f1)" --arg f "v$v/${complet##*/}" '{code: $c, sha256: $s, fichier: $f}' > "$o/maj/app.json"
    gpg --batch --yes --detach-sign -o "$o/maj/app.json.sig" "$o/maj/app.json"
    gh release upload "v$v" -R $depot "$app" "$complet" --clobber
    gh release view "maj-$v" -R $depot >/dev/null 2>&1 || gh release create "maj-$v" -R $depot --prerelease --title "Mise à jour $v (pour les PC)" --notes "Les paquets que Bismo télécharge tout seul. Pour installer Bismo, prends plutôt la version [$v](https://github.com/$depot/releases/tag/v$v)."
    gh release upload "maj-$v" -R $depot "$m"/* --clobber
    gh release edit "v$v" -R $depot --draft=false --latest
    # en dernier : c'est ce qui annonce la version aux PC installés
    gh release view maj -R $depot >/dev/null 2>&1 || gh release create maj -R $depot --prerelease --title "Dernière mise à jour (pour les PC)" --notes "Ce que Bismo consulte pour savoir s'il est à jour."
    gh release upload maj -R $depot "$o/maj/app.json.sig" "$o/maj/app.json" "$o/maj/version.json.sig" "$o/maj/version.json" --clobber
    gh workflow run Site -R $depot # le bouton « Télécharger » du site passe à cette version
    echo "En ligne : https://github.com/$depot/releases/tag/v$v" ;;
  *) sed -n 2,6p "$0"; exit 1 ;;
esac
