import QtCore
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

// L'horloge du bureau : posée sur le fond, sans carte
PlasmoidItem {
    id: h
    readonly property real u: Math.max(.6, Screen.height / 900) * [.7, 1, 1.3][Math.max(0, Math.min(2, Plasmoid.configuration.taille))]
    // on regarde le fond lui-même : il peut être sombre alors que les fenêtres sont claires. En attendant sa couleur, on suit les fenêtres
    property bool nuit: systeme.window.hslLightness < .5
    readonly property var encres: nuit ? ["#ffffff", "#cbb8ff", "#ff9fd0", "#9fd4ff", "#83f7d8"] : ["#17161f", "#5b32dd", "#b3246a", "#1b57ba", "#0a6552"]
    // place réservée au texte le plus large, pour que rien ne bouge d'une minute à l'autre
    readonly property var place: ({ "lettres": [860, 190], "chiffres": [620, 210], "empilee": [300, 330], "aiguilles": [280, 262], "cristal": [280, 262] })[Plasmoid.configuration.style] || [860, 190]
    property date maintenant: new Date()
    property Item dessous: null // la partie du fond cachée par l'horloge : un fond peut être sombre ici et vif ailleurs

    // l'écran verrouillé reprend ces choix (theme/verrou/LockScreenUi.qml)
    Settings {
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/bismo-horlogerc"
        category: "Horloge"
        property string style: Plasmoid.configuration.style
        property int taille: Plasmoid.configuration.taille
        property int couleur: Plasmoid.configuration.couleur
        property bool date: Plasmoid.configuration.date
    }

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    toolTipMainText: ""
    toolTipSubText: ""

    signal regarder()
    SystemPalette { id: systeme; onWindowChanged: { regarde.fois = 0; regarde.restart() } }
    Kirigami.ImageColors {
        id: fond
        source: h.dessous
        // ce qui rend l'heure illisible, c'est du très sombre sous du noir ou du très clair sous du blanc : on compte les deux
        onPaletteChanged: {
            if (!palette.length) return
            let sombre = 0, clair = 0, somme = 0, poids = 0
            for (const s of palette) { const c = s.color, l = .299 * c.r + .587 * c.g + .114 * c.b; somme += l * s.ratio; poids += s.ratio; if (l < .3) sombre += s.ratio; else if (l > .8) clair += s.ratio }
            h.nuit = sombre + clair > .1 * poids ? sombre > clair : somme < .5 * poids
        }
    }
    Timer { // le fond peut finir de charger ou de fondre après le signal : on regarde quatre fois, puis on s'arrête
        id: regarde
        property int fois: 0
        interval: 1500; running: true; repeat: true
        onTriggered: { h.regarder(); if (++fois >= 4) { fois = 0; stop() } }
    }
    Connections { target: Plasmoid.containment?.wallpaperGraphicsObject ?? null; ignoreUnknownSignals: true; function onAccentColorChanged() { regarde.fois = 0; regarde.restart() } } // le fond vient de changer
    Timer {
        running: true; repeat: true; triggeredOnStart: true; interval: 60000
        onTriggered: { const d = new Date(); h.maintenant = d; h.regarder(); interval = Math.max(200, 60020 - d.getSeconds() * 1000 - d.getMilliseconds()) }
    }

    fullRepresentation: Item {
        Layout.minimumWidth: h.place[0] * h.u
        Layout.minimumHeight: (h.place[1] + (Plasmoid.configuration.date ? 56 : 0)) * h.u
        id: vue
        // une toute petite copie de ce morceau de fond, presque transparente : invisible elle ne serait pas dessinée
        ShaderEffectSource {
            id: copie
            width: 96; height: 48; z: -1; opacity: .004; live: false; hideSource: false
            sourceItem: Plasmoid.containment?.wallpaperGraphicsObject ?? null
            Component.onCompleted: h.dessous = copie
            Connections {
                target: h
                function onRegarder() {
                    const p = copie.sourceItem; if (!p || !vue.width) return
                    const o = vue.mapToItem(p, 0, 0); copie.sourceRect = Qt.rect(o.x, o.y, vue.width, vue.height); copie.scheduleUpdate(); fond.update()
                }
            }
        }
        Cadran {
            u: h.u
            style: Plasmoid.configuration.style
            date: Plasmoid.configuration.date
            maintenant: h.maintenant
            encre: h.encres[Plasmoid.configuration.couleur] || h.encres[0]
            Behavior on encre { ColorAnimation { duration: 300 } }
        }
    }
}
