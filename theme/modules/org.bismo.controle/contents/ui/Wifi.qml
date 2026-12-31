import QtQuick
import QtQuick.Layouts
import org.kde.kitemmodels as KItemModels
import org.kde.plasma.networkmanagement as PlasmaNM
import "Icones.js" as I

Page {
    id: p
    titre: "Wi-Fi"; interrupteur: true; allume: menu.wifiAllume; module: "kcm_networkmanagement"
    onBascule: menu.basculerWifi()
    property string demande: ""      // réseau dont on attend le mot de passe
    property string rate: ""         // réseau qui n'a pas voulu
    property string essai: ""
    Component.onCompleted: menu.gestion.requestScan()
    Timer { interval: 10200; repeat: true; running: p.allume && p.demande === ""; onTriggered: menu.gestion.requestScan() }
    Connections { target: menu.gestion; function onConnectionActivationFailed(chemin, message) { p.rate = p.essai } }
    PlasmaNM.NetworkModel { id: tous }
    PlasmaNM.AppletProxyModel { id: tries; sourceModel: tous }
    KItemModels.KSortFilterProxyModel {
        id: reseaux
        sourceModel: tries; filterRoleName: "Type"
        filterRowCallback: (l, parent) => sourceModel.data(sourceModel.index(l, 0, parent), filterRole) === PlasmaNM.Enums.Wireless
    }
    Vide { visible: !p.allume; humeur: "souci"; titre: "Le Wi-Fi est coupé."; suite: "Rallume-le pour voir les réseaux autour de toi." }
    Vide { visible: p.allume && liste.count === 0; humeur: "calme"; titre: "Kubi cherche des réseaux…" }
    ListView {
        id: liste
        visible: p.allume && count > 0; model: reseaux; clip: true; boundsBehavior: Flickable.StopAtBounds
        Layout.fillWidth: true; implicitHeight: Math.min(contentHeight, 380); reuseItems: false
        displaced: Transition { NumberAnimation { properties: "y"; duration: 180; easing.type: Easing.OutCubic } }
        delegate: Column {
            id: d
            required property int index
            required property var model
            readonly property bool actif: model.ConnectionState === PlasmaNM.Enums.Activated
            readonly property bool encours: model.ConnectionState === PlasmaNM.Enums.Activating
            readonly property bool ouvert: model.SecurityType === PlasmaNM.Enums.NoneSecurity || model.SecurityType === PlasmaNM.Enums.UnknownSecurity
            readonly property bool simple: [PlasmaNM.Enums.StaticWep, PlasmaNM.Enums.WpaPsk, PlasmaNM.Enums.Wpa2Psk, PlasmaNM.Enums.SAE].includes(model.SecurityType)
            readonly property string nomReseau: model.ItemUniqueName
            readonly property bool attend: p.demande === nomReseau
            width: liste.width
            function toucher() {
                p.rate = ""; p.essai = nomReseau
                if (actif || encours) menu.gestion.deactivateConnection(model.ConnectionPath, model.DevicePath)
                else if (model.Uuid) menu.gestion.activateConnection(model.ConnectionPath, model.DevicePath, model.SpecificPath)
                else if (ouvert) menu.gestion.addAndActivateConnection(model.DevicePath, model.SpecificPath)
                else if (simple) { p.demande = attend ? "" : nomReseau; geler(attend) }
                else menu.reglages("kcm_networkmanagement") // réseau d'entreprise : il faut plus qu'un mot de passe
            }
            // la liste ne bouge pas pendant qu'on tape
            function geler(oui) { tries.setData(tries.mapFromSource ? tries.index(index, 0) : tries.index(index, 0), oui, PlasmaNM.NetworkModel.DelayModelUpdatesRole) }
            function rejoindre() { if (champ.text.length < 8) return; p.essai = nomReseau; menu.gestion.addAndActivateConnection(model.DevicePath, model.SpecificPath, champ.text); geler(false); p.demande = "" }
            Mot { visible: d.index === (menu.wifiRejoint ? 1 : 0); height: visible ? 36 : 0; leftPadding: 14; verticalAlignment: Text.AlignVCenter; text: menu.wifiRejoint ? "Autres réseaux" : "Réseaux autour de toi"; taille: 14; color: "#cbc7e0" }
            Rang {
                width: parent.width; trait: I.force(d.model.Signal); texte: d.nomReseau; choisi: d.actif || d.attend
                detail: d.actif ? "Connecté" : d.encours ? "Connexion…" : p.rate === d.nomReseau ? "Ça n'a pas marché" : d.model.Uuid ? "Connu" : d.ouvert ? "Ouvert" : ""
                marque: d.actif ? I.ok : d.ouvert || d.model.Uuid || d.encours ? "" : I.cadenas
                onClic: d.toucher()
            }
            Row {
                visible: d.attend; topPadding: 6; bottomPadding: 10; leftPadding: 50; spacing: 8
                onVisibleChanged: if (visible) champ.forceActiveFocus()
                Rectangle {
                    width: d.width - 50 - 8 - bouton.width - 8; height: 44; radius: 16; color: Qt.rgba(1, 1, 1, .12); border.width: champ.activeFocus ? 3 : 0; border.color: "#b7a2ff"
                    TextInput {
                        id: champ
                        anchors { fill: parent; leftMargin: 14; rightMargin: 14 } verticalAlignment: TextInput.AlignVCenter; clip: true; echoMode: TextInput.Password; passwordCharacter: "•"
                        color: "#fff"; selectionColor: "#5b32dd"; font: indice.font; onAccepted: d.rejoindre()
                        Keys.onEscapePressed: { d.geler(false); p.demande = "" }
                        Accessible.role: Accessible.EditableText; Accessible.name: "Mot de passe de " + d.nomReseau; Accessible.passwordEdit: true
                    }
                    Mot { id: indice; x: 14; anchors.verticalCenter: parent.verticalCenter; visible: champ.text === ""; text: "Mot de passe"; poids: Font.Medium; color: "#cbc7e0" }
                }
                Clic { id: bouton; width: 112; height: 44; radius: 22; enabled: champ.text.length >= 8; opacity: enabled ? 1 : .5; color: "#6d45ee"; nom: "Rejoindre"; onClic: d.rejoindre(); Mot { anchors.centerIn: parent; text: "Rejoindre"; poids: Font.Bold } }
            }
        }
    }
}
