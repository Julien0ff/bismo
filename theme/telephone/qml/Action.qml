import QtQuick
import "../accueil"
// un bouton avec son icône
Rectangle {
    id: b
    property string trait
    property string texte
    property bool plein: false
    signal clic
    readonly property color dessin: plein ? "#fff" : ui.encre
    width: r.width + 40; height: 46; radius: 23; color: plein ? ui.accent : s.containsMouse ? Qt.darker(ui.creux, 1.05) : ui.creux
    scale: s.pressed ? .96 : 1; Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
    activeFocusOnTab: true; Accessible.role: Accessible.Button; Accessible.name: texte; Accessible.onPressAction: clic(); Keys.onReturnPressed: clic(); Keys.onSpacePressed: clic()
    Row { id: r; anchors.centerIn: parent; spacing: 9
        Trait { d: b.trait; couleur: b.dessin; width: 20; height: 20; epais: 2.2; anchors.verticalCenter: parent.verticalCenter }
        Text { text: b.texte; color: b.dessin; anchors.verticalCenter: parent.verticalCenter; font { family: ui.police; pixelSize: 16; weight: Font.DemiBold } } }
    MouseArea { id: s; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: b.clic() }
    Halo {}
}
