import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.coreaddons as KCoreAddons
import org.kde.plasma.components as PC
import org.kde.plasma.plasma5support as P5
import org.kde.plasma.private.sessions as Sessions

FocusScope {
    id: p
    required property var menu
    readonly property string police: Kirigami.Theme.defaultFont.family
    readonly property bool cherche: champ.text.trim() !== ""
    property int choix: 0
    property var trouves: null
    readonly property int nTrouves: trouves ? trouves.count : 0
    property bool rien: false
    readonly property var favoris: menu.racine.favoritesModel

    Layout.preferredWidth: 656; Layout.minimumWidth: 656; Layout.maximumWidth: 656
    Layout.preferredHeight: 664; Layout.minimumHeight: 420; Layout.maximumHeight: 664
    focus: true

    // une souris immobile sous la liste ne doit pas changer le choix fait au clavier
    property var souris: null
    function aBouge(g) { const b = souris !== null && (Math.abs(g.x - souris.x) > 2 || Math.abs(g.y - souris.y) > 2); if (b || souris === null) souris = g; return b }
    property bool eveillee: false
    property var repos: null
    HoverHandler { onPointChanged: { const g = point.scenePosition; if (!hovered || p.eveillee) return; if (p.repos === null) p.repos = g; else if (Math.abs(g.x - p.repos.x) + Math.abs(g.y - p.repos.y) > 2) p.eveillee = true } }
    property int vue: 0 // change à chaque ouverture : une nouvelle photo garde la même adresse, il faut la relire
    function fermer() { menu.expanded = false }
    function lancer(modele, rang) { if (modele && modele.trigger(rang, "", null) !== false) fermer() }
    function relire() { trouves = menu.recherche.count > 0 ? menu.recherche.modelForRow(0) : null; choix = 0 }

    Connections {
        target: p.menu
        function onExpandedChanged() {
            p.eveillee = false; p.repos = null;
            if (p.menu.expanded) { p.vue++; champ.forceActiveFocus() }
            else { champ.text = ""; page.contentY = 0; grille.currentIndex = -1 }
        }
    }
    Connections {
        target: p.menu.recherche
        function onCountChanged() { p.relire() }
        function onQueryingChanged() { p.relire() }
    }
    Component.onCompleted: { champ.forceActiveFocus(); commande.connectSource(voirMaj) }
    onVueChanged: commande.connectSource(voirMaj)

    // Kubi ne s'inquiète qu'après un vrai silence, pas pendant que la recherche tourne
    readonly property bool vide: cherche && nTrouves === 0
    onVideChanged: { rien = false; if (vide) silence.restart(); else silence.stop() }
    Timer { id: silence; interval: 450; onTriggered: p.rien = true }

    Sessions.SessionManagement { id: session }
    KCoreAddons.KUser { id: moi }
    P5.DataSource { id: commande; engine: "executable"; onNewData: (s, d) => { if (s === p.voirMaj) p.maj = d["exit code"] === 0; disconnectSource(s) } }
    // une mise à jour prête se signale ici, sans jamais couper le travail en cours
    readonly property string voirMaj: "grep -q '\"etat\": \"prete\"' /var/lib/bismo/maj/etat.json"
    property bool maj: false

    ColumnLayout {
        anchors.fill: parent; anchors.margins: 4; spacing: 6

        Rectangle {
            Layout.fillWidth: true; implicitHeight: 64; radius: 26; color: Qt.rgba(1, 1, 1, .1)
            Kubi {
                id: kubi
                x: 10; anchors.verticalCenter: parent.verticalCenter; vivant: p.menu.expanded
                humeur: p.rien ? "souci" : p.nTrouves > 0 && /[0-9]\s*[-+*\/x×÷^]\s*[0-9]/.test(champ.text) ? "content" : "calme"
                regard: p.cherche ? Math.min(1, -.2 + champ.cursorPosition / 16) : 0
            }
            TextInput {
                id: champ
                HoverHandler { cursorShape: Qt.IBeamCursor }
                anchors { left: kubi.right; leftMargin: 12; right: effacer.visible ? effacer.left : parent.right; rightMargin: 12; top: parent.top; bottom: parent.bottom }
                verticalAlignment: TextInput.AlignVCenter; clip: true; focus: true; selectByMouse: true
                color: "#fff"; selectionColor: "#5b32dd"; selectedTextColor: "#fff"
                font { family: p.police; pixelSize: 20; weight: Font.Medium }
                Accessible.role: Accessible.EditableText
                Accessible.name: "Rechercher"
                onTextChanged: { p.menu.recherche.query = text; p.choix = 0; p.souris = null; page.contentY = 0 }
                Keys.onPressed: e => {
                    if (e.key === Qt.Key_Escape) { if (text) text = ""; else p.fermer(); e.accepted = true }
                    else if (e.key === Qt.Key_Down) {
                        if (p.cherche) p.choix = Math.min(p.nTrouves - 1, p.choix + 1)
                        else { grille.currentIndex = 0; grille.forceActiveFocus() }
                        e.accepted = true
                    } else if (e.key === Qt.Key_Up) { p.choix = Math.max(0, p.choix - 1); e.accepted = true }
                    else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) { if (p.nTrouves > 0) p.lancer(p.trouves, p.choix); e.accepted = true }
                }
                Text {
                    anchors.fill: parent; verticalAlignment: Text.AlignVCenter; visible: !champ.text; elide: Text.ElideRight
                    text: "Une app, un fichier, un réglage, un calcul"; color: "#cbc7e0"; font: champ.font
                }
            }
            Bouton { id: effacer; anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter } visible: champ.text; texte: "Effacer"; onClic: { champ.text = ""; champ.forceActiveFocus() } }
        }

        Flickable {
            id: page
            Layout.fillWidth: true; Layout.fillHeight: true; clip: true
            contentHeight: contenu.implicitHeight; boundsBehavior: Flickable.StopAtBounds
            PC.ScrollBar.vertical: PC.ScrollBar { policy: page.contentHeight > page.height ? PC.ScrollBar.AsNeeded : PC.ScrollBar.AlwaysOff }

            Column {
                id: contenu
                width: page.width - (page.contentHeight > page.height ? 14 : 0)

                // accueil : favoris et derniers fichiers
                Column {
                    width: parent.width; visible: !p.cherche
                    Item {
                        width: parent.width; height: 44
                        Text { x: 12; anchors.verticalCenter: parent.verticalCenter; text: "Favoris"; color: "#fff"; font { family: p.police; pixelSize: 16; weight: Font.Bold } }
                        Bouton { anchors { right: parent.right; rightMargin: 4 } texte: "Toutes les apps"; onClic: { p.fermer(); p.menu.montrerTout() } }
                    }
                    GridView {
                        id: grille
                        width: parent.width; height: Math.min(2, Math.ceil(count / 6)) * cellHeight
                        cellWidth: Math.floor(width / 6); cellHeight: 110; interactive: false; clip: true
                        currentIndex: -1; keyNavigationEnabled: true
                        model: p.favoris
                        delegate: Tuile { eveillee: p.eveillee; rang: index % 6 + Math.floor(index / 6) * 2; ouverte: p.menu.expanded
                            required property int index
                            required property var model
                            width: grille.cellWidth; height: grille.cellHeight
                            nom: model.display ?? ""; icone: model.decoration
                            actif: grille.activeFocus && GridView.isCurrentItem
                            onOuvrir: p.lancer(p.favoris, index)
                            onOptions: menuApp.montrer(this, model.favoriteId)
                        }
                        Keys.onPressed: e => {
                            if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) p.lancer(p.favoris, currentIndex)
                            else if (e.key === Qt.Key_Escape || (e.key === Qt.Key_Up && currentIndex < 6)) { currentIndex = -1; champ.forceActiveFocus() }
                            else if (e.text && e.text >= " " && !(e.modifiers & (Qt.ControlModifier | Qt.AltModifier))) { currentIndex = -1; champ.forceActiveFocus(); champ.insert(champ.length, e.text) }
                            else return
                            e.accepted = true
                        }
                    }
                    Item {
                        width: parent.width; height: 52
                        Text { x: 12; anchors { verticalCenter: parent.verticalCenter; verticalCenterOffset: 4 } text: "Reprendre"; color: "#fff"; font { family: p.police; pixelSize: 16; weight: Font.Bold } }
                    }
                    Repeater {
                        model: p.menu.recents
                        Ligne {
                            required property int index
                            required property var model
                            width: contenu.width; visible: index < 3; height: visible ? implicitHeight : 0
                            nom: model.display ?? ""; detail: model.description ?? ""; icone: model.decoration
                            onOuvrir: p.lancer(p.menu.recents, index)
                        }
                    }
                    Text {
                        visible: p.menu.recents.count === 0; x: 12; width: parent.width - 24; wrapMode: Text.Wrap
                        text: "Les fichiers que tu ouvres se retrouvent ici."; color: "#cbc7e0"; font { family: p.police; pixelSize: 15 }
                    }
                }

                // résultats
                Column {
                    width: parent.width; visible: p.cherche; spacing: 4; topPadding: 8
                    Text { visible: p.rien; x: 14; topPadding: 8; text: "Je n’ai rien trouvé sur ce PC."; color: "#e6e3f3"; font { family: p.police; pixelSize: 17 } }
                    Repeater {
                        model: p.cherche ? p.trouves : null
                        Ligne {
                            id: resultat
                            required property int index
                            required property var model
                            width: contenu.width; deuxLignes: true; choisi: index === p.choix
                            nom: model.display ?? ""; detail: model.description || model.group || ""; action: /calculat|conver/i.test(model.group ?? "") ? "Copier" : "Ouvrir"; icone: model.decoration
                            onOuvrir: p.lancer(p.trouves, index)
                            onSurvol: g => { if (p.aBouge(g)) p.choix = index }
                            onChoisiChanged: if (choisi) { if (y < page.contentY) page.contentY = Math.max(0, y - 8); else if (y + height > page.contentY + page.height) page.contentY = y + height - page.height }
                        }
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true; Layout.leftMargin: 12; spacing: 8
            Rectangle {
                id: photo
                implicitWidth: 40; implicitHeight: 40; radius: 20; color: "#5ff0c8"
                Accessible.role: Accessible.Button; Accessible.name: "Changer ma photo de profil"
                // la photo du compte, sinon l'initiale. Un clic ouvre la page du compte
                Kirigami.ShadowedImage { id: portrait; anchors.fill: parent; radius: 20; color: "transparent"; source: moi.faceIconUrl.toString() ? moi.faceIconUrl + "?" + p.vue : ""; sourceSize: Qt.size(160, 160); fillMode: Image.PreserveAspectCrop; visible: status === Image.Ready }
                Rectangle { anchors { fill: parent; margins: -3 } radius: width / 2; color: "transparent"; border { width: 2; color: "#b7a2ff" } visible: surPhoto.hovered }
                HoverHandler { id: surPhoto; cursorShape: Qt.PointingHandCursor }
                TapHandler { onTapped: { p.fermer(); commande.connectSource("systemsettings kcm_users") } }
                Text { visible: !portrait.visible; anchors.centerIn: parent; text: nomUtilisateur.text.charAt(0).toUpperCase(); color: "#0b3f35"; font { family: p.police; pixelSize: 17; weight: Font.Bold } }
            }
            Text { id: nomUtilisateur; Layout.fillWidth: true; Layout.leftMargin: 4; elide: Text.ElideRight; text: moi.fullName || moi.loginName; textFormat: Text.PlainText; color: "#fff"; font { family: p.police; pixelSize: 16; weight: Font.DemiBold } }
            Bouton { visible: p.maj; aide: "Installer la mise à jour"; trait: "M19.5 12a7.5 7.5 0 1 1-2.2-5.3L19.5 9M19.5 4.5V9H15"; onClic: { p.fermer(); commande.connectSource("bismo-mises-a-jour") }
                Rectangle { x: parent.width - 13; y: 5; width: 8; height: 8; radius: 2; rotation: 14; antialiasing: true; color: "#5ff0c8" } }
            Bouton { aide: "Clair ou sombre"; trait: "M12 8a4 4 0 1 0 0 8a4 4 0 0 0 0-8M12 2.5v1.5M12 20v1.5M2.5 12h1.5M20 12h1.5M5.3 5.3l1 1M17.7 17.7l1 1M5.3 18.7l1-1M17.7 6.3l1-1"; onClic: commande.connectSource("bismo-theme basculer") }
            Bouton { aide: "Verrouiller"; trait: "M7.5 11V8.5a4.5 4.5 0 0 1 9 0V11M7 11h10a2 2 0 0 1 2 2v5a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2v-5a2 2 0 0 1 2-2z"; onClic: { p.fermer(); session.lock() } }
            Bouton { aide: "Éteindre"; trait: "M12 4v8M7.5 7a7.5 7.5 0 1 0 9 0"; onClic: { p.fermer(); session.requestLogoutPrompt() } }
        }
    }

    MenuFavoris { id: menuApp; favoris: p.favoris }
}
