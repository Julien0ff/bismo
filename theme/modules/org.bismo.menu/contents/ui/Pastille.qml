import QtQuick
import org.kde.kirigami as Kirigami

// Un choix dans une rangée : plein quand il est actif
Item {
    id: b
    property string texte
    property bool choisie: false
    signal clic
    implicitWidth: t.implicitWidth + 36; implicitHeight: 44
    activeFocusOnTab: true
    Accessible.role: Accessible.RadioButton
    Accessible.name: texte
    Accessible.checked: choisie
    Accessible.onPressAction: clic()
    Keys.onReturnPressed: clic()
    Keys.onSpacePressed: clic()
    Rectangle { anchors.fill: parent; radius: height / 2; color: b.choisie ? "#5b32dd" : "#fff"; opacity: b.choisie ? 1 : s.pressed ? .2 : s.containsMouse ? .12 : 0 }
    Rectangle { anchors.fill: parent; radius: height / 2; color: "transparent"; border.width: 3; border.color: "#cbb8ff"; visible: b.activeFocus }
    Text { id: t; anchors.centerIn: parent; text: b.texte; color: "#fff"; font { family: Kirigami.Theme.defaultFont.family; pixelSize: 16; weight: Font.DemiBold } }
    MouseArea { id: s; anchors.fill: parent; hoverEnabled: true; onClicked: b.clic() }
}
