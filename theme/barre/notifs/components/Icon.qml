/*
    SPDX-FileCopyrightText: 2018-2019 Kai Uwe Broulik <kde@privat.broulik.de>
    SPDX-FileCopyrightText: 2024 Marco Martin <mart@kde.org>

    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts

import org.kde.kirigami as Kirigami

Kirigami.Icon {
    id: iconItem
    Layout.alignment: Qt.AlignTop

    property ModelInterface modelInterface
    readonly property bool dragging: (jobIconLoader.item as JobIconItem)?.dragging ?? false

    // Sur la carte, l'icône de l'app prend la place quand il n'y a pas d'image ; dans l'historique, elle est déjà dans l'en-tête
    property bool carte: false
    readonly property bool image: Boolean(modelInterface.icon) && modelInterface.icon !== modelInterface.applicationIconSource

    readonly property bool fichier: (jobIconLoader.item as JobIconItem)?.shown ?? false
    readonly property bool photo: image && (typeof modelInterface.icon !== "string" || /^(file:|\/)/.test(modelInterface.icon))

    implicitWidth: Kirigami.Units.iconSizes.large
    implicitHeight: Kirigami.Units.iconSizes.large

    source: image ? modelInterface.icon : carte && !fichier ? modelInterface.applicationIconSource : null
    // don't show two identical icons
    visible: valid || fichier

    smooth: true

    // une photo a les coins ronds, comme le reste ; une icône garde sa silhouette
    layer.enabled: carte && photo
    layer.effect: MultiEffect {
        maskEnabled: true
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1
        maskSource: masque
    }
    Item {
        id: masque
        anchors.fill: parent
        visible: false
        layer.enabled: iconItem.carte && iconItem.photo
        layer.smooth: true
        Rectangle { anchors.fill: parent; radius: 13 }
    }

    Loader {
        id: jobIconLoader
        anchors.fill: parent
        active: iconItem.modelInterface.jobDetails?.effectiveDestUrl ?? false
        sourceComponent: JobIconItem {
            modelInterface: iconItem.modelInterface
        }
    }
}
