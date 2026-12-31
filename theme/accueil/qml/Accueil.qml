import QtQuick
import QtQuick.Window
import "textes.js" as T

Window {
    id: ui
    width: 1440; height: 900; visible: true; visibility: Window.FullScreen
    title: "Bismo"; color: "#17132a"

    // ---- apparence
    readonly property real u: Math.min(width / 1440, height / 900)
    readonly property string police: "Bismo Sans"
    readonly property bool animations: true
    property bool pret: false      // rien ne bouge avant la première image
    property bool clavier: false   // le contour ne se montre que si on se sert du clavier
    readonly property bool couleur: etape >= 1 && etape <= 7
    readonly property bool nuit: etape === 0 || etape === 8 && ambiance === "sombre"
    readonly property color encre: couleur ? "#2a0f55" : nuit ? "#f3f1fb" : "#17161f"
    readonly property color accent: couleur ? "#2a0f55" : nuit ? "#7b55f5" : "#5b32dd"
    readonly property color carte: couleur ? Qt.rgba(1, 1, 1, .55) : nuit ? "#2b2643" : "#fbfaff"
    readonly property color champ: couleur ? Qt.rgba(1, 1, 1, .75) : carte

    // ---- réponses
    property int etape: 0
    property string langue: "fr"
    property int disposition: 0
    property string ambiance: "auto"
    property string fond: "Bismo"
    property string horloge: "lettres"
    property string prenom
    property string mdp
    property string photo: "01 Kubi.png"
    property string pc
    property string mode: "essai"  // essai, cote, tout
    property int disque: 0
    property real place: 0         // pour « à côté », en octets
    // ---- ce que dit la machine
    property var reseaux: []
    property bool cherche: true
    property bool enLigne: false
    property var disques: null
    readonly property var d: disques && disques.length ? disques[Math.min(disque, disques.length - 1)] : null
    property real progres: 0       // -1 : échec
    property bool pose: false      // la copie a commencé : on ne change plus de disque
    property bool copie: false
    property bool finale: false
    property bool installe: demo && progres >= 100 // seul l'installateur peut le dire, jamais la barre
    property string souci
    property string humeur: ""
    onProgresChanged: if (progres < 0) humeur = ""

    function t(k) { return T.textes[langue][k] ?? T.textes.fr[k] ?? k }
    function go(o) { const g = o / 1e9; return (g < 1 ? Math.max(1, Math.round(g * 10)) / 10 : Math.round(g)).toLocaleString(Qt.locale(langue), "f", g < 1 ? 1 : 0) + (langue === "fr" ? " Go" : " GB") }
    function aller(n) { souci = ""; humeur = ""; etape = n; if (n >= 1 && n <= 7) son.item?.note(n - 1) }
    function installateur(nom, entree) { moteur.lancer(nom, ["sudo", "-n", "/usr/bin/bismo-installer", nom], JSON.stringify(entree)) }

    function chercherReseaux() {
        if (demo) { reseaux = [{ nom: "Maison", cle: true }, { nom: "Salon 5G", cle: true }, { nom: "Bibliothèque", cle: false }]; cherche = false; return }
        moteur.lancer("heure", ["sudo", "-n", "timedatectl", "set-timezone", T.claviers[disposition][3]]) // l'essai aussi est à la bonne heure
        moteur.lancer("etat", ["nmcli", "-t", "-f", "TYPE,STATE", "device"]); moteur.lancer("reseaux", ["nmcli", "-t", "-f", "SECURITY,SIGNAL,SSID", "device", "wifi", "list", "--rescan", "yes"])
    }
    function chercherDisques() {
        if (demo) { disques = [{ chemin: "/dev/demo", nom: "Samsung SSD", taille: 512e9, contenu: "windows", occupe: 214e9, cote: { partition: "/dev/demo3", taille: 500e9, min: 230e9 }, raison: "" }]; return }
        moteur.lancer("disques", ["sudo", "-n", "/usr/bin/bismo-installer", "disques"])
    }
    onDChanged: { if (d && d.cote) { const dispo = d.cote.taille - d.cote.min; place = Math.max(30e9, Math.min(dispo, dispo * .6)) } mode = !d ? "essai" : d.cote ? "cote" : d.contenu === "vide" ? "tout" : "essai" }
    function choisirClavier(i) {
        disposition = i; const c = T.claviers[i]; if (demo) return
        moteur.lancer("clavier", ["sh", "-c", 'kwriteconfig6 --file kxkbrc --group Layout --key Use true; kwriteconfig6 --file kxkbrc --group Layout --key LayoutList "$1"; kwriteconfig6 --file kxkbrc --group Layout --key VariantList "$2"; dbus-send --type=signal /Layouts org.kde.keyboard.reloadConfig', "sh", c[0], c[1]])
    }
    function commencer() { // la copie part tout de suite, pendant les questions suivantes
        if (mode === "essai") return aller(8)
        if (!pose) { pose = true; copie = false; progres = 0; if (demo) essai.start(); else installateur("poser", { disque: d.chemin, mode: mode, partition: mode === "cote" ? d.cote.partition : "", place: mode === "cote" ? Math.round(place) : 0 }) }
        aller(4)
    }
    function terminer() {
        const l = T.langues.find(l => l.code === langue), c = T.claviers[disposition]
        finale = true; aller(8); if (demo || !copie) return
        installateur("finir", { locale: l.locale, clavier: c[0], variante: c[1], fuseau: c[3], prenom: prenom.trim(), mdp: mdp, photo: photo, pc: pc.trim(), ambiance: ambiance, fond: fond, horloge: horloge }); mdp = ""
    }
    Timer { id: essai; interval: 500; repeat: true; onTriggered: { ui.progres = Math.min(100, ui.progres + 2); if (ui.progres === 100) stop() } }
    Connections {
        target: moteur
        function onLigne(nom, l) {
            if (nom === "etat" && /^ethernet:connected/.test(l) || nom === "etat" && /^wifi:connected/.test(l)) ui.enLigne = true
            else if (nom === "reseaux") {
                const m = l.match(/^((?:\\.|[^:\\])*):(\d+):(.*)$/); if (!m || !m[3]) return
                const n = m[3].replace(/\\(.)/g, "$1"); if (!ui.reseaux.some(r => r.nom === n)) ui.reseaux = [...ui.reseaux, { nom: n, cle: m[1] !== "" && m[1] !== "--" }]
            }
            else if (nom === "disques") { try { ui.disques = JSON.parse(l) } catch (e) { ui.disques = [] } }
            else if (nom === "poser" || nom === "finir") { const m = l.match(/^(PROGRES|ERREUR) (.*)$/); if (!m) return; if (m[1] === "PROGRES") ui.progres = Math.min(99, Number(m[2])); else ui.souci = m[2] }
        }
        function onFini(nom, code, erreur) {
            if (nom === "reseaux") ui.cherche = false
            else if (nom === "disques" && !ui.disques) ui.disques = []
            else if (nom === "connexion") { ui.attente = false; if (code === 0) { ui.enLigne = true; ui.aller(3) } else { ui.souci = ui.t("wifiFaux"); ui.humeur = "souci" } }
            else if (nom === "poser") { if (code !== 0) { if (!ui.souci) ui.souci = erreur; ui.progres = -1; ui.etape = 8 } else { ui.copie = true; if (ui.finale) ui.terminer() } }
            else if (nom === "finir") { if (code !== 0) { if (!ui.souci) ui.souci = erreur; ui.progres = -1 } else { ui.progres = 100; ui.installe = true } }
        }
    }
    property bool attente: false

    Rectangle { anchors.fill: parent; color: ui.nuit ? "#17132a" : "#e6e4f7"; Behavior on color { ColorAnimation { duration: 700 } } }
    Cristal {
        id: kubi
        anchors.fill: parent; etape: ui.etape
        humeur: ui.etape === 0 ? (leve ? "calme" : "dort") : ui.progres < 0 && ui.etape === 8 ? "souci" : ui.etape === 8 ? (ui.mode === "essai" || ui.installe ? "content" : "calme") : ui.humeur || (ui.etape === 1 ? "content" : "calme")
    }
    // le réveil : une couche après l'autre, puis il ouvre les yeux
    Timer { interval: 60; running: true; onTriggered: ui.pret = true }
    Timer { interval: 270; repeat: true; running: ui.pret && kubi.couches < 7; onTriggered: kubi.couches++ }
    Timer { interval: 700; running: kubi.couches === 7 && !kubi.leve; onTriggered: { kubi.leve = true; if (son.item) son.item.joue = true } }
    Timer { interval: 1300; running: kubi.leve && ui.etape === 0; onTriggered: ui.aller(1) }
    Text { visible: ui.etape === 0 && !kubi.leve; anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 120 * ui.u } text: ui.t("demarre"); color: ui.encre; font { family: ui.police; pixelSize: 22 * ui.u; weight: Font.DemiBold } }
    Component.onCompleted: { chercherReseaux(); chercherDisques() }

    MouseArea { anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton; onPressed: m => { ui.clavier = false; m.accepted = false } onPositionChanged: m => kubi.regard = Qt.point((m.x / width - .5) * 2, (m.y / height - .5) * 2) }
    Shortcut { sequences: ["Tab", "Shift+Tab"]; enabled: false }

    // ---- la question en cours
    Loader {
        id: page
        focus: true
        x: ui.width * .072; width: 640 * ui.u; height: ui.height
        sourceComponent: [null, langues, wifi, ui.sur ? effacer : ou, qui, motDePasse, gouts, nomDuPc, fin][ui.etape]
        onLoaded: { entree.restart(); if (item.premier) item.premier.prendre(); else item.forceActiveFocus() }
        Keys.onPressed: e => { if (e.key === Qt.Key_Tab || e.key === Qt.Key_Backtab) ui.clavier = true }
        transform: Translate { id: monte }
        ParallelAnimation {
            id: entree
            SequentialAnimation { PropertyAction { target: page; property: "opacity"; value: 0 } PauseAnimation { duration: 380 } NumberAnimation { target: page; property: "opacity"; to: 1; duration: 420; easing.type: Easing.OutCubic } }
            SequentialAnimation { PropertyAction { target: monte; property: "y"; value: 16 * ui.u } PauseAnimation { duration: 380 } NumberAnimation { target: monte; property: "y"; to: 0; duration: 500; easing.type: Easing.OutCubic } }
        }
    }
    property bool sur: false

    component Question: FocusScope {
        id: q
        property string titre
        property string texte
        property var premier: null
        signal suite
        default property alias corps: corps.data
        property alias actions: actions.data
        height: parent ? parent.height : 0
        Keys.onReturnPressed: suite(); Keys.onEnterPressed: suite()
        Column {
            anchors.verticalCenter: parent.verticalCenter; width: parent.width
            Text { width: parent.width; text: q.titre; textFormat: Text.PlainText; wrapMode: Text.Wrap; color: ui.encre; lineHeight: .95; font { family: ui.police; pixelSize: 60 * ui.u; weight: Font.Bold; letterSpacing: -1.2 * ui.u } Accessible.role: Accessible.Heading; Accessible.name: text }
            Item { width: 1; height: 12 * ui.u }
            Text { visible: q.texte; width: 540 * ui.u; text: q.texte; textFormat: Text.PlainText; wrapMode: Text.Wrap; lineHeight: 1.12; color: ui.encre; opacity: .95; font { family: ui.police; pixelSize: 20 * ui.u; weight: Font.Medium } }
            Item { width: 1; height: 28 * ui.u }
            Column { id: corps; width: parent.width; spacing: 10 * ui.u }
            Item { width: 1; height: 32 * ui.u }
            Row { id: actions; spacing: 8 * ui.u }
        }
    }
    component Titre: Text { color: ui.encre; leftPadding: 6 * ui.u; topPadding: 8 * ui.u; font { family: ui.police; pixelSize: 17 * ui.u; weight: Font.DemiBold } }
    component Note: Text { color: ui.encre; leftPadding: 6 * ui.u; width: 540 * ui.u; wrapMode: Text.Wrap; textFormat: Text.PlainText; font { family: ui.police; pixelSize: 17 * ui.u; weight: Font.DemiBold } Accessible.role: Accessible.StaticText; Accessible.name: text }
    readonly property string onde: "M3.5 10a12.5 12.5 0 0 1 17 0M7 13.7a7.5 7.5 0 0 1 10 0M12 18h.01"

    Component { id: langues
        Question {
            id: q
            property bool liste: false
            titre: ui.t("bonjour"); texte: ui.t("bonjourP"); onSuite: ui.aller(2)
            Row { spacing: 10 * ui.u; visible: !q.liste
                Repeater { model: T.langues; Choix { required property var modelData; width: 255 * ui.u; texte: modelData.nom; choisi: ui.langue === modelData.code; onClic: { ui.langue = modelData.code; ui.choisirClavier(T.claviers.findIndex(c => c[0] === modelData.clavier)) } } } }
            Note { visible: !q.liste; topPadding: 8 * ui.u; text: ui.t("clavier") + " : " + T.claviers[ui.disposition][2] }
            Grid { visible: q.liste; columns: 2; spacing: 10 * ui.u
                Repeater { model: T.claviers; Choix { required property var modelData; required property int index; width: 255 * ui.u; implicitHeight: 54 * ui.u; texte: modelData[2]; choisi: ui.disposition === index; onClic: ui.choisirClavier(index) } } }
            Champ { visible: q.liste; width: 520 * ui.u; indice: ui.t("essaiClavier"); onValide: ui.aller(2) }
            actions: [ Bouton { plein: true; texte: ui.t("suite"); onClic: ui.aller(2) }, Bouton { visible: !q.liste; texte: ui.t("autreClavier"); onClic: q.liste = true } ]
        }
    }

    Component { id: wifi
        Question {
            id: q
            property int choix: 0
            readonly property var r: ui.reseaux[choix]
            function relier() { if (ui.enLigne || !r) return ui.aller(3); if (ui.attente) return; if (demo) return ui.aller(3); ui.souci = ""; ui.humeur = ""; ui.attente = true; moteur.lancer("connexion", ["nmcli", "--wait", "25", "device", "wifi", "connect", r.nom, ...(r.cle ? ["password", cle.texte] : [])]) }
            titre: ui.enLigne ? ui.t("cable") : ui.t("wifi"); texte: ui.enLigne ? ui.t("cableP") : ui.t("wifiP"); onSuite: relier()
            Repeater { model: ui.enLigne ? [] : ui.reseaux.slice(0, 5); Choix { required property var modelData; required property int index; width: 460 * ui.u; dessin: ui.onde; verrou: modelData.cle; texte: modelData.nom; choisi: q.choix === index; onClic: { q.choix = index; ui.souci = ""; if (modelData.cle) cle.prendre() } } }
            Champ { id: cle; visible: !ui.enLigne && !!q.r && q.r.cle; secret: true; indice: q.r ? ui.t("mdpDe") + q.r.nom : ""; onValide: q.relier(); onEcrit: { ui.souci = ""; ui.humeur = "" } }
            Note { visible: !ui.enLigne && (!ui.reseaux.length || text !== ""); text: ui.souci || (ui.attente ? ui.t("connexion") : ui.reseaux.length ? "" : ui.cherche ? ui.t("cherche") : ui.t("aucun")) }
            actions: [ Bouton { plein: true; texte: ui.enLigne || !q.r ? ui.t("suite") : ui.t("connecter"); onClic: q.relier() }, Bouton { visible: !ui.enLigne && !!q.r; texte: ui.t("plusTard"); onClic: ui.aller(3) }, Bouton { texte: ui.t("retour"); onClic: ui.aller(1) } ]
        }
    }

    Component { id: ou
        Question {
            titre: ui.t("ou"); onSuite: valider()
            function valider() { if (ui.pose) return ui.aller(4); if (ui.mode === "tout" && ui.d.contenu !== "vide") { ui.sur = true; ui.humeur = "souci" } else ui.commencer() }
            texte: ui.disques === null ? ui.t("ouCherche") : !ui.d ? ui.t("ouRien") : ui.t({ windows: "ouWin", linux: "ouLinux", vide: "ouVide" }[ui.d.contenu] ?? "ouDonnees") + ui.go(ui.d.taille) + "."
            // la barre du disque ; avec « à côté », on tire la séparation
            Item {
                id: barre
                visible: !!ui.d; width: 560 * ui.u; height: 46 * ui.u
                readonly property real part: !ui.d || ui.mode === "essai" ? 0 : ui.mode === "tout" ? 1 : ui.place / ui.d.cote.taille
                Rectangle { height: parent.height; radius: 18 * ui.u; color: "#fff"; width: Math.max(0, parent.width * (1 - barre.part) - (barre.part ? 2 * ui.u : 0)); visible: width > 1; clip: true; Behavior on width { enabled: !tire.pressed; NumberAnimation { duration: 500; easing.type: Easing.InOutCubic } }
                    Text { anchors.centerIn: parent; color: "#17161f"; text: ui.d ? ({ windows: "Windows", linux: "Linux", vide: ui.t("libre") }[ui.d.contenu] ?? ui.d.nom) + (ui.mode === "cote" ? "  " + ui.go(ui.d.cote.taille - ui.place) : "") : ""; font { family: ui.police; pixelSize: 16 * ui.u; weight: Font.DemiBold } } }
                Rectangle { height: parent.height; radius: 18 * ui.u; color: ui.accent; width: Math.max(0, parent.width * barre.part - 2 * ui.u); anchors.right: parent.right; visible: width > 1; clip: true; Behavior on width { enabled: !tire.pressed; NumberAnimation { duration: 500; easing.type: Easing.InOutCubic } }
                    Text { anchors.centerIn: parent; color: "#fff"; text: "Bismo" + (ui.mode === "cote" ? "  " + ui.go(ui.place) : ""); font { family: ui.police; pixelSize: 16 * ui.u; weight: Font.DemiBold } } }
                MouseArea { id: tire; anchors.fill: parent; enabled: ui.mode === "cote" && !ui.pose; cursorShape: enabled ? Qt.SizeHorCursor : Qt.ArrowCursor; onPositionChanged: m => { const max = ui.d.cote.taille - ui.d.cote.min; ui.place = Math.max(30e9, Math.min(max, (1 - m.x / width) * ui.d.cote.taille)) } }
            }
            Choix { width: 560 * ui.u; texte: ui.t("nulle"); detail: ui.t("nulleP"); choisi: ui.mode === "essai"; actif: !ui.pose; onClic: ui.mode = "essai" }
            Choix { visible: !!ui.d && ui.d.contenu === "windows"; width: 560 * ui.u; texte: ui.t("cote"); detail: ui.d && ui.d.cote ? ui.t("coteP") : ui.d ? ui.d.raison : ""; choisi: ui.mode === "cote"; actif: !ui.pose && !!ui.d && !!ui.d.cote; onClic: ui.mode = "cote" }
            Choix { visible: !!ui.d; width: 560 * ui.u; texte: ui.t("tout"); detail: ui.d && ui.d.contenu === "vide" ? ui.t("toutVide") : ui.t("toutP"); choisi: ui.mode === "tout"; actif: !ui.pose; onClic: ui.mode = "tout" }
            Note { visible: ui.mode === "cote"; text: ui.t("garde") }
            actions: [ Bouton { plein: true; texte: ui.mode === "essai" ? ui.t("essayer") : ui.mode === "cote" ? ui.t("installerCote") : ui.t("suite"); onClic: parent.parent.parent.valider() }, Bouton { visible: !ui.pose && !!ui.disques && ui.disques.length > 1; texte: ui.t("disqueSuivant"); onClic: ui.disque = (ui.disque + 1) % ui.disques.length }, Bouton { texte: ui.t("retour"); onClic: ui.aller(2) } ]
        }
    }

    Component { id: effacer
        Question { // Entrée ne fait rien ici : effacer se clique
            titre: ui.t("vraiment")
            Rectangle {
                width: 580 * ui.u; height: al.height + 52 * ui.u; radius: 32 * ui.u; color: "#fff"
                Column { id: al; x: 28 * ui.u; y: 26 * ui.u; width: parent.width - 56 * ui.u; spacing: 8 * ui.u
                    Text { width: parent.width; wrapMode: Text.Wrap; text: (ui.d.contenu === "windows" ? "Windows" + ui.t("et") : "") + ui.go(ui.d.occupe) + ui.t("disparait"); color: "#17161f"; font { family: ui.police; pixelSize: 26 * ui.u; weight: Font.Bold } }
                    Text { width: parent.width; wrapMode: Text.Wrap; text: ui.t("disparaitP"); color: "#17161f"; lineHeight: 1.12; font { family: ui.police; pixelSize: 17 * ui.u; weight: Font.Medium } }
                    Item { width: 1; height: 8 * ui.u }
                    Row { spacing: 8 * ui.u
                        Bouton { plein: true; fond: "#5b32dd"; texte: ui.t("garder"); onClic: { ui.sur = false; ui.humeur = ""; ui.mode = ui.d.cote ? "cote" : "essai" } }
                        Bouton { plein: true; fond: "#b3193c"; texte: ui.t("efface"); onClic: { ui.sur = false; ui.commencer() } } }
                }
            }
        }
    }

    Component { id: qui
        Question {
            id: q
            premier: nom; titre: ui.t("qui"); texte: ui.t("quiP"); onSuite: valider()
            function valider() { if (!ui.prenom.trim()) { ui.souci = ui.t("manquePrenom"); ui.humeur = "souci"; nom.prendre() } else ui.aller(5) }
            Row { spacing: 22 * ui.u
                Portrait { width: 108 * ui.u; fichier: ui.photo; anchors.verticalCenter: parent.verticalCenter }
                Column { spacing: 6 * ui.u; Titre { text: ui.t("prenom"); topPadding: 0 } Champ { id: nom; width: 400 * ui.u; texte: ui.prenom; indice: ""; saisie.maximumLength: 40; onEcrit: { ui.prenom = texte; ui.souci = ""; ui.humeur = "" } onValide: q.valider() } } }
            Titre { text: ui.t("photo") }
            Grid { columns: 8; spacing: 12 * ui.u; Repeater { model: moteur.fichiers("/usr/share/plasma/avatars"); Portrait { required property string modelData; width: 60 * ui.u; fichier: modelData; bouton: true; choisi: ui.photo === modelData; onClic: ui.photo = modelData } } }
            Note { topPadding: 4 * ui.u; text: ui.souci || ui.t("photoP") }
            actions: [ Bouton { plein: true; texte: ui.t("suite"); onClic: q.valider() }, Bouton { texte: ui.t("retour"); onClic: ui.aller(3) } ]
        }
    }

    Component { id: motDePasse
        Question {
            id: q
            premier: m; titre: ui.t("mdp"); texte: ui.t("mdpP"); onSuite: valider()
            function valider() { if (!ui.mdp) { ui.souci = ui.t("manqueMdp"); m.prendre() } else ui.aller(6) }
            Binding { target: ui; property: "humeur"; value: ui.souci && !ui.mdp ? "souci" : m.saisie.activeFocus ? (m.montre ? "regarde" : "cache") : ""; when: ui.etape === 5; restoreMode: Binding.RestoreNone }
            Titre { text: ui.t("mdpChamp"); topPadding: 0 }
            Champ { id: m; secret: true; indice: ""; texte: ui.mdp; onEcrit: { ui.mdp = texte; ui.souci = "" } onValide: q.valider() }
            Note { topPadding: 4 * ui.u; text: ui.souci || ui.t("mdpRetiens") }
            actions: [ Bouton { plein: true; texte: ui.t("suite"); onClic: q.valider() }, Bouton { texte: ui.t("retour"); onClic: ui.aller(4) } ]
        }
    }

    Component { id: gouts
        Question {
            titre: ui.t("gout"); texte: ui.t("goutP"); onSuite: ui.aller(7)
            Titre { text: ui.t("ambiance"); topPadding: 0 }
            Row { spacing: 10 * ui.u; Repeater { model: [["auto", "heure"], ["clair", "clair"], ["sombre", "sombre"]]; Choix { required property var modelData; serre: true; implicitHeight: 54 * ui.u; texte: ui.t(modelData[1]); choisi: ui.ambiance === modelData[0]; onClic: ui.ambiance = modelData[0] } } }
            Titre { text: ui.t("fond") }
            Grid { columns: 4; spacing: 12 * ui.u
                Repeater { model: ["Bismo", "BismoVallee", "BismoGeode", "BismoTemple", "BismoPluie", "BismoKubi", "BismoBrume"]
                    Portrait { required property string modelData; width: 136 * ui.u; height: 78 * ui.u; radius: 16 * ui.u; bouton: true; dossier: "/usr/share/bismo/vignettes/"; fichier: modelData + (ui.ambiance === "sombre" ? "-sombre.jpg" : "-clair.jpg"); choisi: ui.fond === modelData; onClic: ui.fond = modelData } } }
            Titre { text: ui.t("horloge") }
            Row { spacing: 10 * ui.u; Repeater { model: ["lettres", "chiffres", "aiguilles"]; Choix { required property string modelData; serre: true; implicitHeight: 54 * ui.u; texte: ui.t(modelData); choisi: ui.horloge === modelData; onClic: ui.horloge = modelData } } }
            actions: [ Bouton { plein: true; texte: ui.t("suite"); onClic: ui.aller(7) }, Bouton { texte: ui.t("retour"); onClic: ui.aller(5) } ]
        }
    }

    Component { id: nomDuPc
        Question {
            id: q
            premier: n; titre: ui.t("pc"); texte: ui.t("pcP"); onSuite: valider()
            function valider() { if (!ui.pc.trim()) { ui.souci = ui.t("manquePc"); ui.humeur = "souci"; n.prendre() } else ui.terminer() }
            Component.onCompleted: if (!ui.pc) { ui.pc = ui.t("pcDe") + ui.prenom.trim(); n.texte = ui.pc; n.saisie.selectAll() }
            Titre { text: ui.t("pcChamp"); topPadding: 0 }
            Champ { id: n; texte: ui.pc; indice: ""; saisie.maximumLength: 40; onEcrit: { ui.pc = texte; ui.souci = ""; ui.humeur = "" } onValide: q.valider() }
            Note { topPadding: 4 * ui.u; text: ui.souci }
            actions: [ Bouton { plein: true; texte: ui.t("terminer"); onClic: q.valider() }, Bouton { texte: ui.t("retour"); onClic: ui.aller(6) } ]
        }
    }

    Component { id: fin
        Question {
            readonly property bool essai: ui.mode === "essai" && !ui.pose
            readonly property bool rate: ui.progres < 0
            readonly property bool prete: ui.installe
            titre: rate ? ui.t("rate") : essai ? ui.t("essaiPret") : !prete ? ui.t("presque") : ui.prenom.trim() ? ui.t("pretNom") + ui.prenom.trim() + "." : ui.t("pret")
            texte: rate ? ui.souci : essai ? ui.t("essaiP") : prete ? ui.t("pretP") : ui.t("presqueP")
            Rectangle { visible: !parent.parent.parent.essai && !parent.parent.parent.rate && !parent.parent.parent.prete; width: 460 * ui.u; height: 14 * ui.u; radius: height / 2; color: Qt.alpha(ui.encre, .14)
                Rectangle { height: parent.height; radius: height / 2; color: ui.accent; width: Math.max(height, parent.width * ui.progres / 100); Behavior on width { NumberAnimation { duration: 500 } } }
                Accessible.role: Accessible.ProgressBar; Accessible.name: Math.round(ui.progres) + " %" }
            actions: [ Bouton { visible: parent.parent.parent.essai || parent.parent.parent.rate; plein: true; texte: ui.t("bureau"); onClic: Qt.quit() },
                Bouton { visible: parent.parent.parent.prete && !parent.parent.parent.essai; plein: true; texte: ui.t("redemarrer"); onClic: demo ? Qt.quit() : moteur.lancer("redemarrer", ["systemctl", "reboot"]) },
                Bouton { visible: parent.parent.parent.essai; texte: ui.t("retour"); onClic: ui.aller(3) } ]
        }
    }

    // ---- toujours là : l'installation qui avance, et le son
    Rectangle {
        visible: ui.pose && ui.couleur; anchors { right: parent.right; rightMargin: 36 * ui.u; top: parent.top; topMargin: 32 * ui.u }
        width: ins.width + 44 * ui.u; height: 52 * ui.u; radius: height / 2; color: "#2a0f55"
        Row { id: ins; anchors.centerIn: parent; spacing: 14 * ui.u
            Text { anchors.verticalCenter: parent.verticalCenter; text: ui.copie ? ui.t("installe") : ui.t("installation"); color: "#fff"; font { family: ui.police; pixelSize: 17 * ui.u; weight: Font.DemiBold } }
            Rectangle { anchors.verticalCenter: parent.verticalCenter; width: 120 * ui.u; height: 8 * ui.u; radius: height / 2; color: Qt.rgba(1, 1, 1, .22); Rectangle { height: parent.height; radius: height / 2; color: "#5ff0c8"; width: parent.width * Math.min(1, Math.max(0, ui.progres) / 90); Behavior on width { NumberAnimation { duration: 500 } } } } }
    }
    Loader { id: son; source: "Son.qml" }
    Bouton { visible: ui.etape > 0 && son.status === Loader.Ready; x: ui.width * .072 - 22 * ui.u; y: 32 * ui.u; implicitHeight: 52 * ui.u; texte: son.item && son.item.muet ? (ui.langue === "fr" ? "Remettre le son" : "Unmute") : (ui.langue === "fr" ? "Couper le son" : "Mute"); onClic: son.item.muet = !son.item.muet }
}
