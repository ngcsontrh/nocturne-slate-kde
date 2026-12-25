.pragma library
// @ts-check

/**
 * Pure helper utilities for formatting weekday headers and matching calendar dates
 * returned by KDE Plasma's `org.kde.plasma.workspace.calendar` backend.
 */

/**
 * Builds an ordered 7-entry array of localized weekday labels starting at `firstDayOfWeek`.
 *
 * @param {number} firstDayOfWeek First day index (0 = Sunday, 1 = Monday, ..., 6 = Saturday).
 * @param {(weekday: number) => string} dayNameFn Locale-aware formatter (e.g. `Qt.locale().dayName`).
 * @returns {string[]} Localized short weekday labels in display order.
 */
function buildWeekdays(firstDayOfWeek, dayNameFn) {
    /** @type {string[]} */
    const labels = []
    for (let i = 0; i < 7; i++) {
        labels.push(dayNameFn((firstDayOfWeek + i) % 7))
    }
    return labels
}

/**
 * Checks whether a 1-based `(year, month, day)` tuple from KDE's `DaysModel` matches `refDate`.
 *
 * @param {number} year 4-digit calendar year.
 * @param {number} month 1-based month number (1 = January, 12 = December).
 * @param {number} day Day of month (1-31).
 * @param {Date} refDate Reference date from `org.kde.plasma.clock`.
 * @returns {boolean} True when all date components match.
 */
function isSameDay(year, month, day, refDate) {
    return (
        year === refDate.getFullYear()
        && month === (refDate.getMonth() + 1)
        && day === refDate.getDate()
    )
}

/**
 * Checks whether a 1-based `(year, month)` pair matches the month of `refDate`.
 *
 * @param {number} year 4-digit calendar year.
 * @param {number} month 1-based month number (1 = January, 12 = December).
 * @param {Date} refDate Reference date from `org.kde.plasma.clock`.
 * @returns {boolean} True when year and month match.
 */
function isSameMonth(year, month, refDate) {
    return (
        year === refDate.getFullYear()
        && month === (refDate.getMonth() + 1)
    )
}
