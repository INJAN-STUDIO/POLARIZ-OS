import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtQuick.Window
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami

// Polariz Launchpad: a full-screen app launcher.
// - the compact (panel) icon is the Polariz mountain mark
// - the Windows/Meta key opens it (Plasma's "launcher menu" activation)
// - apps scroll vertically, favourites sit in a row at the bottom, type to search
PlasmoidItem {
    id: root

    preferredRepresentation: compactRepresentation
    Plasmoid.icon: "polariz-menu"
    toolTipMainText: i18n("Polariz Launchpad")
    toolTipSubText: i18n("Press the Windows key to open")

    property bool open: false
    property var apps: []
    property var shown: []
    property string query: ""
    readonly property int iconSize: Plasmoid.configuration.iconSize
    readonly property int favSize: Plasmoid.configuration.favIconSize

    function q(s) { return "'" + String(s).replace(/'/g, "'\\''") + "'" }
    function codePath() { return Qt.resolvedUrl("../code/apps.py").toString().replace("file://", "") }

    property double lastToggle: 0
    function toggle() {
        // Windows key can reach us two ways (activated signal, expanded popup); only the first counts
        var now = Date.now()
        if (now - lastToggle < 350) return
        lastToggle = now
        open = !open
        if (open) { query = ""; refresh() }
    }
    function refresh() { exec.run("python3 " + q(codePath())) }

    function applyFilter() {
        var s = query.trim().toLowerCase()
        if (s === "") { shown = apps; return }
        var out = []
        for (var i = 0; i < apps.length; i++)
            if (apps[i].name.toLowerCase().indexOf(s) >= 0) out.push(apps[i])
        shown = out
    }
    onQueryChanged: applyFilter()

    function favApps() {
        var ids = Plasmoid.configuration.favorites, out = []
        for (var i = 0; i < ids.length; i++)
            for (var j = 0; j < apps.length; j++)
                if (apps[j].id === ids[i]) { out.push(apps[j]); break }
        return out
    }
    property var favs: []
    function updateFavs() { favs = favApps() }
    Connections {
        target: Plasmoid.configuration
        function onFavoritesChanged() { root.updateFavs() }
    }
    onAppsChanged: { updateFavs(); applyFilter() }

    function isFav(id) { return Plasmoid.configuration.favorites.indexOf(id) >= 0 }
    function toggleFav(id) {
        var f = Plasmoid.configuration.favorites.slice()
        var i = f.indexOf(id)
        if (i >= 0) f.splice(i, 1); else f.push(id)
        Plasmoid.configuration.favorites = f
    }

    // Dolphin always uses the bundled blue Polariz icon
    function iconFor(app) {
        return (app.id === "org.kde.dolphin.desktop") ? Qt.resolvedUrl("../images/dolphin.svg") : app.icon
    }
    // power buttons: Plasma's session management first (shows the usual confirmation), D-Bus commands as a fallback
    Loader { id: powerLoader; source: "Power.qml" }
    function sh(c) { exec.run("sh -c " + q("(" + c + ") >/dev/null 2>&1 &") + " # " + Date.now()) }
    function power(kind) {
        open = false
        if (kind === "lock") {
            sh("loginctl lock-session || dbus-send --session --dest=org.freedesktop.ScreenSaver /ScreenSaver org.freedesktop.ScreenSaver.Lock")
            return
        }
        if (powerLoader.item) {
            try { powerLoader.item.run(kind); return }
            catch (e) { console.log("Polariz Launchpad: session API failed, using D-Bus: " + e) }
        }
        var m = (kind === "logout") ? "promptLogout" : (kind === "restart") ? "promptReboot" : "promptShutDown"
        sh("dbus-send --session --type=method_call --dest=org.kde.LogoutPrompt /LogoutPrompt org.kde.LogoutPrompt." + m
           + " || qdbus6 org.kde.LogoutPrompt /LogoutPrompt " + m + " || qdbus-qt6 org.kde.LogoutPrompt /LogoutPrompt " + m)
    }

    function launch(app) {
        open = false
        // gio launch understands .desktop files; kioclient6 is the fallback
        var p = q(app.path)
        exec.run("sh -c " + q("(setsid gio launch " + p + " || setsid kioclient6 exec " + p + ") >/dev/null 2>&1 &") + " # " + Date.now())
    }

    P5Support.DataSource {
        id: exec
        engine: "executable"
        connectedSources: []
        function run(cmd) { connectSource(cmd) }
        onNewData: function (source, data) {
            disconnectSource(source)
            if (source.indexOf("apps.py") >= 0) {
                try { root.apps = JSON.parse(data["stdout"]) }
                catch (e) { console.log("Polariz Launchpad: could not read the app list: " + e) }
            }
        }
    }

    // Plasma "activates" the launcher-menu applet when the Windows key is pressed: for a PlasmoidItem that
    // expands it. We turn that into opening/closing the full-screen launchpad instead of showing a popup.
    onExpandedChanged: {
        if (expanded) {
            expanded = false
            collapseTimer.restart()
            toggle()
        }
    }
    Timer { id: collapseTimer; interval: 30; onTriggered: root.expanded = false }
    // Plasma 6: PlasmoidItem.activationTogglesExpanded (default true) makes the Windows key open a popup; we want our own window.
    // Wrapped in try so an older/newer Plasma without the property cannot break the widget.
    Connections {
        target: Plasmoid
        function onActivated() { root.toggle() }
    }

    Component.onCompleted: {
        try { root.activationTogglesExpanded = false } catch (e) {}
        refresh()
    }

    // ---------------- panel icon
    compactRepresentation: Item {
        id: compact
        Layout.minimumWidth: Plasmoid.configuration.hideTile ? 1 : Kirigami.Units.iconSizes.large
        Layout.preferredWidth: Plasmoid.configuration.hideTile ? 1 : Math.max(Kirigami.Units.iconSizes.large, height)
        Layout.maximumWidth: Plasmoid.configuration.hideTile ? 1 : 100000
        Layout.minimumHeight: Plasmoid.configuration.hideTile ? 1 : Layout.minimumWidth
        Rectangle {
            id: tile
            visible: !Plasmoid.configuration.hideTile
            anchors.centerIn: parent
            width: Math.min(parent.width, parent.height)
            height: width
            radius: width * 0.26
            gradient: Gradient {
                GradientStop { position: 0; color: "#8fe6ff" }
                GradientStop { position: 1; color: "#3a6fe0" }
            }
            border.width: 1
            border.color: "#aaffffff"
            scale: ma.containsMouse ? 1.1 : 1.0
            Behavior on scale { NumberAnimation { duration: 120 } }
            Kirigami.Icon {
                anchors.centerIn: parent
                width: parent.width * 0.82
                height: width
                source: "polariz-menu"
            }
        }
        MouseArea {
            id: ma
            anchors.fill: parent
            hoverEnabled: true
            enabled: !Plasmoid.configuration.hideTile
            onClicked: root.toggle()
        }
    }
    fullRepresentation: Item { implicitWidth: 1; implicitHeight: 1 }

    // ---------------- full-screen launchpad
    Window {
        id: lp
        visible: root.open
        visibility: root.open ? Window.FullScreen : Window.Hidden
        flags: Qt.FramelessWindowHint
        color: "transparent"
        title: "Polariz Launchpad"

        onVisibleChanged: if (visible) { requestActivate(); search.forceActiveFocus() }
        onActiveChanged: if (!active && root.open && visible) closeTimer.restart()
        Timer { id: closeTimer; interval: 250; onTriggered: if (!lp.active) root.open = false }

        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#e61a3a78" }
                GradientStop { position: 1.0; color: "#f2050c24" }
            }
            opacity: root.open ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 180 } }

            Keys.onEscapePressed: root.open = false
            MouseArea { anchors.fill: parent; onClicked: root.open = false }

            // Restart / Lock / Log out / Power off, top right, lined down
            Column {
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.topMargin: 34
                anchors.rightMargin: 30
                spacing: 14
                Repeater {
                    model: [
                        { kind: "restart", icon: "system-reboot", label: "Restart" },
                        { kind: "lock", icon: "system-lock-screen", label: "Lock" },
                        { kind: "logout", icon: "system-log-out", label: "Log out" },
                        { kind: "poweroff", icon: "system-shutdown", label: "Power off" }
                    ]
                    delegate: Rectangle {
                        id: pb
                        required property var modelData
                        width: 56; height: 56; radius: 28
                        color: pm.containsMouse ? "#44ffffff" : "#26ffffff"
                        border.color: "#70ffffff"; border.width: 1
                        scale: pm.containsMouse ? 1.08 : 1.0
                        Behavior on scale { NumberAnimation { duration: 120 } }
                        Kirigami.Icon {
                            anchors.centerIn: parent
                            width: 28; height: 28
                            source: pb.modelData.icon
                            color: "white"
                        }
                        // label to the left on hover
                        Rectangle {
                            visible: pm.containsMouse
                            anchors.right: parent.left
                            anchors.rightMargin: 10
                            anchors.verticalCenter: parent.verticalCenter
                            width: lbl.implicitWidth + 22; height: 32; radius: 16
                            color: "#cc0a1a40"
                            QQC2.Label { id: lbl; anchors.centerIn: parent; text: pb.modelData.label; color: "white"; font.pixelSize: 15 }
                        }
                        MouseArea {
                            id: pm
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: root.power(pb.modelData.kind)
                        }
                    }
                }
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.topMargin: 36
                anchors.bottomMargin: 24
                anchors.leftMargin: 120
                anchors.rightMargin: 120
                spacing: 18

                Rectangle {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: 420
                    Layout.preferredHeight: 44
                    radius: 22
                    color: "#30ffffff"
                    border.color: "#60ffffff"
                    border.width: 1
                    QQC2.TextField {
                        id: search
                        anchors.fill: parent
                        anchors.leftMargin: 14
                        anchors.rightMargin: 14
                        background: null
                        color: "white"
                        placeholderText: i18n("Search apps")
                        placeholderTextColor: "#b0cfe8"
                        font.pixelSize: 17
                        horizontalAlignment: TextInput.AlignHCenter
                        onTextChanged: root.query = text
                        Keys.onEscapePressed: root.open = false
                        Keys.onReturnPressed: if (root.shown.length > 0) root.launch(root.shown[0])
                        Keys.onEnterPressed: if (root.shown.length > 0) root.launch(root.shown[0])
                        Connections { target: root; function onOpenChanged() { if (root.open) search.text = "" } }
                    }
                }

                GridView {
                    id: grid
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    readonly property int cell: root.iconSize + 64
                    readonly property int cols: Math.max(2, Math.floor(width / cell))
                    cellWidth: Math.floor(width / cols)
                    cellHeight: root.iconSize + 56
                    model: root.shown
                    QQC2.ScrollBar.vertical: QQC2.ScrollBar { }

                    delegate: Item {
                        id: cellItem
                        width: grid.cellWidth
                        height: grid.cellHeight
                        required property var modelData
                        Column {
                            anchors.centerIn: parent
                            spacing: 8
                            scale: m.containsMouse ? 1.07 : 1.0
                            Behavior on scale { NumberAnimation { duration: 120 } }
                            Kirigami.Icon {
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: root.iconSize
                                height: width
                                source: root.iconFor(cellItem.modelData)
                            }
                            QQC2.Label {
                                width: grid.cellWidth - 20
                                horizontalAlignment: Text.AlignHCenter
                                text: cellItem.modelData.name
                                elide: Text.ElideRight
                                color: "white"
                                font.pixelSize: 16
                            }
                        }
                        MouseArea {
                            id: m
                            anchors.fill: parent
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            onClicked: function (mouse) {
                                if (mouse.button === Qt.RightButton) { menu.app = cellItem.modelData; menu.popup() }
                                else root.launch(cellItem.modelData)
                            }
                        }
                    }
                }

                // favourites row
                Rectangle {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredHeight: root.favSize + 36
                    Layout.preferredWidth: Math.max(240, favRow.implicitWidth + 56)
                    radius: 34
                    color: "#26ffffff"
                    border.color: "#50ffffff"
                    border.width: 1
                    visible: root.favs.length > 0
                    Row {
                        id: favRow
                        anchors.centerIn: parent
                        spacing: 22
                        Repeater {
                            model: root.favs
                            delegate: Kirigami.Icon {
                                required property var modelData
                                width: root.favSize
                                height: width
                                source: root.iconFor(modelData)
                                scale: fm.containsMouse ? 1.12 : 1.0
                                Behavior on scale { NumberAnimation { duration: 120 } }
                                MouseArea {
                                    id: fm
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                                    onClicked: function (mouse) {
                                        if (mouse.button === Qt.RightButton) { menu.app = modelData; menu.popup() }
                                        else root.launch(modelData)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        QQC2.Menu {
            id: menu
            property var app: ({ id: "" })
            QQC2.MenuItem {
                text: root.isFav(menu.app.id) ? i18n("Remove from favourites") : i18n("Add to favourites")
                onTriggered: root.toggleFav(menu.app.id)
            }
        }
    }
}
