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

    ControlController {
        id: controlController
        isLightTheme: uiTheme.isLight
    }

    // Taskbar-only widget: always show compact icon in panel and open popup on click
    preferredRepresentation: compactRepresentation

    compactRepresentation: CompactView {
        theme: uiTheme
        isVertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
        expanded: root.expanded
        onToggleExpanded: root.expanded = !root.expanded
    }

    fullRepresentation: Item {
        id: popup
        Layout.preferredWidth: 340
        Layout.preferredHeight: Math.max(300, mainCol.implicitHeight)
        Layout.minimumWidth: 320
        Layout.minimumHeight: 280

        ColumnLayout {
            id: mainCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            spacing: 0

            // Top quick-toggle 3x2 grid shell
            GridLayout {
                id: tilesGrid
                Layout.fillWidth: true
                Layout.margins: 16
                columns: 3
                rowSpacing: 14
                columnSpacing: 12
                uniformCellWidths: true

                ControlTile { theme: uiTheme; label: "Wi-Fi"; hasChevron: true }
                ControlTile { theme: uiTheme; label: "Bluetooth"; hasChevron: true }
                ControlTile { theme: uiTheme; label: "Display"; hasChevron: true }
                ControlTile { theme: uiTheme; label: "Do Not Disturb" }
                ControlTile { theme: uiTheme; label: "Dark mode"; outlinedStyle: true; active: !uiTheme.isLight }
                ControlTile { theme: uiTheme; label: "Energy saver" }
            }

            // Divider
            Rectangle {
                Layout.fillWidth: true
                Layout.leftMargin: 16
                Layout.rightMargin: 16
                Layout.preferredHeight: 1
                color: uiTheme.hairline
            }

            // Sliders section shell (brightness + volume)
            ColumnLayout {
                id: slidersCol
                Layout.fillWidth: true
                Layout.margins: 16
                spacing: 14

                ControlSlider {
                    theme: uiTheme
                    value: 0
                    interactive: false
                }

                ControlSlider {
                    theme: uiTheme
                    value: 0
                    interactive: false
                }
            }

            // Footer bar shell (battery + settings)
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 46
                color: uiTheme.footerBg

                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    height: 1
                    color: uiTheme.hairline
                }
            }
        }
    }
}
