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

    WeatherController {
        id: weatherController

        cityName: Plasmoid.configuration.cityName || "Hanoi"
        cityRegion: Plasmoid.configuration.cityRegion || "Vietnam"
        latitude: Plasmoid.configuration.latitude
        longitude: Plasmoid.configuration.longitude
        useFahrenheit: Plasmoid.configuration.useFahrenheit

        onLocationSelected: function(name, region, latitude, longitude) {
            Plasmoid.configuration.cityName = name
            Plasmoid.configuration.cityRegion = region
            Plasmoid.configuration.latitude = latitude
            Plasmoid.configuration.longitude = longitude
        }

        onUnitToggled: function(useFahrenheit) {
            Plasmoid.configuration.useFahrenheit = useFahrenheit
        }
    }

    readonly property bool isDesktop: Plasmoid.formFactor === PlasmaCore.Types.Planar

    preferredRepresentation: isDesktop ? fullRepresentation : compactRepresentation

    compactRepresentation: CompactView {
        controller: weatherController
        theme: uiTheme
        isVertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
        expanded: root.expanded
        onToggleExpanded: root.expanded = !root.expanded
    }

    // Desktop uses always-expanded card view (340×500); panel uses flyout popup (340×492)
    fullRepresentation: Item {
        Layout.preferredWidth: 340
        Layout.preferredHeight: root.isDesktop ? 500 : 492
        Layout.minimumWidth: root.isDesktop ? 320 : 316
        Layout.minimumHeight: root.isDesktop ? 460 : 440

        Loader {
            anchors.fill: parent
            active: root.isDesktop
            visible: active
            sourceComponent: DesktopView {
                controller: weatherController
                theme: uiTheme
            }
        }

        Loader {
            anchors.fill: parent
            active: !root.isDesktop
            visible: active
            sourceComponent: Item {
                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 10

                    SearchBar {
                        Layout.fillWidth: true
                        controller: weatherController
                        theme: uiTheme
                    }

                    CurrentWeatherCard {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 132
                        controller: weatherController
                        theme: uiTheme
                    }

                    MetricsRow {
                        Layout.fillWidth: true
                        controller: weatherController
                        theme: uiTheme
                    }

                    HourlyForecastCard {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 82
                        controller: weatherController
                        theme: uiTheme
                    }

                    DailyForecastCard {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        controller: weatherController
                        theme: uiTheme
                    }
                }

                SearchDropdown {
                    x: 14
                    y: 52
                    width: parent.width - 28
                    controller: weatherController
                    theme: uiTheme
                }
            }
        }
    }
}
