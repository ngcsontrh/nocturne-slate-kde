import QtQuick
import QtQuick.Layouts

/**
 * Compact taskbar-only representation (quick settings sliders glyph).
 */
Item {
    id: compact

    required property var theme
    required property bool isVertical
    required property bool expanded

    signal toggleExpanded()

    Layout.fillWidth: isVertical
    Layout.preferredHeight: isVertical ? 36 : -1
    Layout.preferredWidth: isVertical ? -1 : 36
    Layout.minimumWidth: 32
    Layout.minimumHeight: 30

    Rectangle {
        anchors.fill: parent
        anchors.margins: 2
        radius: 7
        color: compact.expanded
            ? compact.theme.compactActiveBg
            : (compactMouse.containsMouse ? compact.theme.compactHoverBg : "transparent")
        border.width: compact.expanded ? 1 : 0
        border.color: compact.theme.compactBorder
    }

    Canvas {
        anchors.centerIn: parent
        width: 18
        height: 18
        property bool lightMode: compact.theme.isLight
        onLightModeChanged: requestPaint()
        onPaint: {
            const ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            ctx.strokeStyle = compact.theme.iconPrimary.toString()
            ctx.fillStyle = compact.theme.iconPrimary.toString()
            ctx.lineWidth = 1.4
            ctx.lineCap = "round"
            // Top slider
            ctx.beginPath()
            ctx.moveTo(2.5, 5.5)
            ctx.lineTo(15.5, 5.5)
            ctx.stroke()
            ctx.beginPath()
            ctx.arc(6.5, 5.5, 2.0, 0, Math.PI * 2)
            ctx.fill()
            // Bottom slider
            ctx.beginPath()
            ctx.moveTo(2.5, 12.5)
            ctx.lineTo(15.5, 12.5)
            ctx.stroke()
            ctx.beginPath()
            ctx.arc(11.5, 12.5, 2.0, 0, Math.PI * 2)
            ctx.fill()
        }
    }

    MouseArea {
        id: compactMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: compact.toggleExpanded()
    }
}
