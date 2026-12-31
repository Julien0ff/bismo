/*
 *   SPDX-FileCopyrightText: 2021 Jan Blackquill <uhhadd@gmail.com>
 *   Modifié pour Bismo.
 *
 *   SPDX-License-Identifier: LGPL-2.0-only
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

ItemDelegate {
    id: delegate

    property bool showArrow: false
    property bool selected: delegate.highlighted || delegate.pressed
    property bool isSearching: false
    property real leadingPadding: 0
    required property bool showDefaultIndicator
    required property QtObject /*QAction*/ auxiliaryAction
    readonly property color encre: selected ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor

    width: ListView.view?.width ?? 0
    height: 44
    leftInset: 8; rightInset: 8; topInset: 2; bottomInset: 2
    leftPadding: 20; rightPadding: 16; topPadding: 2; bottomPadding: 2

    Accessible.name: text
    Accessible.onPressAction: clicked()

    background: Rectangle {
        radius: 14
        color: delegate.selected ? Kirigami.Theme.highlightColor
             : delegate.hovered && delegate.enabled ? Qt.alpha(Kirigami.Theme.textColor, .08) : "transparent"
        border.width: delegate.visualFocus && !delegate.selected ? 2 : 0
        border.color: Kirigami.Theme.focusColor
    }

    contentItem: RowLayout {
        spacing: 12

        Kirigami.Icon {
            Layout.leftMargin: delegate.leadingPadding
            Layout.preferredWidth: 22
            Layout.preferredHeight: 22
            source: delegate.icon.name.endsWith("-symbolic") ? delegate.icon.name : delegate.icon.name + "-symbolic"
            fallback: delegate.icon.name
            isMask: true
            color: delegate.encre
        }

        Label {
            Layout.fillWidth: true
            text: delegate.text
            color: delegate.encre
            font.weight: delegate.selected ? Font.DemiBold : Font.Normal
            elide: Text.ElideRight
            textFormat: Text.PlainText
        }

        Rectangle { // réglage changé
            Layout.preferredWidth: 9
            Layout.preferredHeight: 9
            radius: 4.5
            color: "#ffac49"
            visible: delegate.showDefaultIndicator && systemsettings.defaultsIndicatorsVisible
        }

        Loader {
            Layout.rightMargin: -8
            enabled: delegate.auxiliaryAction?.enabled ?? false
            visible: status === Loader.Ready
            sourceComponent: {
                const action = delegate.auxiliaryAction;
                return action && action.visible ? (action.checkable ? interrupteur : bouton) : null;
            }
        }

        Kirigami.Icon {
            Layout.preferredWidth: 16
            Layout.preferredHeight: 16
            opacity: .7
            visible: delegate.showArrow && !(delegate.auxiliaryAction?.visible ?? false)
            source: LayoutMirroring.enabled ? "go-previous-symbolic" : "go-next-symbolic"
            isMask: true
            color: delegate.encre
        }
    }

    Component {
        id: bouton
        ToolButton {
            implicitWidth: 36
            implicitHeight: 36
            icon.color: delegate.encre
            display: AbstractButton.IconOnly
            text: delegate.auxiliaryAction.text
            icon.name: systemsettings.actionIconName(delegate.auxiliaryAction)
            onClicked: delegate.auxiliaryAction.trigger()
            ToolTip.text: delegate.auxiliaryAction.tooltip || delegate.auxiliaryAction.text
            ToolTip.delay: Kirigami.Units.toolTipDelay
            ToolTip.visible: ToolTip.text !== "" && hovered
        }
    }
    Component {
        id: interrupteur
        Switch {
            Accessible.name: delegate.auxiliaryAction.text
            checked: delegate.auxiliaryAction.checked
            onToggled: delegate.auxiliaryAction.trigger()
            ToolTip.text: delegate.auxiliaryAction.tooltip || delegate.auxiliaryAction.text
            ToolTip.delay: Kirigami.Units.toolTipDelay
            ToolTip.visible: ToolTip.text !== "" && hovered
        }
    }
}
