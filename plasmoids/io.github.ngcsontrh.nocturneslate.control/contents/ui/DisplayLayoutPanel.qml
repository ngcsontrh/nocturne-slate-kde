import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents

/**
 * Expandable KDE display layout selector panel triggered from the Display tile.
 * Uses `kscreen-doctor` under the hood to switch multi-display modes.
 */
Rectangle {
    id: panel

    required property var controller
    required property var theme

    Layout.fillWidth: true
    Layout.leftMargin: 16
    Layout.rightMargin: 16
    Layout.bottomMargin: 12
    implicitHeight: col.implicitHeight + 16
    radius: 10
    color: theme.cardBg
    border.width: 1
    border.color: theme.cardBorder

    readonly property var modes: [
        { id: "extend-right", label: "Extend Right" },
        { id: "extend-left",  label: "Extend Left" },
        { id: "mirror",       label: "Mirror Displays" },
        { id: "primary",      label: "Primary Only" },
        { id: "external",     label: "External Only" }
    ]

    ColumnLayout {
        id: col
        anchors.fill: parent
        anchors.margins: 8
        spacing: 4

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 6
            Layout.rightMargin: 4
            Layout.bottomMargin: 2

            PlasmaComponents.Label {
                Layout.fillWidth: true
                text: "Display Layout (" + panel.controller.displayOutputs.length + ")"
                font.pixelSize: 11
                font.weight: Font.DemiBold
                color: panel.theme.textMuted
            }

            PlasmaComponents.Label {
                text: "Settings"
                font.pixelSize: 11
                font.weight: Font.Medium
                color: panel.theme.accentCyan

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: panel.controller.openDisplaySettings()
                }
            }
        }

        Repeater {
            model: panel.modes

            Rectangle {
                required property var modelData
                readonly property bool isCurrent: panel.controller.activeDisplayMode === modelData.id
                readonly property bool available: panel.controller.displayOutputs.length >= 2

                Layout.fillWidth: true
                Layout.preferredHeight: 30
                radius: 7
                opacity: available ? 1.0 : 0.45
                color: isCurrent
                    ? panel.theme.tileTintedBg
                    : ((available && mArea.containsMouse) ? panel.theme.tileHoverBg : "transparent")
                border.width: isCurrent ? 1 : 0
                border.color: panel.theme.accentCyan

                PlasmaComponents.Label {
                    anchors.left: parent.left
                    anchors.leftMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.label
                    font.pixelSize: 11
                    font.weight: isCurrent ? Font.DemiBold : Font.Normal
                    color: isCurrent ? panel.theme.accentCyan : panel.theme.textPrimary
                }

                MouseArea {
                    id: mArea
                    anchors.fill: parent
                    enabled: parent.available
                    hoverEnabled: true
                    cursorShape: parent.available ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: panel.controller.applyDisplayMode(modelData.id)
                }
            }
        }
    }
}
