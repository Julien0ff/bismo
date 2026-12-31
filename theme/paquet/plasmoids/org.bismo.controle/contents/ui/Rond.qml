import QtQuick

Clic {
    property alias trait: t.d
    implicitWidth: 44; implicitHeight: 44; radius: 22
    Trait { id: t; anchors.centerIn: parent }
}
