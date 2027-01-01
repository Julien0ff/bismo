import QtQuick
import QtQuick.Effects
import QtQuick.Window
import "../accueil"

// « Personnaliser la barre » : deux formes à cliquer, un interrupteur. Tout s'applique tout de suite, sur la vraie barre.
Window {
    id: ui
    width: 760; height: 404; minimumWidth: 760; maximumWidth: 760; minimumHeight: 404; maximumHeight: 404; visible: true
    title: t("titre"); color: nuit ? "#231f38" : "#ffffff"

    // ---- ce que les pièces de l'accueil attendent
    readonly property real u: .75
    readonly property string police: "Bismo Sans"
    readonly property bool animations: true
    property bool clavier: false
    readonly property bool nuit: Application.styleHints.colorScheme === Qt.Dark
    readonly property color encre: nuit ? "#f3f1fb" : "#17161f"
    readonly property color gris: nuit ? "#c3bedb" : "#5d5a70"
    readonly property color accent: nuit ? "#7b55f5" : "#5b32dd"

    readonly property bool fr: !Qt.locale().name.startsWith("en")
    readonly property var textes: ({
        titre: ["Personnaliser la barre", "Customize the bar"], forme: ["Sa forme", "Its shape"],
        gelule: ["Gélule", "Pill"], geluleP: ["Juste la place qu’il faut, au milieu", "Just the room it needs, centered"],
        large: ["Toute la largeur", "Full width"], largeP: ["D’un bord à l’autre de l’écran", "From one edge to the other"],
        cacher: ["La cacher quand une fenêtre est en grand", "Hide it when a window is maximized"], cacherP: ["Elle revient dès que la souris touche le bas de l’écran.", "It comes back when the mouse touches the bottom of the screen."],
        absente: ["Je ne trouve pas la barre de Bismo sur ce bureau.", "I can’t find the Bismo bar on this desktop."] })
    function t(k) { return (textes[k] || ["", ""])[fr ? 0 : 1] }

    // ---- la vraie barre, par les scripts de Plasma
    property bool large: false
    property bool cacher: false
    property bool absente: false
    readonly property string barres: "const b = panels().filter(p => p.widgets('org.bismo.heure').length);"
    function plasma(nom, code) { moteur.lancer(nom, ["busctl", "--user", "--json=short", "call", "org.kde.plasmashell", "/PlasmaShell", "org.kde.PlasmaShell", "evaluateScript", "s", barres + code]) }
    function lire() { plasma("lire", "if (b.length) { const h = b[0].widgets('org.bismo.heure')[0]; h.currentConfigGroup = ['General']; print(JSON.stringify({ large: b[0].lengthMode === 'fill', cacher: String(h.readConfig('cacher', false)) === 'true' })) }") }
    function former(l) { large = l; plasma("ecrire", "b.forEach(p => { p.alignment = 'center'; p.lengthMode = '" + (l ? "fill" : "fit") + "'; p.floating = true })") }
    function masquer(c) { cacher = c; plasma("ecrire", "b.forEach(p => p.widgets('org.bismo.heure').forEach(h => { h.currentConfigGroup = ['General']; h.writeConfig('cacher', " + c + "); h.reloadConfig() }))") }
    Component.onCompleted: lire()
    onActiveChanged: if (active) lire()
    Connections {
        target: moteur
        function onLigne(nom, texte) {
            if (nom !== "lire") return
            try { const s = JSON.parse(texte).data[0]; ui.absente = !s; if (s) { const j = JSON.parse(s); ui.large = j.large; ui.cacher = j.cacher } } catch (x) {}
        }
        function onFini(nom, code) { if (nom === "lire" && code !== 0) ui.absente = true; else if (nom === "ecrire") ui.lire() }
    }

    component Forme: Item {
        id: f
        property bool etendue: false
        property string nom
        property string detail
        readonly property bool choisie: ui.large === etendue
        height: col.height
        activeFocusOnTab: true
        Accessible.role: Accessible.RadioButton; Accessible.name: nom; Accessible.description: detail; Accessible.checked: choisie; Accessible.onPressAction: ui.former(etendue)
        Keys.onSpacePressed: ui.former(etendue); Keys.onReturnPressed: ui.former(etendue)
        Column {
            id: col
            width: parent.width; spacing: 4
            Item {
                width: parent.width; height: width * .56
                Rectangle { id: coins; anchors.fill: parent; radius: 20; visible: false; layer.enabled: true }
            Rectangle {
                anchors.fill: parent
                layer.enabled: true; layer.effect: MultiEffect { maskEnabled: true; maskSource: coins; maskThresholdMin: .5; maskSpreadAtMin: 1 }
                gradient: Gradient { GradientStop { position: 0; color: ui.nuit ? "#2b2450" : "#ece9f8" } GradientStop { position: 1; color: ui.nuit ? "#17122e" : "#d9dcf3" } }
                // un coin du fond de Bismo
                Repeater {
                    model: ["#fb5a9f", "#ffb85c", "#4fe0b8", "#56b0fb", "#9a6bff"]
                    Rectangle {
                        required property int index; required property string modelData
                        width: 190 - index * 34; height: width; radius: width * .2; rotation: 62 - index * 4; color: modelData
                        x: parent.width * .84 - width / 2; y: parent.height * .5 - height / 2; opacity: ui.nuit ? .85 : 1
                    }
                }
                Rectangle {
                    id: mini
                    anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 9 }
                    width: f.etendue ? parent.width - 18 : 158; height: 30; radius: 12; color: "#1d1932"
                    Row {
                        anchors { left: parent.left; leftMargin: 9; verticalCenter: parent.verticalCenter } spacing: 6
                        Repeater { model: ["#ff9ccb", "#56b0fb", "#ffb85c", "#4fe0b8", "#9a6bff"]; Rectangle { required property string modelData; width: 14; height: 14; radius: 4.5; color: modelData } }
                    }
                    Rectangle { anchors { right: parent.right; rightMargin: 9; verticalCenter: parent.verticalCenter } width: 26; height: 7; radius: 3.5; color: "#fff"; opacity: .8 }
                }
            }
                Rectangle { anchors.fill: parent; radius: 20; color: "transparent"; border { width: f.choisie ? 3 : 1; color: f.choisie ? ui.accent : Qt.alpha(ui.encre, zone.containsMouse ? .35 : .14) } }
            }
            Item { width: 1; height: 6 }
            Text { x: 4; text: f.nom; color: ui.encre; font { family: ui.police; pixelSize: 17; weight: f.choisie ? Font.Bold : Font.DemiBold } }
            Text { x: 4; width: parent.width - 8; wrapMode: Text.WordWrap; text: f.detail; color: ui.gris; font { family: ui.police; pixelSize: 14 } }
        }
        MouseArea { id: zone; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: ui.former(f.etendue) }
        Rectangle { visible: f.activeFocus; anchors { fill: parent; margins: -6 } radius: 24; color: "transparent"; border { width: 2; color: ui.accent } }
    }

    Column {
        anchors { fill: parent; margins: 36; topMargin: 16 }
        spacing: 18
        Text { visible: ui.absente; width: parent.width; wrapMode: Text.WordWrap; text: ui.t("absente"); color: ui.encre; font { family: ui.police; pixelSize: 16 } }
        Row {
            id: formes
            visible: !ui.absente; width: parent.width; spacing: 22
            Forme { width: (formes.width - 22) / 2; nom: ui.t("gelule"); detail: ui.t("geluleP") }
            Forme { width: (formes.width - 22) / 2; etendue: true; nom: ui.t("large"); detail: ui.t("largeP") }
        }
        Item {
            id: inter
            visible: !ui.absente; width: parent.width; height: 68
            activeFocusOnTab: true
            Accessible.role: Accessible.CheckBox; Accessible.name: ui.t("cacher"); Accessible.description: ui.t("cacherP"); Accessible.checked: ui.cacher; Accessible.onPressAction: ui.masquer(!ui.cacher)
            Keys.onSpacePressed: ui.masquer(!ui.cacher); Keys.onReturnPressed: ui.masquer(!ui.cacher)
            Rectangle { anchors { fill: parent; leftMargin: -14; rightMargin: -14 } radius: 20; color: Qt.alpha(ui.encre, sur.containsMouse ? .08 : .045); border { width: inter.activeFocus ? 2 : 0; color: ui.accent } }
            Column {
                anchors { left: parent.left; leftMargin: 6; right: glisse.left; rightMargin: 16; verticalCenter: parent.verticalCenter } spacing: 2
                Text { width: parent.width; elide: Text.ElideRight; text: ui.t("cacher"); color: ui.encre; font { family: ui.police; pixelSize: 16; weight: Font.DemiBold } }
                Text { width: parent.width; elide: Text.ElideRight; text: ui.t("cacherP"); color: ui.gris; font { family: ui.police; pixelSize: 14 } }
            }
            Rectangle {
                id: glisse
                anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
                width: 50; height: 30; radius: 15; color: ui.cacher ? ui.accent : Qt.alpha(ui.encre, .5)
                Behavior on color { ColorAnimation { duration: 140 } }
                Rectangle { y: 4; x: ui.cacher ? 24 : 4; width: 22; height: 22; radius: 11; color: "#fff"; Behavior on x { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } } }
            }
            MouseArea { id: sur; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: ui.masquer(!ui.cacher) }
        }
    }
}
