import QtQuick
import org.kde.plasma.private.volume
import "Icones.js" as I

Jauge {
    readonly property var sortie: PreferredDevice.sink
    enabled: !!sortie; opacity: enabled ? 1 : .5
    nom: "Volume"; trait: valeur > 0 ? I.son : I.muet
    valeur: !sortie || sortie.muted ? 0 : sortie.volume / PulseAudio.NormalVolume
    onRegle: v => { sortie.muted = v === 0; if (v > 0) sortie.volume = Math.round(v * PulseAudio.NormalVolume) }
    onLache: if (sortie) retour.play(sortie.index)
    onIcone: sortie.muted = !sortie.muted
    VolumeFeedback { id: retour }
}
