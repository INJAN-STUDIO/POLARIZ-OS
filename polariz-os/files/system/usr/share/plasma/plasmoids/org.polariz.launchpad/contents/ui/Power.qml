import QtQuick
import org.kde.plasma.private.sessions as Sessions

// Plasma's own session management (the same thing the standard Leave buttons use). Loaded separately so that, if this
// module is missing on some Plasma version, the Launchpad still works and falls back to D-Bus commands.
Item {
    Sessions.SessionManagement { id: sm }
    function run(kind) {
        if (kind === "restart") sm.requestReboot()
        else if (kind === "logout") sm.requestLogout()
        else if (kind === "poweroff") sm.requestShutdown()
    }
}
