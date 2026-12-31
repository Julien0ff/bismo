/*
   SPDX-FileCopyrightText: 2017 Marco Martin <mart@kde.org>
   SPDX-FileCopyrightText: 2023 ivan tkachenko <me@ratijas.tk>

   SPDX-License-Identifier: LGPL-2.0-only
*/

import QtQuick
import org.kde.kirigami as Kirigami

Kirigami.ApplicationItem {
    id: root

    implicitWidth: wideScreen ? 540 : 270
    wideScreen: pageStack.depth > 1 && systemsettings.width > Kirigami.Units.gridUnit * 70

    background: Item {}
    pageStack.initialPage: mainColumn
    pageStack.separatorVisible: false
    pageStack.background: Item {} // le panneau arrondi est dessous, dans Main.qml
    pageStack.defaultColumnWidth: wideScreen ? root.width / 2 : root.width

    property alias searchMode: mainColumn.searchMode
    readonly property real headerHeight: mainColumn.header.height

    CategoriesPage {
        id: mainColumn
        focus: true
    }

    SubCategoryPage {
        id: subCategoryColumn
        enabled: pageStack.visibleItems.includes(subCategoryColumn)
    }
}
