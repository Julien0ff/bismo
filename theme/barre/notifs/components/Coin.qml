/*
    SPDX-FileCopyrightText: 2027 Foxy

    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

import QtQuick

import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3

// Le coin de la carte : l'app et l'heure, remplacées par les boutons quand la souris est dessus.
// La largeur ne change pas entre les deux, sinon le titre bougerait sous la souris.
Item {
    id: coin

    required property ModelInterface modelInterface
    property bool survol: false
    // la largeur laissée par le titre sur une ligne : si le nom de l'app n'y tient pas, l'icône suffit à le dire
    property real place: 0
    readonly property string nom: modelInterface.applicationName === (modelInterface.summary || modelInterface.applicationName) ? "" : modelInterface.applicationName
    readonly property string heure: {
        const t = modelInterface.time;
        return t && !isNaN(t.getTime()) ? Qt.formatTime(t, Qt.locale().timeFormat(Locale.ShortFormat).replace(/.ss?/i, "")) : "";
    }

    implicitWidth: Math.max(etiquette.visible ? etiquette.implicitWidth : 0, boutons.implicitWidth)
    implicitHeight: etiquette.implicitHeight

    TextMetrics {
        id: complet
        font: etiquette.font
        text: coin.nom + " · " + (boutons.restant || coin.heure)
    }

    PlasmaComponents3.Label {
        id: etiquette
        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
        text: [complet.width <= coin.place ? coin.nom : "", boutons.restant || coin.heure].filter(x => x).join(" · ")
        textFormat: Text.PlainText
        opacity: coin.survol ? 0 : 0.72
        Behavior on opacity { NumberAnimation { duration: Kirigami.Units.shortDuration } }
    }

    HeadingButtons {
        id: boutons
        anchors { right: parent.right; rightMargin: -Kirigami.Units.smallSpacing; verticalCenter: parent.verticalCenter }
        heure: false
        modelInterface: coin.modelInterface
        opacity: coin.survol ? 1 : 0
        enabled: coin.survol
        Behavior on opacity { NumberAnimation { duration: Kirigami.Units.shortDuration } }
    }
}
