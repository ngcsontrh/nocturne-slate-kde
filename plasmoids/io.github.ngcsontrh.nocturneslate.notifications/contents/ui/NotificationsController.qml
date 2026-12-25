import QtQuick
import org.kde.notificationmanager as NotificationManager
import "../code/notificationUtils.js" as NotificationUtils

/**
 * State controller for the Nocturne Slate Notifications plasmoid.
 * Uses KDE Plasma 6's `org.kde.notificationmanager.Notifications` model directly
 * for listing, dismissing, clearing, invoking actions, and replying to notifications.
 */
QtObject {
    id: controller

    /** Live KDE Plasma 6 notifications model. */
    readonly property NotificationManager.Notifications model: NotificationManager.Notifications {
        showNotifications: true
        showJobs: false
        showExpired: true
        showDismissed: false
        sortMode: NotificationManager.Notifications.SortByDate
        groupMode: NotificationManager.Notifications.GroupDisabled
    }

    /** Total count of notifications currently shown in the list. */
    readonly property int totalCount: model.count
    /** Unread notifications count reported by KDE NotificationManager. */
    readonly property int unreadCount: model.unreadNotificationsCount
    /** Badge count shown in the header and compact panel representation. */
    readonly property int badgeCount: unreadCount > 0 ? unreadCount : totalCount

    /** Snapshot of the currently opened notification detail item, or null in list view. */
    property var selectedItem: null
    /** Whether the inline reply text field is expanded in the detail view. */
    property bool replyOpen: false
    /** Periodic clock reference used to keep relative timestamps fresh. */
    property double nowMs: Date.now()

    /** Refreshes relative timestamp labels every 30 seconds. */
    readonly property Timer timeTickTimer: Timer {
        interval: 30000
        running: true
        repeat: true
        onTriggered: controller.nowMs = Date.now()
    }

    /** Formats a short relative timestamp (e.g. "2m ago"). */
    function formatRelativeShort(created) {
        return NotificationUtils.formatRelativeShort(created, controller.nowMs)
    }

    /** Formats a long relative timestamp (e.g. "2 minutes ago"). */
    function formatRelativeLong(created) {
        return NotificationUtils.formatRelativeLong(created, controller.nowMs)
    }

    /** Extracts a readable display label from a URL/attachment string. */
    function formatUrlLabel(url) {
        return NotificationUtils.formatUrlLabel(url)
    }

    /** Opens the detail view for the given notification snapshot. */
    function openDetail(item) {
        controller.selectedItem = item
        controller.replyOpen = false
    }

    /** Returns from the detail view back to the notifications list. */
    function closeDetail() {
        controller.selectedItem = null
        controller.replyOpen = false
    }

    /** Dismisses/closes a single notification at row `rowIndex`. */
    function closeAt(rowIndex) {
        if (rowIndex < 0 || rowIndex >= model.count) {
            return
        }
        const idx = model.index(rowIndex, 0)
        if (controller.selectedItem && controller.selectedItem.rowIndex === rowIndex) {
            controller.closeDetail()
        }
        model.close(idx)
    }

    /** Closes the currently viewed notification in detail view and navigates back. */
    function closeSelected() {
        if (!controller.selectedItem) {
            return
        }
        const targetRow = controller.selectedItem.rowIndex
        controller.closeDetail()
        if (targetRow >= 0 && targetRow < model.count) {
            model.close(model.index(targetRow, 0))
        }
    }

    /** Clears all expired/closable notifications via KDE NotificationManager. */
    function clearAll() {
        controller.closeDetail()
        model.clear(NotificationManager.Notifications.ClearExpired)
        for (let i = model.count - 1; i >= 0; i--) {
            model.close(model.index(i, 0))
        }
    }

    /** Invokes the notification's default action (e.g. open app). */
    function invokeDefault(rowIndex) {
        if (rowIndex < 0 || rowIndex >= model.count) {
            return
        }
        model.invokeDefaultAction(model.index(rowIndex, 0), NotificationManager.Notifications.Close)
        if (controller.selectedItem && controller.selectedItem.rowIndex === rowIndex) {
            controller.closeDetail()
        }
    }

    /** Invokes a specific named action button on a notification. */
    function invokeAction(rowIndex, actionId) {
        if (rowIndex < 0 || rowIndex >= model.count || !actionId) {
            return
        }
        model.invokeAction(model.index(rowIndex, 0), actionId, NotificationManager.Notifications.Close)
        if (controller.selectedItem && controller.selectedItem.rowIndex === rowIndex) {
            controller.closeDetail()
        }
    }

    /** Sends an inline reply to the notification via KDE NotificationManager. */
    function sendReply(rowIndex, text) {
        const msg = String(text || "").trim()
        if (rowIndex < 0 || rowIndex >= model.count || msg.length === 0) {
            return
        }
        model.reply(model.index(rowIndex, 0), msg, NotificationManager.Notifications.Close)
        controller.closeDetail()
    }
}
