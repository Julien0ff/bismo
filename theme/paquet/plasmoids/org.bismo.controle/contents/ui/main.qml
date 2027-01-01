import QtQuick
import QtQuick.Layouts
import org.kde.kcmutils as KCMUtils
import org.kde.notificationmanager as Notifs
import org.kde.plasma.networkmanagement as PlasmaNM
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5
import org.kde.plasma.plasmoid
import org.kde.plasma.private.battery
import org.kde.plasma.private.volume
import "Icones.js" as I

// Le panneau de contrôle de Bismo : une pilule dans la barre, un seul panneau, des pages de détail
PlasmoidItem {
    id: menu
    switchWidth: 0; switchHeight: 0
    preferredRepresentation: compactRepresentation
    toolTipMainText: "Contrôle"

    // clic droit, comme partout sur la barre
    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: Qt.locale().name.startsWith("en") ? "Customize the Bar…" : "Personnaliser la barre…"
            icon.name: "configure"
            onTriggered: commande.connectSource("bismo-barre")
        }
    ]
    toolTipSubText: [wifiPresent ? (wifiAllume ? "Wi-Fi : " + (wifiNom || "pas connecté") : "Wi-Fi coupé") : enLigne ? "Connecté par câble" : "Pas de réseau", sortie ? (sortie.muted ? "Son coupé" : "Son : " + Math.round(sortie.volume / PulseAudio.NormalVolume * 100) + " %") : "Pas de son", batteriePresente ? "Batterie : " + batterie + " %" : ""].filter(Boolean).join("\n")

    // ---- réseau
    readonly property alias gestion: gestionnaire
    readonly property bool wifiPresent: appareils.wirelessDeviceAvailable
    readonly property bool wifiAllume: connexions.wirelessEnabled && connexions.wirelessHwEnabled
    readonly property bool enLigne: etatReseau.connectivity === 4 || etatReseau.activeConnections !== ""
    property string wifiNom: ""
    property int wifiForce: 100
    readonly property bool wifiRejoint: wifiNom !== ""
    PlasmaNM.Handler { id: gestionnaire }
    PlasmaNM.AvailableDevices { id: appareils }
    PlasmaNM.EnabledConnections { id: connexions }
    PlasmaNM.NetworkStatus { id: etatReseau }
    PlasmaNM.ConnectionIcon { id: liaison; connectivity: etatReseau.connectivity }
    readonly property bool wifiArrive: liaison.connecting && !wifiRejoint
    PlasmaNM.NetworkModel { id: reseaux }
    Instantiator { // le réseau Wi-Fi en cours, son nom et sa force
        model: reseaux
        delegate: QtObject {
            required property var model
            readonly property bool actif: model.Type === PlasmaNM.Enums.Wireless && model.ConnectionState === PlasmaNM.Enums.Activated
            readonly property int force: model.Signal
            onForceChanged: if (actif) menu.wifiForce = force
            onActifChanged: { if (actif) { menu.wifiNom = model.ItemUniqueName; menu.wifiForce = force } else if (menu.wifiNom === model.ItemUniqueName) menu.wifiNom = "" }
            Component.onCompleted: if (actif) { menu.wifiNom = model.ItemUniqueName; menu.wifiForce = force }
        }
        onObjectRemoved: (i, o) => { if (o.actif) menu.wifiNom = "" }
    }
    function basculerWifi() { gestionnaire.enableWireless(!wifiAllume) }

    // ---- Bluetooth, s'il est installé
    readonly property var blue: chargeur.item
    Loader { id: chargeur; source: "EtatBlue.qml" }

    // ---- son et batterie
    readonly property var sortie: PreferredDevice.sink
    BatteryControlModel { id: pile }
    readonly property bool batteriePresente: pile.hasInternalBatteries
    readonly property int batterie: pile.percent
    readonly property bool branchee: pile.pluggedIn
    readonly property string autonomie: {
        const m = Math.round(pile.smoothedRemainingMsec / 60000)
        if (!batteriePresente || m <= 0) return branchee && batterie >= 99 ? "Pleine" : ""
        const t = m >= 60 ? Math.floor(m / 60) + " h " + String(m % 60).padStart(2, "0") : m + " min"
        return branchee ? "pleine dans " + t : "encore " + t
    }

    // ---- notifications
    Notifs.Settings { id: notifs; live: true }
    property var maintenant: new Date()
    readonly property bool calme: { const d = notifs.notificationsInhibitedUntil; return d && !isNaN(d.getTime()) && d > maintenant }
    function basculerCalme() {
        maintenant = new Date()
        if (calme) { notifs.notificationsInhibitedUntil = undefined; notifs.revokeApplicationInhibitions() }
        else { const d = new Date(); d.setFullYear(d.getFullYear() + 1); notifs.notificationsInhibitedUntil = d }
        notifs.save()
    }

    // ---- thème : automatique, clair, sombre
    property string theme: "auto"
    function themeSuivant() { theme = ({ auto: "clair", clair: "sombre", sombre: "auto" })[theme]; lancer("bismo-theme " + theme) }
    function lancer(c) { commande.connectSource(c) }
    P5.DataSource { id: commande; engine: "executable"; onNewData: (s, d) => { disconnectSource(s); if (s.startsWith("kreadconfig6")) menu.theme = d.stdout.trim().split("\n")[0] === "true" ? "auto" : d.stdout.includes("sombre") ? "sombre" : "clair" } }
    function lireTheme() { lancer("kreadconfig6 --file kdeglobals --group KDE --key AutomaticLookAndFeel --default true; kreadconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage --default org.bismo.clair") }
    Component.onCompleted: lireTheme()
    onExpandedChanged: if (menu.expanded) { maintenant = new Date(); lireTheme() }
    function reglages(m) { expanded = false; m ? KCMUtils.KCMLauncher.openSystemSettings(m) : lancer("systemsettings") }

    compactRepresentation: Item {
        id: pilule
        Layout.minimumWidth: rang.width + 28 + 8; Layout.maximumWidth: Layout.minimumWidth
        Rectangle {
            anchors.centerIn: parent; width: rang.width + 28; height: 46; radius: 23
            color: Qt.rgba(1, 1, 1, menu.expanded ? .26 : z.containsMouse ? .2 : .12)
            Behavior on color { ColorAnimation { duration: 140 } }
            Row {
                id: rang
                anchors.centerIn: parent; spacing: 12
                Trait { d: menu.wifiPresent ? (!menu.wifiAllume ? I.coupe : menu.wifiRejoint ? I.force(menu.wifiForce) : I.faible) : I.cable; opacity: menu.enLigne || menu.wifiRejoint ? 1 : .55 }
                Trait { d: menu.sortie && !menu.sortie.muted && menu.sortie.volume > 0 ? I.son : I.muet }
                Trait { visible: menu.batteriePresente; d: menu.branchee ? I.eclair : I.batterie(menu.batterie); couleur: menu.batterie <= 12 && !menu.branchee ? "#ff9d6b" : "#fff" }
            }
        }
        MouseArea {
            id: z
            property bool etait: false
            property real molette: 0
            anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.MiddleButton
            onPressed: etait = menu.expanded
            onClicked: e => { if (e.button === Qt.MiddleButton) GlobalService.globalMuteSinks(); else menu.expanded = !etait }
            onWheel: e => { molette += e.angleDelta.y; while (Math.abs(molette) >= 120) { const s = Math.sign(molette); molette -= 120 * s; s > 0 ? GlobalService.volumeUp() : GlobalService.volumeDown() } }
        }
        Accessible.role: Accessible.Button
        Accessible.name: menu.toolTipMainText + ". " + menu.toolTipSubText
        Accessible.onPressAction: menu.expanded = !menu.expanded
    }

    fullRepresentation: Item {
        id: full
        property string page: "Accueil"
        readonly property int h: scene.item ? scene.item.implicitHeight : 300
        Layout.preferredWidth: 412; Layout.minimumWidth: 412; Layout.maximumWidth: 412
        Layout.preferredHeight: h + 8; Layout.minimumHeight: h + 8; Layout.maximumHeight: h + 8
        clip: true
        function aller(p) { scene.sens = p === "Accueil" ? -1 : 1; page = p; glisse.restart() }
        Connections { target: menu; function onExpandedChanged() { if (menu.expanded) { full.page = "Accueil"; scene.forceActiveFocus() } } }
        Keys.onEscapePressed: page === "Accueil" ? menu.expanded = false : aller("Accueil")
        Loader {
            id: scene
            property int sens: 1
            property real pas: 0
            y: 4; x: 4 + pas; width: parent.width - 8; focus: true
            source: full.page + ".qml"
            transform: Scale { origin.x: scene.width / 2; origin.y: scene.height / 2 }
            ParallelAnimation {
                id: glisse
                NumberAnimation { target: scene; property: "pas"; from: 36 * scene.sens; to: 0; duration: 240; easing.type: Easing.OutCubic }
                NumberAnimation { target: scene; property: "opacity"; from: 0; to: 1; duration: 180 }
            }
        }
        Connections { target: scene.item; ignoreUnknownSignals: true; function onOuvrir(p) { full.aller(p) } function onRetour() { full.aller("Accueil") } }
    }
}
