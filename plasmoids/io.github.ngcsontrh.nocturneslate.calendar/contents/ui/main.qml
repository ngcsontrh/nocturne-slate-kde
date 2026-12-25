import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    Theme {
        id: uiTheme
        isLight: (0.2126 * Kirigami.Theme.backgroundColor.r
                + 0.7152 * Kirigami.Theme.backgroundColor.g
                + 0.0722 * Kirigami.Theme.backgroundColor.b) > 0.5
    }
    CalendarController { id: calendarController }

    readonly property bool isDesktop: Plasmoid.formFactor === PlasmaCore.Types.Planar

    preferredRepresentation: isDesktop ? fullRepresentation : compactRepresentation

    compactRepresentation: CompactView {
        controller: calendarController
        theme: uiTheme
        isVertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
        expanded: root.expanded
        onToggleExpanded: root.expanded = !root.expanded
    }

    // Desktop uses always-expanded card view (340×500); panel uses collapsible frosted slate flyout
    fullRepresentation: Item {
        Layout.preferredWidth: root.isDesktop ? 340 : 312
        Layout.preferredHeight: root.isDesktop
            ? 500
            : (calendarController.calendarExpanded ? 364 : 50)
        Layout.minimumWidth: root.isDesktop ? 320 : 296
        Layout.minimumHeight: root.isDesktop
            ? 460
            : (calendarController.calendarExpanded ? 344 : 50)

        Loader {
            anchors.fill: parent
            active: root.isDesktop
            visible: active
            sourceComponent: DesktopView {
                controller: calendarController
                theme: uiTheme
            }
        }

        Loader {
            anchors.fill: parent
            active: !root.isDesktop
            visible: active
            sourceComponent: ColumnLayout {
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
                    Layout.bottomMargin: 14
                    controller: calendarController
                    theme: uiTheme
                }
            }
        }
    }
}
