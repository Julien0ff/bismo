import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5
import org.kde.plasma.plasmoid
import org.kde.plasma.private.kicker as Kicker

PlasmoidItem {
    id: appli
    switchWidth: 0; switchHeight: 0
    preferredRepresentation: compactRepresentation
    hideOnWindowDeactivate: true
    Plasmoid.icon: "bismo-logo"
    toolTipMainText: "Menu"
    toolTipSubText: ""
    P5.DataSource { id: lanceur; engine: "executable"; onNewData: (s, d) => disconnectSource(s) }

    // clic droit, comme partout sur la barre
    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: Qt.locale().name.startsWith("en") ? "Customize the Bar…" : "Personnaliser la barre…"
            icon.name: "configure"
            onTriggered: lanceur.connectSource("bismo-barre")
        }
    ]

    property alias racine: racine
    property alias recherche: recherche
    property alias recents: recents

    Kicker.RootModel {
        id: racine
        autoPopulate: false
        appletInterface: appli
        appNameFormat: 0; flat: true; sorted: true
        showSeparators: false; showRootSeparator: false
        showAllApps: false; showTopLevelItems: false
        showRecentApps: false; showRecentDocs: false; showRecentFolders: false
        showPowerSession: false; showFavoritesPlaceholder: false
        Component.onCompleted: {
            favoritesModel.initForClient("org.bismo.menu.favoris-" + Plasmoid.id)
            if (!Plasmoid.configuration.favorisPrets) {
                favoritesModel.portOldFavorites(Plasmoid.configuration.favoris)
                Plasmoid.configuration.favorisPrets = true
            }
            refresh()
        }
    }
    Kicker.RunnerModel {
        id: recherche
        appletInterface: appli
        favoritesModel: racine.favoritesModel
        mergeResults: true
        runners: ["krunner_services", "krunner_systemsettings", "krunner_recentdocuments", "baloosearch", "calculator", "unitconverter", "krunner_powerdevil", "krunner_sessions", "locations"]
    }
    Kicker.RecentUsageModel { id: recents; shownItems: Kicker.RecentUsageModel.OnlyDocs; ordering: Kicker.RecentUsageModel.Recent }

    // la vue plein écran n'est créée qu'à la première ouverture
    Loader { id: toutes; active: false; sourceComponent: ToutesLesApps { menu: appli; visualParent: appli } }
    function montrerTout() { toutes.active = true; toutes.item.ouvrir() }

    compactRepresentation: Item {
        Layout.minimumWidth: 54
        Layout.maximumWidth: 54
        Kirigami.Icon {
            anchors.centerIn: parent; width: 46; height: 46; roundToIconSize: false; source: "bismo-logo"
            scale: s.pressed ? .92 : s.containsMouse || appli.expanded ? 1.1 : 1
            Behavior on scale { NumberAnimation { duration: Kirigami.Units.longDuration; easing.type: Easing.OutBack; easing.overshoot: 2 } }
        }
        MouseArea {
            id: s
            property bool etait: false
            anchors.fill: parent; hoverEnabled: true
            onPressed: etait = appli.expanded
            onClicked: appli.expanded = !etait
        }
        Accessible.role: Accessible.Button
        Accessible.name: "Menu"
        Accessible.onPressAction: appli.expanded = !appli.expanded
    }
    fullRepresentation: Panneau { menu: appli }
}
