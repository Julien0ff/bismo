import QtQuick

// Surface à cliquer : souris, clavier et lecteur d'écran d'un coup
Rectangle {
    id: b
    property string nom
    property bool coche: false
    property bool cochable: false
    readonly property bool dessus: z.containsMouse
    signal clic
    color: Qt.rgba(1, 1, 1, dessus ? .14 : 0)
    activeFocusOnTab: true
    border.width: activeFocus && clavier ? 3 : 0; border.color: "#b7a2ff"
    property bool clavier: false
    onActiveFocusChanged: clavier = activeFocus && !z.pressed
    Behavior on color { ColorAnimation { duration: 140 } }
    scale: z.pressed ? .97 : 1
    Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutBack } }
    Accessible.role: cochable ? Accessible.CheckBox : Accessible.Button
    Accessible.name: nom
    Accessible.checkable: cochable
    Accessible.checked: coche
    Accessible.onPressAction: clic()
    Keys.onReturnPressed: clic()
    Keys.onEnterPressed: clic()
    Keys.onSpacePressed: clic()
    MouseArea { id: z; anchors.fill: parent; hoverEnabled: true; onClicked: b.clic() }
}
