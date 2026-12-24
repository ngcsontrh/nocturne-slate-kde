import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root

    Theme { id: uiTheme }
    CalendarController { id: calendarController }

    preferredRepresentation: compactRepresentation

    compactRepresentation: CompactView {
        controller: calendarController
        theme: uiTheme
        isVertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
        expanded: root.expanded
        onToggleExpanded: root.expanded = !root.expanded
    }

    // Windows 11-style frosted glass Calendar flyout
    fullRepresentation: Item {
        Layout.preferredWidth: 312
        Layout.preferredHeight: calendarController.calendarExpanded ? 416 : 112
        Layout.minimumWidth: 296
        Layout.minimumHeight: calendarController.calendarExpanded ? 396 : 108

        ColumnLayout {
            anchors.fill: parent
            spacing: 0

            CalendarHeader {
                Layout.fillWidth: true
                Layout.preferredHeight: 50
                controller: calendarController
                theme: uiTheme
            }

            CalendarGrid {
                visible: calendarController.calendarExpanded
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.leftMargin: 16
                Layout.rightMargin: 16
                Layout.topMargin: 12
                Layout.bottomMargin: 8
                controller: calendarController
                theme: uiTheme
            }

            FocusTimerBar {
                Layout.fillWidth: true
                Layout.preferredHeight: 54
                controller: calendarController
                theme: uiTheme
            }
        }
    }
}
