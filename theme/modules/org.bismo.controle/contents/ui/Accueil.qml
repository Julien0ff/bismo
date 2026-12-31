import QtQuick
import QtQuick.Layouts
import org.kde.plasma.private.brightnesscontrolplugin
import "Icones.js" as I

ColumnLayout {
    id: a
    signal ouvrir(string page)
    spacing: 10
    ScreenBrightnessControl { id: ecrans; isSilent: true }
    GridLayout {
        Layout.fillWidth: true; columns: 2; rowSpacing: 10; columnSpacing: 10; uniformCellWidths: true
        Tuile { visible: menu.wifiPresent; Layout.fillWidth: true; nom: "Wi-Fi"; fleche: true; allume: menu.wifiAllume; detail: menu.wifiAllume ? menu.wifiNom || (menu.wifiArrive ? "Connexion…" : "Pas connecté") : "Coupé"; trait: menu.wifiAllume ? I.wifi : I.coupe; onBascule: menu.basculerWifi(); onOuvre: a.ouvrir("Wifi") }
        Tuile { visible: !menu.wifiPresent; Layout.fillWidth: true; cochable: false; nom: "Réseau"; allume: menu.enLigne; detail: menu.enLigne ? "Par câble" : "Débranché"; trait: I.cable; onBascule: menu.reglages("kcm_networkmanagement") }
        Tuile { visible: menu.blue?.present ?? false; Layout.fillWidth: true; nom: "Bluetooth"; fleche: true; allume: menu.blue?.allume ?? false; detail: menu.blue?.detail ?? ""; trait: I.blue; onBascule: menu.blue.basculer(); onOuvre: a.ouvrir("Blue") }
        Tuile { Layout.fillWidth: true; nom: "Au calme"; allume: menu.calme; detail: menu.calme ? "Aucune notification" : "Notifications actives"; trait: menu.calme ? I.calme : I.cloche; onBascule: menu.basculerCalme() }
        Tuile { Layout.fillWidth: true; cochable: false; Layout.columnSpan: menu.blue?.present ? 1 : 2; nom: "Clair, sombre"; allume: menu.theme !== "auto"; detail: ({ auto: "Automatique", clair: "Clair", sombre: "Sombre" })[menu.theme]; trait: menu.theme === "sombre" ? I.lune : I.soleil; onBascule: menu.themeSuivant() }
    }
    RowLayout {
        Layout.fillWidth: true; spacing: 10
        Volume { Layout.fillWidth: true }
        Rond { implicitWidth: 56; implicitHeight: 56; radius: 24; color: Qt.rgba(1, 1, 1, dessus ? .16 : .09); trait: I.droite; nom: "Détails du son"; onClic: a.ouvrir("Son") }
    }
    Repeater {
        model: ecrans.displays
        Jauge {
            required property var model
            Layout.fillWidth: true; nom: "Luminosité, " + model.label; trait: I.soleil; valeur: model.brightness / Math.max(1, model.maxBrightness)
            onRegle: v => ecrans.setBrightness(model.displayName, Math.round(Math.max(.02, v) * model.maxBrightness)) // jamais tout noir
        }
    }
    RowLayout {
        Layout.fillWidth: true; Layout.topMargin: 2
        Clic {
            visible: menu.batteriePresente; implicitHeight: 44; implicitWidth: b.width + 28; radius: 18; nom: "Batterie, " + menu.batterie + " %"; onClic: a.ouvrir("Batterie")
            Row { id: b; anchors.centerIn: parent; spacing: 10
                Trait { width: 26; height: 26; d: menu.branchee ? I.eclair : I.batterie(menu.batterie); anchors.verticalCenter: parent.verticalCenter }
                Mot { text: menu.batterie + " %"; anchors.verticalCenter: parent.verticalCenter }
                Mot { text: menu.autonomie; visible: text !== ""; taille: 15; poids: Font.Medium; color: "#cbc7e0"; anchors.verticalCenter: parent.verticalCenter }
            }
        }
        Item { Layout.fillWidth: true }
        Rond { trait: I.reglages; nom: "Réglages"; onClic: menu.reglages("") }
    }
}
