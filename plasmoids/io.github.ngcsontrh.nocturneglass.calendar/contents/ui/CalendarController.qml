import QtQuick
import "../code/calendarUtils.js" as CalendarUtils

/**
 * State and timer controller for the Nocturne Glass Calendar plasmoid.
 * Manages the live clock, viewed month navigation, flyout expansion state,
 * and the focus countdown timer.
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
    /** Whether the calendar grid section of the flyout is expanded. */
    property bool calendarExpanded: true

    // Focus timer state
    /** Configured focus session length in minutes (5–180). */
    property int focusMinutes: CalendarUtils.DEFAULT_FOCUS_MINUTES
    /** Remaining seconds in the active focus countdown. */
    property int remainingSeconds: CalendarUtils.DEFAULT_FOCUS_MINUTES * 60
    /** True while the focus countdown is actively ticking. */
    property bool timerRunning: false

    // Derived view data (monthDays only recomputes when month/year or calendar day changes)
    /** Weekday column headers starting on Sunday. */
    readonly property var weekdays: CalendarUtils.WEEKDAYS
    /** Array of 42 CalendarCell objects for the currently viewed month. */
    readonly property var monthDays: CalendarUtils.buildMonthDays(viewYear, viewMonth, todayDate)
    /** First day of the currently viewed month, used for formatting the month/year header. */
    readonly property date viewedMonthDate: new Date(viewYear, viewMonth, 1)
    /** Formatted remaining countdown string ("M:SS"). */
    readonly property string formattedCountdown: CalendarUtils.formatCountdown(remainingSeconds)

    /** Internal 1-second timer driving both the clock label and focus countdown. */
    readonly property Timer tickTimer: Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: controller.handleTick()
    }

    /**
     * Advances the live clock, refreshes `todayDate` on midnight rollover,
     * and decrements the focus countdown when running.
     */
    function handleTick() {
        const current = new Date()
        controller.nowDate = current
        if (CalendarUtils.dateKey(current) !== CalendarUtils.dateKey(controller.todayDate)) {
            controller.todayDate = current
        }

        if (!controller.timerRunning) {
            return
        }

        if (controller.remainingSeconds > 0) {
            controller.remainingSeconds -= 1
        } else {
            controller.timerRunning = false
            controller.remainingSeconds = controller.focusMinutes * 60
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

    /** Toggles visibility of the expandable calendar grid section. */
    function toggleCalendarExpanded() {
        controller.calendarExpanded = !controller.calendarExpanded
    }

    /**
     * Adjusts the configured focus duration while stopped, clamped to allowed bounds.
     * @param {number} delta Change in minutes (positive or negative).
     */
    function adjustFocusMinutes(delta) {
        if (controller.timerRunning) {
            return
        }
        const next = CalendarUtils.clampFocusMinutes(controller.focusMinutes + delta)
        if (next !== controller.focusMinutes) {
            controller.focusMinutes = next
            controller.remainingSeconds = next * 60
        }
    }

    /** Decreases the focus session duration by one step (`FOCUS_STEP_MINUTES`). */
    function decreaseFocusMinutes() {
        adjustFocusMinutes(-CalendarUtils.FOCUS_STEP_MINUTES)
    }

    /** Increases the focus session duration by one step (`FOCUS_STEP_MINUTES`). */
    function increaseFocusMinutes() {
        adjustFocusMinutes(CalendarUtils.FOCUS_STEP_MINUTES)
    }

    /** Starts the focus countdown from `focusMinutes`, or stops and resets it when running. */
    function toggleTimer() {
        if (controller.timerRunning) {
            controller.timerRunning = false
            controller.remainingSeconds = controller.focusMinutes * 60
        } else {
            controller.remainingSeconds = controller.focusMinutes * 60
            controller.timerRunning = true
        }
    }
}
