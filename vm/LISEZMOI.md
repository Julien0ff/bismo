# Machine d'essai de Bismo
Arch + Plasma dans un conteneur Docker, joignable seulement depuis ce PC. 3 Go de mémoire, 4 cœurs.

- Démarrer : `./demarrer.sh`
- Voir l'écran : `vncviewer 127.0.0.1:5901` (paquet `tigervnc`)
- Terminal : `./ssh.sh` (utilisateur `kubi`, mot de passe `bismo`)
- Copier le thème après `node ../theme/generer.js` : `./copier-theme.sh`, puis `./relancer-bureau.sh neuf` (efface les réglages du bureau d'essai)
- Recompiler une partie : `./compiler.sh fenetres`, `barre`, `style`, `accueil` ou `reglages-app` (l'app Réglages, posée dans /usr/local, celle de KDE reste intacte)
- Remettre Kubi au démarrage après un changement dans `theme/amorcage` : `./installer-amorcage.sh`
- Changer le thème depuis ici : `./lancer.sh bismo-theme sombre` (ou `clair`, `auto`). Par `ssh.sh` seul, la commande plante, faute de session graphique
- Changer le nom des apps : `./ssh.sh 'sudo bash -s' < ../theme/outils/noms-des-apps.sh`, puis `./lancer.sh kbuildsycoca6 --noincremental` pour que le menu suive
- Recharger les animations de fenêtres et de menus : `./recharger-effets.sh`
- Éteindre : `./arreter.sh`

## Filmer les animations
KWin coupe les animations sans vraie carte graphique : `copier-theme.sh` les force, dans cette machine seulement. Pour filmer, les ralentir 8 fois (`kwriteconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor --notify 8` dans la machine, puis `./recharger-effets.sh`), lancer `./filmer.js sortie.mp4 8 -- clic X Y pause MS …`, qui remet la bonne vitesse au montage, puis remettre 1.

## Vérifier les sons
`node theme/sons/synthese.js && node theme/sons/monter.js && node theme/sons/paquet.js`, puis `vm/copier-theme.sh`. Pour savoir ce qui sort vraiment, enregistrer dans la machine avec `parecord -d @DEFAULT_SINK@.monitor --file-format=wav x.wav`, puis `node theme/sons/reconnaitre.js x.wav` donne le nom et l'heure de chaque son. Après 5 minutes la machine se verrouille seule.

## Simuler un portable
`sudo modprobe mac80211_hwsim radios=3` (Wi-Fi, avec `hostapd` sur wlan1 et wlan2 après `nmcli device set wlan1 managed no`), `sudo modprobe test_power` (batterie, réglable dans `/sys/module/test_power/parameters`), `sudo modprobe snd-dummy` (carte son). Tout disparaît au redémarrage. Modes de batterie : `POWER_PROFILE_DAEMON_FAKE_DRIVER=1` pour power-profiles-daemon. Pas de Bluetooth simulé.

## Paquet d'Explore
Dans la machine : `makepkg -f` dans une copie de `theme/paquets/explore`, puis `sudo pacman -U`. À chaque version : changer `pkgver` et l'empreinte du .deb.

## La clé USB
Tout se fabrique dans la machine d'essai, rien n'est installé sur ce PC.
- `../cle/fabriquer.sh paquet` : le paquet `bismo` (`-R` pour ne pas recompiler si seuls le thème ou les scripts ont changé)
- `../cle/fabriquer.sh iso` : l'image (`iso 3` compresse peu, pour les essais), puis `prendre` la range dans `cle/sortie/bismo.iso`
- `./arreter.sh`, puis `./essai-cle.sh cle neuf` : un PC vierge démarre sur la clé. `disque` : le même, sans la clé. `stop` : l'éteindre. Les deux machines ensemble prennent trop de mémoire.
- À côté de Windows : `./faux-windows.sh` une fois (machine d'essai allumée), puis `BISMO_PC=windows ./essai-cle.sh cle neuf`
- Le piloter : `BISMO_DISQUE=disque-cle ./piloter.js photo x.png`. L'écran : `vncviewer 127.0.0.1:5902`
- L'accueil sans rien modifier : `bismo-accueil --demo`

## Les mises à jour
- `../cle/version.json` : version et date d'Arch de ce qu'on fabrique. Vérifier que la date existe sur archive.archlinux.org (certains jours manquent)
- Tout fabriquer dans un conteneur jetable, comme GitHub : la commande est en tête de `../cle/atelier.sh`
- Sortir une version : changer `version.json` et la version de l'app, écrire `../docs/versions/<version>.md`, pousser l'étiquette `v<version>`, attendre le workflow « Version ». Fabriquer l'app signée (`:app:assembleSiteRelease`) et la copier dans `../telephone/sortie/bismo-connect-<version>.apk`. Puis `../cle/publier.sh preparer "Nouveauté"…`, essayer la clé du brouillon, et `../cle/publier.sh envoyer`
- `../cle/serveur` a la même forme que les téléchargements de GitHub : `maj/` annonce la dernière version, `maj-<version>/` contient ses paquets
- Essayer : `essai-maj/serveur.py <adresse du pont docker>`, puis dans le terminal du PC simulé `curl <adresse>:8088/s/p | sudo sh` (adresse à ajuster dans `essai-maj/pose/p`). `essai-maj/dis.sh "commande"` lance alors une commande en root dans ce PC, `dis.sh "$(cat essai-maj/bilan.txt)"` fait le point
- Ne jamais mettre cette « oreille » ailleurs que dans un PC simulé

## Le téléphone
L'app est dans `../telephone` (Android, « Bismo Connect »), le côté PC dans `../theme/telephone` : `bismo-lien` (le service, posé sur KDE Connect) et la fenêtre « Téléphone ». Rien ne passe par Internet.
- Poser le côté PC dans la machine d'essai : `./copier-telephone.sh`. La fenêtre en photo : `./voir-telephone.sh x.png`
- Fabriquer l'app : `cd ../telephone && JAVA_HOME=~/.gradle/jdks/eclipse_adoptium-21-amd64-linux.2 ./gradlew :app:assembleSiteDebug`, puis `./essai-telephone.sh adb install -r …/app-site-debug.apk`. `site` est l'app de bismo.thefoxy.me, sans les notifications (Play Protect la bloquerait) ; `play` est celle du Play Store, avec tout. `./gradlew --stop` rend la mémoire
- Téléphone simulé : `./essai-telephone.sh allumer` (reste au premier plan), `ponts` (relie les deux machines simulées), `lier` (sans caméra), `viser` (met un vrai code, pris de travers, devant la caméra ; puis toucher « Scanner le code »), `photo x.png`, `adb …`
- `lier` et `viser` ont besoin du lien en clair, donné seulement si le service tourne avec `BISMO_ESSAI=1` (`~/.config/systemd/user/bismo-lien.service.d/essai.conf` dans la machine d'essai). Ne jamais livrer ce réglage
- Un code sert une seule fois et vit 10 minutes
- L'app doit finir le chiffrement en une seconde, sinon KDE Connect raccroche : tout est préparé avant la connexion, et elle réessaie trois fois
