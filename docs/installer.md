# Installer Bismo

## 1. Vérifier le PC
- Processeur 64 bits (Intel ou AMD) et démarrage **UEFI**.
- **Secure Boot désactivé.** Dans Windows : Paramètres, Système, Récupération, Démarrage avancé, puis « Changer les paramètres du microprogramme UEFI ». L'option est souvent dans « Boot » ou « Security ».
- Si Windows chiffre le disque (BitLocker), note la clé de récupération **avant** de toucher à Secure Boot : Windows peut la demander au démarrage suivant.
- Sauvegarde tes fichiers importants ailleurs que sur ce PC.

## 2. Préparer la clé USB
Tout ce que contient la clé sera effacé.
1. Télécharge `bismo-….iso` et `bismo-….iso.sha256` depuis la page des versions.
2. Vérifie le fichier. Windows : `certutil -hashfile bismo-2027.2.iso SHA256`. Linux : `sha256sum -c bismo-2027.2.iso.sha256`.
3. Écris l'image avec [balenaEtcher](https://etcher.balena.io), [Rufus](https://rufus.ie) (choisis « Image DD » s'il le demande) ou GNOME Disques.

## 3. Démarrer dessus
Redémarre et ouvre le menu de démarrage : F12, F11, F9, F8 ou Échap selon la marque. Choisis la clé. Kubi te pose sept questions.

« Nulle part, j'essaie d'abord » lance le bureau depuis la clé : rien n'est écrit sur le PC, et rien n'est gardé à l'extinction.

## 4. Relier le téléphone
Installe `bismo-connect-….apk` sur le téléphone, ouvre « Téléphone » sur le PC et scanne le code. Les deux doivent être sur le même Wi-Fi.

## Si ça coince
| Ce que tu vois | Ce qu'il faut faire |
| --- | --- |
| La clé n'apparaît pas, ou « Secure Boot violation » | Désactive Secure Boot, et vérifie que le PC démarre en UEFI |
| Une mise à jour s'est mal passée | Rien : après deux essais ratés, le PC revient seul à la version d'avant. Tu peux aussi revenir depuis l'app « Mises à jour » |
| Le téléphone ne trouve pas le PC | Vérifie qu'ils sont sur le même Wi-Fi. Les réseaux « invité » empêchent souvent les appareils de se voir |
| Autre chose | Ouvre un ticket dans l'onglet « Issues », avec le modèle du PC et une photo de l'écran |
