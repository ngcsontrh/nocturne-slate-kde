.pragma library
// @ts-check

/**
 * Pure calendar date math, 6x7 month grid generation, and focus timer helpers.
 * Designed for Qt 6 QML (QJSEngine) with zero external or Qt dependencies.
 */

/**
 * Represents a calendar month in JavaScript Date coordinates.
 * @typedef {Object} MonthRef
 * @property {number} year Full 4-digit year (e.g. 2026).
 * @property {number} month Zero-based month index (0 = January, 11 = December).
 */

/**
 * Represents a single cell in a 6x7 month calendar grid.
 * @typedef {Object} CalendarCell
 * @property {number} day Day of month (1-31).
 * @property {boolean} inMonth True when the day belongs to the currently viewed month.
 * @property {boolean} isToday True when the day matches the reference "today" date.
 */

/**
 * Short weekday labels starting on Sunday (matching Date.prototype.getDay()).
 * @type {readonly string[]}
 */
var WEEKDAYS = ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]

/**
 * Fixed number of cells rendered in the calendar grid (6 rows × 7 columns).
 * @type {number}
 */
var GRID_CELL_COUNT = 42

/** @type {number} Default focus session length in minutes. */
var DEFAULT_FOCUS_MINUTES = 30

/** @type {number} Minimum allowed focus session length in minutes. */
var MIN_FOCUS_MINUTES = 5

/** @type {number} Maximum allowed focus session length in minutes. */
var MAX_FOCUS_MINUTES = 180

/** @type {number} Step size in minutes for increment/decrement controls. */
var FOCUS_STEP_MINUTES = 5

/**
 * Builds a stable day-level cache key ("YYYY-M-D") for detecting midnight rollover.
 *
 * @param {Date} date Date instance to convert.
 * @returns {string} Key combining full year, zero-based month, and day of month.
 */
function dateKey(date) {
    return date.getFullYear() + "-" + date.getMonth() + "-" + date.getDate()
}

/**
 * Shifts a year/month pair forward or backward by a number of months,
 * correctly handling year boundaries (e.g. Dec + 1 -> Jan next year).
 *
 * @param {number} year Starting 4-digit year.
 * @param {number} month Starting zero-based month index (0-11).
 * @param {number} delta Number of months to move (positive or negative).
 * @returns {MonthRef} Resulting normalized year and zero-based month.
 */
function shiftMonth(year, month, delta) {
    const shifted = new Date(year, month + delta, 1)
    return {
        year: shifted.getFullYear(),
        month: shifted.getMonth()
    }
}

/**
 * Clamps a focus timer duration into the supported [MIN_FOCUS_MINUTES, MAX_FOCUS_MINUTES] range.
 *
 * @param {number} minutes Candidate focus duration in minutes.
 * @returns {number} Clamped duration in minutes.
 */
function clampFocusMinutes(minutes) {
    if (minutes < MIN_FOCUS_MINUTES) {
        return MIN_FOCUS_MINUTES
    }
    if (minutes > MAX_FOCUS_MINUTES) {
        return MAX_FOCUS_MINUTES
    }
    return minutes
}

/**
 * Formats a countdown duration in seconds as "M:SS" (e.g. 65 -> "1:05", 1800 -> "30:00").
 * Negative or fractional inputs are floored and clamped to zero.
 *
 * @param {number} totalSeconds Remaining duration in seconds.
 * @returns {string} Formatted countdown string.
 */
function formatCountdown(totalSeconds) {
    const safeSeconds = Math.max(0, Math.floor(totalSeconds))
    const minutes = Math.floor(safeSeconds / 60)
    const seconds = safeSeconds % 60
    return minutes + ":" + (seconds < 10 ? "0" + seconds : seconds)
}

/**
 * Generates a 42-cell (6x7) grid for the given month, padded with trailing days
 * from the previous month and leading days from the next month.
 *
 * @param {number} year Target 4-digit year to display.
 * @param {number} month Target zero-based month index (0-11).
 * @param {Date} [today] Reference date used to mark the `isToday` cell (defaults to now).
 * @returns {CalendarCell[]} Ordered list of 42 calendar cell descriptors (Sunday-first).
 */
function buildMonthDays(year, month, today) {
    const refDate = today || new Date()
    const firstDay = new Date(year, month, 1).getDay() // 0 = Sun
    const daysInMonth = new Date(year, month + 1, 0).getDate()
    const prevMonthDays = new Date(year, month, 0).getDate()
    /** @type {CalendarCell[]} */
    const cells = []

    for (let i = firstDay - 1; i >= 0; i--) {
        cells.push({
            day: prevMonthDays - i,
            inMonth: false,
            isToday: false
        })
    }

    for (let d = 1; d <= daysInMonth; d++) {
        const isToday = (
            year === refDate.getFullYear()
            && month === refDate.getMonth()
            && d === refDate.getDate()
        )
        cells.push({
            day: d,
            inMonth: true,
            isToday: isToday
        })
    }

    while (cells.length < GRID_CELL_COUNT) {
        cells.push({
            day: cells.length - firstDay - daysInMonth + 1,
            inMonth: false,
            isToday: false
        })
    }

    return cells
}
