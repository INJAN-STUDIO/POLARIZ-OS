import QtQuick
import org.kde.pipewire as PipeWire
import org.kde.taskmanager as TaskManager

// Hover preview shown above a dock icon: app/window name and a live thumbnail of the window (Wayland, via PipeWire).
Item {
    id: p
    property string title: ""
    property string winUuid: ""
    implicitWidth: 256
    implicitHeight: winUuid !== "" ? 172 : 36

    Text {
        x: 12; y: 8
        width: parent.width - 24
        text: p.title
        color: "#ffffff"
        font.pixelSize: 14
        elide: Text.ElideRight
    }
    Rectangle {
        visible: p.winUuid !== ""
        x: 12; y: 34
        width: parent.width - 24
        height: 130
        radius: 8
        color: "#33000000"
        clip: true
        TaskManager.ScreencastingRequest {
            id: req
            uuid: p.visible ? p.winUuid : ""
        }
        PipeWire.PipeWireSourceItem {
            anchors.fill: parent
            visible: req.nodeId > 0
            nodeId: req.nodeId
        }
    }
}
