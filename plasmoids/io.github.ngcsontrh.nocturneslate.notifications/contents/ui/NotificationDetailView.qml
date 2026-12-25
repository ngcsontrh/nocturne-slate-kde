import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents

// Detail view matching the reference mockup: Back/Title/Clear header + detail card + action bar
ColumnLayout {
    id: detailView

    required property var controller
    required property var theme

    readonly property var item: controller.selectedItem

    spacing: 0

    // Header: Back | Notification | Clear
    Item {
        Layout.fillWidth: true
        Layout.preferredHeight: 54

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            spacing: 8

            Rectangle {
                Layout.preferredWidth: backRow.implicitWidth + 18
                Layout.preferredHeight: 28
                radius: 8
                color: backMouse.containsMouse ? detailView.theme.hoverBg : detailView.theme.pillBg
                border.width: 1
                border.color: detailView.theme.hairline

                RowLayout {
                    id: backRow
                    anchors.centerIn: parent
                    spacing: 4

                    PlasmaComponents.Label {
                        text: "←"
                        font.pixelSize: 12
                        color: detailView.theme.textPrimary
                    }
                    PlasmaComponents.Label {
                        text: "Back"
                        font.pixelSize: 11
                        font.weight: Font.Medium
                        color: detailView.theme.textPrimary
                    }
                }

                MouseArea {
                    id: backMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: detailView.controller.closeDetail()
                }
            }

            PlasmaComponents.Label {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: "Notification"
                font.pixelSize: 15
                font.weight: Font.DemiBold
                color: detailView.theme.textPrimary
            }

            Rectangle {
                Layout.preferredWidth: clearRow.implicitWidth + 18
                Layout.preferredHeight: 28
                radius: 8
                color: clearMouse.containsMouse ? detailView.theme.hoverBg : detailView.theme.pillBg
                border.width: 1
                border.color: detailView.theme.hairline

                RowLayout {
                    id: clearRow
                    anchors.centerIn: parent
                    spacing: 5

                    Canvas {
                        Layout.preferredWidth: 12
                        Layout.preferredHeight: 12
                        property bool lightMode: detailView.theme.isLight
                        onLightModeChanged: requestPaint()
                        onPaint: {
                            const ctx = getContext("2d")
                            ctx.clearRect(0, 0, width, height)
                            ctx.strokeStyle = detailView.theme.textMuted.toString()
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
                        text: "Clear"
                        font.pixelSize: 11
                        font.weight: Font.Medium
                        color: detailView.theme.textPrimary
                    }
                }

                MouseArea {
                    id: clearMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: detailView.controller.closeSelected()
                }
            }
        }

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 1
            color: detailView.theme.hairline
        }
    }

    // Detail card body
    Item {
        Layout.fillWidth: true
        Layout.fillHeight: true

        Rectangle {
            anchors.fill: parent
            anchors.margins: 12
            radius: 12
            color: detailView.theme.cardBg
            border.width: 1
            border.color: detailView.theme.cardBorder

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 12

                // Icon + Summary + App name · long relative time
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    Rectangle {
                        Layout.preferredWidth: 40
                        Layout.preferredHeight: 40
                        radius: 10
                        color: detailView.theme.subtleBg
                        border.width: 1
                        border.color: detailView.theme.hairline

                        Kirigami.Icon {
                            anchors.centerIn: parent
                            width: 26
                            height: 26
                            source: detailView.item ? detailView.item.applicationIconName : "notifications"
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        PlasmaComponents.Label {
                            Layout.fillWidth: true
                            text: detailView.item ? detailView.item.summary : ""
                            font.pixelSize: 14
                            font.weight: Font.DemiBold
                            color: detailView.theme.textPrimary
                            elide: Text.ElideRight
                        }

                        PlasmaComponents.Label {
                            Layout.fillWidth: true
                            text: detailView.item
                                ? (detailView.item.applicationName + " · " + detailView.controller.formatRelativeLong(detailView.item.created))
                                : ""
                            font.pixelSize: 11
                            color: detailView.theme.textMuted
                            elide: Text.ElideRight
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    color: detailView.theme.hairline
                }

                // Scrollable full body text + optional URL/attachment chips
                Flickable {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    contentWidth: width
                    contentHeight: bodyCol.implicitHeight
                    clip: true

                    ColumnLayout {
                        id: bodyCol
                        width: parent.width
                        spacing: 10

                        PlasmaComponents.Label {
                            Layout.fillWidth: true
                            text: detailView.item && detailView.item.body.length > 0
                                ? detailView.item.body
                                : "No additional details."
                            font.pixelSize: 12
                            lineHeight: 1.4
                            wrapMode: Text.WordWrap
                            color: detailView.item && detailView.item.body.length > 0
                                ? detailView.theme.textPrimary
                                : detailView.theme.textMuted
                        }

                        // Attachment / URL chips from KDE notification urls role
                        Flow {
                            visible: detailView.item && detailView.item.urls && detailView.item.urls.length > 0
                            Layout.fillWidth: true
                            spacing: 6

                            Repeater {
                                model: (detailView.item && detailView.item.urls) ? detailView.item.urls : []

                                Rectangle {
                                    required property var modelData
                                    implicitWidth: chipRow.implicitWidth + 18
                                    implicitHeight: 26
                                    radius: 7
                                    color: detailView.theme.pillBg
                                    border.width: 1
                                    border.color: detailView.theme.hairline

                                    RowLayout {
                                        id: chipRow
                                        anchors.centerIn: parent
                                        spacing: 5

                                        Kirigami.Icon {
                                            Layout.preferredWidth: 13
                                            Layout.preferredHeight: 13
                                            source: "document-open"
                                            color: detailView.theme.textMuted
                                        }
                                        PlasmaComponents.Label {
                                            text: detailView.controller.formatUrlLabel(modelData)
                                            font.pixelSize: 11
                                            color: detailView.theme.textPrimary
                                            elide: Text.ElideRight
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // Inline reply input (when KDE notification supports reply action)
                RowLayout {
                    visible: detailView.controller.replyOpen && detailView.item && detailView.item.hasReplyAction
                    Layout.fillWidth: true
                    spacing: 6

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 32
                        radius: 8
                        color: detailView.theme.inputBg
                        border.width: 1
                        border.color: replyInput.activeFocus ? detailView.theme.accentCyan : detailView.theme.hairline

                        QQC2.TextField {
                            id: replyInput
                            anchors.fill: parent
                            anchors.leftMargin: 8
                            anchors.rightMargin: 8
                            background: Item {}
                            color: detailView.theme.textPrimary
                            placeholderText: detailView.item ? detailView.item.replyPlaceholderText : "Write a reply..."
                            placeholderTextColor: detailView.theme.textMuted
                            font.pixelSize: 11
                            Keys.onReturnPressed: {
                                detailView.controller.sendReply(detailView.item.rowIndex, text)
                                text = ""
                            }
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: sendLabel.implicitWidth + 18
                        Layout.preferredHeight: 32
                        radius: 8
                        color: detailView.theme.accentCyan

                        PlasmaComponents.Label {
                            id: sendLabel
                            anchors.centerIn: parent
                            text: detailView.item ? detailView.item.replySubmitButtonText : "Send"
                            font.pixelSize: 11
                            font.weight: Font.DemiBold
                            color: detailView.theme.badgeText
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                detailView.controller.sendReply(detailView.item.rowIndex, replyInput.text)
                                replyInput.text = ""
                            }
                        }
                    }
                }
            }
        }
    }

    // Bottom action row: Dismiss + default/custom KDE actions + Reply
    RowLayout {
        Layout.fillWidth: true
        Layout.leftMargin: 12
        Layout.rightMargin: 12
        Layout.bottomMargin: 12
        spacing: 8

        Item { Layout.fillWidth: true }

        // Dismiss
        Rectangle {
            Layout.preferredWidth: dismissLabel.implicitWidth + 20
            Layout.preferredHeight: 30
            radius: 8
            color: dismissMouse.containsMouse ? detailView.theme.hoverBg : detailView.theme.pillBg
            border.width: 1
            border.color: detailView.theme.hairline

            PlasmaComponents.Label {
                id: dismissLabel
                anchors.centerIn: parent
                text: "Dismiss"
                font.pixelSize: 11
                font.weight: Font.Medium
                color: detailView.theme.textPrimary
            }

            MouseArea {
                id: dismissMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: detailView.controller.closeSelected()
            }
        }

        // Open App (default action)
        Rectangle {
            visible: detailView.item && detailView.item.hasDefaultAction
            Layout.preferredWidth: openLabel.implicitWidth + 20
            Layout.preferredHeight: 30
            radius: 8
            color: openMouse.containsMouse ? detailView.theme.hoverBg : detailView.theme.pillBg
            border.width: 1
            border.color: detailView.theme.hairline

            PlasmaComponents.Label {
                id: openLabel
                anchors.centerIn: parent
                text: detailView.item ? detailView.item.defaultActionLabel : "Open App"
                font.pixelSize: 11
                font.weight: Font.Medium
                color: detailView.theme.textPrimary
            }

            MouseArea {
                id: openMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: detailView.controller.invokeDefault(detailView.item.rowIndex)
            }
        }

        // Custom actions from KDE NotificationManager (e.g. Reply / Mark read / etc.)
        Repeater {
            model: (detailView.item && detailView.item.actions) ? detailView.item.actions : []

            Rectangle {
                required property var modelData
                required property int index
                readonly property bool isLast: detailView.item
                    && index === detailView.item.actions.length - 1
                    && !detailView.item.hasReplyAction

                Layout.preferredWidth: actLabel.implicitWidth + 20
                Layout.preferredHeight: 30
                radius: 8
                color: isLast
                    ? detailView.theme.accentCyan
                    : (actMouse.containsMouse ? detailView.theme.hoverBg : detailView.theme.pillBg)
                border.width: isLast ? 0 : 1
                border.color: detailView.theme.hairline

                PlasmaComponents.Label {
                    id: actLabel
                    anchors.centerIn: parent
                    text: modelData.label
                    font.pixelSize: 11
                    font.weight: isLast ? Font.DemiBold : Font.Medium
                    color: isLast ? detailView.theme.badgeText : detailView.theme.textPrimary
                }

                MouseArea {
                    id: actMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: detailView.controller.invokeAction(detailView.item.rowIndex, modelData.id)
                }
            }
        }

        // Reply button (cyan primary pill when supported)
        Rectangle {
            visible: detailView.item && detailView.item.hasReplyAction
            Layout.preferredWidth: replyBtnLabel.implicitWidth + 22
            Layout.preferredHeight: 30
            radius: 8
            color: detailView.theme.accentCyan

            PlasmaComponents.Label {
                id: replyBtnLabel
                anchors.centerIn: parent
                text: detailView.item ? detailView.item.replyActionLabel : "Reply"
                font.pixelSize: 11
                font.weight: Font.DemiBold
                color: detailView.theme.badgeText
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: detailView.controller.replyOpen = !detailView.controller.replyOpen
            }
        }
    }
}
