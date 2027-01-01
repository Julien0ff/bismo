# Où se trouve quoi

| Dossier | Contenu |
| --- | --- |
| `theme/generer.js`, `curseurs.js`, `fonds.js`, `avatars.js` | Fabriquent icônes, curseurs, couleurs, thèmes et images dans `theme/paquet` |
| `theme/barre`, `theme/style`, `theme/fenetres` | Barre des tâches, style des apps, contrôles des fenêtres (C++, dérivés de Plasma) |
| `theme/modules`, `theme/effets` | Menu, horloge, panneau de contrôle ; animations de KWin |
| `theme/accueil` | L'accueil de la clé et l'installateur (`bismo-installer`, Python) |
| `theme/reglages-app` | L'app Réglages, dérivée de celle de KDE |
| `theme/maj` | Les mises à jour, côté PC |
| `theme/telephone` | La liaison avec le téléphone, côté PC : `bismo-lien` et la fenêtre « Téléphone » |
| `telephone` | L'app Android « Bismo Connect » (Kotlin, Compose) |
| `cle` | La fabrication : paquet, image de la clé, publication des mises à jour |
| `vm` | La machine d'essai et ses outils |

## Les mises à jour
Une version de Bismo est Arch **figé à une date** (`cle/version.json`), plus le paquet `bismo` et Explore, signés. Tout s'installe ensemble ou pas du tout, car la barre et le style sont compilés pour une version précise de Plasma. L'installation se fait avant l'ouverture du bureau, après une copie btrfs du système. Le menu de démarrage compte les essais : sans confirmation du nouveau système, il reprend la copie.

Les PC les trouvent dans les téléchargements GitHub du projet (`theme/maj/maj.conf`). GitHub fabrique les paquets, mais ils sont signés à la main avec `cle/publier.sh` : la clé de signature n'est jamais en ligne.

## La liaison avec le téléphone
Le transport est le protocole de KDE Connect, version 8. `bismo-lien` ajoute le code à scanner, la copie des photos et le nom du PC.
- Le code contient l'empreinte du certificat du PC et un secret à usage unique, valable 10 minutes.
- Le téléphone prouve qu'il a vu ce code (HMAC-SHA256). Sans cette preuve, la demande n'est pas acceptée automatiquement.
- Les deux certificats sont ensuite épinglés. Rien ne sort du réseau local.

## Fabriquer
```sh
docker run --rm --privileged -v "$PWD:/projet" archlinux:base-devel /projet/cle/atelier.sh   # paquet et image de la clé
cd telephone && ./gradlew :app:assembleSiteRelease                                                # app Android
```
Le conteneur demande `--privileged` parce que la fabrication de l'image monte des disques. Compter une dizaine de Go libres.
