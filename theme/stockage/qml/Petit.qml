import QtQuick
import "../accueil"
// un bouton court, au bout d'une ligne
Rectangle {
    id: b
    property string texte
    property string aide
    property bool plein: false
    signal clic
    width: Math.max(84, m.implicitWidth + 32); height: 44; radius: 22; color: plein ? ui.accent : Qt.alpha(ui.encre, s.containsMouse ? .16 : .09)
    opacity: enabled ? 1 : .45
    activeFocusOnTab: true; Accessible.role: Accessible.Button; Accessible.name: texte; Accessible.description: aide; Accessible.onPressAction: clic(); Keys.onReturnPressed: clic(); Keys.onSpacePressed: clic()
    Text { id: m; anchors.centerIn: parent; text: b.texte; color: b.plein ? "#fff" : ui.encre; font { family: ui.police; pixelSize: 15; weight: Font.DemiBold } }
    MouseArea { id: s; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: b.clic() }
    Halo {}
}
