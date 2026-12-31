import QtQuick
import org.kde.kirigami as Kirigami
import "Heure.js" as Heure

// L'horloge elle-même : sur le bureau et, en petit, dans ses réglages. u = taille d'un pixel de la maquette (écran de 900 de haut).
Item {
    id: c
    property string style: "lettres"
    property date maintenant: new Date()
    property color encre: "#fff"
    property bool date: true
    property real u: 1
    property bool anime: Kirigami.Units.longDuration > 1
    readonly property int hh: maintenant.getHours()
    readonly property int mm: maintenant.getMinutes()
    readonly property bool francais: Qt.locale().name.startsWith("fr")
    readonly property string jour: { const s = maintenant.toLocaleDateString(Qt.locale(), "dddd d MMMM"); return s.charAt(0).toUpperCase() + s.slice(1) }
    readonly property string police: Kirigami.Theme.defaultFont.family
    readonly property string chiffres: maintenant.toLocaleTimeString(Qt.locale(), Locale.ShortFormat)
    implicitWidth: col.implicitWidth
    implicitHeight: col.implicitHeight

    function deux(n) { return (n < 10 ? "0" : "") + n }

    component Gros: Text {
        id: g
        property string valeur
        property bool pret: false
        Component.onCompleted: { text = valeur; pret = true }
        onValeurChanged: { if (!pret) return; if (c.anime) passage.restart(); else text = valeur }
        SequentialAnimation { // l'ancienne heure s'efface, la nouvelle remonte à sa place
            id: passage
            NumberAnimation { target: g; property: "opacity"; to: 0; duration: 180; easing.type: Easing.InCubic }
            ScriptAction { script: { g.text = g.valeur; monte.y = 14 * c.u } }
            ParallelAnimation {
                NumberAnimation { target: g; property: "opacity"; to: 1; duration: 320; easing.type: Easing.OutCubic }
                NumberAnimation { target: monte; property: "y"; to: 0; duration: 420; easing.type: Easing.OutCubic }
            }
        }
        transform: Translate { id: monte }
        color: c.encre; textFormat: Text.PlainText
        font { family: c.police; weight: Font.Bold; features: ({ "tnum": 1 }) }
        lineHeightMode: Text.ProportionalHeight
    }
    component Carre: Rectangle {
        id: q
        property real cote; property real pastille: 0
        property color haut; property color bas
        anchors.centerIn: parent; width: cote * c.u; height: width; radius: width * .2; antialiasing: true
        gradient: Gradient { GradientStop { position: 0; color: q.haut } GradientStop { position: 1; color: q.bas } }
        Behavior on rotation { RotationAnimation { duration: 600; direction: RotationAnimation.Shortest; easing.type: Easing.OutBack } }
        Rectangle { visible: q.pastille > 0; width: q.pastille * c.u; height: width; radius: width / 2; color: "#fff"; y: 9 * c.u; anchors.horizontalCenter: parent.horizontalCenter }
    }
    component Aiguille: Rectangle {
        property real longueur; property real epais
        x: 130 * c.u - width / 2; y: 130 * c.u - height + width / 2
        width: epais * c.u; height: longueur * c.u + width / 2; radius: width / 2; color: c.encre; antialiasing: true
        transformOrigin: Item.Bottom
        Behavior on rotation { enabled: c.anime; RotationAnimation { duration: 500; direction: RotationAnimation.Shortest; easing.type: Easing.OutBack } }
    }

    Column {
        id: col
        spacing: (c.style === "aiguilles" || c.style === "cristal" ? 20 : 6) * c.u
        Text {
            visible: c.date; text: c.jour; color: c.encre; textFormat: Text.PlainText; leftPadding: 4 * c.u
            font { family: c.police; pixelSize: 28 * c.u; weight: Font.DemiBold }
        }
        Loader {
            sourceComponent: c.style === "aiguilles" ? aiguilles : c.style === "cristal" ? cristal : c.style === "empilee" ? empilee : c.style === "lettres" && c.francais ? lettres : chiffres
        }
    }

    Component {
        id: lettres
        Gros { valeur: Heure.lettres(c.hh, c.mm).join("\n"); lineHeight: .86; font.pixelSize: 96 * c.u; font.letterSpacing: -2.5 * c.u }
    }
    Component {
        id: chiffres
        Gros { valeur: c.chiffres; lineHeight: .82; font.pixelSize: 210 * c.u; font.letterSpacing: -8 * c.u }
    }
    Component {
        id: empilee
        Gros { valeur: c.deux(c.hh) + "\n" + c.deux(c.mm); lineHeight: .68; font.pixelSize: 220 * c.u; font.letterSpacing: -8 * c.u }
    }
    Component {
        id: aiguilles
        Item {
            implicitWidth: 260 * c.u; implicitHeight: 260 * c.u
            Rectangle { anchors.fill: parent; anchors.margins: 3 * c.u; radius: width / 2; color: "transparent"; border { width: 14 * c.u; color: c.encre } antialiasing: true }
            Aiguille { longueur: 60; epais: 16; rotation: (c.hh % 12) * 30 + c.mm / 2 }
            Aiguille { longueur: 88; epais: 12; rotation: c.mm * 6 }
        }
    }
    Component {
        id: cristal
        Item { // le grand carré donne les minutes, celui du milieu l'heure
            implicitWidth: 260 * c.u; implicitHeight: 260 * c.u
            Carre { cote: 200; pastille: 18; haut: "#7fcbff"; bas: "#369df5"; rotation: c.mm * 6 }
            Carre { cote: 128; pastille: 15; haut: "#ff7cc2"; bas: "#f0459f"; rotation: (c.hh % 12) * 30 + c.mm / 2 }
            Carre { cote: 56; haut: "#ffd48a"; bas: "#ffac49" }
        }
    }

    Accessible.role: Accessible.StaticText
    Accessible.name: c.jour + ", " + c.chiffres
}
