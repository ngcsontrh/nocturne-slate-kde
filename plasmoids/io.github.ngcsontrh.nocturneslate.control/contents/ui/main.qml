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

                ControlSlider {
                    theme: uiTheme
                    value: 0
                    interactive: false
                }

                ControlSlider {
                    theme: uiTheme
                    value: 0
                    interactive: false
                }
            }

            // Footer bar shell (battery + settings)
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
            }
        }
    }
}
