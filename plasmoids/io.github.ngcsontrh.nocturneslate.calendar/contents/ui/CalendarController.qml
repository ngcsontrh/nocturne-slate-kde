import QtQuick
import "../code/calendarUtils.js" as CalendarUtils

/**
 * State controller for the Nocturne Slate Calendar plasmoid.
 * Manages the live clock, viewed month navigation, and panel flyout expansion state.
 */
QtObject {
    id: controller

    // Live clock & calendar view state
    /** Current wall-clock timestamp, updated once per second. */
    property date nowDate: new Date()
    /** Calendar day used for highlighting "today"; only updated on midnight rollover. */
    property date todayDate: new Date()
    /** Currently viewed 4-digit year in the month grid. */
    property int viewYear: new Date().getFullYear()
    /** Currently viewed zero-based month index (0 = Jan, 11 = Dec). */
    property int viewMonth: new Date().getMonth()
    /** Whether the calendar grid section of the taskbar flyout is expanded. */
    property bool calendarExpanded: true

    // Derived view data (monthDays only recomputes when month/year or calendar day changes)
    /** Weekday column headers starting on Sunday. */
    readonly property var weekdays: CalendarUtils.WEEKDAYS
    /** Array of 42 CalendarCell objects for the currently viewed month. */
    readonly property var monthDays: CalendarUtils.buildMonthDays(viewYear, viewMonth, todayDate)
    /** First day of the currently viewed month, used for formatting the month/year header. */
    readonly property date viewedMonthDate: new Date(viewYear, viewMonth, 1)

    /** Internal 1-second timer driving the live clock label and midnight rollover. */
    readonly property Timer tickTimer: Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: controller.handleTick()
    }

    /**
     * Advances the live clock and refreshes `todayDate` on midnight rollover.
     */
    function handleTick() {
        const current = new Date()
        controller.nowDate = current
        if (CalendarUtils.dateKey(current) !== CalendarUtils.dateKey(controller.todayDate)) {
            controller.todayDate = current
        }
    }

    /**
     * Moves the calendar grid view forward or backward by `delta` months.
     * @param {number} delta Month offset (e.g. -1 for previous month, +1 for next month).
     */
    function shiftMonth(delta) {
        const next = CalendarUtils.shiftMonth(controller.viewYear, controller.viewMonth, delta)
        controller.viewYear = next.year
        controller.viewMonth = next.month
    }

    /** Jumps the calendar grid view back to the month containing `nowDate`. */
    function resetToToday() {
        controller.viewYear = controller.nowDate.getFullYear()
        controller.viewMonth = controller.nowDate.getMonth()
    }

    /** Toggles visibility of the expandable calendar grid section on taskbar flyout. */
    function toggleCalendarExpanded() {
        controller.calendarExpanded = !controller.calendarExpanded
    }
}
