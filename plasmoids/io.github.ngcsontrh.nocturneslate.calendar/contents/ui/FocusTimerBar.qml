import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents

// Footer bar: focus timer duration stepper and start/stop button
Item {
    id: bar

    required property var controller
    required property var theme

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: 1
        color: bar.theme.hairline
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 16
        spacing: 8

        // Decrement button
        Rectangle {
            width: 28
            height: 28
            radius: 6
            color: minusMouse.containsMouse ? bar.theme.stepperHoverBg : bar.theme.pillBg
            border.width: 1
            border.color: bar.theme.hairline
            opacity: bar.controller.timerRunning ? 0.45 : 1.0

            PlasmaComponents.Label {
                anchors.centerIn: parent
                text: "−"
                font.pixelSize: 14
                color: bar.theme.textPrimary
            }

            MouseArea {
                id: minusMouse
                anchors.fill: parent
                hoverEnabled: true
                enabled: !bar.controller.timerRunning
                cursorShape: Qt.PointingHandCursor
                onClicked: bar.controller.decreaseFocusMinutes()
            }
        }

        // Duration / countdown readout
        PlasmaComponents.Label {
            Layout.minimumWidth: 60
            horizontalAlignment: Text.AlignHCenter
            text: bar.controller.timerRunning
                ? bar.controller.formattedCountdown
                : (bar.controller.focusMinutes + " mins")
            font.pixelSize: 12
            font.weight: Font.Medium
            color: bar.controller.timerRunning ? bar.theme.accentCyan : bar.theme.textPrimary
        }

        // Increment button
        Rectangle {
            width: 28
            height: 28
            radius: 6
            color: plusMouse.containsMouse ? bar.theme.stepperHoverBg : bar.theme.pillBg
            border.width: 1
            border.color: bar.theme.hairline
            opacity: bar.controller.timerRunning ? 0.45 : 1.0

            PlasmaComponents.Label {
                anchors.centerIn: parent
                text: "+"
                font.pixelSize: 14
                color: bar.theme.textPrimary
            }

            MouseArea {
                id: plusMouse
                anchors.fill: parent
                hoverEnabled: true
                enabled: !bar.controller.timerRunning
                cursorShape: Qt.PointingHandCursor
                onClicked: bar.controller.increaseFocusMinutes()
            }
        }

        Item { Layout.fillWidth: true }

        // Focus start/stop button
        Rectangle {
            Layout.preferredHeight: 30
            Layout.preferredWidth: 88
            radius: 6
            color: bar.controller.timerRunning
                ? bar.theme.accentActiveBg
                : (focusMouse.containsMouse ? bar.theme.accentHoverBg : bar.theme.pillBg)
            border.width: 1
            border.color: bar.controller.timerRunning
                ? bar.theme.accentCyan
                : bar.theme.focusBorder

            Row {
                anchors.centerIn: parent
                spacing: 6

                Canvas {
                    width: 10
                    height: 10
                    anchors.verticalCenter: parent.verticalCenter
                    property bool runningState: bar.controller.timerRunning
                    property bool lightMode: bar.theme.isLight
                    onRunningStateChanged: requestPaint()
                    onLightModeChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d")
                        ctx.clearRect(0, 0, width, height)
                        ctx.fillStyle = (runningState ? bar.theme.accentCyan : bar.theme.iconPrimary).toString()
                        if (runningState) {
                            ctx.fillRect(1.5, 1.5, 7, 7)
                        } else {
                            ctx.beginPath()
                            ctx.moveTo(2, 1)
                            ctx.lineTo(9, 5)
                            ctx.lineTo(2, 9)
                            ctx.closePath()
                            ctx.fill()
                        }
                    }
                }

                PlasmaComponents.Label {
                    anchors.verticalCenter: parent.verticalCenter
                    text: bar.controller.timerRunning ? "Stop" : "Focus"
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: bar.controller.timerRunning ? bar.theme.accentCyan : bar.theme.textPrimary
                }
            }

            MouseArea {
                id: focusMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: bar.controller.toggleTimer()
            }
        }
    }
}
