import QtQuick
import "../code/weatherUtils.js" as WeatherUtils

/**
 * State, timer, and Open-Meteo network controller for the Nocturne Slate Weather plasmoid.
 * Persisted configuration values are bound from `Plasmoid.configuration` in `main.qml`
 * and written back through the `locationSelected` and `unitToggled` signals.
 */
QtObject {
    id: controller

    // Persisted location & unit (bound from Plasmoid.configuration in main.qml)
    /** Active display city name (empty until the user selects a location). */
    property string cityName: ""
    /** Active display region and country label. */
    property string cityRegion: ""
    /** Active decimal latitude for forecast requests (`NaN` until selected). */
    property real latitude: NaN
    /** Active decimal longitude for forecast requests (`NaN` until selected). */
    property real longitude: NaN
    /** True when displaying Fahrenheit/mph, false for Celsius/km/h. */
    property bool useFahrenheit: false

    /** True once the user has chosen a valid location. */
    readonly property bool hasLocation: cityName.trim().length > 0 && isFinite(latitude) && isFinite(longitude)

    // Live weather state
    /** True while a weather forecast request is in flight. */
    property bool loading: false
    /** Error message for the latest failed forecast fetch (empty on success). */
    property string errorText: ""
    /** Current air temperature in °C (`NaN` before first fetch). */
    property real currentTemp: NaN
    /** Current apparent/feels-like temperature in °C (`NaN` before first fetch). */
    property real feelsLike: NaN
    /** Current rounded relative humidity percentage (`NaN` before first fetch). */
    property real humidity: NaN
    /** Current wind speed in km/h (`NaN` before first fetch). */
    property real windSpeed: NaN
    /** Current rounded mean sea-level pressure in hPa (`NaN` before first fetch). */
    property real pressure: NaN
    /** Current WMO weather interpretation code (`-1` before first fetch). */
    property int weatherCode: -1
    /** True when the current API timestamp falls during daytime. */
    property bool isDay: true
    /** Localized "hh:mm" timestamp of the last successful forecast refresh. */
    property string updatedAt: ""
    /** Next 6 HourlyForecastItem entries from the forecast API. */
    property var hourlyList: []
    /** Next 5 DailyForecastItem entries with normalized bar offsets. */
    property var dailyList: []

    // Autocomplete search state
    /** Current text inside the city search field. */
    property string searchQuery: ""
    /** True while a geocoding autocomplete request is in flight. */
    property bool searching: false
    /** Controls visibility of the floating autocomplete dropdown. */
    property bool dropdownOpen: false
    /** Status or error label displayed inside the search dropdown. */
    property string searchStatus: ""
    /** Array of GeocodingResult city suggestions returned by Open-Meteo. */
    property var suggestions: []

    // Internal request tracking (lowercase names required by QML parser)
    /** Monotonic sequence counter for discarding stale geocoding responses. */
    property int searchSeq: 0
    /** Monotonic sequence counter for discarding stale forecast responses. */
    property int weatherSeq: 0
    /** Active geocoding XMLHttpRequest instance, or null. */
    property var searchXhr: null
    /** Active forecast XMLHttpRequest instance, or null. */
    property var weatherXhr: null
    /** True when the latest geocoding request was aborted due to timeout. */
    property bool searchTimedOut: false
    /** True when the latest forecast request was aborted due to timeout. */
    property bool weatherTimedOut: false

    // Derived presentation helpers
    /** WeatherMeta (`{ icon, label }`) for the current conditions. */
    readonly property var currentMeta: hasLocation
        ? WeatherUtils.weatherMeta(weatherCode, isDay)
        : ({ icon: "📍", label: "No location" })
    /** Array of 3 WeatherMetric items for Humidity, Wind, and Pressure. */
    readonly property var metrics: WeatherUtils.buildMetrics(humidity, windSpeed, pressure, useFahrenheit)
    /** Subtitle displayed beneath the city name (error text or "Region · hh:mm"). */
    readonly property string subtitleText: !hasLocation
        ? "Enter a city above"
        : (errorText.length > 0
            ? errorText
            : (cityRegion + (updatedAt ? " · " + updatedAt : "")))

    /**
     * Emitted when the user picks a city from autocomplete results.
     * @param name Normalized city name.
     * @param region Normalized region/country string.
     * @param latitude Selected city latitude.
     * @param longitude Selected city longitude.
     */
    signal locationSelected(string name, string region, real latitude, real longitude)

    /**
     * Emitted when the user toggles between Celsius (`false`) and Fahrenheit (`true`).
     * @param useFahrenheit New unit preference.
     */
    signal unitToggled(bool useFahrenheit)

    Component.onCompleted: {
        if (controller.hasLocation) {
            fetchWeather()
        }
    }
    Component.onDestruction: {
        cancelSearch()
        cancelWeather()
    }

    /** Auto-refresh timer firing every 30 minutes when a location is set. */
    readonly property Timer refreshTimer: Timer {
        interval: WeatherUtils.REFRESH_INTERVAL_MS
        running: controller.hasLocation
        repeat: true
        onTriggered: controller.fetchWeather()
    }

    /** Debounce timer (300ms) for geocoding autocomplete queries. */
    readonly property Timer searchDebounce: Timer {
        interval: WeatherUtils.SEARCH_DEBOUNCE_MS
        repeat: false
        onTriggered: controller.searchCities(controller.searchQuery)
    }

    /** 10s request timeout timer for geocoding XHRs (QML XHR lacks a reliable native timeout). */
    readonly property Timer searchTimeoutTimer: Timer {
        interval: WeatherUtils.REQUEST_TIMEOUT_MS
        repeat: false
        onTriggered: {
            controller.searchTimedOut = true
            if (controller.searchXhr) {
                controller.searchXhr.abort()
            }
        }
    }

    /** 10s request timeout timer for forecast XHRs. */
    readonly property Timer weatherTimeoutTimer: Timer {
        interval: WeatherUtils.REQUEST_TIMEOUT_MS
        repeat: false
        onTriggered: {
            controller.weatherTimedOut = true
            if (controller.weatherXhr) {
                controller.weatherXhr.abort()
            }
        }
    }

    /**
     * Formats a Celsius temperature according to the active `useFahrenheit` setting.
     * @param {number} tempC Temperature in degrees Celsius.
     * @returns {string} Rounded temperature string with degree symbol (e.g. `"22°"` or `"--°"`).
     */
    function formatTemp(tempC) {
        return WeatherUtils.formatTemp(tempC, controller.useFahrenheit)
    }

    /**
     * Returns icon and label metadata for a WMO weather code.
     * @param {number} code WMO weather code.
     * @param {boolean} [dayFlag] False for nighttime icon variants.
     * @returns {{ icon: string, label: string }} Weather icon and description.
     */
    function weatherMeta(code, dayFlag) {
        return WeatherUtils.weatherMeta(code, dayFlag)
    }

    /**
     * Formats the subtitle string for a geocoding dropdown suggestion.
     * @param {Object} item GeocodingResult object.
     * @returns {string} Comma-separated region and country label.
     */
    function formatSuggestionRegion(item) {
        return WeatherUtils.formatSuggestionRegion(item)
    }

    /** Emits `unitToggled` with the inverted `useFahrenheit` flag. */
    function toggleUnit() {
        controller.unitToggled(!controller.useFahrenheit)
    }

    /**
     * Updates the search query and restarts the debounced autocomplete lookup.
     * @param {string} query Raw text entered by the user.
     */
    function updateSearchQuery(query) {
        controller.searchQuery = query
        controller.searchDebounce.restart()
    }

    /** Hides the autocomplete dropdown without clearing the current query. */
    function closeDropdown() {
        controller.dropdownOpen = false
    }

    /** Cancels any pending debounce timer or in-flight geocoding request. */
    function cancelSearch() {
        controller.searchSeq += 1
        controller.searchDebounce.stop()
        controller.searchTimeoutTimer.stop()
        if (controller.searchXhr) {
            controller.searchXhr.abort()
            controller.searchXhr = null
        }
        controller.searching = false
    }

    /** Cancels any in-flight forecast request and resets the loading flag. */
    function cancelWeather() {
        controller.weatherSeq += 1
        controller.weatherTimeoutTimer.stop()
        if (controller.weatherXhr) {
            controller.weatherXhr.abort()
            controller.weatherXhr = null
        }
        controller.loading = false
    }

    /** Cancels active searches and resets query, suggestions, status, and dropdown visibility. */
    function clearSearch() {
        cancelSearch()
        controller.searchQuery = ""
        controller.suggestions = []
        controller.dropdownOpen = false
        controller.searchStatus = ""
    }

    /** Selects the top autocomplete suggestion if any results are available. */
    function selectFirstSuggestion() {
        if (controller.suggestions.length > 0) {
            selectLocation(controller.suggestions[0])
        }
    }

    /**
     * Persists the chosen city via `locationSelected`, clears search UI state,
     * and immediately fetches the forecast for the new coordinates.
     * @param {Object} item GeocodingResult selected by the user.
     */
    function selectLocation(item) {
        const location = WeatherUtils.formatLocation(item)
        clearSearch()
        controller.locationSelected(location.name, location.region, location.latitude, location.longitude)
        fetchWeather(location.latitude, location.longitude)
    }

    /**
     * Queries the Open-Meteo Geocoding API for matching cities worldwide.
     * Queries shorter than `MIN_SEARCH_LENGTH` clear results without making a request.
     * @param {string} rawQuery Un-trimmed city search text.
     */
    function searchCities(rawQuery) {
        const q = (rawQuery || "").trim()
        cancelSearch()
        const seq = controller.searchSeq

        if (q.length < WeatherUtils.MIN_SEARCH_LENGTH) {
            controller.suggestions = []
            controller.searchStatus = q.length === 0 ? "" : "Type at least 2 characters..."
            controller.dropdownOpen = q.length > 0
            return
        }

        controller.searchTimedOut = false
        controller.searching = true
        controller.dropdownOpen = true
        controller.searchStatus = "Searching..."

        const xhr = new XMLHttpRequest()
        controller.searchXhr = xhr
        xhr.open("GET", WeatherUtils.buildGeocodingUrl(q))
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE || seq !== controller.searchSeq) {
                return
            }
            controller.searchTimeoutTimer.stop()
            controller.searchXhr = null
            controller.searching = false

            if (xhr.status === 200) {
                const parsed = WeatherUtils.parseGeocodingResponse(xhr.responseText)
                controller.suggestions = parsed.suggestions
                controller.searchStatus = parsed.status
            } else {
                controller.suggestions = []
                controller.searchStatus = WeatherUtils.resolveSearchError(xhr.status, controller.searchTimedOut)
            }
        }
        controller.searchTimeoutTimer.restart()
        xhr.send()
    }

    /**
     * Fetches current conditions plus hourly and 5-day forecasts from Open-Meteo.
     * Cancels any previous in-flight weather request before sending the new one.
     * @param {number} [latOverride] Optional latitude override (used immediately after selecting a city).
     * @param {number} [lonOverride] Optional longitude override (used immediately after selecting a city).
     */
    function fetchWeather(latOverride, lonOverride) {
        const hasOverride = (typeof latOverride === "number" && typeof lonOverride === "number")
        if (!hasOverride && !controller.hasLocation) {
            cancelWeather()
            controller.errorText = ""
            return
        }
        const lat = hasOverride ? latOverride : controller.latitude
        const lon = hasOverride ? lonOverride : controller.longitude
        if (!isFinite(lat) || !isFinite(lon)) {
            cancelWeather()
            controller.errorText = ""
            return
        }

        cancelWeather()
        const seq = controller.weatherSeq

        controller.weatherTimedOut = false
        controller.loading = true
        controller.errorText = ""

        const xhr = new XMLHttpRequest()
        controller.weatherXhr = xhr
        xhr.open("GET", WeatherUtils.buildForecastUrl(lat, lon))
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE || seq !== controller.weatherSeq) {
                return
            }
            controller.weatherTimeoutTimer.stop()
            controller.weatherXhr = null
            controller.loading = false

            if (xhr.status === 200) {
                const parsed = WeatherUtils.parseWeatherResponse(
                    xhr.responseText,
                    function(dt) { return Qt.formatDate(dt, "ddd") },
                    Qt.formatTime(new Date(), "hh:mm")
                )
                if (parsed.ok) {
                    const data = parsed.data
                    controller.currentTemp = data.currentTemp
                    controller.feelsLike = data.feelsLike
                    controller.humidity = data.humidity
                    controller.windSpeed = data.windSpeed
                    controller.pressure = data.pressure
                    controller.weatherCode = data.weatherCode
                    controller.isDay = data.isDay
                    controller.updatedAt = data.updatedAt
                    controller.hourlyList = data.hourlyList
                    controller.dailyList = data.dailyList
                } else {
                    controller.errorText = parsed.error
                }
            } else {
                controller.errorText = WeatherUtils.resolveWeatherError(xhr.status, controller.weatherTimedOut)
            }
        }
        controller.weatherTimeoutTimer.restart()
        xhr.send()
    }
}
