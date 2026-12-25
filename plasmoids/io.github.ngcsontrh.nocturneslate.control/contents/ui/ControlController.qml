import QtQuick
import org.kde.plasma.plasma5support as Plasma5Support

/**
 * Controller shell for Nocturne Slate Control Center.
 * Provides a shared Plasma5Support executable runner for KDE system tools
 * (`plasma-apply-lookandfeel`, `kscreen-doctor`, `kcmshell6`, `qdbus6`, `nmcli`, etc.).
 */
QtObject {
    id: controller

    /** True when the active Plasma theme is light. */
    property bool isLightTheme: false

    /** Internal map of pending command callbacks keyed by command string. */
    property var pendingCallbacks: ({})

    /** KDE Plasma executable data engine for running official KDE CLI/D-Bus commands. */
    readonly property Plasma5Support.DataSource execSource: Plasma5Support.DataSource {
        engine: "executable"
        connectedSources: []
        onNewData: function(sourceName, data) {
            const stdout = data["stdout"] || ""
            const stderr = data["stderr"] || ""
            const exitCode = data["exit code"]
            disconnectSource(sourceName)
            const cb = controller.pendingCallbacks[sourceName]
            if (cb) {
                const next = Object.assign({}, controller.pendingCallbacks)
                delete next[sourceName]
                controller.pendingCallbacks = next
                cb(stdout, stderr, exitCode)
            }
        }
    }

    /**
     * Executes a shell command via KDE's executable DataEngine and invokes `callback(stdout, stderr, exitCode)`.
     */
    function runCommand(cmd, callback) {
        if (callback) {
            const next = Object.assign({}, controller.pendingCallbacks)
            next[cmd] = callback
            controller.pendingCallbacks = next
        }
        execSource.connectSource(cmd)
    }
}
