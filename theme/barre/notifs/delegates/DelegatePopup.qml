/*
    SPDX-FileCopyrightText: 2018-2019 Kai Uwe Broulik <kde@privat.broulik.de>
    SPDX-FileCopyrightText: 2024 Marco Martin <mart@kde.org>
    SPDX-FileCopyrightText: 2027 Foxy

    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

import QtQuick
import QtQuick.Layouts

import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami
import org.kde.kquickcontrolsaddons as KQuickControlsAddons

import org.kde.notificationmanager as NotificationManager

import "../components" as Components

// La carte de Bismo : l'icône à gauche, le titre et l'heure en haut, le texte dessous, puis les boutons.
BaseDelegate {
    id: delegateRoot

    Layout.preferredWidth: (footerLoader.item as Item)?.implicitWidth ?? -1

    body: bodyLabel
    icon: icon
    footer: footerLoader.item as Item
    columns: 3
    columnSpacing: Kirigami.Units.largeSpacing * 1.5

    Accessible.role: Accessible.Notification

    HoverHandler { id: souris }

    Item {
        visible: icon.valid || icon.fichier // une app sans icône ne laisse pas de trou
        Layout.row: 0
        Layout.column: 0
        Layout.rowSpan: 3
        Layout.alignment: Qt.AlignTop
        implicitWidth: Kirigami.Units.iconSizes.large
        implicitHeight: implicitWidth

        Components.Icon {
            id: icon
            anchors.fill: parent
            carte: true
            modelInterface: delegateRoot.modelInterface
        }

        // l'app qui parle, quand l'image est celle de quelqu'un ou d'un fichier
        Kirigami.Icon {
            anchors { left: parent.left; bottom: parent.bottom; leftMargin: -5; bottomMargin: -5 }
            width: 26
            height: 26
            source: delegateRoot.modelInterface.applicationIconSource
            visible: valid && icon.image
        }
    }

    Components.Summary {
        id: summary
        Layout.fillWidth: true
        Layout.row: 0
        Layout.column: 1
        // seul, le titre se centre sur l'icône
        Layout.fillHeight: seul
        verticalAlignment: seul ? Text.AlignVCenter : Text.AlignTop
        readonly property bool seul: !delegateRoot.hasBodyText && !footerLoader.visible
        // sans titre, l'app en tient lieu : la ligne du haut n'est jamais vide
        secours: true
        color: delegateRoot.modelInterface.urgency === NotificationManager.Notifications.CriticalUrgency ? Kirigami.Theme.neutralTextColor : Kirigami.Theme.textColor
        modelInterface: delegateRoot.modelInterface

        KQuickControlsAddons.MouseEventListener {
            anchors.fill: parent
            visible: delegateRoot.modelInterface.hasDefaultAction && !delegateRoot.hasBodyText
            onClicked: delegateRoot.modelInterface.defaultActionInvoked();
        }
    }

    Components.Coin {
        Layout.row: 0
        Layout.column: 2
        Layout.alignment: (summary.seul ? Qt.AlignVCenter : Qt.AlignTop) | Qt.AlignRight
        survol: souris.hovered
        place: delegateRoot.width - Kirigami.Units.iconSizes.large - 2 * delegateRoot.columnSpacing - summary.metrics.width - 4
        modelInterface: delegateRoot.modelInterface
    }

    KQuickControlsAddons.MouseEventListener {
        Layout.topMargin: Math.round(Kirigami.Units.smallSpacing / 2)
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.row: 1
        Layout.column: 1
        Layout.columnSpan: 2
        Layout.maximumHeight: Kirigami.Units.gridUnit * delegateRoot.modelInterface.maximumLineCount
        // The body doesn't need to influence the implicit width in any way, this avoids a binding loop
        implicitWidth: -1
        implicitHeight: scroll.implicitHeight
        visible: delegateRoot.hasBodyText
        onClicked: {
            if (delegateRoot.modelInterface.hasDefaultAction && !delegateRoot.hoveredLink) {
                delegateRoot.modelInterface.defaultActionInvoked();
            }
        }
        PlasmaComponents3.ScrollView {
            id: scroll
            anchors.fill: parent
            contentWidth: bodyLabel.width

            // This avoids a binding loop
            PlasmaComponents3.ScrollBar.vertical.visible: delegateRoot.modelInterface.maximumLineCount > 0 && bodyLabel.implicitHeight > parent.Layout.maximumHeight
            PlasmaComponents3.ScrollBar.horizontal.visible: false

            Components.Body {
                id: bodyLabel
                width: scroll.width - scroll.PlasmaComponents3.ScrollBar.vertical.width
                modelInterface: delegateRoot.modelInterface
                Accessible.ignored: true // ignore HTML body in favor of Accessible.description on delegateRoot
            }
        }
    }

    Components.FooterLoader {
        id: footerLoader
        Layout.topMargin: Kirigami.Units.largeSpacing
        Layout.fillWidth: true
        Layout.row: 2
        Layout.column: 1
        Layout.columnSpan: 2
        modelInterface: delegateRoot.modelInterface
        iconContainerItem: icon
    }
}
