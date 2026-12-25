import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami

// Polariz Shore Dock. Lives in a tall, transparent bottom panel.
// The glowing shore line and the icy sea are part of the Polariz Shore wallpaper. This widget (in a panel whose
// frame is invisible) only draws the apps standing on that line, their reflections and a dot under running apps.
PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    readonly property int isz: Plasmoid.configuration.iconSize
    readonly property real sw: Screen.width
    readonly property real sh: Screen.height
    // wallpaper (1376x768) is scaled to fill the screen, centred; the shore edge function matches the wallpaper
    readonly property real sc: Math.max(sw / 1376, sh / 768)
    readonly property real ox: (sw - 1376 * sc) / 2
    readonly property real oy: (sh - 768 * sc) / 2
    function edge(xs) {            // shore edge y in SCREEN pixels at screen x
        var x = (xs - ox) / sc
        return oy + sc * (690 + 7 * Math.sin(x / 210) + 3 * Math.sin(x / 57 + 1))
    }
    // the dock panel is not floating and sits on the bottom screen edge; it is 123px tall
    readonly property int panelH: 123
    readonly property real panelTop: sh - panelH
    function ey(xs) { return edge(xs) - panelTop }   // shore edge y inside this panel

    // ---- task model (running dots + real windows). If it cannot be created we fall back to a plain launcher list.
    property var tm: null
    function makeModel() {
        try {
            var o = Qt.createQmlObject(
                'import QtQuick\nimport org.kde.taskmanager as TaskManager\n' +
                'TaskManager.TasksModel { groupMode: TaskManager.TasksModel.GroupApplications; ' +
                'sortMode: TaskManager.TasksModel.SortManual; launchInPlace: true; separateLaunchers: false }',
                root, "polariz-tasksmodel")
            o.launcherList = Plasmoid.configuration.launchers
            tm = o
        } catch (e) {
            console.log("Polariz Shore Dock: task model unavailable, using plain launchers: " + e)
            tm = null
        }
    }
    ListModel {
        id: plain
        ListElement { decoration: "system-file-manager"; display: "Files"; IsActive: false; IsLauncher: true; url: "applications:org.kde.dolphin.desktop" }
        ListElement { decoration: "firefox"; display: "Firefox"; IsActive: false; IsLauncher: true; url: "applications:org.mozilla.firefox.desktop" }
        ListElement { decoration: "utilities-terminal"; display: "Terminal"; IsActive: false; IsLauncher: true; url: "applications:org.kde.konsole.desktop" }
        ListElement { decoration: "preferences-system"; display: "Settings"; IsActive: false; IsLauncher: true; url: "applications:systemsettings.desktop" }
    }
    Component.onCompleted: makeModel()

    P5Support.DataSource {
        id: exec
        engine: "executable"
        connectedSources: []
        onNewData: function (source, data) { disconnectSource(source) }
        function run(cmd) { connectSource(cmd) }
    }
    function sh_(c) { exec.run("sh -c '" + c + " #" + Date.now() + "'") }

    fullRepresentation: Item {
        id: dock
        // rounded glass pill, drawn here (the panel itself is full width with an invisible frame, so the pill can grow
        // and shrink smoothly as apps open and close, and the panel never has to resize)
        readonly property int pad: 34
        readonly property int gap: 22
        readonly property int pillH: 111
        readonly property real pillW: rep.count * root.isz + Math.max(0, rep.count - 1) * gap + 2 * pad
        readonly property real pillX: (width - pillW) / 2
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.minimumHeight: root.panelH
        Layout.preferredHeight: root.panelH

        // soft shadow under the pill
        Rectangle {
            x: dock.pillX + 4; y: 8
            width: dock.pillW - 8; height: dock.pillH
            radius: 44
            color: "#2a001a40"
            Behavior on width { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
            Behavior on x { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
        }
        Rectangle {
            id: pill
            x: dock.pillX; y: 0
            width: dock.pillW; height: dock.pillH
            radius: 44
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#6aeaf6ff" }
                GradientStop { position: 0.45; color: "#44a9d4ff" }
                GradientStop { position: 1.0; color: "#3a7fb2ff" }
            }
            border.width: 1
            border.color: "#b0ffffff"
            Behavior on width { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
            Behavior on x { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
            // inner top highlight
            Rectangle {
                x: 28; y: 1; width: parent.width - 56; height: 1
                color: "#d0ffffff"
            }
        }

        Repeater {
            id: rep
            model: root.tm ? root.tm : plain
            delegate: Item {
                id: it
                readonly property string appId: { var a = model.AppId; return (a === undefined || a === null) ? "" : String(a).toLowerCase() }
                readonly property bool isDolphin: appId === "org.kde.dolphin" || appId === "dolphin" || model.decoration === "system-file-manager"
                // Dolphin always uses the bundled blue Polariz icon, whatever the icon cache says
                readonly property var iconSrc: isDolphin ? Qt.resolvedUrl("../images/dolphin.svg") : model.decoration
                readonly property string title: String(model.display)
                readonly property string winUuid: {
                    var l = model.WinIdList
                    return (l !== undefined && l !== null && l.length > 0) ? String(l[0]) : ""
                }
                width: root.isz; height: root.isz
                x: dock.pillX + dock.pad + index * (root.isz + dock.gap)
                y: 14
                Behavior on x { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                Kirigami.Icon {
                    anchors.fill: parent
                    source: it.iconSrc
                    scale: ma.containsMouse ? 1.14 : 1.0
                    transformOrigin: Item.Bottom
                    Behavior on scale { NumberAnimation { duration: 120 } }
                }
                // running dot
                Rectangle {
                    visible: !model.IsLauncher
                    width: 5; height: 5; radius: 2.5
                    color: model.IsActive ? "#9af4ff" : "#d8e8ff"
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.bottom
                    anchors.topMargin: 3
                }
                // reflection: mirrored copy, 4 strips that fade out step by step
                Repeater {
                    model: 4
                    delegate: Item {
                        required property int index
                        readonly property real sh4: root.isz * 0.095
                        x: 0
                        y: root.isz + 8 + index * sh4
                        width: root.isz; height: sh4
                        clip: true
                        opacity: [0.34, 0.24, 0.15, 0.07][index]
                        Kirigami.Icon {
                            y: -index * parent.sh4
                            width: root.isz; height: root.isz
                            source: it.iconSrc
                            transform: Scale { yScale: -1; origin.y: root.isz / 2 }
                        }
                    }
                }
                // hover preview: window title + live thumbnail (Wayland/PipeWire). If Preview.qml cannot load, a plain name tooltip is shown.
                Loader { id: pl; source: "Preview.qml"; visible: false }
                Binding { target: pl.item; property: "title"; value: it.title; when: pl.item !== null }
                Binding { target: pl.item; property: "winUuid"; value: it.winUuid; when: pl.item !== null }
                PlasmaCore.ToolTipArea {
                    anchors.fill: parent
                    active: true
                    mainText: it.title
                    location: Plasmoid.location
                    mainItem: pl.item
                }
                MouseArea {
                    id: ma; anchors.fill: parent; hoverEnabled: true
                    onClicked: {
                        if (root.tm) {
                            var ix = root.tm.makeModelIndex(index)
                            if (model.IsLauncher) root.tm.requestNewInstance(ix)
                            else root.tm.requestActivate(ix)
                        } else {
                            root.sh_("kioclient6 exec " + model.url)
                        }
                    }
                }
            }
        }
    }
}
