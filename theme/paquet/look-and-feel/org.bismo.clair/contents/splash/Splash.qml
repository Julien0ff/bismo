import QtQuick

// Chargement de la session. Le démarrage (Plymouth) laisse Kubi à quatre couches, il en gagne une à chaque étape puis ouvre les yeux.
Rectangle {
    id: root
    property int stage
    gradient: Gradient { GradientStop { position: 0; color: "#1d1836" } GradientStop { position: 1; color: "#141026" } }
    Cristal {
        width: Math.min(parent.height, parent.width) * .55
        anchors.centerIn: parent
        couches: Math.min(7, Math.max(4, root.stage + 2))
        torsion: root.stage >= 5 ? 13 : root.stage >= 1 ? 4 : 0
        humeur: root.stage >= 5 ? "content" : root.stage >= 3 ? "calme" : "dort"
    }
}
