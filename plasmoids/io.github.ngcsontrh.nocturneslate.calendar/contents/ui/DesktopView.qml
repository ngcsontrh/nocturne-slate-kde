import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents

/**
 * Always-expanded desktop widget view for Nocturne Slate Calendar.
 * Clean two-card layout sized to match Nocturne Slate Weather DesktopView (340×500):
 * - Spacious hero live clock & date card (click to jump back to today)
 * - Always-visible 6x7 month calendar grid card
 */
Item {
    id: desktop

    required property var controller
    required property var theme

    implicitWidth: 340
    implicitHeight: 500
    Layout.preferredWidth: 340
    Layout.preferredHeight: 500
    Layout.minimumWidth: 320
    Layout.minimumHeight: 460

    readonly property bool isCurrentMonth:
        desktop.controller.viewYear === desktop.controller.todayDate.getFullYear()
        && desktop.controller.viewMonth === desktop.controller.todayDate.getMonth()

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 12

        // Hero live clock & date card (mirrors Weather CurrentWeatherCard)
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 112
            radius: 12
            color: desktop.theme.cardBg
            border.width: 1
            border.color: desktop.theme.cardBorder

            MouseArea {
                anchors.fill: parent
                cursorShape: desktop.isCurrentMonth ? Qt.ArrowCursor : Qt.PointingHandCursor
                onClicked: desktop.controller.resetToToday()
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 18
                anchors.rightMargin: 18
                spacing: 10

                RowLayout {
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 2

                    PlasmaComponents.Label {
                        Layout.alignment: Qt.AlignBaseline
                        text: Qt.formatTime(desktop.controller.nowDate, "hh:mm")
                        font.pixelSize: 44
                        font.weight: Font.Light
                        color: desktop.theme.textPrimary
                    }

                    PlasmaComponents.Label {
                        Layout.alignment: Qt.AlignBaseline
                        text: ":" + Qt.formatTime(desktop.controller.nowDate, "ss")
                        font.pixelSize: 16
                        font.weight: Font.Normal
                        color: desktop.theme.textMuted
                    }
                }

                Item { Layout.fillWidth: true }

                ColumnLayout {
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 3

                    PlasmaComponents.Label {
                        Layout.alignment: Qt.AlignRight
                        text: Qt.formatDate(desktop.controller.nowDate, "dddd")
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                        color: desktop.theme.accentCyan
                    }

                    PlasmaComponents.Label {
                        Layout.alignment: Qt.AlignRight
                        text: Qt.formatDate(desktop.controller.nowDate, "MMMM d, yyyy")
                        font.pixelSize: 11
                        color: desktop.theme.textMuted
                    }

                    Rectangle {
                        visible: !desktop.isCurrentMonth
                        Layout.alignment: Qt.AlignRight
                        Layout.topMargin: 2
                        implicitWidth: todayLabel.implicitWidth + 14
                        implicitHeight: 20
                        radius: 10
                        color: todayMouse.containsMouse
                            ? desktop.theme.accentHoverBg
                            : desktop.theme.pillBg
                        border.width: 1
                        border.color: desktop.theme.compactBorder

                        PlasmaComponents.Label {
                            id: todayLabel
                            anchors.centerIn: parent
                            text: "Today"
                            font.pixelSize: 10
                            font.weight: Font.Medium
                            color: desktop.theme.accentCyan
                        }

                        MouseArea {
                            id: todayMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: desktop.controller.resetToToday()
                        }
                    }
                }
            }
        }

        // Always-expanded calendar grid card
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 12
            color: desktop.theme.cardBg
            border.width: 1
            border.color: desktop.theme.cardBorder

            CalendarGrid {
                anchors.fill: parent
                anchors.leftMargin: 16
                anchors.rightMargin: 16
                anchors.topMargin: 16
                anchors.bottomMargin: 14
                controller: desktop.controller
                theme: desktop.theme
            }
        }
    }
}
