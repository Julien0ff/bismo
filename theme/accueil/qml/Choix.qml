import QtQuick
import QtQuick.Shapes
// une réponse possible
Rectangle {
    id: c
    property string texte
    property string detail
    property string dessin      // tracé au trait, à gauche
    property bool verrou: false // petit cadenas à droite
    property bool choisi: false
    property bool actif: true
    property bool serre: false  // la largeur suit le mot
    signal clic
    readonly property color mot: choisi ? "#fff" : ui.encre
    implicitHeight: (detail ? 80 : 62) * ui.u; radius: 24 * ui.u
    implicitWidth: ligne.implicitWidth + 46 * ui.u
    color: choisi ? ui.accent : ui.carte
    opacity: actif ? 1 : .55
    Behavior on color { ColorAnimation { duration: 140 } }
    activeFocusOnTab: actif
    Accessible.role: Accessible.RadioButton; Accessible.name: texte + (detail ? ". " + detail : ""); Accessible.checked: choisi; Accessible.onPressAction: if (actif) clic()
    Keys.onSpacePressed: if (actif) clic()
    component Trait: Shape {
        property string d
        width: 24; height: 24; preferredRendererType: Shape.CurveRenderer
        ShapePath { strokeColor: c.mot; strokeWidth: 2.3; fillColor: "transparent"; capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin; PathSvg { path: d } }
    }
    Row {
        id: ligne
        anchors { left: parent.left; leftMargin: 23 * ui.u; verticalCenter: parent.verticalCenter }
        spacing: 14 * ui.u
        Item { visible: c.dessin; width: 24 * ui.u; height: width; anchors.verticalCenter: parent.verticalCenter; Trait { d: c.dessin; scale: ui.u; transformOrigin: Item.TopLeft } }
        Column {
            anchors.verticalCenter: parent.verticalCenter; spacing: 2 * ui.u
            Text { text: c.texte; textFormat: Text.PlainText; color: c.mot; elide: Text.ElideRight; width: c.serre ? implicitWidth : Math.min(implicitWidth, c.width - (c.dessin ? 110 : 46) * ui.u); font { family: ui.police; pixelSize: 19 * ui.u; weight: Font.DemiBold } }
            Text { visible: c.detail; text: c.detail; textFormat: Text.PlainText; color: c.mot; font { family: ui.police; pixelSize: 16 * ui.u; weight: Font.Medium } }
        }
    }
    Item { visible: c.verrou; width: 20 * ui.u; height: width; anchors { right: parent.right; rightMargin: 22 * ui.u; verticalCenter: parent.verticalCenter } Trait { scale: ui.u * 20 / 24; transformOrigin: Item.TopLeft; d: "M7.5 11V8.5a4.5 4.5 0 0 1 9 0V11M7 11h10a2 2 0 0 1 2 2v5a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2v-5a2 2 0 0 1 2-2z" } }
    MouseArea { anchors.fill: parent; enabled: c.actif; cursorShape: Qt.PointingHandCursor; onClicked: c.clic() }
    Halo {}
}
