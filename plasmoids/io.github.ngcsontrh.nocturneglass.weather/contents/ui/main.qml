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

    preferredRepresentation: compactRepresentation

    compactRepresentation: CompactView {
        controller: weatherController
        theme: uiTheme
        isVertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
        expanded: root.expanded
        onToggleExpanded: root.expanded = !root.expanded
    }

    // Full frosted glass flyout popup with autocomplete search
    fullRepresentation: Item {
        Layout.preferredWidth: 340
        Layout.preferredHeight: 492
        Layout.minimumWidth: 316
        Layout.minimumHeight: 440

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
