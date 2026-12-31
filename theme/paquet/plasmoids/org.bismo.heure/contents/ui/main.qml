import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import org.kde.plasma.workspace.calendar as Calendrier

// L'heure dans la barre, et le mois en cours quand on clique
PlasmoidItem {
    id: h
    property date maintenant: new Date()
    readonly property string heure: maintenant.toLocaleTimeString(Qt.locale(), Locale.ShortFormat)
    readonly property string jour: { const s = maintenant.toLocaleDateString(Qt.locale(), Locale.LongFormat); return s.charAt(0).toUpperCase() + s.slice(1) }
    preferredRepresentation: compactRepresentation
    hideOnWindowDeactivate: true
    Plasmoid.icon: "preferences-system-time"
    toolTipMainText: jour
    toolTipSubText: ""

    // un réveil par minute, calé sur le changement de minute
    Timer {
        running: true; repeat: true; triggeredOnStart: true; interval: 60000
        onTriggered: { const d = new Date(); h.maintenant = d; interval = Math.max(200, 60020 - d.getSeconds() * 1000 - d.getMilliseconds()) }
    }

    compactRepresentation: Item {
        Layout.minimumWidth: t.implicitWidth + 20
        Layout.maximumWidth: t.implicitWidth + 20
        Rectangle {
            anchors.centerIn: parent; width: parent.width; height: Math.min(46, parent.height); radius: height / 2; color: "#fff"
            opacity: h.expanded || s.containsMouse ? .12 : 0
            Behavior on opacity { NumberAnimation { duration: Kirigami.Units.shortDuration } }
        }
        Text {
            id: t
            anchors.centerIn: parent; text: h.heure; color: "#fff"; textFormat: Text.PlainText
            font { family: Kirigami.Theme.defaultFont.family; pixelSize: 16; weight: Font.DemiBold; features: ({ "tnum": 1 }) }
        }
        MouseArea { id: s; property bool etait: false; anchors.fill: parent; hoverEnabled: true; onPressed: etait = h.expanded; onClicked: h.expanded = !etait }
        Accessible.role: Accessible.Button
        Accessible.name: h.heure + ", " + h.jour
        Accessible.onPressAction: h.expanded = !h.expanded
    }

    fullRepresentation: ColumnLayout {
        Layout.preferredWidth: 380; Layout.preferredHeight: 440; Layout.minimumWidth: 340; Layout.minimumHeight: 400
        spacing: 8
        Text { Layout.leftMargin: 12; Layout.topMargin: 8; text: h.jour; color: "#fff"; font { family: Kirigami.Theme.defaultFont.family; pixelSize: 20; weight: Font.Bold } }
        Calendrier.MonthView {
            Layout.fillWidth: true; Layout.fillHeight: true
            today: h.maintenant; borderOpacity: 0; firstDayOfWeek: Qt.locale().firstDayOfWeek
        }
    }
}
