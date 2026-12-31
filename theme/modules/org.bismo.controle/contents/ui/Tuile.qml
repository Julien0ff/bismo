import QtQuick

// Une grande touche : allumer, couper, et une flèche vers le détail s'il y en a un
Rectangle {
    id: t
    property bool allume: false
    property string nom
    property string detail
    property string trait
    property bool fleche: false
    property bool cochable: true
    signal bascule
    signal ouvre
    implicitHeight: 72; radius: 24
    color: allume ? "#6d45ee" : Qt.rgba(1, 1, 1, .09)
    Behavior on color { ColorAnimation { duration: 180 } }
    Clic {
        anchors { fill: parent; rightMargin: t.fleche ? 42 : 0 }
        radius: 24; nom: t.nom + ", " + t.detail; coche: t.allume; cochable: t.cochable
        onClic: t.bascule()
        Trait { id: ic; x: 16; anchors.verticalCenter: parent.verticalCenter; width: 24; height: 24; d: t.trait }
        Column {
            anchors { left: ic.right; leftMargin: 12; right: parent.right; rightMargin: t.fleche ? 0 : 12; verticalCenter: parent.verticalCenter }
            Mot { width: parent.width; text: t.nom; poids: Font.Bold }
            Mot { width: parent.width; text: t.detail; taille: 14; poids: Font.Medium; color: t.allume ? "#f0ebff" : "#d6d2ea" }
        }
    }
    Rond { visible: t.fleche; anchors { right: parent.right; verticalCenter: parent.verticalCenter }
        width: 44; height: 72; radius: 24; trait: "M9.5 6l6 6-6 6"; nom: "Détails " + t.nom; onClic: t.ouvre() }
}
