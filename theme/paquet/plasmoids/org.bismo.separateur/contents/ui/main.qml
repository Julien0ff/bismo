import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid

PlasmoidItem {
    preferredRepresentation: fullRepresentation
    Layout.minimumWidth: 14
    Layout.maximumWidth: 14
    fullRepresentation: Item {
        Layout.minimumWidth: 14
        Layout.maximumWidth: 14
        Rectangle { anchors.centerIn: parent; width: 2; height: 30; radius: 1; color: "#fff"; opacity: .22 }
    }
}
