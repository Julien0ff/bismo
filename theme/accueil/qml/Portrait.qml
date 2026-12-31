import QtQuick
import QtQuick.Effects
// une image arrondie : photo de profil ou vignette de fond
Item {
    id: p
    property string dossier: "/usr/share/plasma/avatars/"
    property string fichier
    property bool bouton: false
    property bool choisi: false
    property real radius: width / 2
    signal clic
    height: width
    activeFocusOnTab: bouton
    Accessible.role: bouton ? Accessible.RadioButton : Accessible.Graphic; Accessible.name: fichier.replace(/^\d+ |\.\w+$/g, ""); Accessible.checked: choisi; Accessible.onPressAction: clic()
    Keys.onSpacePressed: clic()
    Image { id: im; anchors.fill: parent; source: "file://" + p.dossier + encodeURIComponent(p.fichier); sourceSize: Qt.size(width * 2, 0); fillMode: Image.PreserveAspectCrop; visible: false; asynchronous: true }
    Rectangle { id: masque; anchors.fill: parent; radius: p.radius; visible: false; layer.enabled: true; layer.smooth: true; antialiasing: true }
    MultiEffect { anchors.fill: parent; source: im; maskEnabled: true; maskSource: masque; maskThresholdMin: .5; maskSpreadAtMin: 1 }
    Rectangle { anchors { fill: parent; margins: -7 * ui.u } radius: p.radius + 7 * ui.u; color: "transparent"; visible: p.choisi; border { width: 4 * ui.u; color: ui.accent } }
    MouseArea { anchors.fill: parent; enabled: p.bouton; cursorShape: Qt.PointingHandCursor; onClicked: p.clic() }
    Rectangle { anchors { fill: parent; margins: -12 * ui.u } radius: p.radius + 12 * ui.u; color: "transparent"; visible: p.activeFocus && ui.clavier; border { width: 2 * ui.u; color: ui.encre } }
}
