import QtQuick
Rectangle {
    id: c
    property alias texte: t.text
    property alias saisie: t
    property string indice
    property bool secret: false
    property bool montre: false
    signal valide
    signal ecrit
    function prendre() { t.forceActiveFocus() }
    width: 460 * ui.u; height: 62 * ui.u; radius: 24 * ui.u; color: ui.champ
    TextInput {
        id: t
        anchors { fill: parent; leftMargin: 22 * ui.u; rightMargin: (c.secret ? 100 : 22) * ui.u }
        verticalAlignment: TextInput.AlignVCenter; clip: true; activeFocusOnTab: true; selectByMouse: true
        echoMode: c.secret && !c.montre ? TextInput.Password : TextInput.Normal; passwordCharacter: "●"
        inputMethodHints: c.secret ? Qt.ImhHiddenText | Qt.ImhSensitiveData | Qt.ImhNoAutoUppercase | Qt.ImhNoPredictiveText : Qt.ImhNoPredictiveText
        color: ui.encre; selectionColor: ui.accent; selectedTextColor: "#fff"
        font { family: ui.police; pixelSize: 20 * ui.u; weight: Font.DemiBold }
        Accessible.role: Accessible.EditableText; Accessible.name: c.indice; Accessible.passwordEdit: c.secret
        onTextEdited: c.ecrit()
        onAccepted: c.valide()
        Text { anchors.fill: parent; verticalAlignment: Text.AlignVCenter; visible: !t.text; text: c.indice; color: Qt.alpha(ui.encre, .72); font: t.font; elide: Text.ElideRight }
    }
    Bouton { visible: c.secret; anchors { right: parent.right; rightMargin: 8 * ui.u; verticalCenter: parent.verticalCenter } implicitHeight: 46 * ui.u; implicitWidth: 86 * ui.u; texte: c.montre ? ui.t("cacher") : ui.t("voir"); onClic: { c.montre = !c.montre; c.prendre() } }
    Rectangle { anchors { fill: parent; margins: -6 * ui.u } radius: parent.radius + 6 * ui.u; color: "transparent"; border { width: 3 * ui.u; color: ui.encre } visible: t.activeFocus }
}
