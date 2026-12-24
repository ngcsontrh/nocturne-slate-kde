import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents

PlasmoidItem {
    id: root

    // Persisted location & unit
    property string cityName: Plasmoid.configuration.cityName || "Hanoi"
    property string cityRegion: Plasmoid.configuration.cityRegion || "Vietnam"
    property real latitude: Plasmoid.configuration.latitude
    property real longitude: Plasmoid.configuration.longitude
    property bool useFahrenheit: Plasmoid.configuration.useFahrenheit

    // Live weather state
    property bool loading: false
    property string errorText: ""
    property real currentTemp: NaN
    property real feelsLike: NaN
    property int humidity: 0
    property real windSpeed: 0
    property real pressure: 0
    property int weatherCode: 0
    property bool isDay: true
    property string updatedAt: ""
    property var hourlyList: []
    property var dailyList: []

    // Autocomplete search & request state
    property string searchQuery: ""
    property bool searching: false
    property bool dropdownOpen: false
    property string searchStatus: ""
    property var suggestions: []
    property int searchSeq: 0
    property int weatherSeq: 0
    property var searchXhr: null
    property var weatherXhr: null
    property bool searchTimedOut: false
    property bool weatherTimedOut: false

    // Palette matching Nocturne Glass (smoked slate frosted glass + cyan accent)
    readonly property color accentCyan: "#00e5ff"
    readonly property color accentSky: "#38bdf8"
    readonly property color textPrimary: "#eef2f6"
    readonly property color textMuted: "#9ca7b4"
    readonly property color hairline: Qt.rgba(1, 1, 1, 0.11)
    readonly property color cardBg: Qt.rgba(1, 1, 1, 0.055)
    readonly property color dropBg: "#1a2029"

    preferredRepresentation: compactRepresentation

    Component.onCompleted: fetchWeather()

    // Auto-refresh every 30 minutes
    Timer {
        interval: 1800000
        running: true
        repeat: true
        onTriggered: root.fetchWeather()
    }

    // Debounced geocoding lookup (Open-Meteo international API, no key required)
    Timer {
        id: searchDebounce
        interval: 300
        repeat: false
        onTriggered: root.searchCities(root.searchQuery)
    }

    // 10s timeouts (QML XMLHttpRequest has no reliable native timeout property)
    Timer {
        id: searchTimeoutTimer
        interval: 10000
        repeat: false
        onTriggered: {
            root.searchTimedOut = true
            if (root.searchXhr) {
                root.searchXhr.abort()
            }
        }
    }

    Timer {
        id: weatherTimeoutTimer
        interval: 10000
        repeat: false
        onTriggered: {
            root.weatherTimedOut = true
            if (root.weatherXhr) {
                root.weatherXhr.abort()
            }
        }
    }

    function fmtTemp(tempC) {
        if (isNaN(tempC)) return "--°"
        const val = root.useFahrenheit ? (tempC * 9 / 5 + 32) : tempC
        return Math.round(val) + "°"
    }

    function fmtWind(kmh) {
        if (isNaN(kmh)) return "--"
        if (root.useFahrenheit) return Math.round(kmh * 0.621371) + " mph"
        return Math.round(kmh) + " km/h"
    }

    function weatherMeta(code, dayFlag) {
        const d = (dayFlag !== false)
        if (code === 0) return { icon: d ? "☀" : "☾", label: d ? "Clear sky" : "Clear night" }
        if (code === 1) return { icon: d ? "🌤" : "☾", label: "Mostly clear" }
        if (code === 2) return { icon: "⛅", label: "Partly cloudy" }
        if (code === 3) return { icon: "☁", label: "Overcast" }
        if (code === 45 || code === 48) return { icon: "🌫", label: "Fog" }
        if (code >= 51 && code <= 57) return { icon: "🌦", label: "Drizzle" }
        if (code >= 61 && code <= 65) return { icon: "🌧", label: "Rain" }
        if (code === 66 || code === 67) return { icon: "🌧", label: "Freezing rain" }
        if (code >= 71 && code <= 77) return { icon: "❄", label: "Snow" }
        if (code >= 80 && code <= 82) return { icon: "🌦", label: "Rain showers" }
        if (code === 85 || code === 86) return { icon: "🌨", label: "Snow showers" }
        if (code >= 95) return { icon: "⛈", label: "Thunderstorm" }
        return { icon: "☁", label: "Cloudy" }
    }

    function dayLabel(isoDate, idx) {
        if (idx === 0) return "Today"
        const parts = isoDate.split("-")
        const dt = new Date(parseInt(parts[0], 10), parseInt(parts[1], 10) - 1, parseInt(parts[2], 10))
        return Qt.formatDate(dt, "ddd")
    }

    function selectLocation(item) {
        const regionParts = []
        if (item.admin1 && item.admin1 !== item.name) regionParts.push(item.admin1)
        if (item.country) regionParts.push(item.country)

        root.cityName = item.name
        root.cityRegion = regionParts.join(", ")
        root.latitude = item.latitude
        root.longitude = item.longitude

        Plasmoid.configuration.cityName = root.cityName
        Plasmoid.configuration.cityRegion = root.cityRegion
        Plasmoid.configuration.latitude = root.latitude
        Plasmoid.configuration.longitude = root.longitude

        root.searchSeq += 1
        searchDebounce.stop()
        searchTimeoutTimer.stop()
        if (root.searchXhr) {
            root.searchXhr.abort()
            root.searchXhr = null
        }
        root.searching = false
        root.searchQuery = ""
        root.suggestions = []
        root.dropdownOpen = false
        root.searchStatus = ""
        root.fetchWeather()
    }

    function searchCities(rawQuery) {
        const q = (rawQuery || "").trim()
        const seq = ++root.searchSeq
        searchTimeoutTimer.stop()
        if (root.searchXhr) {
            root.searchXhr.abort()
            root.searchXhr = null
        }

        if (q.length < 2) {
            root.suggestions = []
            root.searching = false
            root.searchStatus = q.length === 0 ? "" : "Type at least 2 characters..."
            root.dropdownOpen = q.length > 0
            return
        }

        root.searchTimedOut = false
        root.searching = true
        root.dropdownOpen = true
        root.searchStatus = "Searching..."

        const url = "https://geocoding-api.open-meteo.com/v1/search?name="
            + encodeURIComponent(q) + "&count=6&language=en&format=json"

        const xhr = new XMLHttpRequest()
        root.searchXhr = xhr
        xhr.open("GET", url)
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE || seq !== root.searchSeq) return
            searchTimeoutTimer.stop()
            root.searchXhr = null
            root.searching = false
            if (xhr.status === 200) {
                try {
                    const data = JSON.parse(xhr.responseText)
                    const list = data.results || []
                    root.suggestions = list
                    root.searchStatus = list.length === 0 ? "No matching cities found" : ""
                } catch (e) {
                    root.suggestions = []
                    root.searchStatus = "Failed to parse results"
                }
            } else if (root.searchTimedOut) {
                root.suggestions = []
                root.searchStatus = "Search timed out"
            } else if (xhr.status === 0) {
                root.suggestions = []
                root.searchStatus = "No internet connection"
            } else {
                root.suggestions = []
                root.searchStatus = "Network error (" + xhr.status + ")"
            }
        }
        searchTimeoutTimer.restart()
        xhr.send()
    }

    function fetchWeather() {
        const seq = ++root.weatherSeq
        weatherTimeoutTimer.stop()
        if (root.weatherXhr) {
            root.weatherXhr.abort()
            root.weatherXhr = null
        }

        root.weatherTimedOut = false
        root.loading = true
        root.errorText = ""

        const url = "https://api.open-meteo.com/v1/forecast"
            + "?latitude=" + root.latitude
            + "&longitude=" + root.longitude
            + "&current=temperature_2m,relative_humidity_2m,apparent_temperature,is_day,weather_code,wind_speed_10m,pressure_msl"
            + "&hourly=temperature_2m,weather_code,precipitation_probability"
            + "&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max"
            + "&timezone=auto&forecast_days=6"

        const xhr = new XMLHttpRequest()
        root.weatherXhr = xhr
        xhr.open("GET", url)
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE || seq !== root.weatherSeq) return
            weatherTimeoutTimer.stop()
            root.weatherXhr = null
            root.loading = false
            if (xhr.status === 200) {
                try {
                    const data = JSON.parse(xhr.responseText)
                    const c = data.current || {}
                    root.currentTemp = Number(c.temperature_2m)
                    root.feelsLike = Number(c.apparent_temperature)
                    root.humidity = Math.round(Number(c.relative_humidity_2m || 0))
                    root.windSpeed = Number(c.wind_speed_10m || 0)
                    root.pressure = Math.round(Number(c.pressure_msl || 0))
                    root.weatherCode = parseInt(c.weather_code || 0, 10)
                    root.isDay = (c.is_day === 1)
                    root.updatedAt = Qt.formatTime(new Date(), "hh:mm")

                    // Next 6 hours from current API timestamp
                    const h = data.hourly || {}
                    const hTimes = h.time || []
                    const hTemps = h.temperature_2m || []
                    const hCodes = h.weather_code || []
                    const hRain = h.precipitation_probability || []
                    const nowPrefix = (c.time || "").slice(0, 13)
                    let startIdx = 0
                    for (let i = 0; i < hTimes.length; i++) {
                        if (hTimes[i].slice(0, 13) >= nowPrefix) { startIdx = i; break }
                    }
                    const nextHours = []
                    for (let i = startIdx; i < Math.min(startIdx + 6, hTimes.length); i++) {
                        nextHours.push({
                            time: hTimes[i].slice(11, 16),
                            temp: Number(hTemps[i]),
                            code: parseInt(hCodes[i] || 0, 10),
                            rain: Math.round(Number(hRain[i] || 0))
                        })
                    }
                    root.hourlyList = nextHours

                    // 5-day forecast with shared temperature range for clean bars
                    const d = data.daily || {}
                    const dTimes = d.time || []
                    const dMax = d.temperature_2m_max || []
                    const dMin = d.temperature_2m_min || []
                    const dCodes = d.weather_code || []
                    const dRain = d.precipitation_probability_max || []
                    const count = Math.min(5, dTimes.length)
                    let minAll = Infinity
                    let maxAll = -Infinity
                    for (let i = 0; i < count; i++) {
                        if (Number(dMin[i]) < minAll) minAll = Number(dMin[i])
                        if (Number(dMax[i]) > maxAll) maxAll = Number(dMax[i])
                    }
                    const span = Math.max(1, maxAll - minAll)
                    const days = []
                    for (let i = 0; i < count; i++) {
                        const lo = Number(dMin[i])
                        const hi = Number(dMax[i])
                        days.push({
                            label: root.dayLabel(dTimes[i], i),
                            min: lo,
                            max: hi,
                            code: parseInt(dCodes[i] || 0, 10),
                            rain: Math.round(Number(dRain[i] || 0)),
                            barStart: (lo - minAll) / span,
                            barWidth: Math.max(0.14, (hi - lo) / span)
                        })
                    }
                    root.dailyList = days
                } catch (e) {
                    root.errorText = "Unable to parse weather data"
                }
            } else if (root.weatherTimedOut) {
                root.errorText = "Request timed out"
            } else if (xhr.status === 0) {
                root.errorText = "No internet connection"
            } else {
                root.errorText = "Weather unavailable (HTTP " + xhr.status + ")"
            }
        }
        weatherTimeoutTimer.restart()
        xhr.send()
    }

    // Compact taskbar representation (fits vertical or horizontal panel)
    compactRepresentation: Item {
        id: compact
        readonly property bool isVertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical

        Layout.fillWidth: isVertical
        Layout.preferredHeight: isVertical ? compactCol.implicitHeight + 12 : -1
        Layout.preferredWidth: isVertical ? -1 : compactRow.implicitWidth + 16
        Layout.minimumWidth: isVertical ? 38 : compactRow.implicitWidth + 12
        Layout.minimumHeight: isVertical ? compactCol.implicitHeight + 10 : 30

        Rectangle {
            anchors.fill: parent
            anchors.margins: 2
            radius: 7
            color: (compactMouse.containsMouse || root.expanded)
                ? Qt.rgba(0.0, 0.898, 1.0, root.expanded ? 0.16 : 0.10)
                : "transparent"
            border.width: root.expanded ? 1 : 0
            border.color: Qt.rgba(0.0, 0.898, 1.0, 0.32)
        }

        ColumnLayout {
            id: compactCol
            visible: compact.isVertical
            anchors.centerIn: parent
            spacing: 0

            PlasmaComponents.Label {
                Layout.alignment: Qt.AlignHCenter
                text: root.weatherMeta(root.weatherCode, root.isDay).icon
                font.pixelSize: 14
            }
            PlasmaComponents.Label {
                Layout.alignment: Qt.AlignHCenter
                text: root.fmtTemp(root.currentTemp)
                font.pixelSize: 10
                font.weight: Font.Medium
                color: root.textPrimary
            }
        }

        RowLayout {
            id: compactRow
            visible: !compact.isVertical
            anchors.centerIn: parent
            spacing: 5

            PlasmaComponents.Label {
                text: root.weatherMeta(root.weatherCode, root.isDay).icon
                font.pixelSize: 14
            }
            PlasmaComponents.Label {
                text: root.fmtTemp(root.currentTemp)
                font.pixelSize: 12
                font.weight: Font.Medium
                color: root.textPrimary
            }
        }

        MouseArea {
            id: compactMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.expanded = !root.expanded
        }
    }

    // Full frosted glass flyout popup with autocomplete search
    fullRepresentation: Item {
        id: full
        Layout.preferredWidth: 340
        Layout.preferredHeight: 492
        Layout.minimumWidth: 316
        Layout.minimumHeight: 440

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 10

            // 1. Search bar row (city autocomplete input + refresh + unit toggle)
            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 34
                    radius: 8
                    color: Qt.rgba(0.05, 0.065, 0.085, 0.48)
                    border.width: 1
                    border.color: searchInput.activeFocus ? root.accentCyan : root.hairline

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 8
                        spacing: 6

                        Canvas {
                            width: 14
                            height: 14
                            Layout.alignment: Qt.AlignVCenter
                            onPaint: {
                                const ctx = getContext("2d")
                                ctx.clearRect(0, 0, width, height)
                                ctx.strokeStyle = "#9ca7b4"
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
                            color: root.textPrimary
                            text: root.searchQuery
                            placeholderText: "Search city worldwide..."
                            placeholderTextColor: Qt.rgba(0.54, 0.65, 0.76, 0.72)
                            font.pixelSize: 12
                            selectByMouse: true
                            onTextEdited: {
                                root.searchQuery = text
                                searchDebounce.restart()
                            }
                            Keys.onEscapePressed: {
                                root.dropdownOpen = false
                                searchInput.focus = false
                            }
                            Keys.onReturnPressed: {
                                if (root.suggestions.length > 0) {
                                    root.selectLocation(root.suggestions[0])
                                }
                            }
                        }

                        Item {
                            visible: root.searchQuery.length > 0
                            width: 16
                            height: 16
                            Layout.alignment: Qt.AlignVCenter

                            Canvas {
                                anchors.centerIn: parent
                                width: 10
                                height: 10
                                onPaint: {
                                    const ctx = getContext("2d")
                                    ctx.clearRect(0, 0, width, height)
                                    ctx.strokeStyle = "#9ca7b4"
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
                                onClicked: {
                                    root.searchQuery = ""
                                    root.suggestions = []
                                    root.dropdownOpen = false
                                }
                            }
                        }
                    }
                }

                // Unit toggle °C / °F
                Rectangle {
                    width: 34
                    height: 34
                    radius: 8
                    color: unitMouse.containsMouse ? Qt.rgba(0.0, 0.898, 1.0, 0.18) : root.cardBg
                    border.width: 1
                    border.color: root.hairline

                    PlasmaComponents.Label {
                        anchors.centerIn: parent
                        text: root.useFahrenheit ? "°F" : "°C"
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                        color: root.textPrimary
                    }
                    MouseArea {
                        id: unitMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.useFahrenheit = !root.useFahrenheit
                            Plasmoid.configuration.useFahrenheit = root.useFahrenheit
                        }
                    }
                }

                // Manual refresh
                Rectangle {
                    width: 34
                    height: 34
                    radius: 8
                    color: refMouse.containsMouse ? Qt.rgba(0.0, 0.898, 1.0, 0.18) : root.cardBg
                    border.width: 1
                    border.color: root.hairline

                    Canvas {
                        anchors.centerIn: parent
                        width: 14
                        height: 14
                        visible: !root.loading
                        onPaint: {
                            const ctx = getContext("2d")
                            ctx.clearRect(0, 0, width, height)
                            ctx.strokeStyle = "#eaf4ff"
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
                        visible: root.loading
                        text: "…"
                        font.pixelSize: 14
                        color: root.accentCyan
                    }
                    MouseArea {
                        id: refMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.fetchWeather()
                    }
                }
            }

            // 2. Hero current weather card
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 132
                radius: 12
                color: root.cardBg
                border.width: 1
                border.color: Qt.rgba(1, 1, 1, 0.10)

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 6

                    RowLayout {
                        Layout.fillWidth: true
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1
                            PlasmaComponents.Label {
                                text: root.cityName
                                font.pixelSize: 15
                                font.weight: Font.DemiBold
                                color: root.textPrimary
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                            PlasmaComponents.Label {
                                text: root.errorText.length > 0
                                    ? root.errorText
                                    : (root.cityRegion + (root.updatedAt ? " · " + root.updatedAt : ""))
                                font.pixelSize: 10
                                color: root.errorText.length > 0 ? "#f87171" : root.textMuted
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }
                        PlasmaComponents.Label {
                            text: root.weatherMeta(root.weatherCode, root.isDay).icon
                            font.pixelSize: 32
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        PlasmaComponents.Label {
                            text: root.fmtTemp(root.currentTemp)
                            font.pixelSize: 38
                            font.weight: Font.Light
                            color: root.textPrimary
                        }

                        ColumnLayout {
                            spacing: 2
                            PlasmaComponents.Label {
                                text: root.weatherMeta(root.weatherCode, root.isDay).label
                                font.pixelSize: 12
                                font.weight: Font.Medium
                                color: root.accentCyan
                            }
                            PlasmaComponents.Label {
                                text: "Feels like " + root.fmtTemp(root.feelsLike)
                                font.pixelSize: 11
                                color: root.textMuted
                            }
                        }
                    }
                }
            }

            // 3. Metrics row: Humidity / Wind / Pressure
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Repeater {
                    model: [
                        { label: "Humidity", value: root.humidity + "%" },
                        { label: "Wind", value: root.fmtWind(root.windSpeed) },
                        { label: "Pressure", value: root.pressure + " hPa" }
                    ]
                    Rectangle {
                        required property var modelData
                        Layout.fillWidth: true
                        Layout.preferredHeight: 46
                        radius: 9
                        color: root.cardBg
                        border.width: 1
                        border.color: root.hairline

                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 1
                            PlasmaComponents.Label {
                                Layout.alignment: Qt.AlignHCenter
                                text: modelData.label
                                font.pixelSize: 10
                                color: root.textMuted
                            }
                            PlasmaComponents.Label {
                                Layout.alignment: Qt.AlignHCenter
                                text: modelData.value
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                                color: root.textPrimary
                            }
                        }
                    }
                }
            }

            // 4. Hourly forecast strip (next 6 hours)
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 82
                radius: 10
                color: root.cardBg
                border.width: 1
                border.color: root.hairline

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 8
                    spacing: 2

                    Repeater {
                        model: root.hourlyList
                        ColumnLayout {
                            required property var modelData
                            Layout.fillWidth: true
                            spacing: 2

                            PlasmaComponents.Label {
                                Layout.alignment: Qt.AlignHCenter
                                text: modelData.time
                                font.pixelSize: 10
                                color: root.textMuted
                            }
                            PlasmaComponents.Label {
                                Layout.alignment: Qt.AlignHCenter
                                text: root.weatherMeta(modelData.code, true).icon
                                font.pixelSize: 15
                            }
                            PlasmaComponents.Label {
                                Layout.alignment: Qt.AlignHCenter
                                text: root.fmtTemp(modelData.temp)
                                font.pixelSize: 11
                                font.weight: Font.Medium
                                color: root.textPrimary
                            }
                            PlasmaComponents.Label {
                                Layout.alignment: Qt.AlignHCenter
                                text: modelData.rain > 0 ? modelData.rain + "%" : ""
                                font.pixelSize: 9
                                color: root.accentSky
                            }
                        }
                    }
                }
            }

            // 5. 5-day forecast card with cyan range bars
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 10
                color: root.cardBg
                border.width: 1
                border.color: root.hairline

                ColumnLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    anchors.topMargin: 8
                    anchors.bottomMargin: 8
                    spacing: 2

                    Repeater {
                        model: root.dailyList
                        RowLayout {
                            required property var modelData
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            spacing: 8

                            PlasmaComponents.Label {
                                Layout.preferredWidth: 42
                                text: modelData.label
                                font.pixelSize: 11
                                font.weight: modelData.label === "Today" ? Font.DemiBold : Font.Normal
                                color: root.textPrimary
                            }
                            PlasmaComponents.Label {
                                Layout.preferredWidth: 20
                                horizontalAlignment: Text.AlignHCenter
                                text: root.weatherMeta(modelData.code, true).icon
                                font.pixelSize: 13
                            }
                            PlasmaComponents.Label {
                                Layout.preferredWidth: 28
                                horizontalAlignment: Text.AlignRight
                                text: modelData.rain > 0 ? modelData.rain + "%" : ""
                                font.pixelSize: 10
                                color: root.accentSky
                            }
                            PlasmaComponents.Label {
                                Layout.preferredWidth: 28
                                horizontalAlignment: Text.AlignRight
                                text: root.fmtTemp(modelData.min)
                                font.pixelSize: 11
                                color: root.textMuted
                            }
                            Item {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 5

                                Rectangle {
                                    anchors.fill: parent
                                    radius: 3
                                    color: Qt.rgba(1, 1, 1, 0.12)
                                }
                                Rectangle {
                                    x: parent.width * modelData.barStart
                                    width: Math.max(8, parent.width * modelData.barWidth)
                                    height: parent.height
                                    radius: 3
                                    gradient: Gradient {
                                        orientation: Gradient.Horizontal
                                        GradientStop { position: 0.0; color: root.accentSky }
                                        GradientStop { position: 1.0; color: root.accentCyan }
                                    }
                                }
                            }
                            PlasmaComponents.Label {
                                Layout.preferredWidth: 28
                                text: root.fmtTemp(modelData.max)
                                font.pixelSize: 11
                                font.weight: Font.Medium
                                color: root.textPrimary
                            }
                        }
                    }
                }
            }
        }

        // Floating autocomplete dropdown overlay (appears below the search bar)
        Rectangle {
            id: dropdown
            visible: root.dropdownOpen && (root.suggestions.length > 0 || root.searchStatus.length > 0)
            x: 14
            y: 52
            width: parent.width - 28
            height: Math.min(256, dropCol.implicitHeight + 10)
            clip: true
            radius: 10
            color: root.dropBg
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.16)
            z: 50

            Column {
                id: dropCol
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: 5
                spacing: 2

                PlasmaComponents.Label {
                    visible: root.searchStatus.length > 0
                    width: parent.width
                    topPadding: 8
                    bottomPadding: 8
                    text: root.searchStatus
                    font.pixelSize: 11
                    color: root.textMuted
                    horizontalAlignment: Text.AlignHCenter
                }

                Repeater {
                    model: root.suggestions
                    Rectangle {
                        required property var modelData
                        width: dropCol.width
                        height: 42
                        radius: 7
                        color: itemMouse.containsMouse ? Qt.rgba(0.0, 0.898, 1.0, 0.16) : "transparent"

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            spacing: 8

                            ColumnLayout {
                                Layout.fillWidth: true
                                Layout.alignment: Qt.AlignVCenter
                                spacing: 1
                                PlasmaComponents.Label {
                                    text: modelData.name
                                    font.pixelSize: 12
                                    font.weight: Font.Medium
                                    color: root.textPrimary
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                                PlasmaComponents.Label {
                                    text: [modelData.admin1, modelData.country].filter(Boolean).join(", ")
                                    font.pixelSize: 10
                                    color: root.textMuted
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                            }

                            PlasmaComponents.Label {
                                Layout.alignment: Qt.AlignVCenter
                                text: modelData.country_code || ""
                                font.pixelSize: 10
                                font.weight: Font.DemiBold
                                color: root.accentCyan
                            }
                        }

                        MouseArea {
                            id: itemMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.selectLocation(modelData)
                        }
                    }
                }
            }
        }
    }
}
