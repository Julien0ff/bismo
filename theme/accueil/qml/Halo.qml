import QtQuick
// le contour qui montre où est le clavier
Rectangle {
    property Item cible: parent
    property real ecart: 3 * ui.u
    anchors { fill: parent; margins: -ecart - border.width }
    radius: cible.radius + ecart + border.width; color: "transparent"
    border { width: 3 * ui.u; color: ui.encre }
    visible: cible.activeFocus && ui.clavier
}
