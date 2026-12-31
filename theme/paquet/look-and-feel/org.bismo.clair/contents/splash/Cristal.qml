import QtQuick
import QtQuick.Shapes

// Le cristal de Kubi : sept couches et un visage qui reste toujours droit.
// couches : combien sont visibles, en partant du centre. torsion : degrés entre deux couches.
Item {
    id: c
    property int couches: 7
    property real torsion: 0
    property string humeur: "dort"   // dort, calme, cache, regarde, souci, content
    property point regard: Qt.point(0, 0)
    property bool anime: true
    readonly property bool eveille: humeur === "calme" || humeur === "content" || humeur === "souci"
    readonly property color encre: "#2a0f55"
    readonly property real u: width / 620
    width: 620; height: width
    Accessible.ignored: true

    SequentialAnimation on scale {
        running: c.anime && c.humeur === "dort"; loops: Animation.Infinite
        NumberAnimation { to: 1.03; duration: 2500; easing.type: Easing.InOutSine }
        NumberAnimation { to: 1; duration: 2500; easing.type: Easing.InOutSine }
    }

    Repeater {
        model: [["#ff7cc2", "#f0459f"], ["#ffd48a", "#ffac49"], ["#83f7d8", "#36d9ad"], ["#7fcbff", "#369df5"], ["#bd9bff", "#8653f0"], ["#ff7cc2", "#f0459f"], ["#ffd48a", "#ffac49"]]
        Item {
            id: r
            required property int index
            required property var modelData
            readonly property bool la: 7 - index <= c.couches
            width: c.width * (1 - index * .115); height: width
            anchors.centerIn: parent
            rotation: index === 6 ? (c.humeur === "souci" ? -6 : 0) : (6 - index) * c.torsion
            scale: la ? 1 : .55
            opacity: la ? 1 : 0
            visible: opacity > 0
            Behavior on rotation {
                enabled: c.anime
                SequentialAnimation { PauseAnimation { duration: (6 - r.index) * 35 } NumberAnimation { duration: 900; easing.type: Easing.Bezier; easing.bezierCurve: [.3, 1.35, .5, 1, 1, 1] } }
            }
            Behavior on scale { enabled: c.anime; NumberAnimation { duration: 700; easing.type: Easing.Bezier; easing.bezierCurve: [.3, 1.35, .5, 1, 1, 1] } }
            Behavior on opacity { enabled: c.anime; NumberAnimation { duration: 200 } }
            Rectangle { anchors.fill: parent; anchors.margins: -4 * c.u; radius: r.width * .14 + 4 * c.u; color: Qt.rgba(42 / 255, 15 / 255, 85 / 255, .12); antialiasing: true }
            Shape {
                anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeColor: "transparent"
                    fillGradient: LinearGradient { x1: 0; y1: 0; x2: r.width; y2: r.width; GradientStop { position: 0; color: r.modelData[0] } GradientStop { position: 1; color: r.modelData[1] } }
                    PathRectangle { width: r.width; height: r.width; radius: r.width * .14 }
                }
            }
        }
    }

    component Traits: ShapePath {
        property real e: visage.width / 130
        scale: Qt.size(e, e)
        strokeColor: c.encre; fillColor: "transparent"; capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin
    }
    Item {
        id: visage
        width: 192 * c.u; height: width
        anchors.centerIn: parent
        rotation: c.humeur === "souci" ? -6 : 0
        anchors.horizontalCenterOffset: c.eveille ? c.regard.x * 12 * c.u : 0
        anchors.verticalCenterOffset: c.eveille ? c.regard.y * 12 * c.u : 0
        Behavior on anchors.horizontalCenterOffset { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
        Behavior on anchors.verticalCenterOffset { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
        Behavior on rotation { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }

        Shape { // les yeux
            id: yeux
            anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
            transform: Scale { id: clin; origin.y: visage.height * .38 }
            Traits {
                strokeWidth: ({ dort: 10, cache: 10, regarde: 10, content: 11 }[c.humeur] ?? 17) * e
                PathSvg { path: ({ dort: "M31 52Q42 63 53 52M77 52Q88 63 99 52", cache: "M31 50L51 57L31 64M99 50L79 57L99 64", regarde: "M31 50L51 57L31 64", content: "M31 56Q42 40 53 56M77 56Q88 40 99 56", souci: "M41 48V55M89 48V55" })[c.humeur] ?? "M41 46V53M89 46V53" }
            }
            Traits { strokeWidth: 17 * e; strokeColor: c.humeur === "regarde" ? c.encre : "transparent"; PathSvg { path: "M89 52V59" } }
        }
        Shape { // la bouche
            anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
            Traits {
                strokeWidth: ({ dort: 14, content: 7 }[c.humeur] ?? 10) * e
                fillColor: c.humeur === "content" ? c.encre : "transparent"
                PathSvg { path: ({ dort: "M65 87V88", cache: "M55 87H75", regarde: "M55 87H75", content: "M45 77H85Q83 102 65 102Q47 102 45 77Z", souci: "M50 94Q65 80 80 94" })[c.humeur] ?? "M49 82Q65 95 81 82" }
            }
        }
        SequentialAnimation {
            running: c.anime && c.humeur === "calme"; loops: Animation.Infinite
            onRunningChanged: if (!running) clin.yScale = 1
            PauseAnimation { duration: 4300 }
            NumberAnimation { target: clin; property: "yScale"; to: .1; duration: 90 }
            NumberAnimation { target: clin; property: "yScale"; to: 1; duration: 110 }
        }
    }
}
