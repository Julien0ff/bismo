import QtQuick
import org.kde.bluezqt as BluezQt

// Séparé du reste : sans Bluetooth installé, ce fichier ne charge pas et la tuile disparaît
QtObject {
    readonly property var gestion: BluezQt.Manager
    readonly property bool present: gestion.operational && gestion.adapters.length > 0
    readonly property bool allume: present && !gestion.bluetoothBlocked && gestion.bluetoothOperational
    readonly property var relies: gestion.devices.filter(a => a.connected)
    readonly property string detail: !allume ? "Coupé" : relies.length === 1 ? relies[0].name : relies.length > 1 ? relies.length + " appareils" : "Allumé"
    function basculer() { const v = !allume; gestion.bluetoothBlocked = !v; for (const a of gestion.adapters) a.powered = v }
}
