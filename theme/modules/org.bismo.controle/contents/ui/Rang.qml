import QtQuick

// Une ligne à choisir dans une liste
Clic {
    id: r
    property string trait
    property string texte
    property string detail
    property string marque       // petit trait à droite
    property bool choisi: false
    implicitHeight: 52; radius: 18
    color: Qt.rgba(1, 1, 1, dessus ? .16 : choisi ? .11 : 0)
    nom: texte + (detail ? ", " + detail : ""); coche: choisi
    Trait { id: ic; x: 14; anchors.verticalCenter: parent.verticalCenter; d: r.trait }
    Mot { anchors { left: ic.right; leftMargin: 14; right: fin.left; rightMargin: 10; verticalCenter: parent.verticalCenter } text: r.texte }
    Row {
        id: fin
        anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter } spacing: 10
        Mot { text: r.detail; taille: 15; poids: Font.Medium; color: "#cbc7e0"; anchors.verticalCenter: parent.verticalCenter }
        Trait { visible: r.marque !== ""; d: r.marque; width: 18; height: 18; couleur: "#cbc7e0"; anchors.verticalCenter: parent.verticalCenter }
    }
}
