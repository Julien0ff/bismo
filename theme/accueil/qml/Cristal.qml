import QtQuick
import QtQuick.Shapes
// Kubi, qu'on traverse : à la question n, les n premières couches ont grandi jusqu'à couvrir l'écran.
Item {
    id: k
    property int etape: 0
    property int couches: 1        // au réveil, combien sont déjà là
    property bool leve: false
    property string humeur: "dort"
    property point regard: Qt.point(0, 0)
    readonly property bool fin: etape === 8
    readonly property real cx: etape === 0 ? width / 2 : width * (fin ? .715 : .736)
    readonly property real cy: etape === 0 ? height * .445 : height / 2
    readonly property real torsion: [0, 10, -9, 9, -8, 7, -6, 6, 5][etape]
    readonly property var teintes: [["#ff7cc2", "#f0459f"], ["#ffd48a", "#ffac49"], ["#83f7d8", "#36d9ad"], ["#7fcbff", "#369df5"], ["#bd9bff", "#8653f0"], ["#ff7cc2", "#f0459f"], ["#ffd48a", "#ffac49"]]
    // plus claires quand elles servent de fond : le texte foncé s'y lit partout
    readonly property var fonds: [["#ffb0da", "#ff86c6"], ["#ffdfa6", "#ffc06d"], ["#a8fbe6", "#62e8c5"], ["#b4e0ff", "#79c4ff"], ["#d8c5ff", "#b69bfc"], ["#ffb0da", "#ff86c6"], ["#ffdfa6", "#ffc06d"]]
    readonly property real plein: 2.5 * Math.hypot(width, height)
    function taille(i) {
        if (etape === 0) return (leve ? 500 : 430) * ui.u * (1 - i * .115) * (i >= 7 - couches ? 1 : .5)
        if (fin) return 590 * ui.u * (1 - i * .115)
        return i < etape ? plein : 530 * ui.u * (1 - (i - etape) * .115)
    }
    readonly property real coeur: etape >= 1 && etape <= 7 ? 530 * ui.u * (1 - (6 - Math.min(etape, 6)) * .115) : taille(6)
    component Va: NumberAnimation { duration: ui.animations ? 950 : 0; easing.type: Easing.Bezier; easing.bezierCurve: k.fin || k.etape === 0 ? [.3, 1.25, .5, 1, 1, 1] : [.45, .05, .15, 1, 1, 1] }
    component Couleurs: Shape {
        id: s
        property var c
        anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
        ShapePath { strokeColor: "transparent"
            fillGradient: LinearGradient { x2: 620; y2: 620; GradientStop { position: 0; color: s.c[0] } GradientStop { position: 1; color: s.c[1] } }
            PathRectangle { width: 620; height: 620; radius: 87 } }
    }
    Repeater {
        model: 7
        Item {
            id: r
            required property int index
            readonly property bool inonde: k.etape >= 1 && k.etape <= 7 && index < k.etape
            width: 620; height: 620; x: k.cx - 310; y: k.cy - 310
            scale: k.taille(index) / 620
            rotation: index === 6 ? (k.humeur === "souci" ? -6 : 0) : (6 - index) * k.torsion
            opacity: k.etape === 0 && index < 7 - k.couches ? 0 : 1; visible: opacity > 0
            Behavior on x { enabled: ui.pret; Va {} } Behavior on y { enabled: ui.pret; Va {} } Behavior on scale { enabled: ui.pret; Va {} } Behavior on rotation { enabled: ui.pret; Va {} }
            Behavior on opacity { enabled: ui.pret; NumberAnimation { duration: 300 } }
            Rectangle { anchors { fill: parent; margins: -5 } radius: 92; color: "#2a0f55"; opacity: .1; antialiasing: true }
            Couleurs { c: k.teintes[r.index] }
            Couleurs { c: k.fonds[r.index]; opacity: r.inonde ? 1 : 0; visible: opacity > 0; Behavior on opacity { NumberAnimation { duration: ui.animations ? 700 : 0 } } }
        }
    }
    Visage {
        humeur: k.humeur
        readonly property real jeu: k.humeur === "dort" || k.humeur === "cache" ? 0 : k.coeur * .07
        x: k.cx - 65 + k.regard.x * jeu; y: k.cy - 65 + k.regard.y * jeu
        scale: k.coeur / 130; rotation: k.humeur === "souci" ? -6 : 0
        Behavior on x { enabled: ui.pret; Va { duration: 500 } } Behavior on y { enabled: ui.pret; Va { duration: 500 } } Behavior on scale { enabled: ui.pret; Va {} } Behavior on rotation { Va {} }
    }
}
