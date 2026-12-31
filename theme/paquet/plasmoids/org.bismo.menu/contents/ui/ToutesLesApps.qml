import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC
import org.kde.plasma.private.kicker as Kicker

// Toutes les apps, en plein écran : un champ, des groupes, de grandes icônes
Kicker.DashboardWindow {
    id: f
    required property var menu
    readonly property var favoris: menu.racine.favoritesModel
    readonly property string police: Kirigami.Theme.defaultFont.family
    property var apps: []
    property var groupes: []
    property string groupe: ""
    property bool eveillee: false
    property var repos: null
    readonly property var montrees: {
        const q = simple(champ.text.trim());
        if (!q) return apps.filter(a => !groupe || a.groupes.includes(groupe));
        const note = a => { const n = simple(a.nom); return n.startsWith(q) ? 0 : n.split(/[\s\-']/).some(m => m.startsWith(q)) ? 1 : n.includes(q) ? 2 : simple(a.detail).includes(q) ? 3 : 9 };
        return apps.map(a => [note(a), a]).filter(x => x[0] < 9).sort((x, y) => x[0] - y[0]).map(x => x[1]);
    }
    function simple(t) { return t.normalize("NFD").replace(/[\u0300-\u036f]/g, "").replace(/’/g, "'").toLowerCase() }

    backgroundColor: "transparent"
    title: "Toutes les apps"

    function ouvrir() { champ.text = ""; groupe = ""; eveillee = false; repos = null; relire(); grille.positionViewAtBeginning(); grille.currentIndex = -1; if (!visible) toggle(); champ.forceActiveFocus() }
    function fermer() { if (visible) toggle() }
    function lancer(a) { if (a && a.modele.trigger(a.rang, "", null) !== false) fermer() }
    onKeyEscapePressed: { if (menuApp.visible) menuApp.close(); else if (champ.text) champ.text = ""; else if (groupe) groupe = ""; else fermer() }

    // une app présente dans deux groupes n'apparaît qu'une fois
    function relire() {
        const t = {}, noms = [];
        for (let g = 0; g < lecture.count; g++) {
            const e = lecture.objectAt(g);
            if (!e || !e.count) continue;
            noms.push(e.nom);
            for (let i = 0; i < e.count; i++) {
                const a = e.objectAt(i), cle = a.cible || a.nom;
                if (t[cle]) t[cle].groupes.push(e.nom);
                else t[cle] = { nom: a.nom, detail: a.detail, icone: a.icone, cible: a.cible, modele: e.model, rang: i, groupes: [e.nom] };
            }
        }
        groupes = noms;
        apps = Object.values(t).sort((a, b) => a.nom.localeCompare(b.nom));
    }

    mainItem: Item {
        id: fond
        width: f.width; height: f.height
        Instantiator {
            id: lecture
            model: f.menu.racine
            delegate: Instantiator {
                required property int index
                readonly property string nom: f.menu.racine.labelForRow(index)
                model: f.menu.racine.modelForRow(index)
                delegate: QtObject {
                    required property var model
                    readonly property string nom: model.display ?? ""
                    readonly property string detail: model.description ?? ""
                    readonly property var icone: model.decoration
                    readonly property string cible: model.favoriteId ?? ""
                }
            }
        }
        Connections { target: f.menu.racine; function onRefreshed() { if (f.visible) Qt.callLater(f.relire) } }

        Rectangle {
            anchors.fill: parent
            gradient: Gradient { GradientStop { position: 0; color: "#fa1d1836" } GradientStop { position: 1; color: "#fa141026" } }
        }
        HoverHandler { onPointChanged: { const g = point.scenePosition; if (!hovered || f.eveillee) return; if (f.repos === null) f.repos = g; else if (Math.abs(g.x - f.repos.x) + Math.abs(g.y - f.repos.y) > 2) f.eveillee = true } }
        // cliquer à côté referme
        MouseArea { anchors.fill: parent; onClicked: f.fermer() }

        Item {
            id: scene
            anchors.fill: parent
            opacity: f.visible ? 1 : 0; scale: f.visible ? 1 : 1.04
            Behavior on opacity { NumberAnimation { duration: Kirigami.Units.longDuration } }
            Behavior on scale { NumberAnimation { duration: Kirigami.Units.longDuration * 1.5; easing.type: Easing.OutCubic } }

            Rectangle {
                id: barre
                width: 520; height: 64; radius: 26; color: Qt.rgba(1, 1, 1, .1)
                anchors { top: parent.top; topMargin: Math.round(parent.height * .06); horizontalCenter: parent.horizontalCenter }
                MouseArea { anchors.fill: parent; onClicked: champ.forceActiveFocus() }
                Kubi {
                    id: kubi
                    x: 10; anchors.verticalCenter: parent.verticalCenter; vivant: f.visible
                    humeur: f.montrees.length === 0 && champ.text.trim() ? "souci" : "calme"
                    regard: champ.text ? Math.min(1, -.2 + champ.cursorPosition / 16) : 0
                }
                TextInput {
                    id: champ
                    HoverHandler { cursorShape: Qt.IBeamCursor }
                    anchors { left: kubi.right; leftMargin: 12; right: effacer.visible ? effacer.left : parent.right; rightMargin: 12; top: parent.top; bottom: parent.bottom }
                    verticalAlignment: TextInput.AlignVCenter; clip: true; focus: true; selectByMouse: true
                    color: "#fff"; selectionColor: "#5b32dd"; selectedTextColor: "#fff"
                    font { family: f.police; pixelSize: 20; weight: Font.Medium }
                    Accessible.role: Accessible.EditableText
                    Accessible.name: "Chercher une app"
                    onTextChanged: { grille.positionViewAtBeginning(); grille.currentIndex = text.trim() && f.montrees.length ? 0 : -1 }
                    Keys.onPressed: e => {
                        if (e.key === Qt.Key_Down && f.montrees.length) { if (grille.currentIndex < 0) grille.currentIndex = 0; grille.forceActiveFocus() }
                        else if ((e.key === Qt.Key_Return || e.key === Qt.Key_Enter) && f.montrees.length && text.trim()) f.lancer(f.montrees[Math.max(0, grille.currentIndex)])
                        else return
                        e.accepted = true
                    }
                    Text { anchors.fill: parent; verticalAlignment: Text.AlignVCenter; visible: !champ.text; text: "Chercher une app"; color: "#cbc7e0"; font: champ.font }
                }
                Bouton { id: effacer; anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter } visible: champ.text; texte: "Effacer"; onClic: { champ.text = ""; champ.forceActiveFocus() } }
            }

            // les groupes ; pendant une recherche, on cherche partout
            Flow {
                id: rangee
                readonly property var noms: [""].concat(f.groupes)
                anchors { top: barre.bottom; topMargin: 20; horizontalCenter: parent.horizontalCenter }
                width: Math.min(parent.width - 96, mesure.implicitWidth); spacing: 4
                opacity: champ.text.trim() ? .35 : 1; enabled: !champ.text.trim()
                Repeater { model: rangee.noms; Pastille { required property string modelData; texte: modelData || "Tout"; choisie: f.groupe === modelData; onClic: { f.groupe = modelData; grille.currentIndex = -1; grille.positionViewAtBeginning(); champ.forceActiveFocus() } } }
            }
            Row { id: mesure; opacity: 0; enabled: false; z: -1; spacing: 4; Repeater { model: rangee.noms; Pastille { required property string modelData; texte: modelData || "Tout" } } }

            GridView {
                id: grille
                readonly property int colonnes: Math.max(3, Math.min(8, Math.floor((parent.width - 96) / 176)))
                anchors { top: rangee.bottom; topMargin: 24; bottom: parent.bottom; bottomMargin: 24; horizontalCenter: parent.horizontalCenter }
                width: colonnes * cellWidth; cellWidth: 176; cellHeight: 178
                clip: true; boundsBehavior: Flickable.StopAtBounds; currentIndex: -1; keyNavigationEnabled: true
                highlightMoveDuration: Kirigami.Units.shortDuration
                model: f.montrees
                PC.ScrollBar.vertical: PC.ScrollBar { policy: grille.contentHeight > grille.height ? PC.ScrollBar.AsNeeded : PC.ScrollBar.AlwaysOff }
                MouseArea { z: -1; width: grille.width; height: Math.max(grille.height, grille.contentHeight); parent: grille.contentItem; onClicked: f.fermer() }
                delegate: Tuile {
                    required property int index
                    required property var modelData
                    width: grille.cellWidth; height: grille.cellHeight; cote: 96; taille: 16; lignes: 2; eveillee: f.eveillee
                    rang: index % grille.colonnes + Math.floor(index / grille.colonnes); ouverte: f.visible
                    nom: modelData.nom; icone: modelData.icone
                    actif: GridView.isCurrentItem && (grille.activeFocus || champ.text.trim() !== "")
                    onOuvrir: f.lancer(modelData)
                    onOptions: menuApp.montrer(this, modelData.cible)
                }
                Keys.onPressed: e => {
                    if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) f.lancer(f.montrees[currentIndex])
                    else if (e.key === Qt.Key_Up && currentIndex < colonnes) { if (!champ.text.trim()) currentIndex = -1; champ.forceActiveFocus() }
                    else if (e.text && e.text >= " " && !(e.modifiers & (Qt.ControlModifier | Qt.AltModifier))) { champ.forceActiveFocus(); champ.insert(champ.length, e.text) }
                    else return
                    e.accepted = true
                }
            }
            Text {
                visible: f.montrees.length === 0 && champ.text.trim(); anchors { top: rangee.bottom; topMargin: 56; horizontalCenter: parent.horizontalCenter }
                text: "Aucune app ne correspond sur ce PC."; color: "#e6e3f3"; font { family: f.police; pixelSize: 18; weight: Font.Medium }
            }
        }
        MenuFavoris { id: menuApp; favoris: f.favoris }
    }
}
