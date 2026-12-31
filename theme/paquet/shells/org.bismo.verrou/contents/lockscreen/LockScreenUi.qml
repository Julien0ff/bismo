/*
    SPDX-FileCopyrightText: 2014 Aleix Pol Gonzalez <aleixpol@blue-systems.com>
    SPDX-FileCopyrightText: 2026 Bismo
    SPDX-License-Identifier: GPL-2.0-or-later

    L'écran de verrouillage de Bismo. La logique d'authentification suit celle de Plasma 6.8.4.
*/
pragma ComponentBehavior: Bound

import QtCore
import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.kscreenlocker as ScreenLocker
import org.kde.plasma.private.battery
import org.kde.plasma.private.keyboardindicator as KeyboardIndicator
import org.kde.plasma.private.sessions
import org.kde.plasma.workspace.components as PW
import org.kde.plasma.workspace.keyboardlayout as Keyboards

Item {
    id: ui
    // la couleur des fenêtres : celle de Plasma reste sombre à cause de la barre
    SystemPalette { id: palette }
    readonly property bool nuit: palette.window.hslLightness < .5
    readonly property color texte: nuit ? "#f3f1fb" : "#17161f"
    readonly property color doux: nuit ? "#cbc7e0" : "#4c4765"
    readonly property color surface: nuit ? "#2f2a4a" : "#f8f7fd"
    readonly property color accent: nuit ? "#d9ccff" : "#5b32dd"
    readonly property string police: Kirigami.Theme.defaultFont.family
    readonly property real u: Math.min(width / 1440, height / 900)
    readonly property bool animations: Kirigami.Units.longDuration > 1

    property bool saisie: fond.uiVisible
    property bool erreur: false
    property bool ouvert: false
    property bool sansMotDePasse: false
    property bool champVisible: true
    property bool expectingPrompt: false
    property bool showPrompt: false
    property string pendingPassword
    // le lecteur est annoncé présent un court instant avant d'être vérifié : on attend avant d'en parler
    property bool lecteurSur: false
    onSaisieChanged: lecteurSur = false
    Timer { interval: 2000; running: ui.saisie; onTriggered: ui.lecteurSur = true }

    Kirigami.Theme.inherit: false
    Kirigami.Theme.colorSet: Kirigami.Theme.Window

    function handleMessage(msg) {
        if (!msg) return;
        if (!root.notification) root.notification = msg;
        else if (!root.notification.includes(msg)) root.notification += "\n" + msg;
        fond.uiVisible = true;
    }
    function ouvrir() { ui.ouvert = true; menu.visible = false; if (ui.animations) sortie.start(); else Qt.quit(); }
    function envoyer() {
        if (!champ.text) return;
        ui.pendingPassword = champ.text;
        ui.verifie = true;
        ui.erreur = false;
        champ.montre = false;
        PasswordSync.password = ""; // vidé tout de suite : ce qu'on retape pendant la vérification n'est jamais perdu
        champ.text = "";
        champ.text = Qt.binding(() => PasswordSync.password);
    }
    property bool verifie: false
    // KDE n'annonce pas la fin du délai après une erreur, et sa question part avant qu'il accepte la réponse : on repasse régulièrement
    Timer { interval: 100; repeat: true; running: ui.pendingPassword.length > 0; onTriggered: ui.repondre() }
    // on peut taper et valider d'une traite : la réponse attend que l'authentification la demande
    property bool demande: false
    function repondre() {
        if (!pendingPassword || !demande || authenticator.inPasswordDelay) return;
        const secret = pendingPassword;
        demande = false;
        pendingPassword = "";
        authenticator.respond(secret);
    }
    Timer { id: sortie; interval: 550; onTriggered: Qt.quit() } // le temps de voir Kubi s'ouvrir

    Connections {
        target: authenticator
        function onFailed(kind) {
            if (kind != 0) return; // les lecteurs d'empreinte ont leur propre message
            ui.demande = false;
            ui.verifie = ui.pendingPassword.length > 0;
            ui.erreur = !ui.verifie;
            root.notification = "";
            champ.forceActiveFocus();
            authenticator.startAuthenticating();
            if (ui.animations && ui.erreur) secousse.start();
        }
        function onSucceeded() {
            authenticator.stopAuthenticating();
            if (!ui.expectingPrompt || authenticator.hadPrompt) ui.ouvrir();
            else { ui.sansMotDePasse = true; bouton.forceActiveFocus(); }
        }
        function onInfoMessageChanged() { ui.handleMessage(authenticator.infoMessage); }
        function onErrorMessageChanged() { ui.handleMessage(authenticator.errorMessage); }
        function onPromptChanged() { ui.handleMessage(authenticator.prompt); ui.demande = true;  }
        function onPromptForSecretChanged() {
            if (!ui.pendingPassword) { champ.montre = false; champ.forceActiveFocus(); }
            if (ui.showPrompt) ui.handleMessage(authenticator.promptForSecret);
            ui.demande = true;
            
        }
    }
    Connections {
        target: root
        function onClearPassword() {
            ui.pendingPassword = "";
            ui.verifie = false;
            champ.forceActiveFocus();
            PasswordSync.password = "";
            champ.text = "";
            champ.text = Qt.binding(() => PasswordSync.password);
        }
    }

    SessionManagement { id: session; onAboutToSuspend: root.clearPassword() }
    KeyboardIndicator.KeyState { id: majuscules; key: Qt.Key_CapsLock }
    BatteryControlModel { id: batterie }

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
        Accessible.role: Accessible.Button
        Accessible.name: texte
        Accessible.onPressAction: clic()
        Keys.onReturnPressed: clic()
        Keys.onEnterPressed: clic()
        Keys.onSpacePressed: clic()
        Rectangle { anchors.fill: parent; radius: height / 2; color: b.plein ? "#5b32dd" : b.icone.toString() ? ui.surface : "transparent" }
        Rectangle { anchors.fill: parent; radius: height / 2; color: b.plein ? "#fff" : ui.texte; opacity: zone.pressed ? .2 : zone.containsMouse ? .1 : 0; Behavior on opacity { NumberAnimation { duration: 120 } } }
        Rectangle { anchors { fill: parent; margins: -4 * ui.u } radius: height / 2; color: "transparent"; border { width: 3 * ui.u; color: ui.nuit ? "#b7a2ff" : "#5b32dd" } visible: b.activeFocus }
        Text {
            id: t
            anchors { verticalCenter: parent.verticalCenter; left: b.gauche ? parent.left : undefined; leftMargin: 18 * ui.u; horizontalCenter: b.gauche ? undefined : parent.horizontalCenter }
            visible: !b.icone.toString(); text: b.texte; color: b.encre; textFormat: Text.PlainText
            font { family: ui.police; pixelSize: b.taille * ui.u; weight: Font.DemiBold }
        }
        Kirigami.Icon { id: trait; source: b.icone; visible: b.icone.toString(); anchors.centerIn: parent; width: 26 * ui.u; height: width; roundToIconSize: false; isMask: true; color: ui.texte }
        MouseArea { id: zone; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: b.clic() }
    }

    MouseArea {
        id: fond
        anchors.fill: parent
        property bool uiVisible: false
        property bool seenPositionChange: false
        property bool blockUI: containsMouse && (champ.text.length > 0 || menu.visible || Keyboards.KWinVirtualKeyboard.visible)
        hoverEnabled: true
        cursorShape: uiVisible ? Qt.ArrowCursor : Qt.BlankCursor
        drag.filterChildren: true
        onPressed: { uiVisible = true; menu.visible = false }
        onPositionChanged: e => {
            uiVisible = seenPositionChange || uiVisible;
            seenPositionChange = true;
            kubi.regard = Qt.point((e.x / width - .5) * 2, (e.y / height - .5) * 2);
        }
        onUiVisibleChanged: {
            if (uiVisible) Window.window.requestActivate();
            if (blockUI) veille.stop();
            else if (uiVisible) veille.restart();
            if (uiVisible) authenticator.startAuthenticating();
            else { authenticator.stopAuthenticating(); ui.demande = false; ui.pendingPassword = ""; ui.verifie = false; ui.erreur = false; root.notification = ""; menu.visible = false; }
        }
        onBlockUIChanged: { if (blockUI) { veille.stop(); uiVisible = true } else veille.restart() }
        Keys.onEscapePressed: {
            if (menu.visible) menu.visible = false;
            else if (uiVisible) {
                uiVisible = false;
                if (Keyboards.KWinVirtualKeyboard.visible) Keyboards.KWinVirtualKeyboard.active = false;
                root.clearPassword();
            }
        }
        Keys.onPressed: e => { uiVisible = true; e.accepted = false }

        Timer { interval: 1000; repeat: true; running: !authenticator.unlocked && fond.uiVisible; onTriggered: authenticator.startAuthenticating() }
        Timer { id: veille; interval: 10000; onTriggered: if (!fond.blockUI && !ui.ouvert && !ui.sansMotDePasse) { champ.montre = false; fond.uiVisible = false } }
        ScreenLocker.ActiveScreenMonitor {
            lockscreenState: ScreenLocker.LockscreenState
            window: fond.Window.window
            onActiveChanged: if (!active) fond.uiVisible = false
        }

        Rectangle {
            anchors.fill: parent
            gradient: Gradient { GradientStop { position: 0; color: ui.nuit ? "#1d1836" : "#eceaf9" } GradientStop { position: 1; color: ui.nuit ? "#141026" : "#d9dcf5" } }
        }

        Item {
            id: secoue
            property real dx: 0
            width: 620 * ui.u; height: width
            x: ui.width - (1440 - 745) * ui.u + dx; y: 95 * ui.u + (ui.height - 900 * ui.u) / 2
            scale: ui.ouvert ? .9 : ui.saisie ? .86 : .8
            Behavior on scale { enabled: ui.animations; NumberAnimation { duration: 900; easing.type: Easing.Bezier; easing.bezierCurve: [.3, 1.2, .5, 1, 1, 1] } }
            Cristal {
                id: kubi
                width: parent.width
                anime: ui.animations
                torsion: ui.ouvert ? 13 : ui.erreur ? -4 : ui.saisie ? 7 : 0
                humeur: ui.ouvert ? "content" : !ui.saisie ? "dort" : champ.text ? (champ.montre ? "regarde" : "cache") : ui.verifie ? "cache" : ui.erreur ? "souci" : "calme"
            }
            SequentialAnimation {
                id: secousse
                loops: 2
                NumberAnimation { target: secoue; property: "dx"; to: -16 * ui.u; duration: 70 }
                NumberAnimation { target: secoue; property: "dx"; to: 16 * ui.u; duration: 120 }
                NumberAnimation { target: secoue; property: "dx"; to: 0; duration: 60 }
            }
        }

        // la même horloge que sur le bureau : style, taille, couleur et date viennent de ses réglages
        Settings {
            id: choix_horloge
            location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/bismo-horlogerc"
            category: "Horloge"
            property string style: "lettres"
            property int taille: 1
            property int couleur: 0
            property bool date: true
        }
        Cadran {
            id: horloge
            readonly property var encres: ui.nuit ? ["#ffffff", "#cbb8ff", "#ff9fd0", "#9fd4ff", "#83f7d8"] : ["#17161f", "#5b32dd", "#b3246a", "#1b57ba", "#0a6552"]
            x: 72 * ui.u; y: 64 * ui.u
            u: ui.u * [.7, 1, 1.3][Math.max(0, Math.min(2, choix_horloge.taille))]
            // elle ne doit toucher ni Kubi à droite, ni le mot de passe en dessous
            scale: Math.min(1, 650 * ui.u / Math.max(1, implicitWidth), 372 * ui.u / Math.max(1, implicitHeight)); transformOrigin: Item.TopLeft
            style: choix_horloge.style; date: choix_horloge.date; anime: ui.animations
            encre: encres[choix_horloge.couleur] || encres[0]
            visible: config.alwaysShowClock && !(config.hideClockWhenIdle && !ui.saisie)
            Timer { running: true; repeat: true; interval: 1000; triggeredOnStart: true; onTriggered: { const d = new Date(); if (d.getMinutes() !== horloge.maintenant.getMinutes() || d.getDate() !== horloge.maintenant.getDate()) horloge.maintenant = d } }
        }

        Text {
            x: 72 * ui.u; y: 520 * ui.u
            opacity: ui.saisie ? 0 : 1; Behavior on opacity { NumberAnimation { duration: 200 } }
            text: "Clique ou appuie sur une touche"; color: ui.texte
            font { family: ui.police; pixelSize: 20 * ui.u; weight: Font.DemiBold }
        }

        Text {
            x: 72 * ui.u; y: 456 * ui.u; visible: ui.ouvert; textFormat: Text.PlainText
            readonly property int h: horloge.maintenant.getHours()
            text: (h >= 18 || h < 5 ? "Bonsoir, " : "Bonjour, ") + kscreenlocker_userName + "."; color: ui.texte
            font { family: ui.police; pixelSize: 48 * ui.u; weight: Font.Bold; letterSpacing: -1 * ui.u }
        }

        Column {
            id: formulaire
            x: 72 * ui.u; y: (456 + (ui.saisie ? 0 : 14)) * ui.u; spacing: 18 * ui.u
            visible: !ui.ouvert
            opacity: ui.saisie ? 1 : 0 // le champ garde le focus : on peut taper tout de suite
            Behavior on opacity { NumberAnimation { duration: ui.animations ? 300 : 0 } }
            Behavior on y { NumberAnimation { duration: ui.animations ? 450 : 0; easing.type: Easing.OutCubic } }
            Row {
                spacing: 14 * ui.u
                Kirigami.ShadowedImage { id: portrait; width: 56 * ui.u; height: width; radius: width / 2; color: "transparent"; source: kscreenlocker_userImage ? "file://" + kscreenlocker_userImage.split("/").map(encodeURIComponent).join("/") : ""; sourceSize: Qt.size(224, 224); fillMode: Image.PreserveAspectCrop; visible: status === Image.Ready; Accessible.ignored: true }
                Text { anchors.verticalCenter: parent.verticalCenter; text: kscreenlocker_userName; textFormat: Text.PlainText; color: ui.texte; font { family: ui.police; pixelSize: 32 * ui.u; weight: Font.Bold } }
            }
            Row {
                spacing: 10 * ui.u
                Rectangle {
                    visible: ui.champVisible && !ui.sansMotDePasse
                    width: 400 * ui.u; height: 60 * ui.u; radius: 24 * ui.u; color: ui.surface
                    border { width: 3 * ui.u; color: ui.erreur && !champ.text ? (ui.nuit ? "#ff9cb0" : "#d03a5c") : "transparent" }
                    TextInput {
                        id: champ
                        HoverHandler { cursorShape: Qt.IBeamCursor }
                        property bool montre: false
                        anchors { fill: parent; leftMargin: 20 * ui.u; rightMargin: 96 * ui.u }
                        verticalAlignment: TextInput.AlignVCenter; clip: true; focus: true
                        text: PasswordSync.password
                        echoMode: montre ? TextInput.Normal : TextInput.Password; passwordCharacter: "●"
                        inputMethodHints: Qt.ImhHiddenText | Qt.ImhSensitiveData | Qt.ImhNoAutoUppercase | Qt.ImhNoPredictiveText
                        color: ui.texte; selectionColor: "#5b32dd"; selectedTextColor: "#fff"
                        cursorVisible: ui.saisie
                        font { family: ui.police; pixelSize: 20 * ui.u }
                        Accessible.role: Accessible.EditableText; Accessible.name: "Mot de passe"; Accessible.passwordEdit: true
                        onTextEdited: ui.erreur = false
                        onAccepted: if (fond.uiVisible) ui.envoyer()
                        // la touche qui réveille l'écran ne doit pas entrer dans le mot de passe
                        Keys.onPressed: e => { if (!fond.uiVisible && (e.key === Qt.Key_Space || e.key === Qt.Key_Return || e.key === Qt.Key_Enter)) { fond.uiVisible = true; e.accepted = true } }
                        Text { anchors.fill: parent; verticalAlignment: Text.AlignVCenter; visible: !champ.text; text: ui.verifie ? "Un instant…" : "Mot de passe"; color: ui.nuit ? "#b9b3d3" : "#5f5a78"; font: champ.font }
                    }
                    Bouton { anchors { right: parent.right; rightMargin: 8 * ui.u; verticalCenter: parent.verticalCenter } implicitHeight: 44 * ui.u; taille: 16; encre: ui.accent; texte: champ.montre ? "Cacher" : "Voir"; onClic: { champ.montre = !champ.montre; champ.forceActiveFocus() } }
                }
                Binding { target: PasswordSync; property: "password"; value: champ.text }
                Bouton { id: bouton; implicitHeight: 60 * ui.u; plein: true; taille: 18; texte: "Ouvrir"; onClic: ui.sansMotDePasse ? ui.ouvrir() : ui.envoyer() }
            }
            Text {
                visible: text; width: 520 * ui.u; wrapMode: Text.Wrap; textFormat: Text.PlainText
                readonly property bool faux: ui.erreur && !champ.text
                text: faux ? "Ce n’est pas ce mot de passe. Réessaie." : majuscules.locked ? "Les majuscules sont verrouillées." : root.notification ? root.notification
                    : !ui.lecteurSur ? "" : authenticator.authenticatorTypes & ScreenLocker.Authenticator.Fingerprint ? "Ou pose ton doigt sur le lecteur." : authenticator.authenticatorTypes & ScreenLocker.Authenticator.Smartcard ? "Ou présente ta carte." : ""
                color: faux ? (ui.nuit ? "#ffb3c1" : "#b3193c") : majuscules.locked ? (ui.nuit ? "#ffd48a" : "#7a4300") : ui.doux
                font { family: ui.police; pixelSize: 17 * ui.u; weight: Font.DemiBold }
                Accessible.role: Accessible.AlertMessage
            }
            Row {
                visible: moyens.count > 1; spacing: 6 * ui.u
                Repeater {
                    id: moyens
                    model: ScreenLocker.AuthenticatorModel
                    Bouton {
                        required property int type
                        required property bool passwordField
                        required property bool expectingPrompt
                        required property string tooltip
                        required property bool showPrompt
                        required property bool functional
                        readonly property bool actuel: authenticator.authenticator === type
                        function choisir() { authenticator.authenticator = type; ui.demande = false; root.notification = ""; ui.champVisible = passwordField; ui.expectingPrompt = expectingPrompt; ui.showPrompt = showPrompt }
                        texte: tooltip; enabled: functional; opacity: functional ? 1 : .5; encre: actuel ? ui.accent : ui.doux
                        onClic: choisir()
                        onFunctionalChanged: if (!functional) ui.handleMessage("Cette façon d’ouvrir la session ne marche pas. Essaie-en une autre.")
                        Component.onCompleted: if (actuel) choisir()
                    }
                }
            }
        }

        Loader { x: 72 * ui.u; anchors { bottom: parent.bottom; bottomMargin: 112 * ui.u } width: 400 * ui.u; height: item ? item.implicitHeight : 0; active: config.showMediaControls; sourceComponent: MediaControls { u: ui.u; texte: ui.texte; doux: ui.doux; surface: ui.surface; police: ui.police } }

        Row {
            anchors { left: parent.left; leftMargin: 54 * ui.u; bottom: parent.bottom; bottomMargin: 48 * ui.u }
            spacing: 4 * ui.u
            visible: ui.saisie && !ui.ouvert
            Bouton {
                visible: clavier.hasMultipleKeyboardLayouts; encre: ui.doux; texte: clavier.layoutNames.longName
                onClic: clavier.keyboardLayout.switchToNextLayout()
                PW.KeyboardLayoutSwitcher { id: clavier; anchors.fill: parent; acceptedButtons: Qt.NoButton }
            }
            Bouton {
                encre: ui.doux; texte: Keyboards.KWinVirtualKeyboard.visible ? "Cacher le clavier" : "Clavier à l’écran"
                onClic: if (Keyboards.KWinVirtualKeyboard.visible) Keyboards.KWinVirtualKeyboard.active = false; else { champ.forceActiveFocus(); Keyboards.KWinVirtualKeyboard.forceActivate() }
            }
        }

        Row {
            anchors { right: parent.right; rightMargin: 48 * ui.u; bottom: parent.bottom; bottomMargin: 44 * ui.u }
            spacing: 20 * ui.u
            Text { visible: batterie.hasInternalBatteries; anchors.verticalCenter: parent.verticalCenter; text: batterie.percent + " %"; color: ui.texte; font { family: ui.police; pixelSize: 17 * ui.u; weight: Font.DemiBold } }
            Bouton { visible: session.canSuspend || session.canHibernate || session.canSwitchUser; implicitHeight: 56 * ui.u; texte: "Alimentation"; icone: Qt.resolvedUrl("alimentation.svg"); onClic: menu.visible = !menu.visible }
        }
        Rectangle {
            id: menu
            visible: false
            anchors { right: parent.right; rightMargin: 48 * ui.u; bottom: parent.bottom; bottomMargin: 112 * ui.u }
            width: 250 * ui.u; height: choix.height + 16 * ui.u; radius: 28 * ui.u; color: ui.surface
            Column {
                id: choix
                x: 8 * ui.u; y: x; width: parent.width - 2 * x
                Bouton { width: parent.width; gauche: true; visible: session.canSuspend; texte: "Mettre en veille"; onClic: { menu.visible = false; session.suspend() } }
                Bouton { width: parent.width; gauche: true; visible: session.canHibernate; texte: "Hiberner"; onClic: { menu.visible = false; session.hibernate() } }
                Bouton { width: parent.width; gauche: true; visible: session.canSwitchUser; texte: "Changer de compte"; onClic: { menu.visible = false; session.switchUser() } }
            }
        }
        Loader { z: 2; active: root.viewVisible; source: "LockOsd.qml"; anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 24 } }
    }
}
