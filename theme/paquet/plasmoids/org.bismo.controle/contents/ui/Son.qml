import QtQuick
import QtQuick.Layouts
import org.kde.plasma.private.volume
import "Icones.js" as I

Page {
    id: p
    titre: "Son"; module: "kcm_pulseaudio"
    Volume { Layout.fillWidth: true }
    Mot { Layout.topMargin: 12; Layout.leftMargin: 14; Layout.bottomMargin: 4; text: "Écouter sur"; taille: 14; color: "#cbc7e0" }
    PulseObjectFilterModel { id: sorties; filterOutInactiveDevices: true; filterVirtualDevices: true; sourceModel: SinkModel {} }
    PulseObjectFilterModel { id: flux; filters: [{ role: "VirtualStream", value: false }, { role: "Client", value: c => c.name !== "libcanberra" }]; sourceModel: SinkInputModel {} }
    Repeater {
        model: sorties
        Rang {
            required property var model
            readonly property var objet: model.PulseObject
            Layout.fillWidth: true; texte: model.Description || model.Name; choisi: objet?.default ?? false
            trait: I.sortie(texte, objet?.formFactor ?? ""); marque: choisi ? I.ok : ""
            onClic: objet.default = true
        }
    }
    Mot { visible: sorties.count === 0; Layout.leftMargin: 14; Layout.bottomMargin: 8; text: "Aucune sortie audio branchée"; poids: Font.Medium }
    Mot { visible: flux.count > 0; Layout.topMargin: 12; Layout.leftMargin: 14; Layout.bottomMargin: 4; text: "Volume par app"; taille: 14; color: "#cbc7e0" }
    Repeater {
        model: flux
        RowLayout {
            id: a
            required property var model
            readonly property var objet: model.PulseObject
            Layout.fillWidth: true; Layout.leftMargin: 14; Layout.bottomMargin: 6; spacing: 12
            Mot { Layout.preferredWidth: 110; text: a.model.Client?.name || a.model.Name }
            Jauge { Layout.fillWidth: true; implicitHeight: 44; radius: 20; nom: "Volume de " + (a.model.Client?.name || a.model.Name); valeur: a.objet?.muted ? 0 : (a.objet?.volume ?? 0) / PulseAudio.NormalVolume; onRegle: v => { a.objet.muted = v === 0; a.objet.volume = v * PulseAudio.NormalVolume } }
        }
    }
    Rang {
        readonly property var micro: PreferredDevice.source
        visible: !!micro; Layout.fillWidth: true; Layout.topMargin: 6; cochable: true
        texte: micro?.muted ? "Micro coupé" : "Micro ouvert"; detail: micro?.muted ? "" : "Toucher pour couper"; trait: micro?.muted ? I.microCoupe : I.micro
        onClic: micro.muted = !micro.muted
    }
}
