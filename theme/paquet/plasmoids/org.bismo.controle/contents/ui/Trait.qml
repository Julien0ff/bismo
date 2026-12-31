import QtQuick
import QtQuick.Shapes

// Icône au trait, dessinée sur une grille de 24
Shape {
    id: t
    property string d
    property color couleur: "#fff"
    width: 22; height: 22
    preferredRendererType: Shape.CurveRenderer
    ShapePath {
        scale: Qt.size(t.width / 24, t.height / 24)
        strokeColor: t.couleur; strokeWidth: 2.2 * t.width / 24; fillColor: "transparent"
        capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin
        PathSvg { path: t.d }
    }
}
