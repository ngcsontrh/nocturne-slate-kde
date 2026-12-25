import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents

// Scrollable notifications list view: header + count badge + Clear all + cards + footer hint
ColumnLayout {
    id: listView

    required property var controller
    required property var theme

    spacing: 0

    // Header bar
    Item {
        Layout.fillWidth: true
        Layout.preferredHeight: 54

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 16
            anchors.rightMargin: 14
            spacing: 8

            PlasmaComponents.Label {
                text: "Notifications"
                font.pixelSize: 16
                font.weight: Font.DemiBold
                color: listView.theme.textPrimary
            }

            Rectangle {
                visible: listView.controller.totalCount > 0
                Layout.preferredWidth: Math.max(22, countLabel.implicitWidth + 12)
                Layout.preferredHeight: 20
                radius: 10
                color: listView.theme.accentCyan

                PlasmaComponents.Label {
                    id: countLabel
                    anchors.centerIn: parent
                    text: listView.controller.badgeCount
                    font.pixelSize: 11
                    font.weight: Font.Bold
                    color: listView.theme.badgeText
                }
            }

            Item { Layout.fillWidth: true }

            Rectangle {
                enabled: listView.controller.totalCount > 0
                opacity: enabled ? 1.0 : 0.45
                Layout.preferredWidth: clearRow.implicitWidth + 18
                Layout.preferredHeight: 28
                radius: 8
                color: (enabled && clearMouse.containsMouse) ? listView.theme.hoverBg : listView.theme.pillBg
                border.width: 1
                border.color: listView.theme.hairline

                RowLayout {
                    id: clearRow
                    anchors.centerIn: parent
                    spacing: 5

                    Canvas {
                        Layout.preferredWidth: 12
                        Layout.preferredHeight: 12
                        property bool lightMode: listView.theme.isLight
                        onLightModeChanged: requestPaint()
                        onPaint: {
                            const ctx = getContext("2d")
                            ctx.clearRect(0, 0, width, height)
                            ctx.strokeStyle = listView.theme.textMuted.toString()
                            ctx.lineWidth = 1.25
                            ctx.lineCap = "round"
                            ctx.lineJoin = "round"
                            // Lid
                            ctx.beginPath()
                            ctx.moveTo(2, 3.2)
                            ctx.lineTo(10, 3.2)
                            ctx.moveTo(4.4, 3.2)
                            ctx.lineTo(4.4, 1.9)
                            ctx.lineTo(7.6, 1.9)
                            ctx.lineTo(7.6, 3.2)
                            ctx.stroke()
                            // Body
                            ctx.beginPath()
                            ctx.moveTo(3.1, 3.2)
                            ctx.lineTo(3.6, 10.2)
                            ctx.lineTo(8.4, 10.2)
                            ctx.lineTo(8.9, 3.2)
                            ctx.stroke()
                            // Inner lines
                            ctx.beginPath()
                            ctx.moveTo(5.1, 5.2)
                            ctx.lineTo(5.1, 8.4)
                            ctx.moveTo(6.9, 5.2)
                            ctx.lineTo(6.9, 8.4)
                            ctx.stroke()
                        }
                    }

                    PlasmaComponents.Label {
                        text: "Clear all"
                        font.pixelSize: 11
                        font.weight: Font.Medium
                        color: listView.theme.textPrimary
                    }
                }

                MouseArea {
                    id: clearMouse
                    anchors.fill: parent
                    enabled: parent.enabled
                    hoverEnabled: true
                    cursorShape: parent.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: listView.controller.clearAll()
                }
            }
        }

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 1
            color: listView.theme.hairline
        }
    }

    // Body: scrollable list or empty state
    Item {
        Layout.fillWidth: true
        Layout.fillHeight: true

        ListView {
            id: notifList
            anchors.fill: parent
            anchors.margins: 12
            spacing: 10
            clip: true
            visible: listView.controller.totalCount > 0
            model: listView.controller.model

            delegate: NotificationListItem {
                width: notifList.width
                controller: listView.controller
                theme: listView.theme
            }
        }

        // Empty state
        ColumnLayout {
            visible: listView.controller.totalCount === 0
            anchors.centerIn: parent
            width: parent.width - 48
            spacing: 10

            Rectangle {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 48
                Layout.preferredHeight: 48
                radius: 24
                color: listView.theme.subtleBg
                border.width: 1
                border.color: listView.theme.hairline

                Kirigami.Icon {
                    anchors.centerIn: parent
                    width: 22
                    height: 22
                    source: "notifications"
                    color: listView.theme.textMuted
                }
            }

            PlasmaComponents.Label {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: "No notifications"
                font.pixelSize: 14
                font.weight: Font.DemiBold
                color: listView.theme.textPrimary
            }

            PlasmaComponents.Label {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                text: "You're all caught up. New KDE notifications will appear here."
                font.pixelSize: 11
                color: listView.theme.textMuted
            }
        }
    }

    // Footer hint
    Item {
        visible: listView.controller.totalCount > 0
        Layout.fillWidth: true
        Layout.preferredHeight: 38

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            height: 1
            color: listView.theme.hairline
        }

        PlasmaComponents.Label {
            anchors.centerIn: parent
            text: "Click a notification to view details"
            font.pixelSize: 11
            color: listView.theme.textMuted
        }
    }
}
