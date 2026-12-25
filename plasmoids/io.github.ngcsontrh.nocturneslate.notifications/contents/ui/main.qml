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

    NotificationsController { id: notificationsController }

    readonly property bool isDesktop: Plasmoid.formFactor === PlasmaCore.Types.Planar

    preferredRepresentation: isDesktop ? fullRepresentation : compactRepresentation

    compactRepresentation: CompactView {
        controller: notificationsController
        theme: uiTheme
        isVertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
        expanded: root.expanded
        onToggleExpanded: root.expanded = !root.expanded
    }

    // Desktop uses always-expanded card view (340×500); panel uses frosted slate flyout
    fullRepresentation: Item {
        Layout.preferredWidth: 340
        Layout.preferredHeight: root.isDesktop ? 500 : 460
        Layout.minimumWidth: 320
        Layout.minimumHeight: root.isDesktop ? 460 : 380

        DesktopView {
            anchors.fill: parent
            controller: notificationsController
            theme: uiTheme
        }
    }
}
