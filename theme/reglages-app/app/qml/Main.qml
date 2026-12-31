/*
   SPDX-FileCopyrightText: 2017 Marco Martin <mart@kde.org>
   SPDX-FileCopyrightText: 2023 ivan tkachenko <me@ratijas.tk>
   Modifié pour Bismo : panneau arrondi, lignes de 44 px, icônes au trait, aucun séparateur.

   SPDX-License-Identifier: LGPL-2.0-only
*/

import QtQuick
import org.kde.kirigami as Kirigami

Rectangle {
    id: root

    // lus par le C++
    readonly property real headerHeight: sideBar.headerHeight
    readonly property int bord: 10

    implicitHeight: sideBar.implicitHeight
    implicitWidth: sideBar.implicitWidth + bord

    LayoutMirroring.enabled: Qt.application.layoutDirection === Qt.RightToLeft
    LayoutMirroring.childrenInherit: true
    Kirigami.Theme.inherit: false
    Kirigami.Theme.colorSet: Kirigami.Theme.View
    color: Kirigami.Theme.backgroundColor

    Rectangle {
        anchors.fill: parent
        anchors.leftMargin: root.bord
        anchors.bottomMargin: root.bord
        radius: 24
        color: Kirigami.Theme.alternateBackgroundColor
    }

    SideBarItem {
        id: sideBar
        anchors.fill: parent
        anchors.leftMargin: root.bord
        anchors.bottomMargin: root.bord
    }
}
