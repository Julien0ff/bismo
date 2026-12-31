import QtQuick
import QtQuick.Window
import "../accueil"

// « Mises à jour » : Kubi grandit couche après couche pendant que la nouvelle version arrive.
Window {
    id: ui
    width: 860; height: 540; minimumWidth: 720; minimumHeight: 480; visible: true
    title: t("titre"); color: nuit ? "#231f38" : "#ffffff"

    // ---- ce que Cristal et Bouton attendent
    readonly property real u: .75
    readonly property string police: "Bismo Sans"
    readonly property bool animations: true
    property bool pret: false
    property bool clavier: false
    readonly property bool nuit: Application.styleHints.colorScheme === Qt.Dark
    readonly property color encre: nuit ? "#f3f1fb" : "#17161f"
    readonly property color gris: nuit ? "#c3bedb" : "#5d5a70"
    readonly property color accent: nuit ? "#7b55f5" : "#5b32dd"
    Component.onCompleted: { lire(); Qt.callLater(() => pret = true) }

    // ---- l'état, écrit par bismo-maj
    property var e: ({ etat: "" })
    property string ici: ""
    property bool demande: false   // un clic attend sa réponse
    property bool sur: false       // « revenir en arrière » : deuxième écran, pour confirmer
    property string suite: ""
    readonly property string etat: demande && e.etat !== "telecharge" ? "cherche" : e.etat || "jamais"
    readonly property var liste: etat === "prete" || etat === "telecharge" || etat === "forfait" ? e.nouveautes || [] : []

    readonly property bool fr: !Qt.locale().name.startsWith("en")
    readonly property var textes: ({
        titre: ["Mises à jour", "Updates"],
        "a-jour": ["Bismo est à jour.", "Bismo is up to date."], jamais: ["Bismo est à jour.", "Bismo is up to date."],
        cherche: ["Je regarde s’il y a du nouveau…", "Checking for updates…"],
        telecharge: ["La version %1 arrive.", "Version %1 is on its way."], telechargeP: ["Tu peux continuer à te servir du PC, ou fermer cette fenêtre.", "Keep using your PC, or close this window."],
        prete: ["La version %1 est prête.", "Version %1 is ready."], preteP: ["Compte deux minutes. Si quelque chose ne va pas, je remets tout comme avant.", "It takes about two minutes. If anything goes wrong, I put everything back."],
        installation: ["Une installation est en cours.", "An update is installing."], essai: ["Je vérifie que tout marche…", "Making sure everything works…"], essaiP: ["Encore quelques secondes.", "Just a few seconds."],
        forfait: ["La version %1 est sortie.", "Version %1 is out."], forfaitP: ["Ta connexion a l’air limitée, alors je n’ai rien téléchargé.", "Your connection looks metered, so I haven’t downloaded anything."],
        annulee: ["Je suis revenu en arrière.", "I went back."], annuleeP: ["La version %1 ne démarrait pas bien sur ce PC. Tes fichiers n’ont pas bougé. J’attends la suivante.", "Version %1 didn’t start properly on this PC. Your files are untouched. I’ll wait for the next one."],
        voulu: ["La version d’avant est remise.", "The previous version is back."], vouluP: ["Tes fichiers n’ont pas bougé. Je ne te reproposerai pas la version %1.", "Your files are untouched. I won’t offer version %1 again."],
        erreur: ["Je n’ai pas pu tout récupérer.", "I couldn’t get everything."],
        "e-reseau": ["Vérifie ta connexion, puis réessaie.", "Check your connection, then try again."], "e-telechargement": ["Le téléchargement s’est arrêté. Réessaie : ce qui est déjà là sera gardé.", "The download stopped. Try again: what’s already here is kept."],
        "e-place": ["Il manque de la place sur le disque. Vide la corbeille ou retire une app, puis réessaie.", "There isn’t enough disk space. Empty the trash or remove an app, then try again."],
        "e-signature": ["Ce fichier ne vient pas de nous : je l’ai refusé. Rien n’a changé sur ton PC.", "This file isn’t from us, so I refused it. Nothing changed on your PC."],
        "e-conflit": ["Une app que tu as ajoutée bloque la mise à jour. Retire-la, puis réessaie.", "An app you added is blocking the update. Remove it, then try again."],
        batterie: ["Branche ton PC d’abord : la batterie est trop faible.", "Plug in your PC first: the battery is too low."],
        "sans-serveur": ["Bismo est à jour.", "Bismo is up to date."], "sans-serveurP": ["Les mises à jour ne sont pas encore ouvertes pour cette version d’essai.", "Updates aren’t open yet for this preview."],
        version: ["Version %1", "Version %1"], verifie: ["Vérifié %1.", "Checked %1."], aujourdhui: ["aujourd’hui à %1", "today at %1"], le: ["le %1", "on %1"],
        chercher: ["Chercher maintenant", "Check now"], reessayer: ["Réessayer", "Try again"], quandmeme: ["Télécharger quand même", "Download anyway"],
        redemarrer: ["Redémarrer et installer", "Restart and install"], eteindre: ["Installer et éteindre", "Install and shut down"],
        revenir: ["Revenir à la version d’avant", "Go back to the previous version"], surT: ["Revenir à la version d’avant ?", "Go back to the previous version?"],
        surP: ["Tes fichiers restent. Les apps et les réglages du système ajoutés depuis la mise à jour seront perdus.", "Your files stay. Apps and system settings added since the update will be lost."], surOui: ["Redémarrer et revenir", "Restart and go back"], non: ["Garder cette version", "Keep this version"] })
    function t(k, x) { return (textes[k] || ["", ""])[fr ? 0 : 1].replace("%1", x ?? "") }
    function quand(s) { const d = new Date(s * 1000), h = d.toLocaleTimeString(Qt.locale(), Locale.ShortFormat); return d.toDateString() === new Date().toDateString() ? t("aujourdhui", h) : t("le", d.toLocaleDateString(Qt.locale(), "d MMMM")) }

    function lire() { moteur.lancer("etat", ["cat", "/var/lib/bismo/maj/etat.json"]); if (!ici) moteur.lancer("version", ["cat", "/etc/bismo/version.json"]) }
    function agir(unite, ensuite) { suite = ensuite || ""; moteur.lancer("agir", ["systemctl", "start", "bismo-maj-" + unite + ".service"]) }
    function chercher() { demande = true; agir("manuel") }
    Connections {
        target: moteur
        function onLigne(nom, texte) { try { const j = JSON.parse(texte); if (nom === "etat") ui.e = j; else if (nom === "version") ui.ici = j.version } catch (x) {} }
        // Plasma ferme les apps une par une et laisse enregistrer ; si on annule, l'installation attendra le prochain redémarrage
        function onFini(nom, code) { if (nom !== "agir") return; ui.demande = false; ui.lire(); if (code === 0 && ui.suite) moteur.lancer("session", ["busctl", "--user", "call", "org.kde.Shutdown", "/Shutdown", "org.kde.Shutdown", "logoutAndReboot"]); ui.suite = "" }
    }
    Timer { interval: 1000; repeat: true; running: true; onTriggered: ui.lire() }

    // ---- Kubi : ses couches sont la barre de progression
    Cristal {
        width: 400; height: parent.height; y: parent.height * .055
        leve: false
        couches: ui.etat === "telecharge" ? 1 + Math.floor((ui.e.progres || 0) * 6 / 100) : 7
        humeur: ui.sur || ui.etat === "erreur" ? "souci" : ui.etat === "prete" ? "content" : ui.etat === "cherche" ? "regarde" : "calme"
    }
    Column {
        anchors { left: parent.left; leftMargin: 420; right: parent.right; rightMargin: 48; verticalCenter: parent.verticalCenter }
        spacing: 0
        Text {
            width: parent.width; wrapMode: Text.WordWrap; color: ui.encre; font { family: ui.police; pixelSize: 32; weight: Font.Bold } lineHeight: 1.08
            text: ui.sur ? ui.t("surT") : ui.etat === "annulee" && ui.e.voulu ? ui.t("voulu") : ui.t(ui.etat, ui.e.version)
            Accessible.role: Accessible.Heading; Accessible.name: text
        }
        Item { width: 1; height: 12 }
        Text {
            width: parent.width; wrapMode: Text.WordWrap; color: ui.gris; font { family: ui.police; pixelSize: 16 } lineHeight: 1.3; visible: text
            text: ui.sur ? ui.t("surP") : ui.etat === "erreur" ? ui.t("e-" + ui.e.raison) : ui.etat === "prete" && ui.e.raison === "batterie" ? ui.t("batterie") : ui.etat === "annulee" ? ui.t(ui.e.voulu ? "vouluP" : "annuleeP", ui.e.refusee)
                : ui.etat === "a-jour" || ui.etat === "jamais" ? (ui.ici ? ui.t("version", ui.ici) + ". " : "") + (ui.e.verifie ? ui.t("verifie", ui.quand(ui.e.verifie)) : "") : ui.t(ui.etat + "P")
        }
        Column {
            width: parent.width; topPadding: 22; spacing: 9; visible: ui.liste.length && !ui.sur
            Repeater {
                model: ui.liste
                Row {
                    required property string modelData
                    required property int index
                    width: parent.width; spacing: 12
                    Rectangle { width: 9; height: 9; radius: 2; rotation: 14; y: 7; antialiasing: true; color: ["#f0459f", "#ffac49", "#2fcfa3", "#369df5", "#8653f0"][index % 5] }
                    Text { width: parent.width - 21; wrapMode: Text.WordWrap; text: modelData; textFormat: Text.PlainText; color: ui.encre; font { family: ui.police; pixelSize: 16 } lineHeight: 1.25 }
                }
            }
        }
        Flow {
            width: parent.width; topPadding: 28; spacing: 8
            Keys.onPressed: ev => { ui.clavier = true; ev.accepted = false }
            Bouton { plein: true; visible: ui.sur; texte: ui.t("surOui"); onClic: ui.agir("revenir", "oui") }
            Bouton { visible: ui.sur; texte: ui.t("non"); onClic: ui.sur = false }
            Bouton { plein: true; visible: !ui.sur && ui.etat === "prete"; texte: ui.t("redemarrer"); onClic: ui.agir("preparer@redemarrer", "oui") }
            Bouton { visible: !ui.sur && ui.etat === "prete"; texte: ui.t("eteindre"); onClic: ui.agir("preparer@eteindre", "oui") }
            Bouton { plein: true; visible: !ui.sur && ["a-jour", "jamais", "erreur", "forfait", "annulee"].includes(ui.etat); texte: ui.t(ui.etat === "erreur" ? "reessayer" : ui.etat === "forfait" ? "quandmeme" : "chercher"); onClic: ui.chercher() }
            Bouton { visible: !ui.sur && ui.etat === "a-jour" && !!ui.e.avant; texte: ui.t("revenir"); onClic: ui.sur = true }
        }
    }
    Shortcut { sequences: ["Tab", "Shift+Tab"]; enabled: !ui.clavier; onActivated: ui.clavier = true }
    Shortcut { sequences: ["Ctrl+W", "Ctrl+Q"]; onActivated: Qt.quit() }
}
