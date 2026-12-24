import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents

PlasmoidItem {
    id: root

    property date nowDate: new Date()
    property int viewYear: nowDate.getFullYear()
    property int viewMonth: nowDate.getMonth() // 0-11
    property bool calendarExpanded: true

    // Focus timer state (in seconds)
    property int focusMinutes: 30
    property int remainingSeconds: focusMinutes * 60
    property bool timerRunning: false

    readonly property color accentCyan: "#00e5ff"
    readonly property color textPrimary: "#eef2f6"
    readonly property color textMuted: "#9ca7b4"
    readonly property color hairline: Qt.rgba(1, 1, 1, 0.11)
    readonly property color pillBg: Qt.rgba(1, 1, 1, 0.07)

    preferredRepresentation: compactRepresentation

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            root.nowDate = new Date()
            if (root.timerRunning) {
                if (root.remainingSeconds > 0) {
                    root.remainingSeconds -= 1
                } else {
                    root.timerRunning = false
                    root.remainingSeconds = root.focusMinutes * 60
                }
            }
        }
    }

    function shiftMonth(delta) {
        let d = new Date(root.viewYear, root.viewMonth + delta, 1)
        root.viewYear = d.getFullYear()
        root.viewMonth = d.getMonth()
    }

    function formatCountdown(secs) {
        const m = Math.floor(secs / 60)
        const s = secs % 60
        return m + ":" + (s < 10 ? "0" + s : s)
    }

    function buildMonthDays(year, month) {
        const firstDay = new Date(year, month, 1).getDay() // 0 = Sun
        const daysInMonth = new Date(year, month + 1, 0).getDate()
        const prevMonthDays = new Date(year, month, 0).getDate()
        const today = root.nowDate
        const cells = []

        for (let i = firstDay - 1; i >= 0; i--) {
            cells.push({ day: prevMonthDays - i, inMonth: false, isToday: false })
        }
        for (let d = 1; d <= daysInMonth; d++) {
            const isToday = (year === today.getFullYear() && month === today.getMonth() && d === today.getDate())
            cells.push({ day: d, inMonth: true, isToday: isToday })
        }
        while (cells.length < 42) {
            cells.push({ day: cells.length - firstDay - daysInMonth + 1, inMonth: false, isToday: false })
        }
        return cells
    }

    // Compact stacked clock for vertical or horizontal taskbar (matches Windows 11 style)
    compactRepresentation: Item {
        id: compact
        readonly property bool isVertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical

        Layout.fillWidth: isVertical
        Layout.preferredHeight: isVertical ? clockCol.implicitHeight + 12 : -1
        Layout.preferredWidth: isVertical ? -1 : clockCol.implicitWidth + 16
        Layout.minimumWidth: isVertical ? 36 : clockCol.implicitWidth + 12
        Layout.minimumHeight: isVertical ? clockCol.implicitHeight + 10 : 32

        Rectangle {
            anchors.fill: parent
            anchors.margins: 2
            radius: 7
            color: (compactMouse.containsMouse || root.expanded)
                ? Qt.rgba(0.0, 0.898, 1.0, root.expanded ? 0.16 : 0.10)
                : "transparent"
            border.width: root.expanded ? 1 : 0
            border.color: Qt.rgba(0.0, 0.898, 1.0, 0.32)
        }

        ColumnLayout {
            id: clockCol
            anchors.centerIn: parent
            spacing: 1

            PlasmaComponents.Label {
                Layout.alignment: Qt.AlignHCenter
                text: Qt.formatTime(root.nowDate, "h:mm")
                font.pixelSize: 12
                font.weight: Font.Medium
                color: root.timerRunning ? root.accentCyan : root.textPrimary
            }

            PlasmaComponents.Label {
                Layout.alignment: Qt.AlignHCenter
                text: root.timerRunning
                    ? root.formatCountdown(root.remainingSeconds)
                    : Qt.formatDate(root.nowDate, "M/d")
                font.pixelSize: 11
                color: root.timerRunning ? root.accentCyan : root.textMuted
            }
        }

        MouseArea {
            id: compactMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.expanded = !root.expanded
        }
    }

    // Windows 11-style frosted glass Calendar flyout
    fullRepresentation: Item {
        Layout.preferredWidth: 312
        Layout.preferredHeight: root.calendarExpanded ? 416 : 112
        Layout.minimumWidth: 296
        Layout.minimumHeight: root.calendarExpanded ? 396 : 108

        ColumnLayout {
            anchors.fill: parent
            spacing: 0

            // Header bar: "Thursday, December 24" + collapse chevron
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 50

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 12

                    PlasmaComponents.Label {
                        Layout.fillWidth: true
                        text: Qt.formatDate(root.nowDate, "dddd, MMMM d")
                        font.pixelSize: 13
                        font.weight: Font.Medium
                        color: root.textPrimary
                        elide: Text.ElideRight

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.viewYear = root.nowDate.getFullYear()
                                root.viewMonth = root.nowDate.getMonth()
                            }
                        }
                    }

                    Rectangle {
                        width: 26
                        height: 26
                        radius: 6
                        color: toggleMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.10) : Qt.rgba(1, 1, 1, 0.05)
                        border.width: 1
                        border.color: root.hairline

                        Canvas {
                            id: toggleIcon
                            anchors.centerIn: parent
                            width: 12
                            height: 12
                            property bool expandedState: root.calendarExpanded
                            onExpandedStateChanged: requestPaint()
                            onPaint: {
                                const ctx = getContext("2d")
                                ctx.clearRect(0, 0, width, height)
                                ctx.strokeStyle = "#eaf4ff"
                                ctx.lineWidth = 1.6
                                ctx.lineCap = "round"
                                ctx.lineJoin = "round"
                                ctx.beginPath()
                                if (expandedState) {
                                    ctx.moveTo(2.5, 4.5)
                                    ctx.lineTo(6, 8)
                                    ctx.lineTo(9.5, 4.5)
                                } else {
                                    ctx.moveTo(2.5, 7.5)
                                    ctx.lineTo(6, 4)
                                    ctx.lineTo(9.5, 7.5)
                                }
                                ctx.stroke()
                            }
                        }

                        MouseArea {
                            id: toggleMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.calendarExpanded = !root.calendarExpanded
                        }
                    }
                }

                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: 1
                    color: root.hairline
                }
            }

            // Expandable calendar body
            ColumnLayout {
                visible: root.calendarExpanded
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.leftMargin: 16
                Layout.rightMargin: 16
                Layout.topMargin: 12
                Layout.bottomMargin: 8
                spacing: 8

                // Month/Year row + prev / next vector chevron buttons
                RowLayout {
                    Layout.fillWidth: true

                    PlasmaComponents.Label {
                        Layout.fillWidth: true
                        text: Qt.formatDate(new Date(root.viewYear, root.viewMonth, 1), "MMMM yyyy")
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        color: root.textPrimary
                    }

                    Rectangle {
                        width: 28
                        height: 28
                        radius: 6
                        color: prevMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.10) : "transparent"

                        Canvas {
                            anchors.centerIn: parent
                            width: 12
                            height: 12
                            onPaint: {
                                const ctx = getContext("2d")
                                ctx.clearRect(0, 0, width, height)
                                ctx.fillStyle = "#9ca7b4"
                                ctx.beginPath()
                                ctx.moveTo(6, 3.2)
                                ctx.lineTo(10, 8.2)
                                ctx.lineTo(2, 8.2)
                                ctx.closePath()
                                ctx.fill()
                            }
                        }

                        MouseArea {
                            id: prevMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.shiftMonth(-1)
                        }
                    }

                    Rectangle {
                        width: 28
                        height: 28
                        radius: 6
                        color: nextMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.10) : "transparent"

                        Canvas {
                            anchors.centerIn: parent
                            width: 12
                            height: 12
                            onPaint: {
                                const ctx = getContext("2d")
                                ctx.clearRect(0, 0, width, height)
                                ctx.fillStyle = "#9ca7b4"
                                ctx.beginPath()
                                ctx.moveTo(2, 3.8)
                                ctx.lineTo(10, 3.8)
                                ctx.lineTo(6, 8.8)
                                ctx.closePath()
                                ctx.fill()
                            }
                        }

                        MouseArea {
                            id: nextMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.shiftMonth(1)
                        }
                    }
                }

                // Day-of-week header
                GridLayout {
                    Layout.fillWidth: true
                    columns: 7
                    rowSpacing: 4
                    columnSpacing: 0

                    Repeater {
                        model: ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]
                        PlasmaComponents.Label {
                            required property string modelData
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                            text: modelData
                            font.pixelSize: 11
                            font.weight: Font.DemiBold
                            color: root.textPrimary
                        }
                    }
                }

                // 6x7 date cells
                GridLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    columns: 7
                    rowSpacing: 2
                    columnSpacing: 0

                    Repeater {
                        model: root.buildMonthDays(root.viewYear, root.viewMonth)

                        Item {
                            required property var modelData
                            Layout.fillWidth: true
                            Layout.preferredHeight: 36

                            Rectangle {
                                width: 32
                                height: 32
                                radius: 16
                                anchors.centerIn: parent
                                color: modelData.isToday
                                    ? root.accentCyan
                                    : (dayMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.08) : "transparent")
                            }

                            PlasmaComponents.Label {
                                anchors.centerIn: parent
                                text: modelData.day
                                font.pixelSize: 12
                                font.weight: modelData.isToday ? Font.Bold : Font.Normal
                                color: modelData.isToday
                                    ? "#04121f"
                                    : (modelData.inMonth ? root.textPrimary : Qt.rgba(0.54, 0.65, 0.76, 0.45))
                            }

                            MouseArea {
                                id: dayMouse
                                anchors.fill: parent
                                hoverEnabled: true
                            }
                        }
                    }
                }
            }

            // Footer bar: Focus timer controls matching Windows 11 flyout
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 54

                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    height: 1
                    color: root.hairline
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
                        color: minusMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.12) : root.pillBg
                        border.width: 1
                        border.color: root.hairline
                        opacity: root.timerRunning ? 0.45 : 1.0

                        PlasmaComponents.Label {
                            anchors.centerIn: parent
                            text: "−"
                            font.pixelSize: 14
                            color: root.textPrimary
                        }

                        MouseArea {
                            id: minusMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            enabled: !root.timerRunning
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (root.focusMinutes > 5) {
                                    root.focusMinutes -= 5
                                    root.remainingSeconds = root.focusMinutes * 60
                                }
                            }
                        }
                    }

                    // Duration / countdown readout
                    PlasmaComponents.Label {
                        Layout.minimumWidth: 60
                        horizontalAlignment: Text.AlignHCenter
                        text: root.timerRunning
                            ? root.formatCountdown(root.remainingSeconds)
                            : (root.focusMinutes + " mins")
                        font.pixelSize: 12
                        font.weight: Font.Medium
                        color: root.timerRunning ? root.accentCyan : root.textPrimary
                    }

                    // Increment button
                    Rectangle {
                        width: 28
                        height: 28
                        radius: 6
                        color: plusMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.12) : root.pillBg
                        border.width: 1
                        border.color: root.hairline
                        opacity: root.timerRunning ? 0.45 : 1.0

                        PlasmaComponents.Label {
                            anchors.centerIn: parent
                            text: "+"
                            font.pixelSize: 14
                            color: root.textPrimary
                        }

                        MouseArea {
                            id: plusMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            enabled: !root.timerRunning
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (root.focusMinutes < 180) {
                                    root.focusMinutes += 5
                                    root.remainingSeconds = root.focusMinutes * 60
                                }
                            }
                        }
                    }

                    Item { Layout.fillWidth: true }

                    // Focus start/stop button
                    Rectangle {
                        Layout.preferredHeight: 30
                        Layout.preferredWidth: 88
                        radius: 6
                        color: root.timerRunning
                            ? Qt.rgba(0.0, 0.898, 1.0, 0.22)
                            : (focusMouse.containsMouse ? Qt.rgba(0.0, 0.898, 1.0, 0.20) : root.pillBg)
                        border.width: 1
                        border.color: root.timerRunning
                            ? root.accentCyan
                            : Qt.rgba(0.62, 0.82, 1.0, 0.22)

                        Row {
                            anchors.centerIn: parent
                            spacing: 6

                            Canvas {
                                width: 10
                                height: 10
                                anchors.verticalCenter: parent.verticalCenter
                                property bool runningState: root.timerRunning
                                onRunningStateChanged: requestPaint()
                                onPaint: {
                                    const ctx = getContext("2d")
                                    ctx.clearRect(0, 0, width, height)
                                    ctx.fillStyle = runningState ? "#00e5ff" : "#eaf4ff"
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
                                text: root.timerRunning ? "Stop" : "Focus"
                                font.pixelSize: 12
                                font.weight: Font.Medium
                                color: root.timerRunning ? root.accentCyan : root.textPrimary
                            }
                        }

                        MouseArea {
                            id: focusMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (root.timerRunning) {
                                    root.timerRunning = false
                                    root.remainingSeconds = root.focusMinutes * 60
                                } else {
                                    root.remainingSeconds = root.focusMinutes * 60
                                    root.timerRunning = true
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
