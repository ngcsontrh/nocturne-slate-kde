import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents

// Compact taskbar representation with bell icon and cyan count badge
Item {
    id: compact

    required property var controller
    required property var theme
    required property bool isVertical
    required property bool expanded

    signal toggleExpanded()

    Layout.fillWidth: isVertical
    Layout.preferredHeight: isVertical ? 38 : -1
    Layout.preferredWidth: isVertical ? -1 : 38
    Layout.minimumWidth: 34
    Layout.minimumHeight: 32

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

    Item {
        width: 20
        height: 20
        anchors.centerIn: parent

        Kirigami.Icon {
            anchors.centerIn: parent
            width: 18
            height: 18
            source: compact.controller.badgeCount > 0 ? "notification-active" : "notifications"
            color: compact.theme.iconPrimary
        }

        Rectangle {
            visible: compact.controller.badgeCount > 0
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.rightMargin: -4
            anchors.topMargin: -4
            height: 14
            width: Math.max(14, badgeLabel.implicitWidth + 6)
            radius: 7
            color: compact.theme.accentCyan

            PlasmaComponents.Label {
                id: badgeLabel
                anchors.centerIn: parent
                text: compact.controller.badgeCount > 99 ? "99+" : compact.controller.badgeCount
                font.pixelSize: 9
                font.weight: Font.Bold
                color: compact.theme.badgeText
            }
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
