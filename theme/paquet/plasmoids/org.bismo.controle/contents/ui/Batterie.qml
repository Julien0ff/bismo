import QtQuick
import QtQuick.Layouts
import org.kde.plasma.private.batterymonitor
import "Icones.js" as I

Page {
    id: p
    titre: "Batterie"; module: "kcm_powerdevilprofilesconfig"
    PowerProfilesControl { id: modes; isSilent: true }
    Rectangle {
        Layout.fillWidth: true; implicitHeight: 72; radius: 24; color: Qt.rgba(1, 1, 1, .09)
        Rectangle { height: parent.height; radius: 24; width: Math.max(150, parent.width * menu.batterie / 100); color: menu.batterie <= 12 && !menu.branchee ? "#ff9d6b" : "#5ff0c8"; Behavior on width { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } } }
        Trait { x: 20; width: 26; height: 26; anchors.verticalCenter: parent.verticalCenter; d: menu.branchee ? I.eclair : I.batterie(menu.batterie); couleur: "#0b3f35" }
        Mot { x: 58; anchors.verticalCenter: parent.verticalCenter; text: menu.batterie + " %"; taille: 20; poids: Font.Bold; color: "#0b3f35" }
    }
    Mot { Layout.fillWidth: true; Layout.topMargin: 12; Layout.leftMargin: 14; Layout.bottomMargin: 6; text: menu.autonomie || (menu.branchee ? "Branchée" : "Sur batterie"); taille: 14; color: "#cbc7e0" }
    Repeater {
        model: [["power-saver", "Économe", "Plus longtemps", I.feuille], ["balanced", "Équilibré", "Au quotidien", I.equilibre], ["performance", "Puissant", "Jeux, montage", I.fusee]].filter(m => modes.profiles.includes(m[0]))
        Rang { required property var modelData; Layout.fillWidth: true; texte: modelData[1]; detail: modelData[2]; trait: modelData[3]; choisi: modes.activeProfile === modelData[0]; marque: choisi ? I.ok : ""; onClic: modes.setProfile(modelData[0]) }
    }
}
