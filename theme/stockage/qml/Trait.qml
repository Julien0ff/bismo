import QtQuick
import QtQuick.Shapes
// une icône au trait, sur sa grille de 24
Item {
    id: t
    property string d
    property color couleur: ui.encre
    property real epais: 2
    width: 22; height: 22
    Shape {
        width: 24; height: 24; scale: t.width / 24; transformOrigin: Item.TopLeft; preferredRendererType: Shape.CurveRenderer
        ShapePath { strokeColor: t.couleur; strokeWidth: t.epais; fillColor: "transparent"; capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin; PathSvg { path: t.d } }
    }
}
