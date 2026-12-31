#!/bin/bash
# Donne aux apps de KDE les noms simples de Bismo, sans toucher aux fichiers des paquets.
o=/usr/local/share/applications; mkdir -p $o
while IFS='|' read -r f fr en; do
  s=/usr/share/applications/$f.desktop; [ -f "$s" ] || continue
  # seul le bloc [Desktop Entry] change ; l'ancien nom reste trouvable dans la recherche
  awk -v fr="$fr" -v en="$en" '
    /^\[/ { d=($0=="[Desktop Entry]"); print; if (d) { print "Name=" en; print "Name[fr]=" fr }; next }
    d && /^Name(\[[^]]*\])?=/ { if ($0 ~ /^Name=/) vieux=substr($0,6); next }
    d && /^Keywords(\[fr\])?=/ { print $0 (/;$/ ? "" : ";") vieux ";"; next }
    { print }' "$s" > "$o/$f.desktop"
done <<'L'
org.kde.dolphin|Explorer|Explorer
org.kde.elisa|Musique|Music
org.kde.gwenview|Photos|Photos
org.kde.kwrite|Notes|Notes
org.kde.konsole|Terminal|Terminal
org.kde.discover|Boutique|Store
systemsettings|Réglages|Settings
org.kde.spectacle|Captures|Screenshots
org.kde.ark|Archives|Archives
L
# KDE Connect travaille derrière notre app Téléphone : ses lanceurs feraient doublon, et son nom apparaîtrait sur les transferts
for f in app daemon nonplasma sms; do s=/usr/share/applications/org.kde.kdeconnect.$f.desktop; [ -f "$s" ] || continue
  awk '/^\[/ { d=($0=="[Desktop Entry]"); print; if (d) print "NoDisplay=true\nName=Phone\nName[fr]=Téléphone\nIcon=bismo-telephone"; next } d && /^(NoDisplay|Name(\[[^]]*\])?|Icon)=/ { next } { print }' "$s" > "$o/${s##*/}"; done
