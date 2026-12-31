import QtQuick
import QtQuick.Layouts

ColumnLayout {
    property alias titre: a.text
    property alias suite: b.text
    property alias humeur: k.humeur
    Layout.fillWidth: true; Layout.topMargin: 14; Layout.bottomMargin: 22; spacing: 4
    Kubi { id: k; Layout.alignment: Qt.AlignHCenter; Layout.bottomMargin: 10; implicitWidth: 84; implicitHeight: 84 }
    Mot { id: a; Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; taille: 18; poids: Font.Bold; wrapMode: Text.Wrap }
    Mot { id: b; visible: text !== ""; Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; poids: Font.Medium; color: "#cbc7e0"; wrapMode: Text.Wrap }
}
