import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents

/**
 * Reusable quick-setting toggle tile matching the Nocturne Slate Control Center design.
 * Supports:
 * - Solid cyan active state (`active: true, outlinedStyle: false`)
 * - Outlined tinted cyan active state (`active: true, outlinedStyle: true`, e.g. Dark mode)
 * - Optional split right-hand chevron button (`hasChevron: true`)
 */
ColumnLayout {
    id: tile

    required property var theme
    required property string label
    property bool active: false
    property bool outlinedStyle: false
    property bool hasChevron: false
    property bool chevronExpanded: false
    property bool busy: false
    default property alias iconContent: iconSlot.data

    signal toggled()
    signal chevronClicked()

    Layout.fillWidth: true
    spacing: 6

    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 46
        radius: 10
        clip: true
        opacity: tile.busy ? 0.65 : 1.0
        color: {
            if (tile.active && !tile.outlinedStyle) {
                return mainMouse.containsMouse ? Qt.lighter(tile.theme.accentCyan, 1.08) : tile.theme.accentCyan
            }
            if (tile.active && tile.outlinedStyle) {
                return mainMouse.containsMouse ? tile.theme.tileTintedHoverBg : tile.theme.tileTintedBg
            }
            return mainMouse.containsMouse ? tile.theme.tileHoverBg : tile.theme.tileBg
        }
        border.width: (tile.active && tile.outlinedStyle) ? 1.5 : 1
        border.color: {
            if (tile.active) {
                return tile.theme.accentCyan
            }
            return tile.theme.tileBorder
        }

        RowLayout {
            anchors.fill: parent
            spacing: 0

            // Primary toggle area
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                Item {
                    id: iconSlot
                    anchors.centerIn: parent
                    width: 22
                    height: 22
                }

                MouseArea {
                    id: mainMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: tile.toggled()
                }
            }

            // Optional divider + chevron area
            Rectangle {
                visible: tile.hasChevron
                Layout.preferredWidth: 1
                Layout.fillHeight: true
                Layout.topMargin: 8
                Layout.bottomMargin: 8
                color: (tile.active && !tile.outlinedStyle)
                    ? Qt.rgba(0.02, 0.07, 0.12, 0.22)
                    : tile.theme.hairline
            }

            Item {
                visible: tile.hasChevron
                Layout.preferredWidth: 32
                Layout.fillHeight: true

                Rectangle {
                    anchors.fill: parent
                    color: chevronMouse.containsMouse
                        ? ((tile.active && !tile.outlinedStyle) ? Qt.rgba(0, 0, 0, 0.10) : tile.theme.tileHoverBg)
                        : "transparent"
                }

                Canvas {
                    anchors.centerIn: parent
                    width: 12
                    height: 12
                    property bool activeState: tile.active && !tile.outlinedStyle
                    property bool expandedState: tile.chevronExpanded
                    property bool lightMode: tile.theme.isLight
                    onActiveStateChanged: requestPaint()
                    onExpandedStateChanged: requestPaint()
                    onLightModeChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d")
                        ctx.clearRect(0, 0, width, height)
                        ctx.strokeStyle = activeState
                            ? tile.theme.activeText.toString()
                            : tile.theme.textPrimary.toString()
                        ctx.lineWidth = 1.6
                        ctx.lineCap = "round"
                        ctx.lineJoin = "round"
                        ctx.beginPath()
                        if (expandedState) {
                            ctx.moveTo(2.5, 4.5)
                            ctx.lineTo(6, 8)
                            ctx.lineTo(9.5, 4.5)
                        } else {
                            ctx.moveTo(4.5, 2.5)
                            ctx.lineTo(8, 6)
                            ctx.lineTo(4.5, 9.5)
                        }
                        ctx.stroke()
                    }
                }

                MouseArea {
                    id: chevronMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: tile.chevronClicked()
                }
            }
        }
    }

    PlasmaComponents.Label {
        Layout.fillWidth: true
        horizontalAlignment: Text.AlignHCenter
        text: tile.label
        font.pixelSize: 11
        font.weight: Font.Medium
        color: tile.theme.textPrimary
        elide: Text.ElideRight
    }
}
