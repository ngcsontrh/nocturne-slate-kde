import QtQuick
import QtQuick.Layouts

/**
 * Reusable cyan slider row for brightness & volume controls.
 */
RowLayout {
    id: row

    required property var theme
    property real value: 0
    property real from: 0
    property real to: 100
    property bool interactive: true
    default property alias iconContent: iconSlot.data
    property alias rightSlot: rightContainer.data

    signal moved(real newValue)

    Layout.fillWidth: true
    spacing: 12

    readonly property real ratio: Math.max(0, Math.min(1, (to - from) > 0 ? (value - from) / (to - from) : 0))

    Item {
        id: iconSlot
        Layout.preferredWidth: 20
        Layout.preferredHeight: 20
        Layout.alignment: Qt.AlignVCenter
    }

    Item {
        id: trackArea
        Layout.fillWidth: true
        Layout.preferredHeight: 24
        Layout.alignment: Qt.AlignVCenter
        opacity: row.interactive ? 1.0 : 0.45

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            height: 4
            radius: 2
            color: row.theme.trackBg
        }

        Rectangle {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(0, parent.width * row.ratio)
            height: 4
            radius: 2
            color: row.theme.accentCyan
        }

        Rectangle {
            width: 14
            height: 14
            radius: 7
            anchors.verticalCenter: parent.verticalCenter
            x: Math.max(0, Math.min(parent.width - width, parent.width * row.ratio - width / 2))
            color: row.theme.accentCyan
            border.width: 2
            border.color: row.theme.isLight ? "#ffffff" : "#0b1118"
        }

        MouseArea {
            anchors.fill: parent
            enabled: row.interactive
            cursorShape: row.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
            function applyPos(mx) {
                const r = Math.max(0, Math.min(1, mx / Math.max(1, width)))
                row.moved(row.from + r * (row.to - row.from))
            }
            onPressed: function(mouse) { applyPos(mouse.x) }
            onPositionChanged: function(mouse) {
                if (pressed) applyPos(mouse.x)
            }
        }
    }

    Row {
        id: rightContainer
        Layout.alignment: Qt.AlignVCenter
        spacing: 2
    }
}
