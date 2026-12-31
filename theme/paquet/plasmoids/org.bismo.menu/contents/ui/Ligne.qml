import QtQuick
import org.kde.kirigami as Kirigami

// Un fichier récent ou un résultat de recherche
Item {
    id: l
    property string nom
    property string detail
    property string action
    property var icone
    property bool choisi: false
    property bool deuxLignes: false
    signal ouvrir
    signal survol(point global)
    implicitHeight: deuxLignes ? 66 : 56
    Accessible.role: Accessible.Button
    Accessible.name: nom + (detail ? ", " + detail : "")
    Accessible.onPressAction: ouvrir()
    Rectangle { anchors.fill: parent; radius: 20; color: l.choisi ? "#5b32dd" : "#fff"; opacity: l.choisi ? 1 : s.containsMouse ? .08 : 0
        Behavior on opacity { enabled: !l.choisi; NumberAnimation { duration: Kirigami.Units.shortDuration } }
    }
    Kirigami.Icon { id: i; roundToIconSize: false; source: l.icone; width: l.deuxLignes ? 44 : 40; height: width; x: 10; anchors.verticalCenter: parent.verticalCenter
        scale: s.pressed ? .92 : s.containsMouse || l.choisi ? 1.08 : 1
        Behavior on scale { NumberAnimation { duration: Kirigami.Units.longDuration; easing.type: Easing.OutBack } }
    }
    Column {
        anchors { left: i.right; leftMargin: 14; right: d.left; rightMargin: 12; verticalCenter: parent.verticalCenter }
        Text { width: parent.width; text: l.nom; color: "#fff"; elide: Text.ElideRight; textFormat: Text.PlainText; font { family: Kirigami.Theme.defaultFont.family; pixelSize: l.deuxLignes ? 18 : 16; weight: Font.DemiBold } }
        Text { width: parent.width; visible: l.deuxLignes && text; text: l.detail; color: l.choisi ? "#e2d9ff" : "#cbc7e0"; elide: Text.ElideRight; textFormat: Text.PlainText; font { family: Kirigami.Theme.defaultFont.family; pixelSize: 14 } }
    }
    Text {
        id: d
        anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
        width: Math.min(implicitWidth, l.width * .4); elide: Text.ElideMiddle; textFormat: Text.PlainText
        text: l.deuxLignes ? (l.choisi ? l.action : "") : l.detail; color: l.choisi ? "#fff" : "#cbc7e0"
        font { family: Kirigami.Theme.defaultFont.family; pixelSize: l.deuxLignes ? 15 : 14; weight: l.deuxLignes ? Font.DemiBold : Font.Normal }
    }
    MouseArea { id: s; anchors.fill: parent; hoverEnabled: true; onPositionChanged: e => l.survol(mapToGlobal(e.x, e.y)); onClicked: l.ouvrir() }
}
