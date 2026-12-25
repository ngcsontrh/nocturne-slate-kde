import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import "../code/notificationUtils.js" as NotificationUtils

// Single notification card matching the Nocturne Slate frosted slate style
Rectangle {
    id: card

    required property var controller
    required property var theme
    required property int index

    required property var summary
    required property var body
    required property var applicationName
    required property var applicationIconName
    required property var iconName
    required property var created
    required property var urgency
    required property var read
    required property var hasDefaultAction
    required property var defaultActionLabel
    required property var actionNames
    required property var actionLabels
    required property var urls
    required property var hasReplyAction
    required property var replyActionLabel
    required property var replyPlaceholderText
    required property var replySubmitButtonText

    readonly property bool isHighlighted: !read || urgency === 2

    radius: 12
    clip: true
    color: cardMouse.containsMouse ? theme.cardHoverBg : theme.cardBg
    border.width: 1
    border.color: theme.cardBorder
    implicitHeight: contentCol.implicitHeight + 24

    // Left cyan accent bar clipped to follow the card's rounded corners
    Canvas {
        id: activeBar
        visible: card.isHighlighted
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: card.radius + 1
        property bool lightMode: card.theme.isLight
        onLightModeChanged: requestPaint()
        onHeightChanged: requestPaint()
        onPaint: {
            const ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            const r = Math.max(0, card.radius - 0.5)
            const w = card.width
            const h = height
            ctx.save()
            ctx.beginPath()
            ctx.moveTo(r, 0.5)
            ctx.lineTo(w, 0.5)
            ctx.lineTo(w, h - 0.5)
            ctx.lineTo(r, h - 0.5)
            ctx.arcTo(0.5, h - 0.5, 0.5, h - r - 0.5, r)
            ctx.lineTo(0.5, r + 0.5)
            ctx.arcTo(0.5, 0.5, r + 0.5, 0.5, r)
            ctx.closePath()
            ctx.clip()
            ctx.fillStyle = card.theme.accentCyan.toString()
            ctx.fillRect(0, 0, 3.5, h)
            ctx.restore()
        }
    }

    MouseArea {
        id: cardMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            card.controller.openDetail({
                rowIndex: card.index,
                summary: String(card.summary || ""),
                body: String(card.body || ""),
                applicationName: String(card.applicationName || "System"),
                applicationIconName: String(card.applicationIconName || card.iconName || "notifications"),
                created: card.created,
                urls: card.urls || [],
                hasDefaultAction: Boolean(card.hasDefaultAction),
                defaultActionLabel: String(card.defaultActionLabel || "Open App"),
                actions: NotificationUtils.buildActions(card.actionNames, card.actionLabels),
                hasReplyAction: Boolean(card.hasReplyAction),
                replyActionLabel: String(card.replyActionLabel || "Reply"),
                replyPlaceholderText: String(card.replyPlaceholderText || "Write a reply..."),
                replySubmitButtonText: String(card.replySubmitButtonText || "Send")
            })
        }
    }

    ColumnLayout {
        id: contentCol
        anchors.fill: parent
        anchors.leftMargin: card.isHighlighted ? 16 : 14
        anchors.rightMargin: 12
        anchors.topMargin: 11
        anchors.bottomMargin: 11
        spacing: 5

        // App icon + app name + dismiss button
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Kirigami.Icon {
                Layout.preferredWidth: 18
                Layout.preferredHeight: 18
                source: String(card.applicationIconName || card.iconName || "notifications")
            }

            PlasmaComponents.Label {
                Layout.fillWidth: true
                text: String(card.applicationName || "System")
                font.pixelSize: 11
                font.weight: Font.Medium
                color: card.theme.textMuted
                elide: Text.ElideRight
            }

            Rectangle {
                Layout.preferredWidth: 20
                Layout.preferredHeight: 20
                radius: 5
                color: closeMouse.containsMouse ? card.theme.hoverBg : "transparent"

                PlasmaComponents.Label {
                    anchors.centerIn: parent
                    text: "×"
                    font.pixelSize: 14
                    color: closeMouse.containsMouse ? card.theme.textPrimary : card.theme.textMuted
                }

                MouseArea {
                    id: closeMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: card.controller.closeAt(card.index)
                }
            }
        }

        // Bold summary + relative timestamp
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            PlasmaComponents.Label {
                Layout.fillWidth: true
                text: String(card.summary || "Notification")
                font.pixelSize: 13
                font.weight: Font.DemiBold
                color: card.theme.textPrimary
                elide: Text.ElideRight
            }

            PlasmaComponents.Label {
                text: card.controller.formatRelativeShort(card.created)
                font.pixelSize: 11
                color: card.theme.textMuted
            }
        }

        // Body preview (up to 2 lines)
        PlasmaComponents.Label {
            visible: String(card.body || "").trim().length > 0
            Layout.fillWidth: true
            text: String(card.body || "").replace(/<[^>]+>/g, " ").replace(/\s+/g, " ").trim()
            font.pixelSize: 11
            lineHeight: 1.25
            color: card.theme.textMuted
            wrapMode: Text.WordWrap
            maximumLineCount: 2
            elide: Text.ElideRight
        }
    }
}
