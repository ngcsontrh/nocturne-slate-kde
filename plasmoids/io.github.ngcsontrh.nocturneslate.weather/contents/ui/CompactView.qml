import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents

// Compact taskbar representation (fits vertical or horizontal panel)
Item {
    id: compact

    required property var controller
    required property var theme
    required property bool isVertical
    required property bool expanded

    signal toggleExpanded()

    Layout.fillWidth: isVertical
    Layout.preferredHeight: isVertical ? compactCol.implicitHeight + 12 : -1
    Layout.preferredWidth: isVertical ? -1 : compactRow.implicitWidth + 16
    Layout.minimumWidth: isVertical ? 38 : compactRow.implicitWidth + 12
    Layout.minimumHeight: isVertical ? compactCol.implicitHeight + 10 : 30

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

    ColumnLayout {
        id: compactCol
        visible: compact.isVertical
        anchors.centerIn: parent
        spacing: 0

        PlasmaComponents.Label {
            Layout.alignment: Qt.AlignHCenter
            text: compact.controller.currentMeta.icon
            font.pixelSize: 14
        }
        PlasmaComponents.Label {
            Layout.alignment: Qt.AlignHCenter
            text: compact.controller.formatTemp(compact.controller.currentTemp)
            font.pixelSize: 10
            font.weight: Font.Medium
            color: compact.theme.textPrimary
        }
    }

    RowLayout {
        id: compactRow
        visible: !compact.isVertical
        anchors.centerIn: parent
        spacing: 5

        PlasmaComponents.Label {
            text: compact.controller.currentMeta.icon
            font.pixelSize: 14
        }
        PlasmaComponents.Label {
            text: compact.controller.formatTemp(compact.controller.currentTemp)
            font.pixelSize: 12
            font.weight: Font.Medium
            color: compact.theme.textPrimary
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
