# La fiche du Play Store

Tout ce qu’il faut copier dans la Play Console, dans l’ordre où elle le demande. Les réponses à Google sont en anglais, prêtes à coller.

- `textes/` : nom, description courte, description longue, nouveautés, et description de chaque image
- `images/` : icône, bannière et écrans, refaits par `node telephone/play/fabriquer.js`
- L’app : `./gradlew :app:bundlePlayRelease`, puis `app/build/outputs/bundle/playRelease/app-play-release.aab`

## 1. Créer l’app
Nom : Bismo Connect. Langue par défaut : français (France). Application, pas jeu. Gratuite.

**Signature, avant d’envoyer le premier fichier.** Dans la signature d’app, choisir d’utiliser la clé qui existe déjà. L’app du site et celle du Play Store auront alors la même signature, et on pourra passer de l’une à l’autre sans désinstaller. Si Google crée sa propre clé, ce ne sera plus possible. La clé et son mot de passe ne vont jamais dans ce dépôt.

## 2. Fiche
Catégorie : Outils. Site : `https://bismo.thefoxy.me`. L’e-mail de contact est obligatoire et visible par tous.

## 3. Contenu de l’application

| Question | Réponse |
|---|---|
| Règles de confidentialité | `https://bismo.thefoxy.me/confidentialite.html#bismo-connect` |
| Publicités | Non |
| Public visé | 13 ans et plus |
| Actualités, santé, finance, administration | Non |
| Classification | Utilitaire ; pas de violence, d’achat, de jeu d’argent ni de discussion entre utilisateurs |

### Accès à l’app
Une partie demande un PC. Coller :

> No account or password is needed. The app connects to a PC running Bismo, a free Linux system (https://bismo.thefoxy.me), on the same local network. To pair: open the Phone app on the PC, tap "Scan the code" in Bismo Connect, and scan the QR code. Without such a PC, only the pairing screen is available. This video shows pairing, browsing the gallery from the PC, downloading photos and notifications on the PC: [VIDEO LINK]

### Sécurité des données
- Collecte ou partage de données : **Non**.

Pourquoi : Google ne compte pas comme « collectées » les données chiffrées de bout en bout que seuls l’envoyeur et le destinataire peuvent lire. Ici, les deux bouts sont le téléphone et le PC de la même personne, et il n’y a pas de serveur. C’est notre lecture de [la règle](https://support.google.com/googleplay/android-developer/answer/10787469). Si Google n’est pas d’accord, déclarer photos, messages, fichiers et autres contenus : collectés, facultatifs, pour le fonctionnement de l’app, chiffrés en transit, non partagés.

### Accès aux photos (READ_MEDIA_IMAGES)
> Core feature: Bismo Connect lets the user browse their phone's photo gallery on their own PC and download the photos they choose there. When the user opens the Phone app on the PC, the phone sends the list of photos and their thumbnails, including while the app is closed on the phone. A full photo is sent only when the user selects it. The photo picker cannot do this: it opens on the phone, needs the user to pick every photo by hand there, and cannot show the gallery on another device. Everything goes directly to the user's own paired PC over the local network, encrypted, and never to a server. Access is off until the user allows it. Users who prefer not to grant it can use the photo picker through "Just pick a few photos to send". ACCESS_MEDIA_LOCATION is used only so that the photos the user sends keep their original details.

### Service au premier plan (connectedDevice)
Cas : transfert continu de données vers un appareil externe.

> The service keeps the encrypted local connection to the user's own paired PC. It carries the gallery, the photos the user picks, files, notifications, replies and the shared clipboard. It starts after the user scans the QR code on their PC, starts again when the phone restarts, and shows an ongoing notification. If it is interrupted or deferred, the PC loses the phone: transfers stop midway, messages no longer arrive and replies are not sent. The user stops it with "Forget this PC". Video: [VIDEO LINK]

### Lecture des notifications
Je n’ai pas trouvé de formulaire pour elle. Si un relecteur pose la question :

> Notification access is optional and off by default. The app explains it before opening Android's settings. Notifications are shown on the user's own paired PC, where they can reply. They are sent directly over the local network, encrypted, and never to a server. The user can mute any app.

## 4. Test fermé
Un compte personnel récent doit réunir 12 testeurs inscrits pendant 14 jours d’affilée, puis demander l’accès à la production.

## Si Google refuse l’accès aux photos
Voir toute la galerie depuis le PC est le point le plus fragile : les règles ne citent ni n’excluent ce cas. En cas de refus, la version du Play Store garde « Choisir seulement quelques photos à envoyer » et perd la galerie sur le PC.
