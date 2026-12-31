import QtQuick
import QtQuick.Layouts
import org.kde.bluezqt as BluezQt
import "Icones.js" as I

Page {
    id: p
    readonly property var gestion: BluezQt.Manager
    titre: "Bluetooth"; interrupteur: true; allume: menu.blue?.allume ?? false; module: "kcm_bluetooth"
    onBascule: menu.blue.basculer()
    Vide { visible: !p.allume; humeur: "souci"; titre: "Le Bluetooth est coupé."; suite: "Rallume-le pour retrouver ton casque ou ta souris." }
    Vide { visible: p.allume && p.gestion.devices.length === 0; titre: "Aucun appareil pour l'instant." }
    Repeater {
        model: p.allume ? p.gestion.devices.filter(a => a.paired).sort((a, b) => b.connected - a.connected || a.name.localeCompare(b.name)) : []
        Rang {
            required property var modelData
            property bool attend: false
            Layout.fillWidth: true; texte: modelData.name; choisi: modelData.connected
            trait: /head|audio/.test(modelData.icon) ? I.casque : I.blue
            detail: attend ? "Un instant…" : modelData.connected ? (modelData.battery ? modelData.battery.percentage + " %" : "Connecté") : ""
            marque: modelData.connected ? I.ok : ""
            onClic: { attend = true; const a = modelData.connected ? modelData.disconnectFromDevice() : modelData.connectToDevice(); a.finished.connect(() => attend = false) }
        }
    }
    Rang { visible: p.allume; Layout.fillWidth: true; Layout.topMargin: 6; trait: "M12 5v14M5 12h14"; texte: "Ajouter un appareil"; onClic: { menu.expanded = false; menu.lancer("bluedevil-wizard") } }
}
