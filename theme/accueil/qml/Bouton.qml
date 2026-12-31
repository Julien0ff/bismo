import QtQuick
// plein : l'action de l'écran. Sinon un simple mot à cliquer.
Rectangle {
    id: b
    property string texte
    property bool plein: false
    property color fond: ui.accent
    signal clic
    readonly property bool dessus: souris.containsMouse
    implicitHeight: 60 * ui.u; implicitWidth: mot.implicitWidth + (plein ? 68 : 44) * ui.u; radius: height / 2
    color: plein ? fond : Qt.alpha(ui.encre, dessus ? .1 : 0)
    scale: souris.pressed ? .96 : 1
    Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
    Behavior on color { ColorAnimation { duration: 120 } }
    activeFocusOnTab: true
    Accessible.role: Accessible.Button; Accessible.name: texte; Accessible.onPressAction: clic()
    Keys.onReturnPressed: clic(); Keys.onEnterPressed: clic(); Keys.onSpacePressed: clic()
    Text { id: mot; anchors.centerIn: parent; text: b.texte; color: b.plein ? "#fff" : ui.encre; font { family: ui.police; pixelSize: 19 * ui.u; weight: Font.DemiBold } }
    MouseArea { id: souris; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: b.clic() }
    Halo {}
}
