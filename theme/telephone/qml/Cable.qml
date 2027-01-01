import QtQuick
import "../accueil"

// L'installation par câble : une seule chose à faire par écran, et la suite vient toute seule dès que c'est fait.
Item {
    id: c
    signal retour
    property string phase: "intro"      // intro, guide, pose, fini, echec
    property var cab: ({ etape: "brancher", marque: "autre" })
    property string etape: "brancher"   // celle qu'on montre : « debogage » attend un peu, car adb voit le téléphone après l'USB
    property string marque: "autre"
    property bool couper: false         // la personne vient d'activer le débogage pour nous : on le refermera
    property bool tarde: false
    property string fait: ""
    property string rate: ""
    property bool lancee: false
    property bool premier: false        // rien n'était relié au départ
    property var bilan: ({})
    property int tableau: 0
    readonly property bool relie: !!ui.tel && ui.tel.la
    readonly property string ecran: phase === "guide" ? etape : phase === "fini" && bilan.lier && !relie ? "relier" : phase

    readonly property var textes: ({
        intro: ["Tes notifications ici.", "Your notifications here."],
        introP: ["Prends un câble USB. Je te montre chaque étape, et je m’occupe du reste.", "Grab a USB cable. I’ll show you each step and take care of the rest."],
        introQ: ["Bismo Connect lira les notifications du téléphone pour les afficher ici. Elles passent par ton Wi-Fi, chiffrées, et ne vont nulle part ailleurs.", "Bismo Connect will read your phone’s notifications to show them here. They travel over your Wi-Fi, encrypted, and go nowhere else."],
        go: ["C’est parti", "Let’s go"], plusTard: ["Plus tard", "Later"], retour: ["Annuler", "Cancel"], etapeN: ["Étape %1 sur 3", "Step %1 of 3"],
        brancher: ["Branche ton téléphone.", "Plug in your phone."], brancherP: ["Avec le câble USB, sur ce PC. Je passe à la suite dès que je le vois.", "With the USB cable, to this PC. I’ll move on as soon as I see it."],
        brancherQ: ["Rien ne se passe ? Certains câbles ne font que charger. Essaies-en un autre, ou une autre prise.", "Nothing happening? Some cables only charge. Try another one, or another port."],
        debogage: ["Active le débogage USB.", "Turn on USB debugging."], debogageQ: ["C’est un réglage un peu caché qui laisse le PC installer l’app. Je le referme à la fin.", "It’s a slightly hidden setting that lets the PC install the app. I’ll turn it back off at the end."],
        autoriser: ["Touche « Autoriser ».", "Tap “Allow”."], autoriserP: ["Le téléphone demande s’il peut faire confiance à ce PC.", "Your phone is asking whether to trust this PC."], autoriserQ: ["Tu ne vois rien ? Déverrouille l’écran, ou débranche et rebranche le câble.", "Don’t see it? Unlock the screen, or unplug the cable and plug it back in."],
        pose: ["Je m’en occupe.", "I’ve got it from here."], prendre: ["Je télécharge Bismo Connect.", "Downloading Bismo Connect."], installer: ["J’installe Bismo Connect. Si le téléphone pose une question, accepte.", "Installing Bismo Connect. If your phone asks, accept."], permettre: ["J’active les notifications.", "Turning on notifications."], poseQ: ["Laisse le câble branché.", "Keep the cable plugged in."],
        relier: ["Touche « Relier ».", "Tap “Connect”."], relierP: ["Bismo Connect vient de s’ouvrir sur le téléphone. C’est le dernier geste.", "Bismo Connect just opened on your phone. This is the last step."], relierQ: ["Le téléphone doit être sur le même Wi-Fi que le PC. Tu peux débrancher le câble.", "Your phone needs to be on the same Wi-Fi as the PC. You can unplug the cable."],
        fini: ["C’est fait !", "All done!"], finiP: ["Tes notifications s’affichent maintenant sur ce PC. Tu peux débrancher.", "Your notifications now show up on this PC. You can unplug."], finiR: ["Il reste une chose : dans Bismo Connect, ouvre la couche Notifications et autorise-les.", "One thing left: in Bismo Connect, open the Notifications layer and allow them."],
        ferme: ["J’ai refermé le débogage USB.", "I turned USB debugging back off."], ouvert: ["Pense à couper le débogage USB dans les réglages du téléphone.", "Remember to turn off USB debugging in your phone’s settings."], terminer: ["Terminer", "Done"],
        echec: ["Ça n’a pas marché.", "That didn’t work."], reessayer: ["Réessayer", "Try again"],
        reseau: ["Je n’arrive pas à télécharger l’app. Vérifie Internet sur ce PC.", "I can’t download the app. Check this PC’s Internet connection."],
        signature: ["L’app téléchargée n’est pas signée par Bismo. Je ne l’ai pas installée.", "The downloaded app isn’t signed by Bismo, so I didn’t install it."],
        autre: ["Une autre version de Bismo Connect est déjà là. Désinstalle-la du téléphone, puis réessaie.", "A different build of Bismo Connect is already there. Uninstall it from your phone, then try again."],
        interdit: ["Le téléphone a refusé. S’il pose une question, accepte-la. Sur un Xiaomi, active aussi « Installer via USB » dans les options pour les développeurs.", "Your phone said no. If it asks, accept. On a Xiaomi, also turn on “Install via USB” in Developer options."],
        protege: ["La protection d’Android a bloqué l’installation. L’app du site marche quand même, sans les notifications.", "Android’s protection blocked the install. The app from the website still works, without notifications."],
        place: ["Il n’y a plus assez de place sur le téléphone.", "There isn’t enough space on your phone."], vieux: ["Il faut Android 10 ou plus récent.", "Android 10 or newer is required."],
        recent: ["Une version plus récente est déjà installée, sans les notifications. Désinstalle-la, puis réessaie.", "A newer version without notifications is already installed. Uninstall it, then try again."],
        debranche: ["Le câble s’est débranché en route.", "The cable came unplugged."], inconnu: ["Débranche et rebranche le câble, puis réessaie.", "Unplug the cable, plug it back in, then try again."],
        iphone: ["C’est un iPhone.", "That’s an iPhone."], iphoneP: ["Bismo Connect n’existe que sur Android pour l’instant.", "Bismo Connect is only on Android for now."],
        droits: ["Ce PC n’a pas le droit de lui parler.", "This PC isn’t allowed to talk to it."], droitsP: ["Débranche le téléphone et rebranche-le. Si ça continue, redémarre le PC.", "Unplug your phone and plug it back in. If it keeps happening, restart the PC."],
        ouvre: ["Ouvre", "Open"], nReg: ["Réglages", "Settings"], fois: ["%1 fois", "%1 times"] })
    function t(k, x) { return (textes[k] || ["", ""])[ui.fr ? 0 : 1].replace("%1", x ?? "") }
    // où se trouve le réglage, selon la marque : [ligne à toucher sept fois, chemin pour y aller, chemin des options]
    readonly property var chemins: ({
        samsung: [["Numéro de version", "Paramètres › À propos du téléphone › Informations sur le logiciel", "Paramètres › Options de développement, tout en bas"], ["Build number", "Settings › About phone › Software information", "Settings › Developer options, at the very bottom"]],
        xiaomi: [["Version de l’OS", "Paramètres › À propos du téléphone", "Paramètres › Paramètres supplémentaires › Options pour les développeurs"], ["OS version", "Settings › About phone", "Settings › Additional settings › Developer options"]],
        oppo: [["Numéro de version", "Paramètres › À propos de l’appareil › Version", "Paramètres › Système et mises à jour › Options pour les développeurs"], ["Build number", "Settings › About device › Version", "Settings › System & updates › Developer options"]],
        autre: [["Numéro de build", "Paramètres › À propos du téléphone, tout en bas", "Paramètres › Système › Options pour les développeurs"], ["Build number", "Settings › About phone, at the very bottom", "Settings › System › Developer options"]] })
    readonly property var ou: (chemins[marque] || chemins.autre)[ui.fr ? 0 : 1]

    Component.onCompleted: premier = !ui.tel
    function demarrer() { phase = "guide"; tarde = false; lenteur.restart(); if (!lancee) { lancee = true; moteur.lancer("cable", ["bismo-cable", "suivre"]) } else voir() }
    function voir() {
        if (cab.marque) marque = cab.marque
        if (cab.etape === "debogage") { if (etape !== "debogage") doute.restart() }
        else { doute.stop(); etape = cab.etape }
        if (phase === "guide" && cab.etape === "pret") poser()
    }
    function poser() { phase = "pose"; fait = "prendre"; moteur.lancer("pose", ["bismo-cable", "installer"].concat(premier ? ["--lier"] : [], couper ? ["--couper"] : [])) }
    onEtapeChanged: { tarde = false; lenteur.restart() }
    Timer { id: doute; interval: 3500; onTriggered: { c.etape = "debogage"; c.couper = true; c.tableau = 0 } }
    Timer { id: lenteur; interval: 15000; onTriggered: c.tarde = true }
    Timer { interval: 3600; repeat: true; running: c.ecran === "debogage"; onTriggered: c.tableau = 1 - c.tableau }
    Connections {
        target: moteur
        function onLigne(nom, texte) {
            if (nom !== "cable" && nom !== "pose") return
            let j; try { j = JSON.parse(texte) } catch (x) { return }
            if (nom === "cable") { c.cab = j; c.voir() }
            else if (j.fait) c.fait = j.fait
            else if (j.echec) { c.rate = j.echec; c.phase = "echec" }
            else if (j.fini) { c.bilan = j; c.phase = "fini" }
        }
        function onFini(nom, code) {
            if (nom === "cable") { c.lancee = false; if (c.phase === "guide") { c.rate = "inconnu"; c.phase = "echec" } }
            else if (nom === "pose" && c.phase === "pose") { c.rate = "inconnu"; c.phase = "echec" }
        }
    }

    // ================================================ le téléphone, qui montre où toucher
    Item {
        width: 452; height: parent.height; clip: true
        Rectangle { width: 900; height: 1300; x: -420; anchors.verticalCenter: parent.verticalCenter; rotation: 5; antialiasing: true; radius: 90
            gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: .4; color: "#a5f7e2" } GradientStop { position: 1; color: "#4fdfb7" } } }
        Rectangle { // le câble
            id: fil; readonly property bool mis: c.ecran !== "intro" && c.ecran !== "brancher" && !(c.ecran === "fini")
            width: 14; height: 190; radius: 7; color: "#17132a"; x: 202; y: tel.y + tel.height + (mis ? 4 : 62)
            Behavior on y { NumberAnimation { duration: 480; easing.type: Easing.OutBack } }
            Rectangle { width: 34; height: 30; radius: 8; x: -10; y: -4; color: "#2a0f55" } Rectangle { width: 20; height: 14; radius: 3; x: -3; y: -16; color: "#c3bedb" }
        }
        Rectangle {
            id: tel; width: 250; height: 470; radius: 44; color: "#17132a"; x: 84; y: (parent.height - height) / 2 - 30; antialiasing: true
            Rectangle {
                id: ec; anchors { fill: parent; margins: 8 } radius: 37; color: "#f6f5fb"; clip: true
                component Mot: Text { color: "#17161f"; wrapMode: Text.WordWrap; font { family: ui.police; pixelSize: 15; weight: Font.DemiBold } }
                component Rangee: Rectangle { // une ligne de réglage ; « ici » : celle à toucher
                    property string nom; property bool ici: false; property bool bascule: false; property bool mise: false; property string pastille
                    x: 14; width: ec.width - 28; height: 52; radius: 16; color: ici ? "#5b32dd" : "#e9e7f3"
                    Rectangle { visible: !parent.nom; x: 14; anchors.verticalCenter: parent.verticalCenter; width: 92; height: 10; radius: 5; color: "#cfcbe0" }
                    Mot { visible: !!parent.nom; anchors { left: parent.left; leftMargin: 14; right: parent.right; rightMargin: parent.bascule || parent.pastille ? 62 : 12; verticalCenter: parent.verticalCenter } text: parent.nom; color: "#fff"; maximumLineCount: 2; elide: Text.ElideRight }
                    Rectangle { visible: parent.bascule; anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter } width: 40; height: 24; radius: 12; color: parent.mise ? "#36d9ad" : "#8f75ec"; Behavior on color { ColorAnimation { duration: 200 } }
                        Rectangle { width: 18; height: 18; radius: 9; y: 3; x: parent.parent.mise ? 19 : 3; color: "#fff"; Behavior on x { NumberAnimation { duration: 200 } } } }
                    Rectangle { visible: !!parent.pastille; anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter } width: 42; height: 28; radius: 14; color: "#ffd48a"; Mot { anchors.centerIn: parent; text: parent.parent.pastille; color: "#2a0f55" } }
                }
                Item { // les deux réglages, l'un après l'autre
                    anchors.fill: parent; visible: c.ecran === "debogage"
                    Column { y: 46; width: parent.width; spacing: 10; opacity: c.tableau === 0 ? 1 : 0; Behavior on opacity { NumberAnimation { duration: 260 } }
                        Mot { x: 18; width: parent.width - 36; text: "1. " + c.ou[1].split(" › ").pop().replace(/,.*/, ""); font.pixelSize: 18; bottomPadding: 8 }
                        Rangee {} Rangee {} Rangee {} Rangee { nom: c.ou[0]; ici: true; pastille: "× 7" } }
                    Column { y: 46; width: parent.width; spacing: 10; opacity: c.tableau === 1 ? 1 : 0; Behavior on opacity { NumberAnimation { duration: 260 } }
                        Mot { x: 18; width: parent.width - 36; text: "2. " + c.ou[2].split(" › ").pop().replace(/,.*/, ""); font.pixelSize: 18; bottomPadding: 8 }
                        Rangee {} Rangee {} Rangee { id: bas; nom: ui.fr ? "Débogage USB" : "USB debugging"; ici: true; bascule: true; Timer { interval: 1100; running: c.tableau === 1; onTriggered: bas.mise = true } Connections { target: c; function onTableauChanged() { bas.mise = false } } } Rangee {} }
                }
                Rectangle { // la question d'Android, ou celle de Bismo Connect
                    visible: c.ecran === "autoriser" || c.ecran === "relier"; anchors.centerIn: parent; width: parent.width - 28; height: q.height + 88; radius: 24; color: "#fff"; border { width: 2; color: "#e2dff0" }
                    Mot { id: q; x: 18; y: 18; width: parent.width - 36; text: c.ecran === "relier" ? (ui.fr ? "Relier ce PC ?" : "Connect this PC?") : (ui.fr ? "Autoriser le débogage USB ?" : "Allow USB debugging?"); font.pixelSize: 17 }
                    Rectangle { anchors { right: parent.right; rightMargin: 14; bottom: parent.bottom; bottomMargin: 14 } width: m.width + 32; height: 42; radius: 21; color: "#5b32dd"; Mot { id: m; anchors.centerIn: parent; color: "#fff"; text: c.ecran === "relier" ? (ui.fr ? "Relier" : "Connect") : (ui.fr ? "Autoriser" : "Allow") }
                        SequentialAnimation on scale { running: parent.parent.visible; loops: Animation.Infinite; NumberAnimation { to: 1.08; duration: 520; easing.type: Easing.InOutSine } NumberAnimation { to: 1; duration: 520; easing.type: Easing.InOutSine } } }
                }
                Column { // deux notifications, pour dire à quoi ça sert
                    visible: c.ecran === "intro" || c.ecran === "fini"; y: 50; width: parent.width; spacing: 10
                    Repeater { model: [["#ff86c6", 120], ["#ffac49", 84]]
                        Rectangle { required property var modelData; x: 14; width: ec.width - 28; height: 62; radius: 18; color: "#fff"
                            Rectangle { x: 12; anchors.verticalCenter: parent.verticalCenter; width: 36; height: 36; radius: 11; color: parent.modelData[0] }
                            Rectangle { x: 60; y: 18; width: 70; height: 10; radius: 5; color: "#8d88a5" } Rectangle { x: 60; y: 35; width: parent.modelData[1]; height: 9; radius: 4.5; color: "#d5d1e5" } } }
                }
                Rectangle { // Kubi, en bas de l'écran
                    visible: ["debogage", "autoriser", "relier"].indexOf(c.ecran) < 0
                    width: 156; height: 190; radius: 24; x: (parent.width - width) / 2; y: parent.height - (c.ecran === "intro" || c.ecran === "fini" ? 150 : 250); Behavior on y { NumberAnimation { duration: 420; easing.type: Easing.OutBack } }
                    gradient: Gradient { GradientStop { position: 0; color: "#ffd48a" } GradientStop { position: 1; color: "#ffac49" } }
                    Visage { x: 13; y: -2; scale: .84; humeur: ({ fini: "content", intro: "content", echec: "souci", droits: "souci", iphone: "regarde", brancher: "dort" })[c.ecran] || "calme" }
                }
            }
        }
    }

    // ================================================ une seule consigne
    Column {
        anchors { left: parent.left; leftMargin: 500; right: parent.right; rightMargin: 56; verticalCenter: parent.verticalCenter }
        component Suite: Text { width: parent.width; topPadding: 12; visible: !!text; wrapMode: Text.WordWrap; lineHeight: 1.3; color: ui.encre; font { family: ui.police; pixelSize: 17 } }
        Text { bottomPadding: 8; readonly property int n: ["brancher", "debogage", "autoriser"].indexOf(c.ecran) + 1; visible: n > 0; text: c.t("etapeN", n); color: ui.nuit ? "#c9b8ff" : ui.accent; font { family: ui.police; pixelSize: 16; weight: Font.Bold } }
        Text { width: parent.width; wrapMode: Text.WordWrap; text: c.t(c.ecran); color: ui.encre; font { family: ui.police; pixelSize: 34; weight: Font.Bold } Accessible.role: Accessible.Heading }
        Suite { text: c.ecran === "pose" ? c.t(c.fait) : c.ecran === "echec" ? (c.t(c.rate) || c.t("inconnu")) : c.ecran === "fini" ? c.t(c.bilan.permis ? "finiP" : "finiR") : c.t(c.ecran + "P") }
        Column { // le chemin, en deux lignes ; celle que montre le téléphone est en avant
            visible: c.ecran === "debogage"; width: parent.width; topPadding: 16; spacing: 10
            Repeater {
                model: [[c.ou[1], ui.fr ? "Touche 7 fois « " + c.ou[0] + " »." : "Tap “" + c.ou[0] + "” 7 times."], [c.ou[2], c.marque === "xiaomi" ? (ui.fr ? "Active « Débogage USB » et « Installer via USB »." : "Turn on “USB debugging” and “Install via USB”.") : ui.fr ? "Active « Débogage USB »." : "Turn on “USB debugging”."]]
                Rectangle {
                    required property var modelData; required property int index
                    width: parent.width; height: cl.height + 28; radius: 20; color: c.tableau === index ? ui.creux : "transparent"; Behavior on color { ColorAnimation { duration: 260 } }
                    Rectangle { x: 14; y: 14; width: 30; height: 30; radius: 15; color: ui.accent; Text { anchors.centerIn: parent; text: parent.parent.index + 1; color: "#fff"; font { family: ui.police; pixelSize: 16; weight: Font.Bold } } }
                    Column { id: cl; x: 58; y: 14; width: parent.width - 74; spacing: 2
                        Text { width: parent.width; wrapMode: Text.WordWrap; text: modelData[1]; color: ui.encre; font { family: ui.police; pixelSize: 17; weight: Font.DemiBold } }
                        Text { width: parent.width; wrapMode: Text.WordWrap; text: modelData[0]; color: ui.gris; font { family: ui.police; pixelSize: 15 } } }
                }
            }
        }
        Item { visible: c.ecran === "pose"; width: parent.width; height: 32
            Rectangle { y: 20; width: parent.width; height: 10; radius: 5; color: ui.creux
                Rectangle { height: 10; radius: 5; color: ui.accent; width: parent.width * ({ prendre: .25, installer: .65, permettre: .92 }[c.fait] || .05); Behavior on width { NumberAnimation { duration: 700; easing.type: Easing.OutCubic } } } } }
        Suite { color: ui.gris; font.pixelSize: 16; text: c.ecran === "fini" ? (c.couper ? c.t(c.bilan.coupe ? "ferme" : "ouvert") : "") : ["brancher", "autoriser"].indexOf(c.ecran) >= 0 ? (c.tarde ? c.t(c.ecran + "Q") : "") : c.t(c.ecran + "Q") }
        Item { width: 1; height: 26 }
        Row {
            spacing: 8; visible: c.ecran !== "pose"; x: ["intro", "fini", "echec"].indexOf(c.ecran) >= 0 ? 0 : -16 // le mot seul s'aligne sur le texte
            Bouton { visible: ["intro", "fini", "echec"].indexOf(c.ecran) >= 0; plein: true; texte: c.t(c.ecran === "intro" ? "go" : c.ecran === "fini" ? "terminer" : "reessayer"); onClic: c.ecran === "fini" ? c.retour() : c.demarrer() }
            Bouton { visible: c.ecran !== "fini"; texte: c.t(c.ecran === "intro" ? "plusTard" : "retour"); onClic: c.retour() }
        }
    }
    Shortcut { sequence: "Escape"; enabled: c.phase !== "pose"; onActivated: c.retour() }
}
