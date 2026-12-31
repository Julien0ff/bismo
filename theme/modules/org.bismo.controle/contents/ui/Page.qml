import QtQuick
import QtQuick.Layouts

// Une page de détail : retour, titre, interrupteur si besoin, contenu
ColumnLayout {
    id: p
    property string titre
    property bool interrupteur: false
    property bool allume: false
    property string module           // page des Réglages
    signal retour
    signal bascule
    default property alias dedans: corps.data
    spacing: 8
    RowLayout {
        Layout.fillWidth: true; spacing: 6
        Rond { trait: "M14.5 6l-6 6 6 6"; nom: "Retour"; onClic: p.retour() }
        Mot { Layout.fillWidth: true; text: p.titre; taille: 20; poids: Font.Bold }
        Rond { trait: "M4 7h9M17 7h3M15 5v4M4 17h3M11 17h9M9 15v4"; nom: "Réglages : " + p.titre; visible: p.module !== ""; onClic: menu.reglages(p.module) }
        Clic {
            visible: p.interrupteur; implicitWidth: 52; implicitHeight: 32; radius: 16; Layout.rightMargin: 8
            color: p.allume ? "#7b55f5" : Qt.rgba(1, 1, 1, .2); nom: p.titre; cochable: true; coche: p.allume; onClic: p.bascule()
            Rectangle { y: 4; width: 24; height: 24; radius: 12; x: p.allume ? 24 : 4; Behavior on x { NumberAnimation { duration: 220; easing.type: Easing.OutBack } } }
        }
    }
    ColumnLayout { id: corps; Layout.fillWidth: true; Layout.fillHeight: true; spacing: 0 }
}
