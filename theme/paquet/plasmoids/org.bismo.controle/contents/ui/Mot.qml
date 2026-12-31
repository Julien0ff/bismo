import QtQuick
import org.kde.kirigami as Kirigami

Text {
    property int taille: 16
    property int poids: Font.DemiBold
    color: "#fff"; textFormat: Text.PlainText; elide: Text.ElideRight
    font { family: Kirigami.Theme.defaultFont.family; pixelSize: taille; weight: poids }
}
