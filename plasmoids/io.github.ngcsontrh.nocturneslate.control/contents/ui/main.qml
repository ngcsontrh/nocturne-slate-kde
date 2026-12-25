import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    Theme {
        id: uiTheme
        isLight: (0.2126 * Kirigami.Theme.backgroundColor.r
                + 0.7152 * Kirigami.Theme.backgroundColor.g
                + 0.0722 * Kirigami.Theme.backgroundColor.b) > 0.5
    }

    ControlController {
        id: controlController
        isLightTheme: uiTheme.isLight
    }

    // Taskbar-only widget: always show compact icon in panel and open popup on click
    preferredRepresentation: compactRepresentation

    compactRepresentation: CompactView {
        theme: uiTheme
        isVertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
        expanded: root.expanded
        onToggleExpanded: root.expanded = !root.expanded
    }

    fullRepresentation: Item {
        id: popup
        Layout.preferredWidth: 340
        Layout.preferredHeight: Math.max(300, mainCol.implicitHeight)
        Layout.minimumWidth: 320
        Layout.minimumHeight: 280

        ColumnLayout {
            id: mainCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            spacing: 0

            // Top quick-toggle 3x2 grid shell
            GridLayout {
                id: tilesGrid
                Layout.fillWidth: true
                Layout.margins: 16
                columns: 3
                rowSpacing: 14
                columnSpacing: 12
                uniformCellWidths: true

                ControlTile {
                    theme: uiTheme
                    label: "Wi-Fi"
                    hasChevron: true
                    active: controlController.wifiEnabled
                    busy: controlController.wifiBusy
                    onToggled: controlController.toggleWifi()
                    onChevronClicked: controlController.openWifiSettings()

                    Canvas {
                        anchors.fill: parent
                        property bool activeState: controlController.wifiEnabled
                        property bool lightMode: uiTheme.isLight
                        onActiveStateChanged: requestPaint()
                        onLightModeChanged: requestPaint()
                        onPaint: {
                            const ctx = getContext("2d")
                            ctx.clearRect(0, 0, width, height)
                            const c = activeState ? uiTheme.activeText.toString() : uiTheme.textPrimary.toString()
                            ctx.strokeStyle = c
                            ctx.fillStyle = c
                            ctx.lineWidth = 1.6
                            ctx.lineCap = "round"
                            const cx = 11, cy = 15.8
                            ctx.beginPath()
                            ctx.arc(cx, cy, 9.2, -0.78 * Math.PI, -0.22 * Math.PI)
                            ctx.stroke()
                            ctx.beginPath()
                            ctx.arc(cx, cy, 6.0, -0.78 * Math.PI, -0.22 * Math.PI)
                            ctx.stroke()
                            ctx.beginPath()
                            ctx.arc(cx, cy, 2.8, -0.78 * Math.PI, -0.22 * Math.PI)
                            ctx.stroke()
                            ctx.beginPath()
                            ctx.arc(cx, cy, 1.1, 0, Math.PI * 2)
                            ctx.fill()
                        }
                    }
                }
                ControlTile {
                    theme: uiTheme
                    label: "Bluetooth"
                    hasChevron: true
                    active: controlController.bluetoothEnabled
                    busy: controlController.bluetoothBusy
                    onToggled: controlController.toggleBluetooth()
                    onChevronClicked: controlController.openBluetoothSettings()

                    Canvas {
                        anchors.fill: parent
                        property bool activeState: controlController.bluetoothEnabled
                        property bool lightMode: uiTheme.isLight
                        onActiveStateChanged: requestPaint()
                        onLightModeChanged: requestPaint()
                        onPaint: {
                            const ctx = getContext("2d")
                            ctx.clearRect(0, 0, width, height)
                            ctx.strokeStyle = activeState ? uiTheme.activeText.toString() : uiTheme.textPrimary.toString()
                            ctx.lineWidth = 1.5
                            ctx.lineCap = "round"
                            ctx.lineJoin = "round"
                            ctx.beginPath()
                            ctx.moveTo(7.2, 7.2)
                            ctx.lineTo(15.2, 14.8)
                            ctx.lineTo(11, 18.8)
                            ctx.lineTo(11, 3.2)
                            ctx.lineTo(15.2, 7.2)
                            ctx.lineTo(7.2, 14.8)
                            ctx.stroke()
                        }
                    }
                }
                ControlTile {
                    theme: uiTheme
                    label: "Display"
                    hasChevron: true
                    chevronExpanded: controlController.displayPanelOpen
                    active: controlController.displayPanelOpen
                    outlinedStyle: true
                    onToggled: controlController.toggleDisplayPanel()
                    onChevronClicked: controlController.toggleDisplayPanel()

                    Canvas {
                        anchors.fill: parent
                        property bool lightMode: uiTheme.isLight
                        onLightModeChanged: requestPaint()
                        onPaint: {
                            const ctx = getContext("2d")
                            ctx.clearRect(0, 0, width, height)
                            ctx.strokeStyle = uiTheme.textPrimary.toString()
                            ctx.lineWidth = 1.4
                            ctx.lineCap = "round"
                            ctx.lineJoin = "round"
                            // Back monitor
                            ctx.strokeRect(8.5, 4.5, 9.5, 7.2)
                            // Front monitor
                            ctx.fillStyle = uiTheme.isLight ? "#e2e8f0" : "#2b3642"
                            ctx.fillRect(3.5, 7.8, 10.5, 7.6)
                            ctx.strokeRect(3.5, 7.8, 10.5, 7.6)
                            // Stand
                            ctx.beginPath()
                            ctx.moveTo(8.8, 15.4)
                            ctx.lineTo(8.8, 18.0)
                            ctx.moveTo(6.2, 18.0)
                            ctx.lineTo(11.4, 18.0)
                            ctx.stroke()
                        }
                    }
                }
                ControlTile {
                    theme: uiTheme
                    label: "Do Not Disturb"
                    active: controlController.dndActive
                    onToggled: controlController.toggleDoNotDisturb()

                    Canvas {
                        anchors.fill: parent
                        property bool activeState: controlController.dndActive
                        property bool lightMode: uiTheme.isLight
                        onActiveStateChanged: requestPaint()
                        onLightModeChanged: requestPaint()
                        onPaint: {
                            const ctx = getContext("2d")
                            ctx.clearRect(0, 0, width, height)
                            const c = activeState ? uiTheme.activeText.toString() : uiTheme.textPrimary.toString()
                            ctx.strokeStyle = c
                            ctx.lineWidth = 1.5
                            ctx.lineCap = "round"
                            ctx.lineJoin = "round"
                            // Crescent moon
                            ctx.beginPath()
                            ctx.arc(11.5, 11, 6.2, 0.35 * Math.PI, 1.85 * Math.PI, false)
                            ctx.arc(14.0, 9.2, 5.2, 1.72 * Math.PI, 0.42 * Math.PI, true)
                            ctx.stroke()
                            // Diagonal slash
                            ctx.beginPath()
                            ctx.moveTo(4.5, 4.5)
                            ctx.lineTo(17.5, 17.5)
                            ctx.stroke()
                        }
                    }
                }
                ControlTile {
                    theme: uiTheme
                    label: uiTheme.isLight ? "Light mode" : "Dark mode"
                    outlinedStyle: true
                    active: !uiTheme.isLight
                    busy: controlController.themeSwitching
                    onToggled: controlController.toggleDarkMode()

                    Canvas {
                        anchors.fill: parent
                        property bool lightMode: uiTheme.isLight
                        onLightModeChanged: requestPaint()
                        onPaint: {
                            const ctx = getContext("2d")
                            ctx.clearRect(0, 0, width, height)
                            const c = uiTheme.textPrimary.toString()
                            ctx.strokeStyle = c
                            ctx.fillStyle = c
                            ctx.lineWidth = 1.4
                            ctx.lineCap = "round"
                            const cx = width / 2, cy = height / 2, r = 5.2
                            // Outer circle
                            ctx.beginPath()
                            ctx.arc(cx, cy, r, 0, Math.PI * 2)
                            ctx.stroke()
                            // Right half filled
                            ctx.beginPath()
                            ctx.arc(cx, cy, r, -Math.PI / 2, Math.PI / 2)
                            ctx.closePath()
                            ctx.fill()
                            // Rays
                            for (let i = 0; i < 8; i++) {
                                const a = i * Math.PI / 4
                                ctx.beginPath()
                                ctx.moveTo(cx + Math.cos(a) * 7.6, cy + Math.sin(a) * 7.6)
                                ctx.lineTo(cx + Math.cos(a) * 9.5, cy + Math.sin(a) * 9.5)
                                ctx.stroke()
                            }
                        }
                    }
                }
                ControlTile {
                    theme: uiTheme
                    label: "Energy saver"
                    active: controlController.energySaverEnabled
                    onToggled: controlController.toggleEnergySaver()

                    Canvas {
                        anchors.fill: parent
                        property bool activeState: controlController.energySaverEnabled
                        property bool lightMode: uiTheme.isLight
                        onActiveStateChanged: requestPaint()
                        onLightModeChanged: requestPaint()
                        onPaint: {
                            const ctx = getContext("2d")
                            ctx.clearRect(0, 0, width, height)
                            const c = activeState ? uiTheme.activeText.toString() : uiTheme.textPrimary.toString()
                            ctx.strokeStyle = c
                            ctx.fillStyle = c
                            ctx.lineWidth = 1.4
                            ctx.lineCap = "round"
                            ctx.lineJoin = "round"
                            // Battery outline (open on left for leaf)
                            ctx.beginPath()
                            ctx.moveTo(9.5, 6.5)
                            ctx.lineTo(16.5, 6.5)
                            ctx.lineTo(16.5, 15.5)
                            ctx.lineTo(9.5, 15.5)
                            ctx.stroke()
                            // Battery terminal
                            ctx.fillRect(16.8, 9.2, 1.8, 3.6)
                            // Leaf on left
                            ctx.beginPath()
                            ctx.moveTo(3.5, 13.8)
                            ctx.quadraticCurveTo(4.0, 6.5, 11.2, 7.2)
                            ctx.quadraticCurveTo(10.8, 14.5, 3.5, 13.8)
                            ctx.fill()
                        }
                    }
                }
            }

            // Expandable multi-display layout switcher (Extend right/left, Mirror, Primary, External)
            DisplayLayoutPanel {
                visible: controlController.displayPanelOpen
                controller: controlController
                theme: uiTheme
            }

            // Divider
            Rectangle {
                Layout.fillWidth: true
                Layout.leftMargin: 16
                Layout.rightMargin: 16
                Layout.preferredHeight: 1
                color: uiTheme.hairline
            }

            // Sliders section shell (brightness + volume)
            ColumnLayout {
                id: slidersCol
                Layout.fillWidth: true
                Layout.margins: 16
                spacing: 14

                // Brightness slider (supports multi-display expansion via KDE ScreenBrightness)
                ControlSlider {
                    theme: uiTheme
                    value: controlController.primaryBrightness
                    interactive: controlController.brightnessDisplays.length > 0
                    onMoved: function(v) {
                        if (controlController.brightnessDisplays.length > 0) {
                            controlController.setDisplayBrightness(controlController.brightnessDisplays[0].id, v)
                        }
                    }

                    Canvas {
                        anchors.fill: parent
                        property bool lightMode: uiTheme.isLight
                        onLightModeChanged: requestPaint()
                        onPaint: {
                            const ctx = getContext("2d")
                            ctx.clearRect(0, 0, width, height)
                            ctx.strokeStyle = uiTheme.textPrimary.toString()
                            ctx.lineWidth = 1.4
                            ctx.lineCap = "round"
                            ctx.beginPath()
                            ctx.arc(10, 10, 4.0, 0, Math.PI * 2)
                            ctx.stroke()
                            for (let i = 0; i < 8; i++) {
                                const a = i * Math.PI / 4
                                ctx.beginPath()
                                ctx.moveTo(10 + Math.cos(a) * 6.3, 10 + Math.sin(a) * 6.3)
                                ctx.lineTo(10 + Math.cos(a) * 8.4, 10 + Math.sin(a) * 8.4)
                                ctx.stroke()
                            }
                        }
                    }

                    rightSlot: [
                        Item {
                            visible: controlController.brightnessDisplays.length > 1
                            width: 24
                            height: 24
                            Canvas {
                                anchors.centerIn: parent
                                width: 12
                                height: 12
                                property bool expanded: controlController.brightnessPanelOpen
                                property bool lightMode: uiTheme.isLight
                                onExpandedChanged: requestPaint()
                                onLightModeChanged: requestPaint()
                                onPaint: {
                                    const ctx = getContext("2d")
                                    ctx.clearRect(0, 0, width, height)
                                    ctx.strokeStyle = uiTheme.textMuted.toString()
                                    ctx.lineWidth = 1.5
                                    ctx.lineCap = "round"
                                    ctx.lineJoin = "round"
                                    ctx.beginPath()
                                    if (expanded) {
                                        ctx.moveTo(2.5, 4.5); ctx.lineTo(6, 8); ctx.lineTo(9.5, 4.5)
                                    } else {
                                        ctx.moveTo(4.5, 2.5); ctx.lineTo(8, 6); ctx.lineTo(4.5, 9.5)
                                    }
                                    ctx.stroke()
                                }
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: controlController.brightnessPanelOpen = !controlController.brightnessPanelOpen
                            }
                        }
                    ]
                }

                // Per-display brightness sliders when expanded
                ColumnLayout {
                    visible: controlController.brightnessPanelOpen && controlController.brightnessDisplays.length > 1
                    Layout.fillWidth: true
                    spacing: 8

                    Repeater {
                        model: controlController.brightnessDisplays

                        ColumnLayout {
                            required property var modelData
                            Layout.fillWidth: true
                            spacing: 2

                            Text {
                                Layout.leftMargin: 32
                                text: modelData.label + " (" + Math.round(modelData.value * 100 / Math.max(1, modelData.max)) + "%)"
                                font.pixelSize: 10
                                color: uiTheme.textMuted
                            }

                            ControlSlider {
                                theme: uiTheme
                                value: Math.round(modelData.value * 100 / Math.max(1, modelData.max))
                                onMoved: function(v) {
                                    controlController.setDisplayBrightness(modelData.id, v)
                                }
                            }
                        }
                    }
                }

                // Volume slider + mute + mixer settings shortcut
                ControlSlider {
                    theme: uiTheme
                    value: controlController.volumeMuted ? 0 : controlController.volumePercent
                    onMoved: function(v) { controlController.setVolume(v) }

                    Canvas {
                        anchors.fill: parent
                        property bool mutedState: controlController.volumeMuted
                        property bool lightMode: uiTheme.isLight
                        onMutedStateChanged: requestPaint()
                        onLightModeChanged: requestPaint()
                        onPaint: {
                            const ctx = getContext("2d")
                            ctx.clearRect(0, 0, width, height)
                            ctx.strokeStyle = uiTheme.textPrimary.toString()
                            ctx.lineWidth = 1.4
                            ctx.lineCap = "round"
                            ctx.lineJoin = "round"
                            // Speaker cone
                            ctx.beginPath()
                            ctx.moveTo(3, 7.5); ctx.lineTo(6.2, 7.5); ctx.lineTo(10.5, 4.2)
                            ctx.lineTo(10.5, 15.8); ctx.lineTo(6.2, 12.5); ctx.lineTo(3, 12.5)
                            ctx.closePath(); ctx.stroke()
                            if (mutedState) {
                                ctx.beginPath()
                                ctx.moveTo(13, 7.2); ctx.lineTo(17.5, 12.8)
                                ctx.moveTo(17.5, 7.2); ctx.lineTo(13, 12.8)
                                ctx.stroke()
                            } else {
                                ctx.beginPath()
                                ctx.arc(10.5, 10, 3.6, -0.35 * Math.PI, 0.35 * Math.PI)
                                ctx.stroke()
                                ctx.beginPath()
                                ctx.arc(10.5, 10, 6.2, -0.38 * Math.PI, 0.38 * Math.PI)
                                ctx.stroke()
                            }
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: controlController.toggleMute()
                        }
                    }

                    rightSlot: [
                        Item {
                            width: 34
                            height: 24
                            Canvas {
                                anchors.centerIn: parent
                                width: 30
                                height: 18
                                property bool lightMode: uiTheme.isLight
                                onLightModeChanged: requestPaint()
                                onPaint: {
                                    const ctx = getContext("2d")
                                    ctx.clearRect(0, 0, width, height)
                                    ctx.strokeStyle = uiTheme.textPrimary.toString()
                                    ctx.fillStyle = uiTheme.isLight ? "#f8fafc" : "#1f2933"
                                    ctx.lineWidth = 1.3
                                    ctx.lineCap = "round"
                                    const ys = [4.5, 9, 13.5]
                                    const xs = [6, 12.5, 8.5]
                                    for (let i = 0; i < 3; i++) {
                                        ctx.beginPath()
                                        ctx.moveTo(1.5, ys[i]); ctx.lineTo(16.5, ys[i])
                                        ctx.stroke()
                                        ctx.beginPath()
                                        ctx.arc(xs[i], ys[i], 2.0, 0, Math.PI * 2)
                                        ctx.fill(); ctx.stroke()
                                    }
                                    // Chevron
                                    ctx.lineJoin = "round"
                                    ctx.beginPath()
                                    ctx.moveTo(22.5, 5.5); ctx.lineTo(26, 9); ctx.lineTo(22.5, 12.5)
                                    ctx.stroke()
                                }
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: controlController.openAudioSettings()
                            }
                        }
                    ]
                }
            }

            // Footer bar (battery status + KDE System Settings button)
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 46
                color: uiTheme.footerBg

                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    height: 1
                    color: uiTheme.hairline
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 14
                    spacing: 8

                    // Battery icon + percentage (shown when battery exists)
                    RowLayout {
                        visible: controlController.hasBattery
                        spacing: 7

                        Canvas {
                            Layout.preferredWidth: 24
                            Layout.preferredHeight: 14
                            property int pct: controlController.batteryPercent
                            property bool charging: controlController.batteryCharging
                            property bool lightMode: uiTheme.isLight
                            onPctChanged: requestPaint()
                            onChargingChanged: requestPaint()
                            onLightModeChanged: requestPaint()
                            onPaint: {
                                const ctx = getContext("2d")
                                ctx.clearRect(0, 0, width, height)
                                const stroke = charging ? uiTheme.accentGreen.toString() : uiTheme.textPrimary.toString()
                                ctx.strokeStyle = stroke
                                ctx.fillStyle = charging ? uiTheme.accentGreen.toString() : uiTheme.textPrimary.toString()
                                ctx.lineWidth = 1.3
                                // Outline
                                ctx.strokeRect(1, 2, 19, 10)
                                // Terminal
                                ctx.fillRect(20.5, 4.8, 2, 4.4)
                                // Charge fill
                                const fw = Math.max(0, Math.min(15, 15 * (pct / 100)))
                                ctx.fillRect(3, 4, fw, 6)
                            }
                        }

                        Text {
                            text: controlController.batteryPercent + "%"
                            font.pixelSize: 12
                            font.weight: Font.Medium
                            color: uiTheme.textPrimary
                        }
                    }

                    Item { Layout.fillWidth: true }

                    // Settings gear button
                    Rectangle {
                        Layout.preferredWidth: 30
                        Layout.preferredHeight: 30
                        radius: 8
                        color: gearMouse.containsMouse ? uiTheme.tileHoverBg : "transparent"

                        Canvas {
                            anchors.centerIn: parent
                            width: 18
                            height: 18
                            property bool lightMode: uiTheme.isLight
                            onLightModeChanged: requestPaint()
                            onPaint: {
                                const ctx = getContext("2d")
                                ctx.clearRect(0, 0, width, height)
                                ctx.strokeStyle = uiTheme.textPrimary.toString()
                                ctx.lineWidth = 1.4
                                ctx.lineCap = "round"
                                ctx.beginPath()
                                ctx.arc(9, 9, 2.8, 0, Math.PI * 2)
                                ctx.stroke()
                                ctx.beginPath()
                                ctx.arc(9, 9, 5.6, 0, Math.PI * 2)
                                ctx.stroke()
                                for (let i = 0; i < 8; i++) {
                                    const a = i * Math.PI / 4
                                    ctx.beginPath()
                                    ctx.moveTo(9 + Math.cos(a) * 5.6, 9 + Math.sin(a) * 5.6)
                                    ctx.lineTo(9 + Math.cos(a) * 7.6, 9 + Math.sin(a) * 7.6)
                                    ctx.stroke()
                                }
                            }
                        }

                        MouseArea {
                            id: gearMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: controlController.openSystemSettings()
                        }
                    }
                }
            }
        }
    }
}
