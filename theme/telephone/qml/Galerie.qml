import QtQuick
import "../accueil"
// La galerie du téléphone, vue d'ici. Un clic choisit, un double clic télécharge et ouvre. Les photos restent là-bas tant qu'on ne les prend pas.
Item {
    id: g
    property var prises: ({})
    property int combien: 0
    property int depuis: -1 // dernier clic, pour prendre une suite avec Maj
    signal retour
    function vider() { prises = ({}); combien = 0; depuis = -1 }
    function prendre(k, suite) {
        const p = Object.assign({}, prises), l = ui.photos
        if (suite && depuis >= 0) for (let i = Math.min(depuis, k); i <= Math.max(depuis, k); i++) p[l[i].id] = true
        else if (p[l[k].id]) delete p[l[k].id]; else p[l[k].id] = true
        depuis = k; prises = p; combien = Object.keys(p).length
    }
    Connections { target: ui; function onPhotosChanged() { const la = new Set(ui.photos.map(p => String(p.id))), p = {}; for (const k in g.prises) if (la.has(k)) p[k] = true; g.prises = p; g.combien = Object.keys(p).length; g.depuis = -1; voir.restart() } }
    onVisibleChanged: if (visible) { voir.restart(); grille.forceActiveFocus() }

    // on ne demande que les miniatures qu'on regarde
    Timer { id: voir; interval: 140; onTriggered: if (g.visible) ui.miniatures(Math.floor(grille.contentY / grille.cellHeight) * grille.colonnes, Math.ceil(grille.height / grille.cellHeight + 2) * grille.colonnes) }

    Item {
        id: haut; x: 30; width: parent.width - 60; height: 84
        Action { id: r; anchors.verticalCenter: parent.verticalCenter; trait: "M15 5l-7 7l7 7"; texte: ui.t("retour"); onClic: g.retour() }
        Text { anchors { left: r.right; leftMargin: 20; verticalCenter: parent.verticalCenter; right: actions.left; rightMargin: 16 } elide: Text.ElideRight; text: g.combien ? ui.t(g.combien > 1 ? "choisies" : "choisie", g.combien) : ui.t("galerie"); color: ui.encre; font { family: ui.police; pixelSize: 24; weight: Font.Bold } Accessible.role: Accessible.Heading }
        Row {
            id: actions; spacing: 8; anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            Bouton { visible: g.combien > 0; implicitHeight: 46; texte: ui.t("aucune"); onClic: g.vider() }
            Action { visible: g.combien > 0 && ui.tel && ui.tel.la; plein: true; trait: ui.traits.prendre; texte: ui.t("telecharger"); onClic: { ui.telecharger(Object.keys(g.prises), false); g.vider() } }
            Action { visible: !g.combien; trait: ui.traits.dossier; texte: ui.t("dossier"); onClic: moteur.lancer("ouvrir", ["sh", "-c", "mkdir -p \"$1\" && xdg-open \"$1\"", "sh", ui.e.dossier]) }
        }
    }
    GridView {
        id: grille
        readonly property int colonnes: Math.max(3, Math.floor(width / 168))
        anchors { top: haut.bottom; bottom: parent.bottom; left: parent.left; right: parent.right; leftMargin: 30; rightMargin: 20 }
        cellWidth: Math.floor(width / colonnes); cellHeight: cellWidth; clip: true; boundsBehavior: Flickable.StopAtBounds; cacheBuffer: 400; bottomMargin: 24
        model: ui.photos.length; activeFocusOnTab: true; keyNavigationEnabled: true
        onContentYChanged: voir.start()
        onColonnesChanged: voir.restart()
        Keys.onSpacePressed: if (currentIndex >= 0) g.prendre(currentIndex, false)
        Keys.onReturnPressed: if (currentIndex >= 0) ui.telecharger([ui.photos[currentIndex].id], true)
        delegate: Item {
            id: c
            required property int index
            readonly property var photo: ui.photos[index] || ({ id: -1, nom: "" })
            readonly property bool prise: !!g.prises[photo.id]
            width: grille.cellWidth; height: grille.cellHeight
            Accessible.role: Accessible.CheckBox; Accessible.name: photo.nom; Accessible.checked: prise; Accessible.onPressAction: g.prendre(index, false)
            Item {
                anchors { fill: parent; rightMargin: 10; bottomMargin: 10 } scale: c.prise ? .9 : s.pressed ? .97 : 1; Behavior on scale { NumberAnimation { duration: 160; easing.type: Easing.OutBack } }
                Vue { anchors.fill: parent; photo: c.photo; rayon: 20 }
                Rectangle { anchors { fill: parent; margins: -4 } radius: 24; color: "transparent"; border { width: 4; color: ui.accent } visible: c.prise }
                Rectangle { anchors { right: parent.right; top: parent.top; margins: 8 } width: 28; height: 28; radius: 14; color: c.prise ? ui.accent : "#66000000"; border { width: 2; color: "#fff" } visible: c.prise || s.containsMouse
                    Trait { anchors.centerIn: parent; width: 16; height: 16; epais: 3.4; d: "M5 12.500l4.500 4.500L19 7.500"; couleur: "#fff"; visible: c.prise } }
                Rectangle { anchors { fill: parent; margins: -3 } radius: 23; color: "transparent"; border { width: 2; color: ui.encre } visible: ui.clavier && grille.activeFocus && grille.currentIndex === c.index }
            }
            MouseArea { id: s; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                onClicked: m => { grille.currentIndex = c.index; g.prendre(c.index, m.modifiers & Qt.ShiftModifier) }
                onDoubleClicked: { if (c.prise) g.prendre(c.index, false); ui.telecharger([c.photo.id], true) } }
        }
    }
    Text { visible: !ui.photos.length; anchors.centerIn: grille; width: 420; wrapMode: Text.WordWrap; horizontalAlignment: Text.AlignHCenter; lineHeight: 1.3; text: ui.t(ui.refus ? "refus" : "vide"); color: ui.gris; font { family: ui.police; pixelSize: 17 } }
    Shortcut { sequence: "Escape"; enabled: g.visible; onActivated: g.combien ? g.vider() : g.retour() }
    Shortcut { sequence: "Ctrl+A"; enabled: g.visible; onActivated: { const p = {}; for (const x of ui.photos) p[x.id] = true; g.prises = p; g.combien = ui.photos.length } }
}
