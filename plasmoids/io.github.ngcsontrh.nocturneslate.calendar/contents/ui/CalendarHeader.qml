import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents

// Header bar: formatted current date (click to jump to today) + collapse chevron
Item {
    id: header

    required property var controller
    required property var theme

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 12

        PlasmaComponents.Label {
            Layout.fillWidth: true
            text: header.controller.formatLongDate(header.controller.nowDate)
            font.pixelSize: 13
            font.weight: Font.Medium
            color: header.theme.textPrimary
            elide: Text.ElideRight

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: header.controller.resetToToday()
            }
        }

        Rectangle {
            width: 26
            height: 26
            radius: 6
            color: toggleMouse.containsMouse ? header.theme.hoverBg : header.theme.subtleBg
            border.width: 1
            border.color: header.theme.hairline

            Canvas {
                anchors.centerIn: parent
                width: 12
                height: 12
                property bool expandedState: header.controller.calendarExpanded
                property bool lightMode: header.theme.isLight
                onExpandedStateChanged: requestPaint()
                onLightModeChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = header.theme.iconPrimary.toString()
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
                onClicked: header.controller.toggleCalendarExpanded()
            }
        }
    }

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 1
        color: header.theme.hairline
    }
}
