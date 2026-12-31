import QtQuick
import QtQuick.Shapes
import "../accueil"
// Le téléphone : son écran montre les couches de l'app. On dépose un fichier dessus, il part.
Item {
    id: p
    property bool la: true
    property bool vise: false
    property string mot
    width: 264; height: 560
    Rectangle { anchors { fill: parent; margins: -7 } radius: 49; color: "#17132a"; antialiasing: true }
    Shape { 
        id: ecran; anchors.fill: parent; preferredRendererType: Shape.CurveRenderer; 
        readonly property var bandes: [["#ff7cc2", "#f0459f"], ["#ffd48a", "#ffac49"], ["#83f7d8", "#36d9ad"], ["#7fcbff", "#369df5"], ["#bd9bff", "#8653f0"]]
        ShapePath { strokeColor: "transparent"; fillColor: "#dfe0f6"; PathRectangle { width: p.width; height: p.height; radius: 42 } }
    }
    Repeater {
        model: 5
        Shape {
            id: b
            required property int index
            property real y0: 150 + index * 66 + (p.vise ? (index - 5) * 10 : 0)
            readonly property real pente: [-17, 12, -12, 10, -7][index]
            anchors.fill: parent; preferredRendererType: Shape.CurveRenderer; opacity: p.la ? 1 : .45
            Behavior on y0 { NumberAnimation { duration: 320; easing.type: Easing.OutBack } }
            Behavior on opacity { NumberAnimation { duration: 300 } }
            component Bande: ShapePath { // descend jusqu'en bas, coins ronds compris
                id: s; property real h: 0
                strokeColor: "transparent"; startX: 0; startY: b.y0 - b.pente + h
                PathLine { x: p.width; y: b.y0 + b.pente + s.h }
                PathLine { x: p.width; y: p.height - 42 }
                PathArc { x: p.width - 42; y: p.height; radiusX: 42; radiusY: 42 }
                PathLine { x: 42; y: p.height }
                PathArc { x: 0; y: p.height - 42; radiusX: 42; radiusY: 42 }
            }
            Bande { h: -4; fillColor: Qt.rgba(.165, .06, .333, .11) }
            Bande { fillGradient: LinearGradient { y1: b.y0; x2: p.width; y2: b.y0 + 420; GradientStop { position: 0; color: ecran.bandes[b.index][0] } GradientStop { position: 1; color: ecran.bandes[b.index][1] } } }
        }
    }
    // Kubi, en bas de l'écran comme dans l'app
    Shape {
        x: (p.width - 176) / 2; width: 176; y: p.height - 96 - (p.vise ? 26 : 0); height: p.height - y; preferredRendererType: Shape.CurveRenderer; opacity: p.la ? 1 : .8
        Behavior on y { NumberAnimation { duration: 320; easing.type: Easing.OutBack } }
        id: coeur
        ShapePath { strokeColor: Qt.rgba(.165, .06, .333, .11); strokeWidth: 7; fillGradient: LinearGradient { x2: 176; y2: 176; GradientStop { position: 0; color: "#ffd48a" } GradientStop { position: 1; color: "#ffac49" } }
            startX: 0; startY: coeur.height
            PathLine { x: 0; y: 25 } PathArc { x: 25; y: 0; radiusX: 25; radiusY: 25 } PathLine { x: 151; y: 0 } PathArc { x: 176; y: 25; radiusX: 25; radiusY: 25 } PathLine { x: 176; y: coeur.height } }
        Visage { x: 88 - 65; y: -65 + 50; scale: .82; humeur: p.vise ? "content" : p.la ? "calme" : "dort" }
    }
    Text { x: 24; y: 40; width: parent.width - 48; wrapMode: Text.WordWrap; text: p.mot; color: "#17161f"; lineHeight: 1.12; font { family: ui.police; pixelSize: 21; weight: Font.Bold } }
}
