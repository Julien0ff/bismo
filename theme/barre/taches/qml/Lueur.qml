import QtQuick
import org.kde.kirigami as Kirigami

// Au survol, une app s'éclaire de sa propre couleur. La couleur n'est cherchée qu'au premier survol.
Rectangle {
    id: l
    property var icone
    property bool allumee: false
    property bool appuyee: false
    property bool vue: false
    onAllumeeChanged: if (allumee) vue = true
    onIconeChanged: if (vue) couleurs.source = icone
    onVueChanged: couleurs.source = icone
    Kirigami.ImageColors { id: couleurs }
    radius: 20
    // la teinte moyenne de l'icône, ramenée à un ton clair ; blanc si l'icône n'a pas de vraie couleur
    readonly property color moyenne: couleurs.average
    color: vue && moyenne.a > 0 && moyenne.hslSaturation > .12 ? Qt.hsla(moyenne.hslHue, .85, .72, 1) : "#fff"
    opacity: appuyee ? .3 : allumee ? .2 : 0
    scale: allumee ? 1 : .8
    Behavior on opacity { NumberAnimation { duration: Kirigami.Units.shortDuration } }
    Behavior on scale { NumberAnimation { duration: Kirigami.Units.longDuration; easing.type: Easing.OutBack } }
    Behavior on color { ColorAnimation { duration: Kirigami.Units.shortDuration } }
}
