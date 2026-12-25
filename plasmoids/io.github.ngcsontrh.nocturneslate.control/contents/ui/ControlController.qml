import QtQuick
import org.kde.plasma.plasma5support as Plasma5Support
import org.kde.notificationmanager as NotificationManager
import "../code/controlUtils.js" as ControlUtils

/**
 * Controller shell for Nocturne Slate Control Center.
 * Provides a shared Plasma5Support executable runner for KDE system tools
 * (`plasma-apply-lookandfeel`, `kscreen-doctor`, `kcmshell6`, `qdbus6`, `nmcli`, etc.).
 */
QtObject {
    id: controller

    /** True when the active Plasma theme is light. */
    property bool isLightTheme: false
    /** True while switching between Nocturne Slate Dark and Light global themes. */
    property bool themeSwitching: false

    /** Native KDE NotificationManager settings object for Do Not Disturb control. */
    readonly property NotificationManager.Settings notificationSettings: NotificationManager.Settings {
        live: true
    }

    /** True while Do Not Disturb mode is active in KDE Plasma. */
    readonly property bool dndActive: {
        const until = notificationSettings.notificationsInhibitedUntil
        return until !== undefined && !isNaN(until.getTime()) && until.getTime() > Date.now()
    }

    /** Toggles Do Not Disturb mode via KDE NotificationManager.Settings. */
    function toggleDoNotDisturb() {
        if (controller.dndActive) {
            notificationSettings.notificationsInhibitedUntil = new Date(0)
        } else {
            // Inhibit for 1 year (matches Plasma's manual "Do Not Disturb" toggle behavior)
            const farFuture = new Date()
            farFuture.setFullYear(farFuture.getFullYear() + 1)
            notificationSettings.notificationsInhibitedUntil = farFuture
        }
        notificationSettings.save()
    }

    /** True while Wi-Fi radio is enabled. */
    property bool wifiEnabled: false
    /** True while toggling Wi-Fi state. */
    property bool wifiBusy: false

    /** Queries current Wi-Fi radio state via NetworkManager (`nmcli`). */
    function refreshWifi() {
        runCommand("nmcli radio wifi", function(stdout, stderr, exitCode) {
            if (exitCode === 0) {
                controller.wifiEnabled = stdout.trim() === "enabled"
            }
        })
    }

    /** Toggles Wi-Fi radio state via NetworkManager (`nmcli`). */
    function toggleWifi() {
        if (controller.wifiBusy) return
        const target = controller.wifiEnabled ? "off" : "on"
        controller.wifiBusy = true
        runCommand("nmcli radio wifi " + target, function(stdout, stderr, exitCode) {
            controller.wifiBusy = false
            if (exitCode === 0) {
                controller.wifiEnabled = (target === "on")
            }
        })
    }

    /** Opens KDE's Network Management settings module. */
    function openWifiSettings() {
        runCommand("kcmshell6 kcm_networkmanagement")
    }

    /** True while Bluetooth controller is powered on. */
    property bool bluetoothEnabled: false
    /** True while toggling Bluetooth power. */
    property bool bluetoothBusy: false

    /** Queries current Bluetooth controller state via `bluetoothctl`. */
    function refreshBluetooth() {
        runCommand("bluetoothctl show", function(stdout, stderr, exitCode) {
            if (exitCode === 0) {
                controller.bluetoothEnabled = /Powered:\s*yes/i.test(stdout)
            }
        })
    }

    /** Toggles Bluetooth controller power via `bluetoothctl`. */
    function toggleBluetooth() {
        if (controller.bluetoothBusy) return
        const target = controller.bluetoothEnabled ? "off" : "on"
        controller.bluetoothBusy = true
        runCommand("bluetoothctl power " + target, function(stdout, stderr, exitCode) {
            controller.bluetoothBusy = false
            if (exitCode === 0) {
                controller.bluetoothEnabled = (target === "on")
            }
        })
    }

    /** Opens KDE's Bluetooth settings module. */
    function openBluetoothSettings() {
        runCommand("kcmshell6 kcm_bluetooth")
    }

    /** Controls visibility of the expandable display layout switcher panel. */
    property bool displayPanelOpen: false
    /** Connected outputs parsed from `kscreen-doctor -j`. */
    property var displayOutputs: []
    /** Last applied display layout mode (`extend-right`, `extend-left`, `mirror`, `primary`, `external`). */
    property string activeDisplayMode: "extend-right"

    /** Refreshes connected display outputs via KDE's `kscreen-doctor -j`. */
    function refreshDisplays() {
        runCommand("kscreen-doctor -j", function(stdout, stderr, exitCode) {
            if (exitCode === 0) {
                controller.displayOutputs = ControlUtils.parseOutputs(stdout)
            }
        })
    }

    /** Toggles the expandable Display Layout switcher panel. */
    function toggleDisplayPanel() {
        controller.displayPanelOpen = !controller.displayPanelOpen
        if (controller.displayPanelOpen) {
            controller.refreshDisplays()
        }
    }

    /** Applies a multi-display layout mode via `kscreen-doctor`. */
    function applyDisplayMode(mode) {
        const cmd = ControlUtils.buildDisplayLayoutCommand(controller.displayOutputs, mode)
        if (!cmd) return
        controller.activeDisplayMode = mode
        runCommand(cmd, function() {
            controller.refreshDisplays()
        })
    }

    /** Opens KDE's Display Configuration settings module. */
    function openDisplaySettings() {
        runCommand("kcmshell6 kcm_kscreen")
    }

    /** True when KDE PowerDevil power profile is set to `power-saver`. */
    property bool energySaverEnabled: false

    /** Queries the active power profile from KDE PowerDevil over D-Bus. */
    function refreshPowerProfile() {
        runCommand(
            "qdbus6 org.kde.Solid.PowerManagement /org/kde/Solid/PowerManagement/Actions/PowerProfile org.kde.Solid.PowerManagement.Actions.PowerProfile.currentProfile",
            function(stdout, stderr, exitCode) {
                if (exitCode === 0) {
                    controller.energySaverEnabled = stdout.trim() === "power-saver"
                }
            }
        )
    }

    /** Toggles between `power-saver` and `balanced` power profiles via KDE PowerDevil D-Bus. */
    function toggleEnergySaver() {
        const nextProfile = controller.energySaverEnabled ? "balanced" : "power-saver"
        controller.energySaverEnabled = (nextProfile === "power-saver")
        runCommand(
            "qdbus6 org.kde.Solid.PowerManagement /org/kde/Solid/PowerManagement/Actions/PowerProfile org.kde.Solid.PowerManagement.Actions.PowerProfile.setProfile " + nextProfile,
            function(stdout, stderr, exitCode) {
                if (exitCode !== 0) {
                    controller.refreshPowerProfile()
                }
            }
        )
    }

    /** List of controllable brightness displays (`{ id, label, value, max }`). */
    property var brightnessDisplays: []
    /** Whether individual per-display brightness sliders are expanded. */
    property bool brightnessPanelOpen: false
    /** Primary brightness percentage (0-100). */
    readonly property int primaryBrightness: brightnessDisplays.length > 0
        ? Math.round(brightnessDisplays[0].value * 100 / Math.max(1, brightnessDisplays[0].max))
        : 0

    /** Discovers all displays exposed by KDE Plasma 6's `org.kde.ScreenBrightness` D-Bus API. */
    function refreshBrightness() {
        const probeCmd =
            "python3 -c \""
            + "import json, subprocess\n"
            + "def q(*a): return subprocess.check_output(['qdbus6', *a], text=True, stderr=subprocess.DEVNULL).strip()\n"
            + "out = []\n"
            + "try:\n"
            + "    names = q('org.kde.ScreenBrightness', '/org/kde/ScreenBrightness', 'org.kde.ScreenBrightness.DisplaysDBusNames').splitlines()\n"
            + "    for n in [x.strip() for x in names if x.strip()]:\n"
            + "        p = '/org/kde/ScreenBrightness/' + n\n"
            + "        lbl = q('org.kde.ScreenBrightness', p, 'org.kde.ScreenBrightness.Display.Label')\n"
            + "        cur = int(q('org.kde.ScreenBrightness', p, 'org.kde.ScreenBrightness.Display.Brightness'))\n"
            + "        mx = int(q('org.kde.ScreenBrightness', p, 'org.kde.ScreenBrightness.Display.MaxBrightness'))\n"
            + "        out.append({'id': n, 'label': lbl or n, 'value': cur, 'max': max(1, mx)})\n"
            + "except Exception:\n"
            + "    try:\n"
            + "        cur = int(q('org.kde.Solid.PowerManagement', '/org/kde/Solid/PowerManagement/Actions/BrightnessControl', 'org.kde.Solid.PowerManagement.Actions.BrightnessControl.brightness'))\n"
            + "        mx = int(q('org.kde.Solid.PowerManagement', '/org/kde/Solid/PowerManagement/Actions/BrightnessControl', 'org.kde.Solid.PowerManagement.Actions.BrightnessControl.brightnessMax'))\n"
            + "        out.append({'id': 'legacy', 'label': 'Display', 'value': cur, 'max': max(1, mx)})\n"
            + "    except Exception:\n"
            + "        pass\n"
            + "print(json.dumps(out))\""
        runCommand(probeCmd, function(stdout, stderr, exitCode) {
            if (exitCode === 0) {
                try {
                    const list = JSON.parse(stdout.trim() || "[]")
                    controller.brightnessDisplays = Array.isArray(list) ? list : []
                } catch (e) {
                    controller.brightnessDisplays = []
                }
            }
        })
    }

    /** Sets brightness percentage (0-100) for a specific display id (or primary display). */
    function setDisplayBrightness(displayId, percent) {
        const pct = Math.max(0, Math.min(100, Math.round(percent)))
        const next = []
        let target = null
        for (let i = 0; i < controller.brightnessDisplays.length; i++) {
            const d = Object.assign({}, controller.brightnessDisplays[i])
            if (d.id === displayId || (!displayId && i === 0)) {
                d.value = Math.round(pct * d.max / 100)
                target = d
            }
            next.push(d)
        }
        controller.brightnessDisplays = next
        if (!target) return
        if (target.id === "legacy") {
            runCommand("qdbus6 org.kde.Solid.PowerManagement /org/kde/Solid/PowerManagement/Actions/BrightnessControl org.kde.Solid.PowerManagement.Actions.BrightnessControl.setBrightness " + target.value)
        } else {
            runCommand("qdbus6 org.kde.ScreenBrightness /org/kde/ScreenBrightness/" + target.id + " org.kde.ScreenBrightness.Display.SetBrightness " + target.value + " 0")
        }
    }

    /** Current system audio sink volume percentage (0-100). */
    property int volumePercent: 50
    /** True while default audio sink is muted. */
    property bool volumeMuted: false

    /** Queries default audio sink volume and mute state via PipeWire (`wpctl`). */
    function refreshVolume() {
        runCommand("wpctl get-volume @DEFAULT_AUDIO_SINK@", function(stdout, stderr, exitCode) {
            if (exitCode === 0) {
                const m = stdout.match(/Volume:\s*([0-9.]+)/)
                if (m) {
                    controller.volumePercent = Math.max(0, Math.min(100, Math.round(parseFloat(m[1]) * 100)))
                }
                controller.volumeMuted = /\[MUTED\]/.test(stdout)
            }
        })
    }

    /** Sets default audio sink volume percentage (0-100) via `wpctl`. */
    function setVolume(percent) {
        const pct = Math.max(0, Math.min(100, Math.round(percent)))
        controller.volumePercent = pct
        runCommand("wpctl set-volume @DEFAULT_AUDIO_SINK@ " + pct + "%")
    }

    /** Toggles mute on the default audio sink via `wpctl`. */
    function toggleMute() {
        controller.volumeMuted = !controller.volumeMuted
        runCommand("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle")
    }

    /** Opens KDE's Audio Volume settings module. */
    function openAudioSettings() {
        runCommand("kcmshell6 kcm_pulseaudio")
    }

    /** True when the device reports a battery. */
    property bool hasBattery: false
    /** Battery charge percentage (0-100). */
    property int batteryPercent: 0
    /** True when battery is charging or plugged in. */
    property bool batteryCharging: false

    /** KDE Plasma powermanagement DataEngine for live battery readings. */
    readonly property Plasma5Support.DataSource powerSource: Plasma5Support.DataSource {
        engine: "powermanagement"
        connectedSources: ["Battery"]
        onNewData: function(sourceName, data) {
            if (sourceName === "Battery") {
                controller.hasBattery = Boolean(data["Has Battery"])
                if (data["Percent"] !== undefined) {
                    controller.batteryPercent = Number(data["Percent"])
                }
                const state = String(data["State"] || "")
                controller.batteryCharging = (state === "Charging" || Boolean(data["Plugged in"]))
            }
        }
    }

    /** Opens KDE System Settings. */
    function openSystemSettings() {
        runCommand("systemsettings")
    }

    /** Refreshes all live system states from KDE backends. */
    function refreshAll() {
        refreshWifi()
        refreshBluetooth()
        refreshDisplays()
        refreshPowerProfile()
        refreshBrightness()
        refreshVolume()
    }

    Component.onCompleted: refreshAll()

    /** Internal map of pending command callbacks keyed by command string. */
    property var pendingCallbacks: ({})

    /** Switches between Nocturne Slate Dark and Light themes via KDE's plasma-apply-lookandfeel. */
    function toggleDarkMode() {
        if (controller.themeSwitching) return
        const target = controller.isLightTheme
            ? "io.github.ngcsontrh.nocturneslate.dark"
            : "io.github.ngcsontrh.nocturneslate.light"
        controller.themeSwitching = true
        runCommand("plasma-apply-lookandfeel -a " + target, function() {
            controller.themeSwitching = false
        })
    }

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
