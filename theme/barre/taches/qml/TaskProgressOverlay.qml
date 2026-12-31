/*
    SPDX-FileCopyrightText: 2016 Kai Uwe Broulik <kde@privat.broulik.de>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Templates as T

T.ProgressBar {
    id: control

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    hoverEnabled: false
    padding: 0

    from: 0
    to: 100
    value: task.smartLauncherItem.progress

    // Bismo : une fine barre sous l'icône, à la place du point
    contentItem: Item {
        Rectangle {
            anchors { bottom: parent.bottom; bottomMargin: 6; horizontalCenter: parent.horizontalCenter }
            width: Math.min(parent.width - 16, 40); height: 4; radius: 2; color: "#5a5380"
            Rectangle {
                LayoutMirroring.enabled: Application.layoutDirection === Qt.RightToLeft
                anchors.left: parent.left
                width: Math.max(4, parent.width * control.position); height: parent.height; radius: 2; color: "#5ff0c8"
                Behavior on width { NumberAnimation { duration: 200 } }
            }
        }
    }

    background: null
}
