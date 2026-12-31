/*
    SPDX-FileCopyrightText: 2016 Kai Uwe Broulik <kde@privat.broulik.de>
    SPDX-FileCopyrightText: 2026 Bismo
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import org.kde.plasma.private.mpris as Mpris

// La musique en cours, posée sur le fond comme les widgets du bureau
Item {
    id: m
    property real u: 1
    property color texte: "#fff"
    property color doux: "#ccc"
    property color surface: "#333"
    property string police
    visible: lecteurs.count > 0
    implicitHeight: 64 * u

    component Commande: Item {
        id: c
        property string nom
        property string dessin
        property bool plein: false
        signal clic
        width: (plein ? 52 : 44) * m.u; height: width
        anchors.verticalCenter: parent?.verticalCenter
        opacity: enabled ? 1 : .4
        activeFocusOnTab: true
        Accessible.role: Accessible.Button; Accessible.name: nom; Accessible.onPressAction: clic()
        Keys.onReturnPressed: clic()
        Keys.onSpacePressed: clic()
        Rectangle { anchors.fill: parent; radius: width / 2; color: c.plein ? m.surface : "transparent" }
        Rectangle { anchors.fill: parent; radius: width / 2; color: m.texte; opacity: z.pressed ? .2 : z.containsMouse ? .1 : 0 }
        Rectangle { anchors { fill: parent; margins: -4 * m.u } radius: width / 2; color: "transparent"; border { width: 3 * m.u; color: "#8f6bff" } visible: c.activeFocus }
        Trait { anchors.centerIn: parent; width: 24 * m.u; height: width; d: c.dessin; couleur: m.texte }
        MouseArea { id: z; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: c.clic() }
    }

    Repeater {
        id: lecteurs
        model: Mpris.MultiplexerModel {}
        Row {
            id: r
            required property var model
            readonly property bool joue: model.playbackStatus === Mpris.PlaybackStatus.Playing
            readonly property bool change: model.canGoPrevious || model.canGoNext
            height: m.height; spacing: 8 * m.u; enabled: model.canControl
            Image {
                id: pochette
                width: 56 * m.u; height: width; anchors.verticalCenter: parent.verticalCenter
                visible: status === Image.Ready; asynchronous: true; fillMode: Image.PreserveAspectCrop
                source: r.model.artUrl; sourceSize: Qt.size(width * 2, width * 2)
            }
            Column {
                anchors.verticalCenter: parent.verticalCenter; spacing: 2 * m.u
                width: 220 * m.u
                Text { width: parent.width; elide: Text.ElideRight; textFormat: Text.PlainText; text: r.model.track || "Sans titre"; color: m.texte; font { family: m.police; pixelSize: 19 * m.u; weight: Font.Bold } }
                Text { width: parent.width; elide: Text.ElideRight; textFormat: Text.PlainText; text: r.model.artist || r.model.identity; color: m.doux; font { family: m.police; pixelSize: 16 * m.u; weight: Font.Medium } }
            }
            Commande { visible: r.change; enabled: r.model.canGoPrevious; nom: "Morceau précédent"; dessin: "M18 5.5v13l-9-6.500zM6 5.500v13"; onClic: r.model.container.Previous() }
            Commande { plein: true; nom: r.joue ? "Pause" : "Lecture"; dessin: r.joue ? "M8 5.500v13M16 5.500v13" : "M8 5.500v13l10-6.500z"; onClic: r.model.container.PlayPause() }
            Commande { visible: r.change; enabled: r.model.canGoNext; nom: "Morceau suivant"; dessin: "M6 5.500v13l9-6.500zM18 5.500v13"; onClic: r.model.container.Next() }
        }
    }
}
