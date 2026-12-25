import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents

// Expandable calendar body: month navigation, weekday labels, and 6x7 date grid
ColumnLayout {
    id: grid

    required property var controller
    required property var theme

    spacing: 8

    // Month/Year row + prev / next vector chevron buttons
    RowLayout {
        Layout.fillWidth: true

        PlasmaComponents.Label {
            Layout.fillWidth: true
            text: grid.controller.monthYearLabel
            font.pixelSize: 13
            font.weight: Font.DemiBold
            color: grid.theme.textPrimary
        }

        Rectangle {
            width: 28
            height: 28
            radius: 6
            color: prevMouse.containsMouse ? grid.theme.hoverBg : "transparent"

            Canvas {
                anchors.centerIn: parent
                width: 12
                height: 12
                property bool lightMode: grid.theme.isLight
                onLightModeChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    ctx.fillStyle = grid.theme.textMuted.toString()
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
                onClicked: grid.controller.shiftMonth(-1)
            }
        }

        Rectangle {
            width: 28
            height: 28
            radius: 6
            color: nextMouse.containsMouse ? grid.theme.hoverBg : "transparent"

            Canvas {
                anchors.centerIn: parent
                width: 12
                height: 12
                property bool lightMode: grid.theme.isLight
                onLightModeChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    ctx.fillStyle = grid.theme.textMuted.toString()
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
                onClicked: grid.controller.shiftMonth(1)
            }
        }
    }

    // Day-of-week header
    GridLayout {
        Layout.fillWidth: true
        columns: 7
        uniformCellWidths: true
        rowSpacing: 4
        columnSpacing: 0

        Repeater {
            model: grid.controller.weekdays
            PlasmaComponents.Label {
                required property string modelData
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: modelData
                font.pixelSize: 11
                font.weight: Font.DemiBold
                color: grid.theme.textPrimary
            }
        }
    }

    // 6x7 date cells
    GridLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        columns: 7
        uniformCellWidths: true
        rowSpacing: 2
        columnSpacing: 0

        Repeater {
            model: grid.controller.daysModel

            Item {
                required property int dayNumber
                required property int monthNumber
                required property int yearNumber
                required property bool isCurrent

                readonly property bool isToday: grid.controller.isTodayCell(yearNumber, monthNumber, dayNumber)

                Layout.fillWidth: true
                Layout.preferredHeight: 36

                Rectangle {
                    width: 32
                    height: 32
                    radius: 16
                    anchors.centerIn: parent
                    color: parent.isToday
                        ? grid.theme.accentCyan
                        : (dayMouse.containsMouse ? grid.theme.dayHoverBg : "transparent")
                }

                PlasmaComponents.Label {
                    anchors.centerIn: parent
                    text: parent.dayNumber
                    font.pixelSize: 12
                    font.weight: parent.isToday ? Font.Bold : Font.Normal
                    color: parent.isToday
                        ? grid.theme.todayText
                        : (parent.isCurrent ? grid.theme.textPrimary : grid.theme.outOfMonthText)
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
