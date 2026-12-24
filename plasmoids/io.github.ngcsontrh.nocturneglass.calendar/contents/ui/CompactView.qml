import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents

// Compact stacked clock for vertical or horizontal taskbar (matches Windows 11 style)
Item {
    id: compact

    required property var controller
    required property var theme
    required property bool isVertical
    required property bool expanded

    signal toggleExpanded()

    Layout.fillWidth: isVertical
    Layout.preferredHeight: isVertical ? clockCol.implicitHeight + 12 : -1
    Layout.preferredWidth: isVertical ? -1 : clockCol.implicitWidth + 16
    Layout.minimumWidth: isVertical ? 36 : clockCol.implicitWidth + 12
    Layout.minimumHeight: isVertical ? clockCol.implicitHeight + 10 : 32

    Rectangle {
        anchors.fill: parent
        anchors.margins: 2
        radius: 7
        color: (compactMouse.containsMouse || compact.expanded)
            ? Qt.rgba(0.0, 0.898, 1.0, compact.expanded ? 0.16 : 0.10)
            : "transparent"
        border.width: compact.expanded ? 1 : 0
        border.color: Qt.rgba(0.0, 0.898, 1.0, 0.32)
    }

    ColumnLayout {
        id: clockCol
        anchors.centerIn: parent
        spacing: 1

        PlasmaComponents.Label {
            Layout.alignment: Qt.AlignHCenter
            text: Qt.formatTime(compact.controller.nowDate, "h:mm")
            font.pixelSize: 12
            font.weight: Font.Medium
            color: compact.controller.timerRunning ? compact.theme.accentCyan : compact.theme.textPrimary
        }

        PlasmaComponents.Label {
            Layout.alignment: Qt.AlignHCenter
            text: compact.controller.timerRunning
                ? compact.controller.formattedCountdown
                : Qt.formatDate(compact.controller.nowDate, "M/d")
            font.pixelSize: 11
            color: compact.controller.timerRunning ? compact.theme.accentCyan : compact.theme.textMuted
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
