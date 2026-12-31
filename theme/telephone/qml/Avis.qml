import QtQuick
import "../accueil"
// une notification du téléphone : on l'efface, ou on y répond
Item {
    id: a
    required property var modelData
    property bool ecrit: false
    height: corps.height + 20
    Item {
        id: image; width: 44; height: 44; y: 10
        Rectangle { anchors.fill: parent; radius: 14; color: ["#f0459f", "#d9822b", "#1fa883", "#369df5", "#8653f0"][a.modelData.app.length % 5]; visible: im.status !== Image.Ready
            Text { anchors.centerIn: parent; text: a.modelData.app.charAt(0); color: "#fff"; font { family: ui.police; pixelSize: 19; weight: Font.Bold } } }
        Image { id: im; anchors.fill: parent; visible: false; asynchronous: true; sourceSize: Qt.size(96, 96); source: a.modelData.image ? "file://" + a.modelData.image : "" }
        Coins { anchors.fill: parent; image: im; rayon: 14; visible: im.status === Image.Ready }
    }
    Column {
        id: corps; x: 58; y: 9; width: parent.width - 58 - 84
        Text { width: parent.width; elide: Text.ElideRight; textFormat: Text.PlainText; text: a.modelData.titre || a.modelData.app; color: ui.encre; font { family: ui.police; pixelSize: 16; weight: Font.DemiBold } }
        Text { width: parent.width; wrapMode: Text.WordWrap; maximumLineCount: 2; elide: Text.ElideRight; textFormat: Text.PlainText; text: a.modelData.texte; visible: text; color: ui.gris; font { family: ui.police; pixelSize: 15 } }
        Item {
            width: parent.width; height: 52; visible: a.ecrit
            Rectangle { y: 9; width: parent.width; height: 42; radius: 21; color: ui.creux
                TextInput { id: champ; anchors { fill: parent; leftMargin: 18; rightMargin: 18 } verticalAlignment: TextInput.AlignVCenter; clip: true; color: ui.encre; selectionColor: ui.accent; font { family: ui.police; pixelSize: 15 }
                    Accessible.name: ui.t("ecris"); Keys.onEscapePressed: a.ecrit = false
                    onAccepted: if (text.trim()) { ui.faire("repondre", [a.modelData.id], text.trim()); text = ""; a.ecrit = false } }
                Text { anchors { left: parent.left; leftMargin: 18; verticalCenter: parent.verticalCenter } visible: !champ.text; text: ui.t("ecris"); color: ui.gris; font { family: ui.police; pixelSize: 15 } } }
        }
    }
    component Rond: Item {
        id: r
        property string d; property string nom; signal clic
        width: 38; height: 38; activeFocusOnTab: true; Accessible.role: Accessible.Button; Accessible.name: nom; Keys.onReturnPressed: clic(); Keys.onSpacePressed: clic()
        Rectangle { anchors.fill: parent; radius: 19; color: ui.creux; opacity: s.containsMouse || r.activeFocus ? 1 : 0; Behavior on opacity { NumberAnimation { duration: 120 } } }
        Trait { d: r.d; width: 20; height: 20; anchors.centerIn: parent; couleur: ui.gris }
        MouseArea { id: s; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: r.clic() }
    }
    Row { anchors.right: parent.right; y: 12; spacing: 2; layoutDirection: Qt.RightToLeft
        Rond { d: ui.traits.fermer; nom: ui.t("fermer"); onClic: ui.faire("fermer", [a.modelData.id]) }
        Rond { visible: a.modelData.repondre; d: ui.traits.retour; nom: ui.t("repondre"); onClic: { a.ecrit = !a.ecrit; if (a.ecrit) champ.forceActiveFocus() } } }
}
