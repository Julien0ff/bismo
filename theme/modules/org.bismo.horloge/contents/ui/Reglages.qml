import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami

KCM.SimpleKCM {
    id: r
    property string cfg_style
    property string cfg_styleDefault
    property int cfg_taille
    property int cfg_tailleDefault
    property int cfg_couleur
    property int cfg_couleurDefault
    property alias cfg_date: date.checked
    property bool cfg_dateDefault
    readonly property bool nuit: Kirigami.Theme.backgroundColor.hslLightness < .5
    readonly property var encres: nuit ? ["#ffffff", "#cbb8ff", "#ff9fd0", "#9fd4ff", "#83f7d8"] : ["#17161f", "#5b32dd", "#b3246a", "#1b57ba", "#0a6552"]
    title: "Horloge"

    component Titre: QQC2.Label { font.weight: Font.DemiBold; Layout.topMargin: 14 }
    component Choix: QQC2.AbstractButton {
        id: b
        checkable: true; autoExclusive: true
        background: Rectangle {
            radius: 18; color: b.checked ? Kirigami.Theme.highlightColor : Qt.alpha(Kirigami.Theme.textColor, b.hovered ? .14 : .07)
            border.width: b.visualFocus ? 3 : 0; border.color: Kirigami.Theme.focusColor
        }
    }

    ColumnLayout {
        spacing: 8
        Titre { text: "Style"; Layout.topMargin: 4 }
        GridLayout {
            columns: 3; columnSpacing: 10; rowSpacing: 10
            Repeater {
                model: [["lettres", "En lettres", .19], ["chiffres", "En chiffres", .2], ["empilee", "Empilée", .18], ["aiguilles", "Aiguilles", .28], ["cristal", "Cristal", .28]]
                Choix {
                    id: s
                    required property var modelData
                    Layout.fillWidth: true; Layout.preferredHeight: 118; Layout.minimumWidth: 176
                    checked: r.cfg_style === modelData[0]
                    onClicked: r.cfg_style = modelData[0]
                    Accessible.name: modelData[1]
                    contentItem: Item {
                        Cadran {
                            anchors.horizontalCenter: parent.horizontalCenter; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: -12
                            u: s.modelData[2]; style: s.modelData[0]; date: false
                            encre: s.checked ? "#fff" : Kirigami.Theme.textColor
                        }
                        QQC2.Label {
                            anchors { bottom: parent.bottom; bottomMargin: 6; horizontalCenter: parent.horizontalCenter }
                            text: s.modelData[1]; color: s.checked ? "#fff" : Kirigami.Theme.textColor
                        }
                    }
                }
            }
        }
        Titre { text: "Taille" }
        RowLayout {
            spacing: 8
            Repeater {
                model: ["Petite", "Moyenne", "Grande"]
                Choix {
                    id: t
                    required property string modelData; required property int index
                    Layout.preferredWidth: 120; Layout.preferredHeight: 44
                    checked: r.cfg_taille === index; onClicked: r.cfg_taille = index; text: modelData
                    contentItem: QQC2.Label { text: t.text; color: t.checked ? "#fff" : Kirigami.Theme.textColor; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; font.weight: t.checked ? Font.DemiBold : Font.Normal }
                }
            }
        }
        Titre { text: "Couleur" }
        RowLayout {
            spacing: 14
            Repeater {
                model: ["Selon le fond", "Violet", "Rose", "Bleu", "Menthe"]
                QQC2.AbstractButton {
                    id: k
                    required property string modelData; required property int index
                    implicitWidth: 44; implicitHeight: 44; checkable: true; autoExclusive: true; hoverEnabled: true
                    checked: r.cfg_couleur === index; onClicked: r.cfg_couleur = index
                    Accessible.name: modelData
                    QQC2.ToolTip.text: modelData; QQC2.ToolTip.visible: hovered; QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    background: Rectangle {
                        radius: 16; color: r.encres[k.index]
                        Rectangle { anchors.fill: parent; anchors.margins: -5; radius: 21; color: "transparent"; border { width: 3; color: Kirigami.Theme.highlightColor } visible: k.checked || k.visualFocus }
                    }
                }
            }
        }
        QQC2.Switch { id: date; text: "Afficher la date"; Layout.topMargin: 14 }
    }
}
