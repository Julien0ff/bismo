import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami

// Le visage de Kubi. humeur : "calme", "content" ou "souci". regard : de -1 (gauche) à 1 (droite)
Item {
    id: k
    property string humeur: "calme"
    property real regard: 0
    property bool vivant: true
    implicitWidth: 46; implicitHeight: 46
    readonly property real u: width / 130
    readonly property color encre: "#2a0f55"
    Accessible.ignored: true

    Rectangle { anchors.fill: parent; radius: 34 * k.u; color: "#ffbf6b" }

    Item {
        id: visage
        width: parent.width; height: parent.height
        x: k.regard * 13 * k.u
        Behavior on x { NumberAnimation { duration: Kirigami.Units.shortDuration; easing.type: Easing.OutCubic } }

        // les yeux
        Repeater {
            model: [41, 89]
            Rectangle {
                required property int modelData
                property real ouvert: 1
                readonly property real h: (k.humeur === "souci" ? 24 : 24) * k.u
                visible: k.humeur !== "content"
                width: 17 * k.u; height: Math.max(5 * k.u, h * ouvert); radius: width / 2
                x: modelData * k.u - width / 2
                y: (k.humeur === "souci" ? 51.5 : 49.5) * k.u - height / 2
                color: k.encre
                Behavior on ouvert { NumberAnimation { duration: 70 } }
                Component.onCompleted: clin.fermer.connect(v => ouvert = v)
            }
        }
        Shape {
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                scale: Qt.size(k.u, k.u)
                strokeColor: k.encre; strokeWidth: (k.humeur === "content" ? 7 : 10) * k.u
                fillColor: k.humeur === "content" ? k.encre : "transparent"
                capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin
                PathSvg { path: k.humeur === "souci" ? "M50 94Q65 80 80 94" : k.humeur === "content" ? "M45 77H85Q83 102 65 102Q47 102 45 77Z" : "M49 82Q65 95 81 82" }
            }
            ShapePath {
                scale: Qt.size(k.u, k.u)
                strokeColor: k.humeur === "content" ? k.encre : "transparent"; strokeWidth: 11 * k.u; fillColor: "transparent"
                capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin
                PathSvg { path: "M31 56Q42 40 53 56M77 56Q88 40 99 56" }
            }
        }
    }
    Timer {
        id: clin
        signal fermer(real v)
        property bool clos: false
        running: k.vivant && k.visible && Kirigami.Units.longDuration > 1
        repeat: true; interval: 3800
        onTriggered: { clos = !clos; fermer(clos ? 0 : 1); interval = clos ? 110 : 3000 + Math.random() * 3500 }
        onRunningChanged: if (!running) { clos = false; fermer(1) }
    }
}
