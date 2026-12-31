// L'écran de connexion : le jumeau de l'écran de verrouillage (theme/verrou). Toujours sombre, il prolonge l'image du démarrage.
// SPDX-License-Identifier: GPL-2.0-or-later
pragma ComponentBehavior: Bound
import QtQuick
import org.kde.kirigami as Kirigami

Rectangle {
    id: ui
    width: 1440; height: 900
    readonly property color texte: "#f3f1fb"
    readonly property color doux: "#cbc7e0"
    readonly property color surface: "#2f2a4a"
    readonly property string police: "Bismo Sans"
    readonly property real u: Math.min(width / 1440, height / 900)
    readonly property bool anglais: Qt.locale().name.startsWith("en")
    function t(fr, en) { return anglais ? en : fr }

    property int qui: Math.max(0, userModel.lastIndex)
    property int session: Math.max(0, sessionModel.lastIndex)
    readonly property var compte: comptes.count > qui ? comptes.objectAt(qui) : null
    property bool verifie: false
    property bool erreur: false
    property bool ouvert: false
    gradient: Gradient { GradientStop { position: 0; color: "#1d1836" } GradientStop { position: 1; color: "#141026" } }

    Instantiator {
        id: comptes
        model: userModel
        delegate: QtObject {
            required property string name
            required property string realName
            required property string icon
            readonly property string nom: realName || name
            readonly property url photo: !icon ? "" : icon.startsWith("file:") ? icon : "file://" + icon.split("/").map(encodeURIComponent).join("/")
        }
    }
    Instantiator { id: sessions; model: sessionModel; delegate: QtObject { required property string name } }
    function entrer() {
        if (verifie || !compte || !champ.text) return
        verifie = true; erreur = false; champ.montre = false
        sddm.login(compte.name, champ.text, session)
    }
    Connections {
        target: sddm
        function onLoginSucceeded() { ui.ouvert = true }
        function onLoginFailed() { ui.verifie = false; ui.erreur = true; champ.text = ""; champ.forceActiveFocus(); secousse.start() }
    }

    component Bouton: Item {
        id: b
        property string texte
        property bool plein: false
        property bool gauche: false
        property color encre: plein ? "#fff" : ui.texte
        property int taille: 17
        property url icone
        signal clic
        implicitWidth: (icone.toString() ? 56 : t.implicitWidth / ui.u + 36) * ui.u
        implicitHeight: 48 * ui.u
        activeFocusOnTab: visible
        Accessible.role: Accessible.Button; Accessible.name: texte; Accessible.onPressAction: clic()
        Keys.onReturnPressed: clic()
        Keys.onEnterPressed: clic()
        Keys.onSpacePressed: clic()
        Rectangle { anchors.fill: parent; radius: height / 2; color: b.plein ? "#5b32dd" : b.icone.toString() ? ui.surface : "transparent" }
        Rectangle { anchors.fill: parent; radius: height / 2; color: "#fff"; opacity: zone.pressed ? .2 : zone.containsMouse ? .1 : 0; Behavior on opacity { NumberAnimation { duration: 120 } } }
        Rectangle { anchors { fill: parent; margins: -4 * ui.u } radius: height / 2; color: "transparent"; border { width: 3 * ui.u; color: "#b7a2ff" } visible: b.activeFocus }
        Text {
            id: t
            anchors { verticalCenter: parent.verticalCenter; left: b.gauche ? parent.left : undefined; leftMargin: 18 * ui.u; horizontalCenter: b.gauche ? undefined : parent.horizontalCenter }
            visible: !b.icone.toString(); text: b.texte; color: b.encre; textFormat: Text.PlainText
            font { family: ui.police; pixelSize: b.taille * ui.u; weight: Font.DemiBold }
        }
        Kirigami.Icon { source: b.icone; visible: b.icone.toString(); anchors.centerIn: parent; width: 26 * ui.u; height: width; roundToIconSize: false; isMask: true; color: ui.texte }
        MouseArea { id: zone; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: b.clic() }
    }
    component Portrait: Kirigami.ShadowedImage { radius: width / 2; color: "transparent"; sourceSize: Qt.size(224, 224); fillMode: Image.PreserveAspectCrop; Accessible.ignored: true }

    MouseArea {
        anchors.fill: parent; hoverEnabled: true
        onPositionChanged: e => kubi.regard = Qt.point((e.x / width - .5) * 2, (e.y / height - .5) * 2)
        onPressed: { menu.visible = false; champ.forceActiveFocus() }
    }

    Item {
        id: secoue
        property real dx: 0
        width: 620 * ui.u; height: width
        x: ui.width - (1440 - 745) * ui.u + dx; y: 95 * ui.u + (ui.height - 900 * ui.u) / 2
        scale: ui.ouvert ? .9 : .86
        Behavior on scale { NumberAnimation { duration: 900; easing.type: Easing.Bezier; easing.bezierCurve: [.3, 1.2, .5, 1, 1, 1] } }
        Cristal {
            id: kubi
            width: parent.width; anime: true
            torsion: ui.ouvert ? 13 : ui.erreur ? -4 : 7
            humeur: ui.ouvert ? "content" : champ.text ? (champ.montre ? "regarde" : "cache") : ui.verifie ? "cache" : ui.erreur ? "souci" : "calme"
        }
        SequentialAnimation {
            id: secousse
            loops: 2
            NumberAnimation { target: secoue; property: "dx"; to: -16 * ui.u; duration: 70 }
            NumberAnimation { target: secoue; property: "dx"; to: 16 * ui.u; duration: 120 }
            NumberAnimation { target: secoue; property: "dx"; to: 0; duration: 60 }
        }
    }

    Cadran {
        id: horloge
        x: 72 * ui.u; y: 64 * ui.u; u: ui.u; style: "lettres"; date: true; anime: true; encre: "#ffffff"
        scale: Math.min(1, 650 * ui.u / Math.max(1, implicitWidth)); transformOrigin: Item.TopLeft
        Timer { running: true; repeat: true; interval: 1000; triggeredOnStart: true; onTriggered: { const d = new Date(); if (d.getMinutes() !== horloge.maintenant.getMinutes() || d.getDate() !== horloge.maintenant.getDate()) horloge.maintenant = d } }
    }

    Column {
        x: 72 * ui.u; y: 456 * ui.u; spacing: 18 * ui.u
        Row {
            spacing: 14 * ui.u
            Portrait { width: 56 * ui.u; height: width; source: ui.compte?.photo ?? ""; visible: status === Image.Ready }
            Text {
                anchors.verticalCenter: parent.verticalCenter; textFormat: Text.PlainText; color: ui.texte
                readonly property int h: horloge.maintenant.getHours()
                text: (ui.ouvert ? (h >= 18 || h < 5 ? ui.t("Bonsoir, ", "Good evening, ") : ui.t("Bonjour, ", "Hello, ")) : "") + (ui.compte?.nom ?? "") + (ui.ouvert ? "." : "")
                font { family: ui.police; pixelSize: 32 * ui.u; weight: Font.Bold }
            }
        }
        Row {
            visible: !ui.ouvert; spacing: 10 * ui.u
            Rectangle {
                width: 400 * ui.u; height: 60 * ui.u; radius: 24 * ui.u; color: ui.surface
                border { width: 3 * ui.u; color: ui.erreur && !champ.text ? "#ff9cb0" : "transparent" }
                TextInput {
                    id: champ
                    HoverHandler { cursorShape: Qt.IBeamCursor }
                    property bool montre: false
                    anchors { fill: parent; leftMargin: 20 * ui.u; rightMargin: 96 * ui.u }
                    verticalAlignment: TextInput.AlignVCenter; clip: true; focus: true; readOnly: ui.verifie
                    echoMode: montre ? TextInput.Normal : TextInput.Password; passwordCharacter: "●"
                    inputMethodHints: Qt.ImhHiddenText | Qt.ImhSensitiveData | Qt.ImhNoAutoUppercase | Qt.ImhNoPredictiveText
                    color: ui.texte; selectionColor: "#5b32dd"; selectedTextColor: "#fff"
                    font { family: ui.police; pixelSize: 20 * ui.u }
                    Accessible.role: Accessible.EditableText; Accessible.name: ui.t("Mot de passe", "Password"); Accessible.passwordEdit: true
                    onTextEdited: ui.erreur = false
                    onAccepted: ui.entrer()
                    Text { anchors.fill: parent; verticalAlignment: Text.AlignVCenter; visible: !champ.text; text: ui.t("Mot de passe", "Password"); color: "#b9b3d3"; font: champ.font }
                }
                Bouton { anchors { right: parent.right; rightMargin: 8 * ui.u; verticalCenter: parent.verticalCenter } implicitHeight: 44 * ui.u; taille: 16; encre: "#d9ccff"; texte: champ.montre ? ui.t("Cacher", "Hide") : ui.t("Voir", "Show"); onClic: { champ.montre = !champ.montre; champ.forceActiveFocus() } }
            }
            Bouton { implicitHeight: 60 * ui.u; plein: true; taille: 18; texte: ui.t("Ouvrir", "Open"); onClic: ui.entrer() }
        }
        Text {
            visible: text && !ui.ouvert; width: 520 * ui.u; wrapMode: Text.Wrap; textFormat: Text.PlainText
            text: ui.erreur && !champ.text ? ui.t("Ce n’est pas ce mot de passe. Réessaie.", "That’s not the password. Try again.") : keyboard.capsLock ? ui.t("Les majuscules sont verrouillées.", "Caps lock is on.") : ""
            color: ui.erreur ? "#ffb3c1" : "#ffd48a"
            font { family: ui.police; pixelSize: 17 * ui.u; weight: Font.DemiBold }
            Accessible.role: Accessible.AlertMessage
        }
        Row { // les autres comptes, s'il y en a
            visible: comptes.count > 1 && !ui.ouvert; spacing: 6 * ui.u
            Repeater {
                model: comptes.count > 1 ? comptes.count : 0
                Bouton {
                    required property int index
                    visible: index !== ui.qui; encre: ui.doux; texte: comptes.objectAt(index)?.nom ?? ""
                    onClic: { ui.qui = index; ui.erreur = false; champ.text = ""; champ.forceActiveFocus() }
                }
            }
        }
    }

    Bouton { // le choix du bureau n'apparaît que s'il y en a plusieurs
        anchors { left: parent.left; leftMargin: 54 * ui.u; bottom: parent.bottom; bottomMargin: 48 * ui.u }
        visible: sessions.count > 1 && !ui.ouvert; encre: ui.doux
        texte: ui.t("Bureau : ", "Desktop: ") + (sessions.count > ui.session ? sessions.objectAt(ui.session).name : "")
        onClic: ui.session = (ui.session + 1) % sessions.count
    }
    Bouton { visible: !ui.ouvert; anchors { right: parent.right; rightMargin: 48 * ui.u; bottom: parent.bottom; bottomMargin: 44 * ui.u } implicitHeight: 56 * ui.u; texte: ui.t("Alimentation", "Power"); icone: Qt.resolvedUrl("alimentation.svg"); onClic: menu.visible = !menu.visible }
    Rectangle {
        id: menu
        visible: false
        anchors { right: parent.right; rightMargin: 48 * ui.u; bottom: parent.bottom; bottomMargin: 112 * ui.u }
        width: 250 * ui.u; height: choix.height + 16 * ui.u; radius: 28 * ui.u; color: ui.surface
        Column {
            id: choix
            x: 8 * ui.u; y: x; width: parent.width - 2 * x
            Bouton { width: parent.width; gauche: true; visible: sddm.canSuspend; texte: ui.t("Mettre en veille", "Sleep"); onClic: { menu.visible = false; sddm.suspend() } }
            Bouton { width: parent.width; gauche: true; visible: sddm.canReboot; texte: ui.t("Redémarrer", "Restart"); onClic: sddm.reboot() }
            Bouton { width: parent.width; gauche: true; visible: sddm.canPowerOff; texte: ui.t("Éteindre", "Shut down"); onClic: sddm.powerOff() }
        }
    }
    Component.onCompleted: champ.forceActiveFocus()
}
