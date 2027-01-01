import QtQuick
// une photo du téléphone : sa miniature, et un anneau pendant qu'elle arrive
Item {
    id: v
    property var photo: ({ id: -1 })
    property real rayon: 20
    readonly property string fichier: { ui.tour; return ui.minis[photo.id] || photo.vignette || "" }
    readonly property bool arrive: { ui.tour; return !!ui.attendues[photo.id] }
    Rectangle { anchors.fill: parent; radius: v.rayon; color: ui.creux }
    Image { id: im; anchors.fill: parent; source: v.fichier ? "file://" + v.fichier.split("/").map(encodeURIComponent).join("/") : ""; sourceSize: Qt.size(360, 360); fillMode: Image.PreserveAspectCrop; asynchronous: true; visible: false }
    Coins { anchors.fill: parent; image: im; rayon: v.rayon; opacity: im.status === Image.Ready ? 1 : 0; Behavior on opacity { NumberAnimation { duration: 180 } } }
    Rectangle { anchors.centerIn: parent; width: 46; height: 46; radius: 15; color: "#ffac49"; visible: v.arrive; antialiasing: true // une couche de Kubi qui tourne
        RotationAnimation on rotation { running: v.arrive; from: 0; to: 360; duration: 1400; loops: Animation.Infinite } }
}
