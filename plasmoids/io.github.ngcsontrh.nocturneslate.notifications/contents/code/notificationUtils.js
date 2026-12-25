.pragma library
// @ts-check

/**
 * Pure formatting helpers for the Nocturne Slate Notifications plasmoid.
 * Zero Qt/KDE dependencies so it can be unit-tested or linted independently.
 */

/**
 * Formats a notification timestamp into a compact relative label for list cards
 * (e.g. "now", "2m ago", "18m ago", "1h ago", "3d ago").
 *
 * @param {Date | null | undefined} created Notification creation timestamp.
 * @param {Date | number} [nowRef] Reference current time.
 * @returns {string} Short relative time label.
 */
function formatRelativeShort(created, nowRef) {
    if (!created || isNaN(created.getTime ? created.getTime() : Number(created))) {
        return ""
    }
    const nowMs = (nowRef instanceof Date) ? nowRef.getTime() : (typeof nowRef === "number" ? nowRef : Date.now())
    const createdMs = created.getTime()
    const diffSec = Math.max(0, Math.floor((nowMs - createdMs) / 1000))
    if (diffSec < 60) return "now"
    const diffMin = Math.floor(diffSec / 60)
    if (diffMin < 60) return diffMin + "m ago"
    const diffHr = Math.floor(diffMin / 60)
    if (diffHr < 24) return diffHr + "h ago"
    const diffDay = Math.floor(diffHr / 24)
    return diffDay + "d ago"
}

/**
 * Formats a notification timestamp into a fuller relative label for detail view
 * (e.g. "just now", "2 minutes ago", "1 hour ago").
 *
 * @param {Date | null | undefined} created Notification creation timestamp.
 * @param {Date | number} [nowRef] Reference current time.
 * @returns {string} Long relative time label.
 */
function formatRelativeLong(created, nowRef) {
    if (!created || isNaN(created.getTime ? created.getTime() : Number(created))) {
        return ""
    }
    const nowMs = (nowRef instanceof Date) ? nowRef.getTime() : (typeof nowRef === "number" ? nowRef : Date.now())
    const createdMs = created.getTime()
    const diffSec = Math.max(0, Math.floor((nowMs - createdMs) / 1000))
    if (diffSec < 60) return "just now"
    const diffMin = Math.floor(diffSec / 60)
    if (diffMin === 1) return "1 minute ago"
    if (diffMin < 60) return diffMin + " minutes ago"
    const diffHr = Math.floor(diffMin / 60)
    if (diffHr === 1) return "1 hour ago"
    if (diffHr < 24) return diffHr + " hours ago"
    const diffDay = Math.floor(diffHr / 24)
    return diffDay === 1 ? "1 day ago" : diffDay + " days ago"
}

/**
 * Extracts a readable display label (filename or host/path) from a URL string.
 *
 * @param {string} url Raw URL or path string.
 * @returns {string} Short chip label.
 */
function formatUrlLabel(url) {
    const s = String(url || "").trim()
    if (!s) return ""
    const withoutQuery = s.split("?")[0].split("#")[0]
    const parts = withoutQuery.split("/").filter(Boolean)
    return parts.length > 0 ? decodeURIComponent(parts[parts.length - 1]) : s
}

/**
 * Normalizes parallel `actionNames` and `actionLabels` arrays from KDE NotificationManager
 * into an ordered list of `{ id, label }` objects.
 *
 * @param {string[] | null | undefined} names Action identifiers.
 * @param {string[] | null | undefined} labels Localized action labels.
 * @returns {Array<{ id: string, label: string }>} Normalized action list.
 */
function buildActions(names, labels) {
    if (!names || !names.length) return []
    const out = []
    for (let i = 0; i < names.length; i++) {
        const id = String(names[i] || "")
        if (!id || id === "default") continue
        const label = (labels && labels[i]) ? String(labels[i]) : id
        out.push({ id: id, label: label })
    }
    return out
}
