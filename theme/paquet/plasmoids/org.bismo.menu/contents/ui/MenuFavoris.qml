import QtQuick
import QtQuick.Templates as T
import org.kde.kirigami as Kirigami

// Clic droit sur une app
T.Menu {
    id: m
    required property var favoris
    property string cible
    property bool dedans: false // relu à chaque ouverture
    function montrer(item, id) { if (!id) return; cible = id; dedans = favoris.isFavorite(id); popup(item) }
    padding: 6; margins: 8
    implicitWidth: choix.implicitWidth + 2 * padding; implicitHeight: choix.implicitHeight + 2 * padding
    contentItem: ListView { model: m.contentModel; implicitHeight: contentHeight; interactive: false; currentIndex: m.currentIndex }
    background: Rectangle { radius: 24; color: "#2a2448"; border.width: 1; border.color: Qt.rgba(1, 1, 1, .16) }
    enter: Transition { NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Kirigami.Units.shortDuration } }
    exit: Transition { NumberAnimation { property: "opacity"; from: 1; to: 0; duration: Kirigami.Units.shortDuration } }
    T.MenuItem {
        id: choix
        implicitWidth: texte.implicitWidth + 32; implicitHeight: 44; hoverEnabled: true
        text: m.dedans ? "Retirer des favoris" : "Ajouter aux favoris"
        contentItem: Text { id: texte; text: choix.text; leftPadding: 16; verticalAlignment: Text.AlignVCenter; color: "#fff"; font { family: Kirigami.Theme.defaultFont.family; pixelSize: 15; weight: Font.DemiBold } }
        background: Rectangle { radius: 18; color: "#fff"; opacity: choix.down ? .2 : choix.highlighted || choix.hovered ? .12 : 0 }
        onTriggered: m.dedans ? m.favoris.removeFavorite(m.cible) : m.favoris.addFavorite(m.cible)
    }
}
