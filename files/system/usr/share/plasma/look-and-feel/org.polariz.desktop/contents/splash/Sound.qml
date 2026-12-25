import QtQuick
import QtMultimedia

SoundEffect {
    source: "boot.wav"
    property bool started: false
    onStatusChanged: if (status === SoundEffect.Ready && !started) { started = true; play() }
}
