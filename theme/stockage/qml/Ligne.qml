import QtQuick
// une proposition : son signe, ce que c'est, ce qu'elle rapporte, et un seul bouton
Item {
    id: l
    property string trait
    property color teinte
    property string nom
    property string detail
    property string poids
    property string bouton
    signal clic
    width: parent ? parent.width : 0; height: visible ? 76 : 0
    Rectangle { anchors { fill: parent; topMargin: 4; bottomMargin: 4 } radius: 22; color: ui.creux }
    Rectangle { id: p; x: 16; anchors.verticalCenter: parent.verticalCenter; width: 42; height: 42; radius: 13; color: l.teinte; Trait { anchors.centerIn: parent; d: l.trait; couleur: "#1a1633"; epais: 2.2 } }
    Column {
        anchors { left: p.right; leftMargin: 16; right: q.left; rightMargin: 14; verticalCenter: parent.verticalCenter } spacing: 2
        Text { width: parent.width; elide: Text.ElideRight; text: l.nom; textFormat: Text.PlainText; color: ui.encre; font { family: ui.police; pixelSize: 17; weight: Font.DemiBold } }
        Text { width: parent.width; elide: Text.ElideRight; text: l.detail; textFormat: Text.PlainText; color: ui.gris; font { family: ui.police; pixelSize: 14 } }
    }
    Text { id: q; anchors { right: b.left; rightMargin: 16; verticalCenter: parent.verticalCenter } text: l.poids; color: ui.encre; font { family: ui.police; pixelSize: 17; weight: Font.Bold; features: ({ "tnum": 1 }) } }
    Petit { id: b; anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter } texte: l.bouton; aide: l.nom; onClic: l.clic() }
}
