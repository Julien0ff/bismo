import QtQuick
import QtMultimedia
// la musique d'accueil, et une note par couche
Item {
    property bool muet: false
    property bool joue: false
    function note(n) { if (muet) return; notes.objectAt(Math.min(6, n)).play() }
    MediaPlayer { id: musique; source: "file:///usr/share/bismo/sons/accueil.ogg"; loops: MediaPlayer.Infinite; audioOutput: AudioOutput { volume: parent.muet ? 0 : .45; Behavior on volume { NumberAnimation { duration: 400 } } } }
    onJoueChanged: joue ? musique.play() : musique.stop()
    Instantiator { id: notes; model: 7; delegate: SoundEffect { required property int index; source: "file:///usr/share/bismo/sons/couche-" + (index + 1) + ".wav"; volume: .5 } }
}
