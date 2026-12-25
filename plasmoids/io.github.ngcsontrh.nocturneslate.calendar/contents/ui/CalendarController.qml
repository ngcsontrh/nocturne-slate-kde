import QtQuick
import org.kde.plasma.clock as PlasmaClock
import org.kde.plasma.workspace.calendar as PlasmaCalendar
import "../code/calendarUtils.js" as CalendarUtils

/**
 * State controller for the Nocturne Slate Calendar plasmoid.
 * Delegates live clock, timezone, locale, and month grid state to KDE Plasma 6:
 * - `org.kde.plasma.clock.Clock` for wall-clock date/time & timezone tracking
 * - `org.kde.plasma.workspace.calendar.Calendar` for month grid, first day of week, & month names
 */
QtObject {
    id: controller

    /** Live KDE system clock tracking seconds and effective system timezone. */
    readonly property PlasmaClock.Clock systemClock: PlasmaClock.Clock {
        trackSeconds: true
    }

    /** KDE Plasma calendar model providing localized month grid and navigation. */
    readonly property PlasmaCalendar.Calendar calendarBackend: PlasmaCalendar.Calendar {
        days: 7
        weeks: 6
        firstDayOfWeek: controller.locale.firstDayOfWeek
        today: controller.systemClock.dateTime
    }

    /** Active system/KDE locale used for date, time, and weekday formatting. */
    readonly property var locale: Qt.locale()

    /** Current timestamp from KDE's system clock. */
    readonly property date nowDate: systemClock.dateTime
    /** Current calendar day from KDE's calendar backend. */
    readonly property date todayDate: calendarBackend.today
    /** Currently viewed 4-digit year (from KDE calendar backend). */
    readonly property int viewYear: calendarBackend.year
    /** Currently viewed 1-based month number (1 = Jan, 12 = Dec). */
    readonly property int viewMonth: calendarBackend.month
    /** Localized name of the currently viewed month (from KDE calendar backend). */
    readonly property string monthName: calendarBackend.monthName
    /** Currently displayed month/year title (e.g. "December 2026"). */
    readonly property string monthYearLabel: calendarBackend.monthName + " " + calendarBackend.year
    /** Abbreviated timezone code from KDE's system clock (e.g. "UTC", "ICT"). */
    readonly property string timeZoneCode: systemClock.timeZoneCode

    /** Whether the calendar grid section of the taskbar flyout is expanded. */
    property bool calendarExpanded: true

    /** Localized short weekday labels starting at KDE's `firstDayOfWeek`. */
    readonly property var weekdays: CalendarUtils.buildWeekdays(
        calendarBackend.firstDayOfWeek,
        function(weekday) {
            return controller.locale.dayName(weekday, Locale.ShortFormat)
        }
    )

    /** KDE `DaysModel` containing the 6x7 day cells for the viewed month. */
    readonly property var daysModel: calendarBackend.daysModel

    /** True when the viewed month contains today's date. */
    readonly property bool isCurrentMonth:
        controller.systemClock.valid
        && controller.calendarBackend.year === controller.systemClock.dateTime.getFullYear()
        && controller.calendarBackend.month === (controller.systemClock.dateTime.getMonth() + 1)

    Component.onCompleted: {
        controller.calendarBackend.updateData()
    }

    /**
     * Checks whether a `DaysModel` cell matches today's date.
     * @param {number} year 4-digit year.
     * @param {number} month 1-based month number.
     * @param {number} day Day of month (1-31).
     * @returns {boolean} True when the cell represents today.
     */
    function isTodayCell(year, month, day) {
        return CalendarUtils.isSameDay(year, month, day, controller.todayDate)
    }

    /**
     * Formats a time value using KDE's active locale (`hh:mm` or locale 12h/24h format).
     * @param {date} dateValue Date/time instance from `systemClock.dateTime`.
     * @returns {string} Locale-formatted time without seconds.
     */
    function formatTime(dateValue) {
        return dateValue.toLocaleTimeString(controller.locale, Locale.ShortFormat)
    }

    /**
     * Formats a compact date string using KDE's active locale (e.g. `12/25/26` or `25/12/2026`).
     * @param {date} dateValue Date instance from `systemClock.dateTime`.
     * @returns {string} Locale-formatted short date.
     */
    function formatShortDate(dateValue) {
        return dateValue.toLocaleDateString(controller.locale, Locale.ShortFormat)
    }

    /**
     * Formats a full localized date string using KDE's active locale.
     * @param {date} dateValue Date instance from `systemClock.dateTime`.
     * @returns {string} Locale-formatted long date.
     */
    function formatLongDate(dateValue) {
        return dateValue.toLocaleDateString(controller.locale, Locale.LongFormat)
    }

    /**
     * Formats the localized weekday name for `dateValue`.
     * @param {date} dateValue Date instance from `systemClock.dateTime`.
     * @returns {string} Locale-formatted full weekday name.
     */
    function formatWeekday(dateValue) {
        return controller.locale.dayName(dateValue.getDay(), Locale.LongFormat)
    }

    /**
     * Formats hours and minutes according to the system locale clock format.
     * @param {date} dateValue Date/time instance from `systemClock.dateTime`.
     * @returns {string} Hours:minutes string.
     */
    function formatHourMinute(dateValue) {
        return Qt.formatTime(dateValue, controller.locale.timeFormat(Locale.ShortFormat).replace(/:ss|\s*[aApP][mM]/g, "").trim())
    }

    /**
     * Formats two-digit seconds from `systemClock.dateTime`.
     * @param {date} dateValue Date/time instance.
     * @returns {string} Seconds string (e.g. "07").
     */
    function formatSeconds(dateValue) {
        return Qt.formatTime(dateValue, "ss")
    }

    /**
     * Moves the calendar grid view forward or backward by `delta` months via KDE backend.
     * @param {number} delta Month offset (-1 for previous month, +1 for next month).
     */
    function shiftMonth(delta) {
        if (delta < 0) {
            calendarBackend.previousMonth()
        } else if (delta > 0) {
            calendarBackend.nextMonth()
        }
    }

    /** Jumps the calendar grid view back to today's month via KDE backend. */
    function resetToToday() {
        calendarBackend.resetToToday()
    }

    /** Toggles visibility of the expandable calendar grid section on taskbar flyout. */
    function toggleCalendarExpanded() {
        controller.calendarExpanded = !controller.calendarExpanded
    }
}
