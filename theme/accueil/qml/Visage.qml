import QtQuick
import QtQuick.Shapes
// Le visage de Kubi, dessiné sur une grille de 130 et agrandi par « scale »
Item {
    id: v
    property string humeur: "calme"
    readonly property color encre: "#2a0f55"
    width: 130; height: 130
    Accessible.ignored: true
    component Traits: ShapePath { strokeColor: v.encre; fillColor: "transparent"; capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin }
    Shape {
        anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
        transform: Scale { id: clin; origin.y: 50 }
        Traits { strokeWidth: ({ dort: 10, cache: 10, regarde: 10, content: 11 }[v.humeur] ?? 17)
            PathSvg { path: ({ dort: "M31 52Q42 63 53 52M77 52Q88 63 99 52", cache: "M31 50L51 57L31 64M99 50L79 57L99 64", regarde: "M31 50L51 57L31 64", content: "M31 56Q42 40 53 56M77 56Q88 40 99 56", souci: "M41 48V55M89 48V55" })[v.humeur] ?? "M41 46V53M89 46V53" } }
        Traits { strokeWidth: 17; strokeColor: v.humeur === "regarde" ? v.encre : "transparent"; PathSvg { path: "M89 52V59" } }
    }
    Shape {
        anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
        Traits { strokeWidth: ({ dort: 14, content: 7 }[v.humeur] ?? 10); fillColor: v.humeur === "content" ? v.encre : "transparent"
            PathSvg { path: ({ dort: "M65 87V88", cache: "M55 87H75", regarde: "M55 87H75", content: "M45 77H85Q83 102 65 102Q47 102 45 77Z", souci: "M50 94Q65 80 80 94" })[v.humeur] ?? "M49 82Q65 95 81 82" } }
    }
    SequentialAnimation {
        running: v.humeur === "calme"; loops: Animation.Infinite; onRunningChanged: if (!running) clin.yScale = 1
        PauseAnimation { duration: 4300 }
        NumberAnimation { target: clin; property: "yScale"; to: .1; duration: 90 }
        NumberAnimation { target: clin; property: "yScale"; to: 1; duration: 110 }
    }
}
