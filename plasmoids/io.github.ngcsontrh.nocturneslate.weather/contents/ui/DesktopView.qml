import QtQuick
import QtQuick.Layouts

/**
 * Always-expanded desktop widget view for Nocturne Slate Weather.
 * Matches Nocturne Slate Calendar DesktopView dimensions (340×500) and card rhythm:
 * - Search bar with city autocomplete
 * - Hero current weather card
 * - Secondary metrics row (Humidity / Wind / Pressure)
 * - 6-hour forecast strip
 * - 5-day forecast card with cyan temperature range bars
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

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 10

        SearchBar {
            id: desktopSearchBar
            Layout.fillWidth: true
            controller: desktop.controller
            theme: desktop.theme
        }

        LocationPromptCard {
            visible: !desktop.controller.hasLocation
            Layout.fillWidth: true
            Layout.fillHeight: true
            theme: desktop.theme
        }

        CurrentWeatherCard {
            visible: desktop.controller.hasLocation
            Layout.fillWidth: true
            Layout.preferredHeight: 124
            controller: desktop.controller
            theme: desktop.theme
        }

        MetricsRow {
            visible: desktop.controller.hasLocation
            Layout.fillWidth: true
            controller: desktop.controller
            theme: desktop.theme
        }

        HourlyForecastCard {
            visible: desktop.controller.hasLocation
            Layout.fillWidth: true
            Layout.preferredHeight: 84
            controller: desktop.controller
            theme: desktop.theme
        }

        DailyForecastCard {
            visible: desktop.controller.hasLocation
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredHeight: 144
            controller: desktop.controller
            theme: desktop.theme
        }
    }

    SearchDropdown {
        x: 14
        y: 52
        width: parent.width - 28
        controller: desktop.controller
        theme: desktop.theme
    }
}
