import QtQuick
import QtQuick.Layouts
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5
import org.kde.plasma.plasmoid

PlasmoidItem {
    preferredRepresentation: fullRepresentation
    P5.DataSource { id: lanceur; engine: "executable"; onNewData: (s, d) => disconnectSource(s) }

    // clic droit, comme partout sur la barre
    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: Qt.locale().name.startsWith("en") ? "Customize the Bar…" : "Personnaliser la barre…"
            icon.name: "configure"
            onTriggered: lanceur.connectSource("bismo-barre")
        }
    ]
    Layout.minimumWidth: 14
    Layout.maximumWidth: 14
    fullRepresentation: Item {
        Layout.minimumWidth: 14
        Layout.maximumWidth: 14
        Rectangle { anchors.centerIn: parent; width: 2; height: 30; radius: 1; color: "#fff"; opacity: .22 }
    }
}
