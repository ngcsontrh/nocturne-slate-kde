import QtQuick
import QtQuick.Layouts

/**
 * Always-expanded desktop widget view for Nocturne Slate Notifications.
 * Sized to match Nocturne Slate Calendar & Weather DesktopView (340×500).
 */
Item {
    id: desktop

    required property var controller
    required property var theme

    implicitWidth: 340
    implicitHeight: 500
    Layout.preferredWidth: 340
    Layout.preferredHeight: 500
    Layout.minimumWidth: 320
    Layout.minimumHeight: 460

    NotificationListView {
        anchors.fill: parent
        visible: desktop.controller.selectedItem === null
        controller: desktop.controller
        theme: desktop.theme
    }

    NotificationDetailView {
        anchors.fill: parent
        visible: desktop.controller.selectedItem !== null
        controller: desktop.controller
        theme: desktop.theme
    }
}
