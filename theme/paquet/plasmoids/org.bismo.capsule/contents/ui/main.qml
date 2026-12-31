import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.plasma.private.mpris as Mpris

PlasmoidItem {
    id: c
    readonly property var lecteur: mpris.currentPlayer
    readonly property bool joue: lecteur?.playbackStatus === Mpris.PlaybackStatus.Playing
    readonly property bool presente: (lecteur?.playbackStatus ?? 0) > Mpris.PlaybackStatus.Stopped && (lecteur?.track ?? "") !== ""
    readonly property string police: Kirigami.Theme.defaultFont.family
    switchWidth: 0; switchHeight: 0
    preferredRepresentation: compactRepresentation
    Plasmoid.status: presente ? PlasmaCore.Types.ActiveStatus : PlasmaCore.Types.HiddenStatus
    onPresenteChanged: if (!presente) expanded = false
    toolTipMainText: lecteur?.track ?? ""
    toolTipSubText: lecteur?.artist ?? ""
    Mpris.Mpris2Model { id: mpris }

    function duree(us) { const s = Math.max(0, Math.floor(us / 1e6)); return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0") }

    component Pochette: Item {
        property int coin: 10
        Rectangle { id: fond; anchors.fill: parent; radius: parent.coin; color: "#fb5a9f"; visible: img.status !== Image.Ready }
        Kirigami.Icon { anchors.fill: parent; roundToIconSize: false; source: "org.kde.elisa"; visible: img.status !== Image.Ready }
        Image {
            id: img; anchors.fill: parent; source: c.lecteur?.artUrl ?? ""; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize: Qt.size(160, 160)
            layer.enabled: true; layer.effect: MultiEffect { maskEnabled: true; maskSource: masque; maskThresholdMin: .5; maskSpreadAtMin: 1 }
        }
        Item { id: masque; anchors.fill: parent; layer.enabled: true; visible: false; Rectangle { anchors.fill: parent; radius: masque.parent.coin } }
    }
    component Rond: Item {
        id: r
        property string trait
        property string nom
        property bool plein: false
        signal clic
        implicitWidth: 44; implicitHeight: 44; opacity: enabled ? 1 : .4
        Accessible.role: Accessible.Button
        Accessible.name: nom
        Accessible.onPressAction: clic()
        Rectangle { anchors.fill: parent; radius: 22; color: "#fff"; opacity: r.plein ? 1 : z.containsMouse ? .14 : 0 }
        Trait { anchors.centerIn: parent; d: r.trait; couleur: r.plein ? "#1d1932" : "#fff" }
        MouseArea { id: z; anchors.fill: parent; hoverEnabled: true; onClicked: r.clic() }
    }

    compactRepresentation: Item {
        Layout.minimumWidth: c.presente ? pilule.width + 8 : 0
        Layout.maximumWidth: Layout.minimumWidth
        visible: c.presente
        Rectangle {
            id: pilule
            anchors.centerIn: parent; height: 46; radius: 23; width: 7 + 32 + 10 + titre.width + 16
            color: Qt.rgba(1, .616, .42, z.containsMouse || c.expanded ? .36 : .24); border.width: 1.5; border.color: Qt.rgba(1, .616, .42, .6)
            Pochette { x: 7; width: 32; height: 32; coin: 11; anchors.verticalCenter: parent.verticalCenter; opacity: c.joue ? 1 : .6 }
            Text {
                id: titre
                x: 49; anchors.verticalCenter: parent.verticalCenter; width: Math.min(implicitWidth, 170); elide: Text.ElideRight; textFormat: Text.PlainText
                text: c.lecteur?.track ?? ""; color: "#fff"; font { family: c.police; pixelSize: 15; weight: Font.DemiBold }
            }
        }
        MouseArea {
            id: z
            property bool etait: false
            anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.MiddleButton
            onPressed: etait = c.expanded
            onClicked: e => { if (e.button === Qt.MiddleButton) c.lecteur.PlayPause(); else c.expanded = !etait }
        }
        Accessible.role: Accessible.Button
        Accessible.name: "Musique : " + (c.lecteur?.track ?? "")
        Accessible.onPressAction: c.expanded = !c.expanded
    }

    fullRepresentation: ColumnLayout {
        Layout.preferredWidth: 324; Layout.minimumWidth: 324; Layout.maximumWidth: 324
        Layout.preferredHeight: 162; Layout.minimumHeight: 162; Layout.maximumHeight: 162
        spacing: 14
        Timer { interval: 1000; repeat: true; triggeredOnStart: true; running: c.expanded && c.presente; onTriggered: c.lecteur.updatePosition() }
        RowLayout {
            Layout.margins: 6; Layout.bottomMargin: 0; spacing: 14
            Pochette { implicitWidth: 60; implicitHeight: 60; coin: 18 }
            ColumnLayout {
                spacing: 2
                Text { Layout.fillWidth: true; elide: Text.ElideRight; textFormat: Text.PlainText; text: c.lecteur?.track ?? ""; color: "#fff"; font { family: c.police; pixelSize: 18; weight: Font.Bold } }
                Text { Layout.fillWidth: true; elide: Text.ElideRight; textFormat: Text.PlainText; text: c.lecteur?.artist || "Artiste inconnu"; color: "#cbc7e0"; font { family: c.police; pixelSize: 14 } }
            }
        }
        Item { // barre d'avancement : 8 px à voir, 24 px à cliquer
            Layout.fillWidth: true; Layout.leftMargin: 6; Layout.rightMargin: 6; implicitHeight: 8
            Rectangle { id: rail; anchors.fill: parent; radius: 4; color: Qt.rgba(1, 1, 1, .18) }
            Rectangle { height: 8; radius: 4; color: "#ff9d6b"; width: c.lecteur?.length > 0 ? Math.max(8, rail.width * Math.min(1, c.lecteur.position / c.lecteur.length)) : 0 }
            MouseArea { anchors.fill: parent; anchors.margins: -8; enabled: c.lecteur?.canSeek ?? false; onClicked: e => { c.lecteur.position = c.lecteur.length * Math.max(0, Math.min(1, (e.x - 8) / rail.width)) } }
        }
        RowLayout {
            Layout.leftMargin: 6; Layout.rightMargin: 6; spacing: 10
            Text { Layout.preferredWidth: 44; text: c.duree(c.lecteur?.position ?? 0); color: "#cbc7e0"; font { family: c.police; pixelSize: 13 } }
            Item { Layout.fillWidth: true }
            Rond { nom: "Précédent"; enabled: c.lecteur?.canGoPrevious ?? false; trait: "M18 6v12l-9-6zM6 6v12"; onClic: c.lecteur.Previous() }
            Rond { nom: c.joue ? "Pause" : "Lecture"; plein: true; trait: c.joue ? "M8.5 6v12M15.5 6v12" : "M8.5 5.5v13l10-6.500z"; onClic: c.lecteur.PlayPause() }
            Rond { nom: "Suivant"; enabled: c.lecteur?.canGoNext ?? false; trait: "M6 6v12l9-6zM18 6v12"; onClic: c.lecteur.Next() }
            Item { Layout.fillWidth: true }
            Text { Layout.preferredWidth: 44; horizontalAlignment: Text.AlignRight; text: c.duree(c.lecteur?.length ?? 0); color: "#cbc7e0"; font { family: c.police; pixelSize: 13 } }
        }
    }
}
