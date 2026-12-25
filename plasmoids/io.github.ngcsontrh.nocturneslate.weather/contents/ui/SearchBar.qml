import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.components as PlasmaComponents

// Search bar row: city autocomplete input + unit toggle + manual refresh
RowLayout {
    id: searchBar

    required property var controller
    required property var theme

    spacing: 6

    /** Moves keyboard focus into the city search text field. */
    function focusInput() {
        searchInput.forceActiveFocus()
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 34
        radius: 8
        color: searchBar.theme.inputBg
        border.width: 1
        border.color: searchInput.activeFocus ? searchBar.theme.accentCyan : searchBar.theme.hairline

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 8
            spacing: 6

            Canvas {
                width: 14
                height: 14
                Layout.alignment: Qt.AlignVCenter
                property bool lightMode: searchBar.theme.isLight
                onLightModeChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = searchBar.theme.textMuted.toString()
                    ctx.lineWidth = 1.5
                    ctx.lineCap = "round"
                    ctx.beginPath()
                    ctx.arc(6, 6, 4.2, 0, Math.PI * 2)
                    ctx.stroke()
                    ctx.beginPath()
                    ctx.moveTo(9.1, 9.1)
                    ctx.lineTo(12.2, 12.2)
                    ctx.stroke()
                }
            }

            QQC2.TextField {
                id: searchInput
                Layout.fillWidth: true
                background: Item {}
                color: searchBar.theme.textPrimary
                text: searchBar.controller.searchQuery
                placeholderText: searchBar.controller.hasLocation
                    ? "Search city worldwide..."
                    : "Enter city name..."
                placeholderTextColor: searchBar.theme.placeholderText
                font.pixelSize: 12
                selectByMouse: true
                onTextEdited: searchBar.controller.updateSearchQuery(text)
                Keys.onEscapePressed: {
                    searchBar.controller.closeDropdown()
                    searchInput.focus = false
                }
                Keys.onReturnPressed: searchBar.controller.selectFirstSuggestion()
            }

            Item {
                visible: searchBar.controller.searchQuery.length > 0
                width: 16
                height: 16
                Layout.alignment: Qt.AlignVCenter

                Canvas {
                    anchors.centerIn: parent
                    width: 10
                    height: 10
                    property bool lightMode: searchBar.theme.isLight
                    onLightModeChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d")
                        ctx.clearRect(0, 0, width, height)
                        ctx.strokeStyle = searchBar.theme.textMuted.toString()
                        ctx.lineWidth = 1.5
                        ctx.lineCap = "round"
                        ctx.beginPath()
                        ctx.moveTo(2, 2)
                        ctx.lineTo(8, 8)
                        ctx.moveTo(8, 2)
                        ctx.lineTo(2, 8)
                        ctx.stroke()
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: searchBar.controller.clearSearch()
                }
            }
        }
    }

    // Unit toggle °C / °F
    Rectangle {
        width: 34
        height: 34
        radius: 8
        color: unitMouse.containsMouse ? searchBar.theme.accentHoverBg : searchBar.theme.cardBg
        border.width: 1
        border.color: searchBar.theme.hairline

        PlasmaComponents.Label {
            anchors.centerIn: parent
            text: searchBar.controller.useFahrenheit ? "°F" : "°C"
            font.pixelSize: 11
            font.weight: Font.DemiBold
            color: searchBar.theme.textPrimary
        }
        MouseArea {
            id: unitMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: searchBar.controller.toggleUnit()
        }
    }

    // Manual refresh
    Rectangle {
        width: 34
        height: 34
        radius: 8
        opacity: searchBar.controller.hasLocation ? 1.0 : 0.45
        color: (searchBar.controller.hasLocation && refMouse.containsMouse)
            ? searchBar.theme.accentHoverBg
            : searchBar.theme.cardBg
        border.width: 1
        border.color: searchBar.theme.hairline

        Canvas {
            anchors.centerIn: parent
            width: 14
            height: 14
            visible: !searchBar.controller.loading
            property bool lightMode: searchBar.theme.isLight
            onLightModeChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = searchBar.theme.iconPrimary.toString()
                ctx.lineWidth = 1.5
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.arc(7, 7, 4.6, -Math.PI * 0.2, Math.PI * 1.35)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(9.8, 2.2)
                ctx.lineTo(11.1, 4.8)
                ctx.lineTo(8.3, 4.9)
                ctx.stroke()
            }
        }
        PlasmaComponents.Label {
            anchors.centerIn: parent
            visible: searchBar.controller.loading
            text: "…"
            font.pixelSize: 14
            color: searchBar.theme.accentCyan
        }
        MouseArea {
            id: refMouse
            anchors.fill: parent
            enabled: searchBar.controller.hasLocation
            hoverEnabled: true
            cursorShape: searchBar.controller.hasLocation ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: searchBar.controller.fetchWeather()
        }
    }
}
