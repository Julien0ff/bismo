import QtQuick
import QtQuick.Effects
// une image aux coins ronds
Item {
    id: c
    property Item image
    property real rayon: 20
    Rectangle { id: masque; anchors.fill: parent; radius: c.rayon; layer.enabled: true; visible: false; antialiasing: true }
    MultiEffect { anchors.fill: parent; source: c.image; maskEnabled: true; maskSource: masque; maskThresholdMin: .5; maskSpreadAtMin: 1 }
}
