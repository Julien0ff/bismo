#!/bin/bash
# Vérifie que tous les scripts suivis par git se lisent sans erreur. N'en exécute aucun.
r=0
while IFS= read -r f; do
  [ -f "$f" ] || continue # lien vers un fichier du futur système
  case "$(head -c 64 "$f" | tr -d '\0' | head -1)" in
    '#!'*python3*) python3 -c 'import ast,sys; ast.parse(open(sys.argv[1]).read())' "$f" || { echo "erreur : $f"; r=1; } ;;
    '#!'*bash | '#!/bin/sh') bash -n "$f" || { echo "erreur : $f"; r=1; } ;;
  esac
done < <(git ls-files)
# seulement nos outils : ceux de Plasma et de KWin ont leur propre moteur, que Node ne sait pas lire
while IFS= read -r f; do node --check "$f" || { echo "erreur : $f"; r=1; }; done < <(git ls-files ':(glob)theme/*.js' ':(glob)theme/sons/*.js' ':(glob)vm/*.js')
exit $r
