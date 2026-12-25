.pragma library
// @ts-check

/**
 * Pure helpers for parsing KDE `kscreen-doctor -j` output and building
 * display layout commands (`extend-right`, `extend-left`, `mirror`, `primary`, `external`).
 */

/**
 * Parses `kscreen-doctor -j` JSON output into connected output descriptors.
 * @param {string} jsonText Raw stdout from `kscreen-doctor -j`.
 * @returns {Array<{ name: string, width: number, height: number, scale: number, priority: number, enabled: boolean }>}
 */
function parseOutputs(jsonText) {
    try {
        const data = JSON.parse(jsonText || "{}")
        const outputs = data.outputs || []
        const result = []
        for (let i = 0; i < outputs.length; i++) {
            const o = outputs[i]
            if (!o.connected) continue
            const mode = (o.modes || []).find(function(m) { return m.id === o.currentModeId })
                || (o.modes && o.modes[0])
                || null
            const size = (mode && mode.size) ? mode.size : { width: 1920, height: 1080 }
            result.push({
                name: String(o.name || ""),
                width: Number(size.width || 1920),
                height: Number(size.height || 1080),
                scale: Number(o.scale || 1),
                priority: Number(o.priority || 99),
                enabled: Boolean(o.enabled)
            })
        }
        result.sort(function(a, b) { return a.priority - b.priority })
        return result
    } catch (e) {
        return []
    }
}

/**
 * Builds a `kscreen-doctor` command string for the requested multi-display layout mode.
 * @param {Array<{ name: string, width: number, height: number, scale: number }>} outputs Connected outputs sorted by priority.
 * @param {string} mode One of: `"extend-right"`, `"extend-left"`, `"mirror"`, `"primary"`, `"external"`.
 * @returns {string} Shell command ready for `Plasma5Support` executable engine, or empty string if < 2 outputs.
 */
function buildDisplayLayoutCommand(outputs, mode) {
    if (!outputs || outputs.length < 2) {
        return ""
    }
    const primary = outputs[0]
    const secondary = outputs[1]
    const pw = Math.round(primary.width / Math.max(0.5, primary.scale))
    const sw = Math.round(secondary.width / Math.max(0.5, secondary.scale))

    if (mode === "extend-right") {
        return "kscreen-doctor output." + primary.name + ".enable output." + primary.name + ".position.0,0"
            + " output." + secondary.name + ".enable output." + secondary.name + ".position." + pw + ",0"
    }
    if (mode === "extend-left") {
        return "kscreen-doctor output." + secondary.name + ".enable output." + secondary.name + ".position.0,0"
            + " output." + primary.name + ".enable output." + primary.name + ".position." + sw + ",0"
    }
    if (mode === "mirror") {
        return "kscreen-doctor output." + primary.name + ".enable output." + primary.name + ".position.0,0"
            + " output." + secondary.name + ".enable output." + secondary.name + ".position.0,0"
    }
    if (mode === "primary") {
        return "kscreen-doctor output." + primary.name + ".enable output." + primary.name + ".position.0,0"
            + " output." + secondary.name + ".disable"
    }
    if (mode === "external") {
        return "kscreen-doctor output." + primary.name + ".disable"
            + " output." + secondary.name + ".enable output." + secondary.name + ".position.0,0"
    }
    return ""
}
