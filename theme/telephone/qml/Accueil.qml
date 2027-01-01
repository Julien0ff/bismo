import QtQuick
import QtQuick.Window
import QtQuick.Shapes
import QtCore
import "../accueil"

// « Téléphone » : un code à scanner la première fois, puis le téléphone, ses notifications et ses photos.
Window {
    id: ui
    width: 1000; height: 652; minimumWidth: 880; minimumHeight: 640; visible: true
    title: t("titre"); color: nuit ? "#231f38" : "#ffffff"

    // ---- ce que les pièces de l'accueil attendent
    readonly property real u: .75
    readonly property string police: "Bismo Sans"
    readonly property bool animations: true
    property bool pret: false
    property bool clavier: false
    readonly property bool nuit: Application.styleHints.colorScheme === Qt.Dark
    readonly property color encre: nuit ? "#f3f1fb" : "#17161f"
    readonly property color gris: nuit ? "#c3bedb" : "#5d5a70"
    readonly property color accent: nuit ? "#7b55f5" : "#5b32dd"
    readonly property color creux: nuit ? "#322d4c" : "#f3f2f9"

    property var e: ({ telephones: [], dossier: "" })
    property bool connu: false       // on a reçu l'état une première fois
    property var qr: []
    property string souci: ""
    property bool sur: false         // « Oublier » : deuxième écran, pour confirmer
    property string mot: ""
    readonly property var tel: e.telephones[0] || null
    readonly property bool fr: !Qt.locale().name.startsWith("en")
    readonly property var textes: ({
        titre: ["Téléphone", "Phone"], relie: ["Relie ton téléphone.", "Connect your phone."],
        relieP: ["Ouvre Bismo Connect sur le téléphone et scanne ce code. Les deux doivent être sur le même Wi-Fi.", "Open Bismo Connect on your phone and scan this code. Both need to be on the same Wi-Fi."],
        relieQ: ["Pas de compte, rien ne passe par Internet. Le code ne sert qu’une fois.", "No account, nothing goes through the Internet. The code works only once."],
        reseau: ["Ce PC n’est relié à aucun réseau. Connecte-le au Wi-Fi, puis réessaie.", "This PC isn’t on any network. Connect it to Wi-Fi, then try again."],
        service: ["La liaison n’a pas démarré sur ce PC. Réessaie dans un instant.", "The connection service hasn’t started. Try again in a moment."], reessayer: ["Réessayer", "Try again"],
        cableT: ["Tu veux aussi tes notifications ?", "Want your notifications too?"], cableP: ["Passe par un câble USB : j’installe l’app et je relie le téléphone. Compte deux minutes.", "Use a USB cable: I’ll install the app and connect your phone. It takes about two minutes."], cableB: ["Par câble", "Use a cable"],
        avisT: ["Vois-les sur ce PC", "See them on this PC"], avisP: ["Un câble USB, deux minutes, une seule fois.", "A USB cable, two minutes, just once."], avisB: ["Activer", "Turn on"],
        batterie: ["Batterie %1 %, sur le même Wi-Fi", "Battery %1%, on the same Wi-Fi"], charge: ["En charge, %1 %", "Charging, %1%"], la: ["Sur le même Wi-Fi", "On the same Wi-Fi"],
        loin: ["Éteint, ou sur un autre Wi-Fi", "Off, or on another Wi-Fi"], loinP: ["Il se reliera tout seul en revenant.", "It’ll reconnect on its own when it’s back."],
        depose: ["Dépose un fichier ici", "Drop a file here"], lache: ["Lâche, je l’envoie", "Let go, I’ll send it"], absent: ["Il n’est pas là", "It’s away"], parti: ["C’est parti", "On its way"],
        sonner: ["Faire sonner", "Ring"], envoyer: ["Envoyer un fichier", "Send a file"], notifs: ["Notifications", "Notifications"],
        rien: ["Rien en attente. Pour les voir ici, autorise-les dans Bismo Connect, couche Notifications.", "Nothing waiting. To see them here, allow them in Bismo Connect, Notifications layer."],
        photos: ["Photos du téléphone", "Photos on the phone"], toutes: ["Tout voir", "See all"], galerie: ["Toutes les photos", "All photos"], retour: ["Retour", "Back"], dossier: ["Photos téléchargées", "Downloaded photos"],
        vide: ["Pas encore de photo à montrer.", "No photos to show yet."], refus: ["Dans Bismo Connect, ouvre la couche Photos et touche « Autoriser les photos » : la galerie s’affichera ici.", "In Bismo Connect, open the Photos layer and tap “Allow photos”: the gallery will show up here."],
        choisie: ["%1 photo choisie", "%1 photo selected"], choisies: ["%1 photos choisies", "%1 photos selected"], aucune: ["Tout décocher", "Clear"], telecharger: ["Télécharger", "Download"],
        retirer: ["Supprimer de ce PC après l’envoi", "Delete from this PC after sending"], retirerP: ["Vers la corbeille, et seulement une fois bien arrivé.", "To the trash, and only once it has safely arrived."],
        arrive: ["Bien arrivé", "It’s there"], garde: ["Arrivé. L’original a changé, je l’ai gardé", "It’s there. The original changed, so I kept it"], rate: ["Je n’ai pas pu l’envoyer", "I couldn’t send it"],
        repondre: ["Répondre", "Reply"], ecris: ["Écris ta réponse", "Write your reply"], fermer: ["Effacer", "Dismiss"],
        oublier: ["Oublier ce téléphone", "Forget this phone"], surT: ["Oublier %1 ?", "Forget %1?"], surP: ["Il faudra scanner un nouveau code pour le relier. Tes photos et tes fichiers restent sur le PC.", "You’ll need to scan a new code to connect it again. Photos and files stay on this PC."], non: ["Garder", "Keep it"], oui: ["Oublier", "Forget"] })
    function t(k, x) { return (textes[k] || ["", ""])[fr ? 0 : 1].replace("%1", x ?? "") }
    readonly property var traits: ({ cable: "M9 3v5M15 3v5M6.500 8h11v3.500a5.500 5.500 0 0 1-11 0zM12 17v4", sonner: "M9 4h6a2 2 0 0 1 2 2v12a2 2 0 0 1-2 2H9a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2zM3.5 9v6M20.5 9v6", envoyer: "M12 19V5M6 11l6-6l6 6", fermer: "M7 7l10 10M17 7L7 17", retour: "M9 7l-5 5l5 5M4 12h10a5 5 0 0 1 5 5v1", prendre: "M12 4v12M6 11l6 6l6-6M5 20.500h14", dossier: "M3.500 8a2.500 2.500 0 0 1 2.500-2.500h3.500l2.500 2.500h6a2.500 2.500 0 0 1 2.500 2.500v6a2.500 2.500 0 0 1-2.500 2.500h-12a2.500 2.500 0 0 1-2.500-2.500z" })

    Component.onCompleted: { suivre(); Qt.callLater(() => pret = true) }
    function suivre() { moteur.lancer("suivre", ["bismo-lien", "suivre"]) }
    function faire(quoi, reste, entree) { moteur.lancer(quoi, ["bismo-lien", quoi, tel.id].concat(reste || []), entree || "") }
    // ---- la galerie
    property var photos: []
    property bool refus: false
    property bool ouverte: false
    property int tour: 0              // change quand une miniature arrive
    property var minis: ({})
    property var demandees: ({})
    property var attendues: ({})      // photos en route ; true : à ouvrir une fois là
    Settings { id: garde; location: StandardPaths.writableLocation(StandardPaths.ConfigLocation) + "/bismo-telephone.conf"; property bool retirer: false }
    readonly property string present: tel && tel.la ? tel.id : ""
    onPresentChanged: { demandees = ({}); attendues = ({}); if (present) faire("galerie") }
    readonly property string lui: tel ? tel.id : ""
    onLuiChanged: { photos = []; minis = ({}); refus = false; if (!lui) ouverte = false; else if (!present) faire("galerie") }
    onActiveChanged: if (active && present && !fraiche.running) { fraiche.restart(); faire("galerie") }
    Timer { id: fraiche; interval: 4000 }
    Timer { interval: 20000; repeat: true; running: ui.active && !!ui.present; onTriggered: ui.faire("galerie") } // une photo prise à l'instant arrive toute seule
    function miniatures(de, n) {
        const l = photos.slice(Math.max(0, de), Math.max(0, de) + n).filter(p => !p.vignette && !minis[p.id] && !demandees[p.id]).map(p => p.id)
        if (!l.length || !present) return
        for (const k of l) demandees[k] = true
        faire("vignettes", l.map(String))
    }
    function telecharger(ids, ouvrir) { if (!present || !ids.length) return; for (const k of ids) attendues[k] = ouvrir ? "ouvrir" : "ranger"; tour++; faire("photos", ids.map(String)); patience.restart() }
    Timer { id: patience; interval: 90000; onTriggered: { ui.attendues = ({}); ui.tour++ } } // la liaison s'est coupée : on n'attend plus
    function envoyer(l) { faire("envoyer", (garde.retirer ? ["--retirer"] : []).concat(l)) }
    function dire(k) { mot = k; oubli.restart() }
    function arrivee(j) {
        if (!tel || j.tel !== tel.id) return
        if (j.photos) { photos = j.photos; if (photos.length) refus = false; Qt.callLater(() => miniatures(0, 8)) }
        else if (j.galerie) { refus = false; demandees = ({}); moteur.lancer("relire", ["bismo-lien", "lire", tel.id]) }
        else if (j.refus) { refus = true; photos = [] }
        else if (j.vignette !== undefined) { minis[j.vignette] = j.fichier; tour++ }
        else if (j.recu) { const a = attendues[j.photo]; if (a) { delete attendues[j.photo]; tour++; patience.restart(); if (a === "ouvrir") moteur.lancer("ouvrir", ["xdg-open", j.recu]) } }
        else if (j.arrive) dire(j.retire ? "arrive" : "garde")
        else if (j.rate) dire("rate")
    }
    function code() { souci = ""; moteur.lancer("code", ["bismo-lien", "code"]) }
    property bool cable: false        // l'installation par câble, avec les notifications
    readonly property bool scanner: connu && !tel
    onScannerChanged: if (scanner) { sur = false; code() } else qr = []
    Connections {
        target: moteur
        function onLigne(nom, texte) {
            let j; try { j = JSON.parse(texte) } catch (x) { return }
            if (nom === "cable" || nom === "pose") return
            if (j.tel) ui.arrivee(j); else if (nom === "suivre") { ui.e = j; ui.connu = true } else if (nom === "code") { ui.qr = j.qr || []; ui.souci = j.erreur || "" }
        }
        function onFini(nom, code) {
            if (nom === "code" && code !== 0) ui.souci = "service"
            else if (nom === "suivre") { if (!ui.connu) { ui.connu = true } relance.restart() }
            else if (nom === "envoyer") { ui.mot = "parti"; oubli.restart() }
        }
    }
    Timer { id: relance; interval: 2000; onTriggered: ui.suivre() }
    Timer { id: oubli; interval: 2600; onTriggered: ui.mot = "" }
    Timer { interval: 540000; repeat: true; running: ui.scanner; onTriggered: ui.code() } // un code neuf avant que l'ancien expire

    // ================================================ la première fois
    Item {
        anchors.fill: parent; visible: ui.scanner && !ui.cable
        Item { // la couche rose du viseur, et le code posé dessus un peu de travers
            width: 452; height: parent.height; clip: true
            Rectangle { width: 900; height: 1300; x: -420; anchors.verticalCenter: parent.verticalCenter; rotation: 5; antialiasing: true; radius: 90
                gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: .4; color: "#ffb0da" } GradientStop { position: 1; color: "#ff86c6" } } }
            Item { // Kubi regarde son code par-dessus la carte
                width: 150; height: 150; x: 190; rotation: -3; y: carte.y - (ui.qr.length ? 88 : 20); Behavior on y { NumberAnimation { duration: 520; easing.type: Easing.OutBack } }
                Rectangle { anchors { fill: parent; margins: -4 } radius: 25; color: "#2a0f55"; opacity: .1; antialiasing: true }
                Rectangle { anchors.fill: parent; radius: 21; antialiasing: true; gradient: Gradient { GradientStop { position: 0; color: "#ffd48a" } GradientStop { position: 1; color: "#ffac49" } } }
                Visage { x: 10; y: -22; scale: .8; humeur: ui.souci ? "souci" : ui.qr.length ? "content" : "dort" }
            }
            Rectangle {
                id: carte; width: 368; height: 368; radius: 44; color: "#fff"; x: 42; anchors.verticalCenterOffset: 26; anchors.verticalCenter: parent.verticalCenter; antialiasing: true
                scale: ui.qr.length ? 1 : .9; opacity: ui.qr.length ? 1 : .6; rotation: ui.qr.length ? -3 : 0
                Behavior on scale { NumberAnimation { duration: 420; easing.type: Easing.OutBack } } Behavior on rotation { NumberAnimation { duration: 420; easing.type: Easing.OutBack } }
                Canvas {
                    id: dessin; anchors.centerIn: parent; width: 608; height: 608; scale: .5; smooth: true
                    property var q: ui.qr
                    onQChanged: requestPaint()
                    onPaint: {
                        const c = getContext("2d"), n = q.length; c.reset(); if (!n) return
                        const s = width / n, plein = (x, y) => q[y] && q[y][x] === "1"; c.fillStyle = "#2a0f55"
                        // des points ronds qui se touchent : ça reste lisible par toutes les caméras
                        for (let y = 0; y < n; y++) for (let x = 0; x < n; x++) if (plein(x, y)) {
                            c.beginPath(); c.roundedRect(x * s + s * .03, y * s + s * .03, s * .94, s * .94, s * .36, s * .36); c.fill()
                            if (plein(x + 1, y)) c.fillRect(x * s + s * .5, y * s + s * .03, s, s * .94)
                            if (plein(x, y + 1)) c.fillRect(x * s + s * .03, y * s + s * .5, s * .94, s)
                        }
                    }
                }
                Accessible.role: Accessible.Graphic; Accessible.name: ui.t("relie")
            }
        }
        Column {
            anchors { left: parent.left; leftMargin: 500; right: parent.right; rightMargin: 56; verticalCenter: parent.verticalCenter }
            Text { width: parent.width; wrapMode: Text.WordWrap; text: ui.t("relie"); color: ui.encre; font { family: ui.police; pixelSize: 34; weight: Font.Bold } Accessible.role: Accessible.Heading }
            Text { width: parent.width; topPadding: 12; wrapMode: Text.WordWrap; lineHeight: 1.3; text: ui.souci ? ui.t(ui.souci) : ui.t("relieP"); color: ui.encre; font { family: ui.police; pixelSize: 17 } }
            Text { width: parent.width; topPadding: 12; visible: !ui.souci; wrapMode: Text.WordWrap; lineHeight: 1.3; text: ui.t("relieQ"); color: ui.gris; font { family: ui.police; pixelSize: 16 } }
            Item { width: 1; height: 22; visible: ui.souci }
            Bouton { plein: true; visible: ui.souci; texte: ui.t("reessayer"); onClic: ui.code() }
            Item { width: 1; height: 26 }
            Rectangle { width: parent.width; height: 2; radius: 1; color: ui.creux }
            Text { width: parent.width; topPadding: 20; text: ui.t("cableT"); color: ui.encre; wrapMode: Text.WordWrap; font { family: ui.police; pixelSize: 18; weight: Font.Bold } }
            Text { width: parent.width; topPadding: 4; bottomPadding: 14; wrapMode: Text.WordWrap; lineHeight: 1.3; text: ui.t("cableP"); color: ui.gris; font { family: ui.police; pixelSize: 16 } }
            Action { trait: ui.traits.cable; texte: ui.t("cableB"); onClic: ui.cable = true }
        }
    }

    // ================================================ relié
    DropArea { id: depot; anchors.fill: parent; enabled: ui.tel && ui.tel.la && !ui.sur && !ui.ouverte && !ui.cable; onDropped: d => { if (d.hasUrls) ui.envoyer(d.urls.map(x => x.toString()).filter(x => x.startsWith("file://"))) } }
    Item {
        anchors.fill: parent; visible: !!ui.tel && !ui.ouverte && !ui.cable
        Portable { x: 48; anchors.verticalCenter: parent.verticalCenter; la: !!ui.tel && ui.tel.la; vise: depot.containsDrag || ui.mot === "parti"; mot: ui.t(ui.mot || (depot.containsDrag ? "lache" : la ? "depose" : "absent")) }
        Column { // confirmation avant d'oublier
            visible: ui.sur; anchors { left: parent.left; leftMargin: 372; right: parent.right; rightMargin: 56; verticalCenter: parent.verticalCenter }
            Text { width: parent.width; wrapMode: Text.WordWrap; text: ui.t("surT", ui.tel ? ui.tel.nom : ""); color: ui.encre; font { family: ui.police; pixelSize: 32; weight: Font.Bold } }
            Text { width: parent.width; topPadding: 12; bottomPadding: 24; wrapMode: Text.WordWrap; lineHeight: 1.3; text: ui.t("surP"); color: ui.gris; font { family: ui.police; pixelSize: 17 } }
            Row { spacing: 8; Bouton { plein: true; texte: ui.t("non"); onClic: ui.sur = false } Bouton { texte: ui.t("oui"); onClic: { ui.sur = false; ui.faire("oublier") } } }
        }
        Flickable {
            id: vue; visible: !ui.sur; anchors { left: parent.left; leftMargin: 350; right: parent.right; rightMargin: 30; top: parent.top; bottom: parent.bottom }
            contentHeight: col.height + 72; boundsBehavior: Flickable.StopAtBounds; clip: true
            Column {
                id: col; x: 22; y: 40; width: vue.width - 40 // 22 : la place du dernier bouton, qui déborde à gauche
                Text { width: parent.width; elide: Text.ElideRight; text: ui.tel ? ui.tel.nom : ""; color: ui.encre; font { family: ui.police; pixelSize: 32; weight: Font.Bold } Accessible.role: Accessible.Heading }
                Text { width: parent.width; topPadding: 3; color: ui.gris; font { family: ui.police; pixelSize: 16 } text: !ui.tel ? "" : !ui.tel.la ? ui.t("loin") + ". " + ui.t("loinP") : ui.tel.batterie < 0 ? ui.t("la") : ui.t(ui.tel.branche ? "charge" : "batterie", ui.tel.batterie); wrapMode: Text.WordWrap }
                Row {
                    topPadding: 20; spacing: 10; visible: !!ui.tel && ui.tel.la
                    Action { trait: ui.traits.envoyer; texte: ui.t("envoyer"); plein: true; onClic: ui.faire("choisir", garde.retirer ? ["--retirer"] : []) }
                    Action { trait: ui.traits.sonner; texte: ui.t("sonner"); onClic: ui.faire("sonner") }
                }
                Item { // supprimer l'original
                    id: opt; width: parent.width; height: 66; visible: !!ui.tel && ui.tel.la; activeFocusOnTab: true
                    property real radius: 12
                    function changer() { garde.retirer = !garde.retirer }
                    Accessible.role: Accessible.CheckBox; Accessible.name: ui.t("retirer"); Accessible.checked: garde.retirer; Accessible.onPressAction: changer(); Keys.onSpacePressed: changer(); Keys.onReturnPressed: changer()
                    Rectangle { id: inter; y: 22; width: 46; height: 28; radius: 14; color: garde.retirer ? ui.accent : Qt.alpha(ui.encre, .22); Behavior on color { ColorAnimation { duration: 140 } }
                        Rectangle { width: 22; height: 22; radius: 11; y: 3; x: garde.retirer ? 21 : 3; color: "#fff"; Behavior on x { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } } } }
                    Column { x: 60; y: 14; width: parent.width - 60
                        Text { width: parent.width; elide: Text.ElideRight; text: ui.t("retirer"); color: ui.encre; font { family: ui.police; pixelSize: 16; weight: Font.DemiBold } }
                        Text { width: parent.width; elide: Text.ElideRight; text: ui.t("retirerP"); color: ui.gris; font { family: ui.police; pixelSize: 14 } } }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: opt.changer() }
                    Halo {}
                }
                Text { topPadding: 26; bottomPadding: 6; text: ui.t("notifs"); visible: !!ui.tel && ui.tel.la; color: ui.encre; font { family: ui.police; pixelSize: 20; weight: Font.Bold } Accessible.role: Accessible.Heading }
                Text { width: parent.width; visible: !!ui.tel && ui.tel.la && ui.tel.avis && !ui.tel.notifs.length; wrapMode: Text.WordWrap; lineHeight: 1.3; text: ui.t("rien"); color: ui.gris; font { family: ui.police; pixelSize: 15 } }
                Rectangle { // l'app du site ne sait pas les lire : on propose le câble
                    width: parent.width; height: 92; radius: 22; color: ui.creux; visible: !!ui.tel && ui.tel.la && !ui.tel.avis
                    Column { anchors { left: parent.left; leftMargin: 20; right: ba.left; rightMargin: 16; verticalCenter: parent.verticalCenter } spacing: 2
                        Text { width: parent.width; elide: Text.ElideRight; text: ui.t("avisT"); color: ui.encre; font { family: ui.police; pixelSize: 16; weight: Font.DemiBold } }
                        Text { width: parent.width; elide: Text.ElideRight; text: ui.t("avisP"); color: ui.gris; font { family: ui.police; pixelSize: 14 } } }
                    Action { id: ba; anchors { right: parent.right; rightMargin: 18; verticalCenter: parent.verticalCenter } trait: ui.traits.cable; texte: ui.t("avisB"); plein: true; onClic: ui.cable = true }
                }
                Repeater { model: ui.tel ? ui.tel.notifs.slice(0, 12) : []; Avis { width: col.width } }
                Item {
                    width: parent.width; height: 66
                    Text { anchors { bottom: parent.bottom; bottomMargin: 10 } text: ui.t("photos"); color: ui.encre; font { family: ui.police; pixelSize: 20; weight: Font.Bold } Accessible.role: Accessible.Heading }
                    Bouton { visible: ui.photos.length; anchors { right: parent.right; bottom: parent.bottom; bottomMargin: 1 } implicitHeight: 40; texte: ui.t("toutes"); onClic: ui.ouverte = true }
                }
                Text { width: parent.width; visible: !ui.photos.length; wrapMode: Text.WordWrap; lineHeight: 1.3; text: ui.t(ui.refus ? "refus" : "vide"); color: ui.gris; font { family: ui.police; pixelSize: 15 } }
                Grid {
                    columns: 4; spacing: 10
                    Repeater {
                        model: Math.min(8, ui.photos.length)
                        Item {
                            id: ph
                            required property int index
                            property real radius: 20
                            readonly property var photo: ui.photos[index] || ({ id: -1, nom: "" })
                            width: (col.width - 30) / 4; height: width; scale: sp.pressed ? .96 : 1; Behavior on scale { NumberAnimation { duration: 120 } }
                            activeFocusOnTab: true; Accessible.role: Accessible.Button; Accessible.name: photo.nom; Accessible.onPressAction: ouvrir(); Keys.onReturnPressed: ouvrir()
                            function ouvrir() { ui.ouverte = true; page.prendre(index, false) }
                            Vue { anchors.fill: parent; photo: ph.photo }
                            MouseArea { id: sp; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: ph.ouvrir() }
                            Halo {}
                        }
                    }
                }
                Item { width: 1; height: 26 }
                Bouton { x: -16; implicitHeight: 44; texte: ui.t("oublier"); onClic: ui.sur = true }
            }
        }
    }
    Galerie { id: page; anchors.fill: parent; visible: ui.ouverte && !!ui.tel; onRetour: { ui.ouverte = false; vider() } }
    Loader { anchors.fill: parent; active: ui.cable; sourceComponent: Cable { onRetour: ui.cable = false } }
    Shortcut { sequences: ["Tab", "Shift+Tab"]; enabled: !ui.clavier; onActivated: ui.clavier = true }
    Shortcut { sequences: ["Ctrl+W", "Ctrl+Q"]; onActivated: Qt.quit() }
}
