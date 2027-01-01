# Où se trouve quoi

| Dossier | Contenu |
| --- | --- |
| `theme/generer.js`, `curseurs.js`, `fonds.js`, `avatars.js` | Fabriquent icônes, curseurs, couleurs, thèmes et images dans `theme/paquet` |
| `theme/barre`, `theme/style`, `theme/fenetres` | Barre des tâches, notifications, style des apps, contrôles des fenêtres (C++, dérivés de Plasma) |
| `theme/modules`, `theme/effets` | Menu, horloge, panneau de contrôle ; animations de KWin |
| `theme/accueil` | L'accueil de la clé et l'installateur (`bismo-installer`, Python) |
| `theme/reglages-app` | L'app Réglages, dérivée de celle de KDE |
| `theme/maj` | Les mises à jour, côté PC |
| `theme/telephone` | La liaison avec le téléphone, côté PC : `bismo-lien` et la fenêtre « Téléphone » |
| `theme/personnaliser` | La fenêtre « Personnaliser la barre » |
| `theme/stockage` | L'app Stockage : ménage, apps inutilisées, vérification des fichiers |
| `telephone` | L'app Android « Bismo Connect » (Kotlin, Compose) |
| `cle` | La fabrication : paquet, image de la clé, publication des mises à jour |
| `vm` | La machine d'essai et ses outils |

## Les mises à jour
Une version de Bismo est Arch **figé à une date** (`cle/version.json`), plus le paquet `bismo` et Explore, signés. Tout s'installe ensemble ou pas du tout, car la barre et le style sont compilés pour une version précise de Plasma. L'installation se fait avant l'ouverture du bureau, après une copie btrfs du système. Le menu de démarrage compte les essais : sans confirmation du nouveau système, il reprend la copie.

Les PC les trouvent dans les téléchargements GitHub du projet (`theme/maj/maj.conf`). GitHub fabrique les paquets, mais ils sont signés à la main avec `cle/publier.sh` : la clé de signature n'est jamais en ligne.

## La liaison avec le téléphone
Le transport est le protocole de KDE Connect, version 8. `bismo-lien` ajoute le code à scanner, la galerie du téléphone, l'envoi qui supprime l'original et le nom du PC.
- Pour demander quelque chose au téléphone, le PC lui envoie l'adresse `bismo://ordres` ; il vient alors chercher sa liste. Rien ne tourne en attendant.
- Un original n'est supprimé qu'après comparaison des empreintes SHA-256. S'il a changé entre-temps, il reste. Essais : `python3 theme/telephone/essais.py`.
- **Par câble** (`bismo-cable`, `cable.py`) : l'app du site ne lit pas les notifications, car Play Protect bloquerait son installation. La fenêtre Téléphone pose donc la version complète avec `adb`, active les notifications, puis envoie le lien de liaison. L'app vient des versions publiées et sa fiche (`app.json`) est signée comme les mises à jour. Le débogage USB est refermé si c'est la fenêtre qui l'a fait activer.
- Le code contient l'empreinte du certificat du PC et un secret à usage unique, valable 10 minutes.
- Le téléphone prouve qu'il a vu ce code (HMAC-SHA256). Sans cette preuve, la demande n'est pas acceptée automatiquement.
- Les deux certificats sont ensuite épinglés. Rien ne sort du réseau local.

## L'app Stockage
`menage.py` cherche, `bismo-stockage` agit, la fenêtre demande. Essais : `python3 theme/stockage/essais.py`.
- Un fichier choisi va à la corbeille, et seulement s'il n'a pas changé depuis l'affichage. D'un fichier en double, une copie reste toujours.
- La vérification utilise ClamAV, à la demande : aucune surveillance en continu. Elle occupe près d'un gigaoctet de mémoire : elle refuse de démarrer s'il en manque, et c'est elle que le système arrête en premier.
- Seules les apps Flatpak (celles de la boutique) se désinstallent depuis cette fenêtre.

## Fabriquer
```sh
docker run --rm --privileged -v "$PWD:/projet" archlinux:base-devel /projet/cle/atelier.sh   # paquet et image de la clé
cd telephone && ./gradlew :app:assembleSiteRelease                                                # app Android
```
Le conteneur demande `--privileged` parce que la fabrication de l'image monte des disques. Compter une dizaine de Go libres.
