import QtQuick

/**
 * Adaptive palette tokens for the Nocturne Slate Weather plasmoid.
 * Automatically switches between dark smoked-slate glass and light frosted slate
 * based on `isLight` (bound from `Kirigami.Theme.backgroundColor` in `main.qml`).
 */
QtObject {
    /** True when the active Plasma/KDE color scheme uses a light background. */
    property bool isLight: false

    readonly property color accentCyan: isLight ? "#0891b2" : "#00e5ff"
    readonly property color accentSky: isLight ? "#0284c7" : "#38bdf8"
    readonly property color textPrimary: isLight ? "#0f172a" : "#eef2f6"
    readonly property color textMuted: isLight ? "#475569" : "#9ca7b4"
    readonly property color iconPrimary: isLight ? "#1e293b" : "#eaf4ff"
    readonly property color errorColor: isLight ? "#dc2626" : "#f87171"
    readonly property color hairline: isLight ? Qt.rgba(0.06, 0.09, 0.16, 0.12) : Qt.rgba(1, 1, 1, 0.11)
    readonly property color cardBorder: isLight ? Qt.rgba(0.06, 0.09, 0.16, 0.11) : Qt.rgba(1, 1, 1, 0.10)
    readonly property color dropBorder: isLight ? Qt.rgba(0.06, 0.09, 0.16, 0.16) : Qt.rgba(1, 1, 1, 0.16)
    readonly property color cardBg: isLight ? Qt.rgba(1, 1, 1, 0.55) : Qt.rgba(1, 1, 1, 0.055)
    readonly property color barTrackBg: isLight ? Qt.rgba(0.06, 0.09, 0.16, 0.12) : Qt.rgba(1, 1, 1, 0.12)
    readonly property color inputBg: isLight ? Qt.rgba(1, 1, 1, 0.72) : Qt.rgba(0.05, 0.065, 0.085, 0.48)
    readonly property color placeholderText: isLight ? Qt.rgba(0.28, 0.35, 0.45, 0.65) : Qt.rgba(0.54, 0.65, 0.76, 0.72)
    readonly property color dropBg: isLight ? "#f1f5f9" : "#1a2029"
    readonly property color accentHoverBg: isLight ? Qt.rgba(0.031, 0.569, 0.698, 0.14) : Qt.rgba(0.0, 0.898, 1.0, 0.18)
    readonly property color dropdownHoverBg: isLight ? Qt.rgba(0.031, 0.569, 0.698, 0.12) : Qt.rgba(0.0, 0.898, 1.0, 0.16)
    readonly property color compactHoverBg: isLight ? Qt.rgba(0.031, 0.569, 0.698, 0.10) : Qt.rgba(0.0, 0.898, 1.0, 0.10)
    readonly property color compactActiveBg: isLight ? Qt.rgba(0.031, 0.569, 0.698, 0.16) : Qt.rgba(0.0, 0.898, 1.0, 0.16)
    readonly property color compactBorder: isLight ? Qt.rgba(0.031, 0.569, 0.698, 0.36) : Qt.rgba(0.0, 0.898, 1.0, 0.32)
}
