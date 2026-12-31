import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC

// Bouton texte (en capsule) ou rond avec une icône au trait
Item {
    id: b
    property string texte
    property string trait
    property string aide: texte
    signal clic
    implicitWidth: trait ? 48 : t.implicitWidth + 28
    implicitHeight: trait ? 48 : 44
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: aide
    Accessible.onPressAction: clic()
    Keys.onReturnPressed: clic()
    Keys.onSpacePressed: clic()
    Rectangle { anchors.fill: parent; radius: height / 2; color: "#fff"; opacity: s.pressed ? .2 : s.containsMouse ? .12 : 0 }
    Rectangle { anchors.fill: parent; radius: height / 2; color: "transparent"; border.width: 3; border.color: "#cbb8ff"; visible: b.activeFocus }
    Text { id: t; anchors.centerIn: parent; visible: !b.trait; text: b.texte; color: "#d3c6ff"; font { family: Kirigami.Theme.defaultFont.family; pixelSize: 15; weight: Font.DemiBold } }
    Trait { anchors.centerIn: parent; visible: b.trait; d: b.trait }
    MouseArea { id: s; anchors.fill: parent; hoverEnabled: true; onClicked: b.clic() }
    PC.ToolTip { visible: b.trait && s.containsMouse; text: b.aide; delay: 600 }
}
