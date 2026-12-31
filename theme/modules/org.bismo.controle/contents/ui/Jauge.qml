import QtQuick

// Jauge pleine : on la tire, on clique dedans, on tourne la molette ou on se sert des flèches
Rectangle {
    id: j
    property string nom
    property string trait
    property real valeur: 0          // de 0 à 1, telle que le système la donne
    property color plein: "#f1edff"
    property color encre: "#2a1f5c"
    readonly property real vue: z.pressed ? z.tiree : Math.max(0, Math.min(1, valeur))
    signal regle(real v)
    signal lache
    signal icone
    implicitHeight: 56; radius: 24; color: Qt.rgba(1, 1, 1, .09)
    activeFocusOnTab: true
    border.width: activeFocus && !z.souris ? 3 : 0; border.color: "#b7a2ff"
    Accessible.role: Accessible.Slider
    Accessible.name: nom + ", " + Math.round(vue * 100) + " %"
    Accessible.onIncreaseAction: pas(1)
    Accessible.onDecreaseAction: pas(-1)
    function pas(s) { regle(Math.max(0, Math.min(1, Math.round(valeur * 100 + s * 5) / 100))); lache() }
    Keys.onLeftPressed: pas(-1)
    Keys.onRightPressed: pas(1)

    component Texte: Mot { anchors { right: parent.right; rightMargin: 20; verticalCenter: parent.verticalCenter } text: Math.round(j.vue * 100) + " %"; poids: Font.Bold; elide: Text.ElideNone }
    Texte {}
    Item { // ce que la jauge couvre s'écrit en foncé, le reste en blanc
        id: couvert
        height: parent.height; clip: true
        width: Math.max(j.trait ? j.height : j.radius * 1.2, j.width * j.vue)
        Behavior on width { enabled: !z.pressed; NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
        Rectangle { anchors.fill: parent; radius: j.radius; color: j.plein }
        Item { width: j.width; height: j.height; Texte { color: j.encre } }
    }
    Trait { visible: j.trait !== ""; d: j.trait; couleur: j.encre; x: 17; anchors.verticalCenter: parent.verticalCenter }
    MouseArea {
        id: z
        property real tiree: 0
        property bool souris: false
        property bool bouge: false
        property real molette: 0
        anchors.fill: parent; preventStealing: true
        function vers(x) { return Math.max(0, Math.min(1, x / j.width)) }
        onPressed: e => { souris = true; bouge = false; tiree = j.trait && e.x < j.height ? j.vue : vers(e.x); if (!(j.trait && e.x < j.height)) { bouge = true; j.regle(tiree) } }
        onPositionChanged: e => { if (!bouge && e.x < j.height) return; bouge = true; tiree = vers(e.x); j.regle(tiree) }
        onReleased: bouge ? j.lache() : j.icone() // toucher l'icône sans tirer : couper ou remettre
        onWheel: e => { molette += e.angleDelta.y || -e.angleDelta.x; while (Math.abs(molette) >= 120) { const s = Math.sign(molette); molette -= 120 * s; j.pas(s) } }
    }
}
