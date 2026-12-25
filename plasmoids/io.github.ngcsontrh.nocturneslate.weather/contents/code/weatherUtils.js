.pragma library
// @ts-check

/**
 * Pure Open-Meteo API URL builders, unit/label formatters, WMO weather code
 * mapping, and JSON response parsers for the Nocturne Slate Weather plasmoid.
 * Designed for Qt 6 QML (QJSEngine) with zero external or Qt dependencies.
 */

/**
 * Display icon and human-readable label for a WMO weather interpretation code.
 * @typedef {Object} WeatherMeta
 * @property {string} icon Unicode weather symbol shown in UI labels.
 * @property {string} label Short English description (e.g. "Partly cloudy").
 */

/**
 * Raw city suggestion entry returned by the Open-Meteo Geocoding API.
 * @typedef {Object} GeocodingResult
 * @property {string} name Primary city or place name.
 * @property {string} [admin1] First-level administrative division (state/province).
 * @property {string} [country] Country name.
 * @property {string} [country_code] Two-letter ISO country code.
 * @property {number} latitude Decimal latitude.
 * @property {number} longitude Decimal longitude.
 */

/**
 * Normalized location persisted to Plasmoid configuration.
 * @typedef {Object} FormattedLocation
 * @property {string} name City name.
 * @property {string} region Combined administrative region and country string.
 * @property {number} latitude Decimal latitude.
 * @property {number} longitude Decimal longitude.
 */

/**
 * Key/value item rendered in the secondary metrics row.
 * @typedef {Object} WeatherMetric
 * @property {string} label Metric title (e.g. "Humidity").
 * @property {string} value Formatted display value (e.g. "68%").
 */

/**
 * Single slot in the 6-hour forecast strip.
 * @typedef {Object} HourlyForecastItem
 * @property {string} time Local hour string in "HH:mm" format.
 * @property {number} temp Temperature in degrees Celsius.
 * @property {number} code WMO weather code.
 * @property {number} rain Precipitation probability percentage (0-100).
 */

/**
 * Single row in the 5-day forecast card including normalized range bar geometry.
 * @typedef {Object} DailyForecastItem
 * @property {string} label Day label ("Today" or abbreviated weekday).
 * @property {number} min Daily minimum temperature in degrees Celsius.
 * @property {number} max Daily maximum temperature in degrees Celsius.
 * @property {number} code WMO weather code.
 * @property {number} rain Maximum precipitation probability percentage (0-100).
 * @property {number} barStart Relative left offset of the range bar in [0, 1].
 * @property {number} barWidth Relative width of the range bar (at least 0.14).
 */

/**
 * Normalized result of parsing a geocoding API response.
 * @typedef {Object} ParsedGeocodingResult
 * @property {GeocodingResult[]} suggestions Matching cities (empty on error or no matches).
 * @property {string} status Status/error message for the dropdown (empty when results exist).
 */

/**
 * Subset of the Open-Meteo `current` response payload.
 * @typedef {Object} OpenMeteoCurrent
 * @property {string} [time] Current local ISO timestamp from the API.
 * @property {number} [temperature_2m] Air temperature (°C).
 * @property {number} [apparent_temperature] Feels-like temperature (°C).
 * @property {number} [relative_humidity_2m] Relative humidity (%).
 * @property {number} [wind_speed_10m] Wind speed at 10m (km/h).
 * @property {number} [pressure_msl] Mean sea-level pressure (hPa).
 * @property {number | string} [weather_code] WMO weather code.
 * @property {number} [is_day] 1 for daytime, 0 for nighttime.
 */

/**
 * Subset of the Open-Meteo `hourly` response payload.
 * @typedef {Object} OpenMeteoHourly
 * @property {string[]} [time] Parallel array of local ISO timestamps.
 * @property {number[]} [temperature_2m] Parallel array of temperatures (°C).
 * @property {Array<number | string>} [weather_code] Parallel array of WMO codes.
 * @property {number[]} [precipitation_probability] Parallel array of rain chances (%).
 */

/**
 * Subset of the Open-Meteo `daily` response payload.
 * @typedef {Object} OpenMeteoDaily
 * @property {string[]} [time] Parallel array of ISO date strings ("YYYY-MM-DD").
 * @property {number[]} [temperature_2m_max] Parallel array of daily highs (°C).
 * @property {number[]} [temperature_2m_min] Parallel array of daily lows (°C).
 * @property {Array<number | string>} [weather_code] Parallel array of WMO codes.
 * @property {number[]} [precipitation_probability_max] Parallel array of max rain chances (%).
 */

/**
 * Subset of the Open-Meteo forecast JSON payload consumed by the plasmoid.
 * @typedef {Object} OpenMeteoForecastResponse
 * @property {OpenMeteoCurrent} [current] Current weather snapshot.
 * @property {OpenMeteoHourly} [hourly] Hourly forecast arrays.
 * @property {OpenMeteoDaily} [daily] Daily forecast arrays.
 */

/**
 * Parsed weather state applied to `WeatherController` properties.
 * @typedef {Object} WeatherData
 * @property {number} currentTemp Current temperature (°C).
 * @property {number} feelsLike Apparent temperature (°C).
 * @property {number} humidity Rounded relative humidity (%).
 * @property {number} windSpeed Wind speed (km/h).
 * @property {number} pressure Rounded sea-level pressure (hPa).
 * @property {number} weatherCode WMO weather code.
 * @property {boolean} isDay True when current timestamp is daytime.
 * @property {string} updatedAt Formatted last-updated clock string.
 * @property {HourlyForecastItem[]} hourlyList Next `HOURLY_COUNT` hourly entries.
 * @property {DailyForecastItem[]} dailyList Next `DAILY_COUNT` daily entries.
 */

/**
 * Discriminated union returned by {@link parseWeatherResponse}.
 * @typedef {{ ok: true, error: "", data: WeatherData } | { ok: false, error: string, data: null }} ParsedWeatherResult
 */

/**
 * Callback used to format a Date into a localized short weekday label.
 * @callback DayFormatter
 * @param {Date} date Date to format.
 * @returns {string} Short weekday string (e.g. "Fri").
 */

/** @type {string} Open-Meteo geocoding search endpoint. */
var GEOCODING_API_URL = "https://geocoding-api.open-meteo.com/v1/search"

/** @type {string} Open-Meteo weather forecast endpoint. */
var FORECAST_API_URL = "https://api.open-meteo.com/v1/forecast"

/** @type {number} Maximum number of city autocomplete suggestions requested. */
var SEARCH_COUNT = 6

/** @type {number} Minimum trimmed query length before calling the geocoding API. */
var MIN_SEARCH_LENGTH = 2

/** @type {number} Number of hourly forecast slots displayed. */
var HOURLY_COUNT = 6

/** @type {number} Number of daily forecast rows displayed. */
var DAILY_COUNT = 5

/** @type {number} Background weather auto-refresh interval in milliseconds (30 minutes). */
var REFRESH_INTERVAL_MS = 1800000

/** @type {number} Debounce delay for autocomplete search input in milliseconds. */
var SEARCH_DEBOUNCE_MS = 300

/** @type {number} Network request timeout in milliseconds. */
var REQUEST_TIMEOUT_MS = 10000

/**
 * Formats a temperature in Celsius into the requested display unit (`°C` or `°F`).
 * Returns `"--°"` when the input is `NaN`.
 *
 * @param {number} tempC Temperature in degrees Celsius.
 * @param {boolean} useFahrenheit True to convert to Fahrenheit, false to keep Celsius.
 * @returns {string} Rounded temperature string with degree symbol.
 */
function formatTemp(tempC, useFahrenheit) {
    if (isNaN(tempC)) {
        return "--°"
    }
    const val = useFahrenheit ? (tempC * 9 / 5 + 32) : tempC
    return Math.round(val) + "°"
}

/**
 * Formats a wind speed in km/h into either `km/h` or `mph`.
 * Returns `"--"` when the input is `NaN`.
 *
 * @param {number} kmh Wind speed in kilometers per hour.
 * @param {boolean} useFahrenheit True to display imperial `mph`, false for metric `km/h`.
 * @returns {string} Rounded wind speed string with unit.
 */
function formatWind(kmh, useFahrenheit) {
    if (isNaN(kmh)) {
        return "--"
    }
    if (useFahrenheit) {
        return Math.round(kmh * 0.621371) + " mph"
    }
    return Math.round(kmh) + " km/h"
}

/**
 * Maps a WMO weather interpretation code and day/night flag to an icon and label.
 *
 * @param {number} code WMO weather code (e.g. 0 = clear, 61-65 = rain, 95+ = thunderstorm).
 * @param {boolean} [dayFlag] False for nighttime icons; defaults to true when omitted.
 * @returns {WeatherMeta} Icon glyph and short human-readable weather condition.
 */
function weatherMeta(code, dayFlag) {
    if (isNaN(code) || code < 0) return { icon: "—", label: "Loading..." }
    const isDay = (dayFlag !== false)
    if (code === 0) return { icon: isDay ? "☀️" : "☾", label: isDay ? "Clear sky" : "Clear night" }
    if (code === 1) return { icon: isDay ? "🌤️" : "☾", label: "Mostly clear" }
    if (code === 2) return { icon: "⛅", label: "Partly cloudy" }
    if (code === 3) return { icon: "☁️", label: "Overcast" }
    if (code === 45 || code === 48) return { icon: "🌫️", label: "Fog" }
    if (code >= 51 && code <= 57) return { icon: "🌦️", label: "Drizzle" }
    if (code >= 61 && code <= 65) return { icon: "🌧️", label: "Rain" }
    if (code === 66 || code === 67) return { icon: "🌧️", label: "Freezing rain" }
    if (code >= 71 && code <= 77) return { icon: "❄️", label: "Snow" }
    if (code >= 80 && code <= 82) return { icon: "🌦️", label: "Rain showers" }
    if (code === 85 || code === 86) return { icon: "🌨️", label: "Snow showers" }
    if (code >= 95) return { icon: "⛈️", label: "Thunderstorm" }
    return { icon: "☁️", label: "Cloudy" }
}

/**
 * Parses an ISO date string ("YYYY-MM-DD") into a local Date at midnight
 * without UTC timezone shift issues.
 *
 * @param {string} isoDate ISO date string ("YYYY-MM-DD").
 * @returns {Date} Local Date instance for that calendar day.
 */
function parseIsoDate(isoDate) {
    const parts = isoDate.split("-")
    return new Date(parseInt(parts[0], 10), parseInt(parts[1], 10) - 1, parseInt(parts[2], 10))
}

/**
 * Builds the row label for a daily forecast entry.
 * Returns `"Today"` for index 0, otherwise delegates to `formatDayFn` (or English fallback).
 *
 * @param {string} isoDate ISO date string ("YYYY-MM-DD").
 * @param {number} idx Zero-based day offset from today.
 * @param {DayFormatter | null} [formatDayFn] Optional locale-aware weekday formatter.
 * @returns {string} Display label for the day row.
 */
function dayLabel(isoDate, idx, formatDayFn) {
    if (idx === 0) {
        return "Today"
    }
    const dt = parseIsoDate(isoDate)
    if (typeof formatDayFn === "function") {
        return formatDayFn(dt)
    }
    const fallback = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
    return fallback[dt.getDay()]
}

/**
 * Normalizes a selected geocoding result for storage in Plasmoid configuration.
 * Omits `admin1` from `region` when it duplicates the city name.
 *
 * @param {GeocodingResult} item Selected city suggestion.
 * @returns {FormattedLocation} Normalized city name, region string, and coordinates.
 */
function formatLocation(item) {
    /** @type {string[]} */
    const regionParts = []
    if (item.admin1 && item.admin1 !== item.name) {
        regionParts.push(item.admin1)
    }
    if (item.country) {
        regionParts.push(item.country)
    }
    return {
        name: item.name,
        region: regionParts.join(", "),
        latitude: item.latitude,
        longitude: item.longitude
    }
}

/**
 * Formats the secondary subtitle shown under a city suggestion in the dropdown.
 *
 * @param {GeocodingResult} item City suggestion entry.
 * @returns {string} Comma-separated region and country string.
 */
function formatSuggestionRegion(item) {
    return [item.admin1, item.country].filter(Boolean).join(", ")
}

/**
 * Builds the display model for the Humidity / Wind / Pressure metrics row.
 *
 * @param {number} humidity Relative humidity percentage.
 * @param {number} windSpeed Wind speed in km/h.
 * @param {number} pressure Sea-level atmospheric pressure in hPa.
 * @param {boolean} useFahrenheit True to display wind in `mph`, false for `km/h`.
 * @returns {WeatherMetric[]} Array of 3 labeled metric items.
 */
function buildMetrics(humidity, windSpeed, pressure, useFahrenheit) {
    return [
        { label: "Humidity", value: isNaN(humidity) ? "--" : Math.round(humidity) + "%" },
        { label: "Wind", value: formatWind(windSpeed, useFahrenheit) },
        { label: "Pressure", value: isNaN(pressure) ? "--" : Math.round(pressure) + " hPa" }
    ]
}

/**
 * Builds the Open-Meteo geocoding search request URL.
 *
 * @param {string} query Trimmed city search query.
 * @returns {string} Encoded geocoding endpoint URL.
 */
function buildGeocodingUrl(query) {
    return GEOCODING_API_URL
        + "?name=" + encodeURIComponent(query)
        + "&count=" + SEARCH_COUNT
        + "&language=en&format=json"
}

/**
 * Builds the Open-Meteo weather forecast request URL for the given coordinates.
 *
 * @param {number} latitude Decimal latitude.
 * @param {number} longitude Decimal longitude.
 * @returns {string} Forecast endpoint URL with current, hourly, and 6-day daily fields.
 */
function buildForecastUrl(latitude, longitude) {
    return FORECAST_API_URL
        + "?latitude=" + latitude
        + "&longitude=" + longitude
        + "&current=temperature_2m,relative_humidity_2m,apparent_temperature,is_day,weather_code,wind_speed_10m,pressure_msl"
        + "&hourly=temperature_2m,weather_code,precipitation_probability"
        + "&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max"
        + "&timezone=auto&forecast_days=6"
}

/**
 * Converts a failed geocoding XHR state into a user-facing dropdown status message.
 *
 * @param {number} status HTTP status code (0 indicates network failure or abort).
 * @param {boolean} timedOut True when aborted by the client timeout timer.
 * @returns {string} Human-readable error message.
 */
function resolveSearchError(status, timedOut) {
    if (timedOut) {
        return "Search timed out"
    }
    if (status === 0) {
        return "No internet connection"
    }
    return "Network error (" + status + ")"
}

/**
 * Converts a failed forecast XHR state into a user-facing error message.
 *
 * @param {number} status HTTP status code (0 indicates network failure or abort).
 * @param {boolean} timedOut True when aborted by the client timeout timer.
 * @returns {string} Human-readable error message.
 */
function resolveWeatherError(status, timedOut) {
    if (timedOut) {
        return "Request timed out"
    }
    if (status === 0) {
        return "No internet connection"
    }
    return "Weather unavailable (HTTP " + status + ")"
}

/**
 * Parses raw JSON text from the Open-Meteo Geocoding API into suggestions and status text.
 *
 * @param {string} responseText Raw XHR response body.
 * @returns {ParsedGeocodingResult} Normalized suggestion list and status string.
 */
function parseGeocodingResponse(responseText) {
    try {
        /** @type {{ results?: GeocodingResult[] }} */
        const data = JSON.parse(responseText)
        const list = data.results || []
        return {
            suggestions: list,
            status: list.length === 0 ? "No matching cities found" : ""
        }
    } catch (e) {
        return {
            suggestions: [],
            status: "Failed to parse results"
        }
    }
}

/**
 * Extracts the next `HOURLY_COUNT` forecast entries starting at the current API hour.
 *
 * @param {OpenMeteoHourly | undefined} hourly Raw hourly section from the forecast payload.
 * @param {string | undefined} nowTimeStr Current local timestamp string from `data.current.time`.
 * @returns {HourlyForecastItem[]} Slice of up to `HOURLY_COUNT` hourly items.
 */
function parseHourlyForecast(hourly, nowTimeStr) {
    const h = hourly || {}
    const hTimes = h.time || []
    const hTemps = h.temperature_2m || []
    const hCodes = h.weather_code || []
    const hRain = h.precipitation_probability || []
    const nowPrefix = (nowTimeStr || "").slice(0, 13)

    let startIdx = 0
    for (let i = 0; i < hTimes.length; i++) {
        if (hTimes[i].slice(0, 13) >= nowPrefix) {
            startIdx = i
            break
        }
    }

    /** @type {HourlyForecastItem[]} */
    const nextHours = []
    for (let i = startIdx; i < Math.min(startIdx + HOURLY_COUNT, hTimes.length); i++) {
        nextHours.push({
            time: hTimes[i].slice(11, 16),
            temp: Number(hTemps[i]),
            code: parseInt(String(hCodes[i] || 0), 10),
            rain: Math.round(Number(hRain[i] || 0))
        })
    }
    return nextHours
}

/**
 * Extracts up to `DAILY_COUNT` daily forecast entries and computes shared-scale
 * temperature range bar offsets (`barStart`, `barWidth`) across all visible days.
 *
 * @param {OpenMeteoDaily | undefined} daily Raw daily section from the forecast payload.
 * @param {DayFormatter | null} [formatDayFn] Optional locale-aware weekday formatter.
 * @returns {DailyForecastItem[]} Ordered list of daily forecast rows.
 */
function parseDailyForecast(daily, formatDayFn) {
    const d = daily || {}
    const dTimes = d.time || []
    const dMax = d.temperature_2m_max || []
    const dMin = d.temperature_2m_min || []
    const dCodes = d.weather_code || []
    const dRain = d.precipitation_probability_max || []
    const count = Math.min(DAILY_COUNT, dTimes.length)

    let minAll = Infinity
    let maxAll = -Infinity
    for (let i = 0; i < count; i++) {
        if (Number(dMin[i]) < minAll) minAll = Number(dMin[i])
        if (Number(dMax[i]) > maxAll) maxAll = Number(dMax[i])
    }
    const span = Math.max(1, maxAll - minAll)

    /** @type {DailyForecastItem[]} */
    const days = []
    for (let i = 0; i < count; i++) {
        const lo = Number(dMin[i])
        const hi = Number(dMax[i])
        days.push({
            label: dayLabel(dTimes[i], i, formatDayFn),
            min: lo,
            max: hi,
            code: parseInt(String(dCodes[i] || 0), 10),
            rain: Math.round(Number(dRain[i] || 0)),
            barStart: (lo - minAll) / span,
            barWidth: Math.max(0.14, (hi - lo) / span)
        })
    }
    return days
}

/**
 * Parses raw JSON text from the Open-Meteo Forecast API into a typed weather snapshot.
 *
 * @param {string} responseText Raw XHR response body.
 * @param {DayFormatter | null} [formatDayFn] Optional locale-aware weekday formatter.
 * @param {string} [updatedAt] Pre-formatted timestamp indicating when data was refreshed.
 * @returns {ParsedWeatherResult} Success result with `data`, or failure result with `error`.
 */
function parseWeatherResponse(responseText, formatDayFn, updatedAt) {
    try {
        /** @type {OpenMeteoForecastResponse} */
        const data = JSON.parse(responseText)
        const c = data.current || {}
        return {
            ok: true,
            error: "",
            data: {
                currentTemp: Number(c.temperature_2m),
                feelsLike: Number(c.apparent_temperature),
                humidity: Math.round(Number(c.relative_humidity_2m || 0)),
                windSpeed: Number(c.wind_speed_10m || 0),
                pressure: Math.round(Number(c.pressure_msl || 0)),
                weatherCode: parseInt(String(c.weather_code || 0), 10),
                isDay: (c.is_day === 1),
                updatedAt: updatedAt || "",
                hourlyList: parseHourlyForecast(data.hourly, c.time),
                dailyList: parseDailyForecast(data.daily, formatDayFn)
            }
        }
    } catch (e) {
        return {
            ok: false,
            error: "Unable to parse weather data",
            data: null
        }
    }
}
