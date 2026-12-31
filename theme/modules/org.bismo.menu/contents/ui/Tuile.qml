import QtQuick
import org.kde.kirigami as Kirigami

// Une app dans une grille : icône et nom
Item {
    id: t
    property string nom
    property var icone
    property int cote: 60
    property int taille: 14
    property int lignes: 1
    property bool actif: false
    property int rang: 0 // sa place dans la vague d'arrivée
    property bool ouverte: true
    signal ouvrir
    signal options
    Accessible.role: Accessible.Button
    Accessible.name: nom
    Accessible.onPressAction: ouvrir()
    // au survol, l'app se soulève et s'éclaire de sa couleur ; une souris immobile à l'ouverture du menu ne compte pas
    property bool vise: false
    property bool eveillee: true // la souris a-t-elle déjà bougé depuis l'ouverture ?
    readonly property bool leve: vise || actif
    onVisibleChanged: vise = false
    // à l'ouverture, les apps arrivent en vague
    property real arrivee: 1
    opacity: Math.min(1, arrivee * 1.4)
    function arriver() { vague.stop(); if (ouverte && Kirigami.Units.longDuration > 1) { arrivee = 0; vague.start() } else arrivee = 1 }
    onOuverteChanged: arriver()
    Component.onCompleted: arriver()
    SequentialAnimation {
        id: vague
        PauseAnimation { duration: Math.min(12, t.rang) * Kirigami.Units.longDuration * .11 }
        NumberAnimation { target: t; property: "arrivee"; to: 1; duration: Kirigami.Units.longDuration * 1.5; easing.type: Easing.OutCubic }
    }
    Lueur { width: t.cote + 18; height: width; radius: 22; anchors { centerIn: i; verticalCenterOffset: -3 } icone: t.icone; allumee: t.vise && !t.actif; appuyee: s.pressed }
    Rectangle { anchors.fill: parent; anchors.margins: 2; radius: 22; color: "transparent"; border.width: 3; border.color: "#cbb8ff"; visible: t.actif; z: 2 }
    Kirigami.Icon { id: i; roundToIconSize: false; source: t.icone; width: t.cote; height: t.cote; anchors.horizontalCenter: parent.horizontalCenter; y: 12 + (t.cote > 60 ? 8 : 0) + (1 - t.arrivee) * 26
        transformOrigin: Item.Bottom
        scale: s.pressed ? .92 : t.leve ? 1.1 : 1
        Behavior on scale { NumberAnimation { duration: Kirigami.Units.longDuration; easing.type: Easing.OutBack; easing.overshoot: 2 } }
        transform: Translate { y: t.leve && !s.pressed ? -3 : 0; Behavior on y { NumberAnimation { duration: Kirigami.Units.longDuration; easing.type: Easing.OutBack; easing.overshoot: 2 } } }
    }
    Text {
        anchors { top: i.bottom; topMargin: 9; left: parent.left; right: parent.right; margins: 6 }
        text: t.nom; color: "#fff"; elide: Text.ElideRight; maximumLineCount: t.lignes; wrapMode: t.lignes > 1 ? Text.Wrap : Text.NoWrap; horizontalAlignment: Text.AlignHCenter; textFormat: Text.PlainText
        font { family: Kirigami.Theme.defaultFont.family; pixelSize: t.taille; weight: Font.Medium }
    }
    MouseArea {
        id: s
        anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.RightButton
        onEntered: t.vise = t.eveillee
        onPositionChanged: t.vise = t.eveillee
        onExited: t.vise = false
        onClicked: e => e.button === Qt.RightButton ? t.options() : t.ouvrir()
    }
}
