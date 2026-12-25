import QtQuick

/**
 * Adaptive palette tokens for the Nocturne Slate Calendar plasmoid.
 * Automatically switches between dark smoked-slate glass and light frosted slate
 * based on `isLight` (bound from `Kirigami.Theme.backgroundColor` in `main.qml`).
 */
QtObject {
    /** True when the active Plasma/KDE color scheme uses a light background. */
    property bool isLight: false

    readonly property color accentCyan: isLight ? "#0891b2" : "#00e5ff"
    readonly property color textPrimary: isLight ? "#0f172a" : "#eef2f6"
    readonly property color textMuted: isLight ? "#475569" : "#9ca7b4"
    readonly property color iconPrimary: isLight ? "#1e293b" : "#eaf4ff"
    readonly property color todayText: isLight ? "#ffffff" : "#04121f"
    readonly property color outOfMonthText: isLight ? Qt.rgba(0.28, 0.35, 0.45, 0.45) : Qt.rgba(0.54, 0.65, 0.76, 0.45)
    readonly property color hairline: isLight ? Qt.rgba(0.06, 0.09, 0.16, 0.12) : Qt.rgba(1, 1, 1, 0.11)
    readonly property color pillBg: isLight ? Qt.rgba(0.06, 0.09, 0.16, 0.06) : Qt.rgba(1, 1, 1, 0.07)
    readonly property color subtleBg: isLight ? Qt.rgba(0.06, 0.09, 0.16, 0.04) : Qt.rgba(1, 1, 1, 0.05)
    readonly property color hoverBg: isLight ? Qt.rgba(0.06, 0.09, 0.16, 0.08) : Qt.rgba(1, 1, 1, 0.10)
    readonly property color dayHoverBg: isLight ? Qt.rgba(0.06, 0.09, 0.16, 0.07) : Qt.rgba(1, 1, 1, 0.08)
    readonly property color stepperHoverBg: isLight ? Qt.rgba(0.06, 0.09, 0.16, 0.10) : Qt.rgba(1, 1, 1, 0.12)
    readonly property color accentHoverBg: isLight ? Qt.rgba(0.031, 0.569, 0.698, 0.16) : Qt.rgba(0.0, 0.898, 1.0, 0.20)
    readonly property color accentActiveBg: isLight ? Qt.rgba(0.031, 0.569, 0.698, 0.20) : Qt.rgba(0.0, 0.898, 1.0, 0.22)
    readonly property color cardBorder: isLight ? Qt.rgba(0.06, 0.09, 0.16, 0.11) : Qt.rgba(1, 1, 1, 0.10)
    readonly property color cardBg: isLight ? Qt.rgba(1, 1, 1, 0.55) : Qt.rgba(1, 1, 1, 0.055)
    readonly property color barTrackBg: isLight ? Qt.rgba(0.06, 0.09, 0.16, 0.12) : Qt.rgba(1, 1, 1, 0.12)
    readonly property color compactHoverBg: isLight ? Qt.rgba(0.031, 0.569, 0.698, 0.10) : Qt.rgba(0.0, 0.898, 1.0, 0.10)
    readonly property color compactActiveBg: isLight ? Qt.rgba(0.031, 0.569, 0.698, 0.16) : Qt.rgba(0.0, 0.898, 1.0, 0.16)
    readonly property color compactBorder: isLight ? Qt.rgba(0.031, 0.569, 0.698, 0.36) : Qt.rgba(0.0, 0.898, 1.0, 0.32)
}
