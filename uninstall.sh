#!/usr/bin/env bash
set -euo pipefail

RESET_THEME=false
if [[ "${1:-}" == "--reset" ]]; then
    RESET_THEME=true
fi

echo "Uninstalling Nocturne Slate (local ~/.local & ~/.config install)..."

if [[ "$RESET_THEME" == true ]]; then
    if command -v plasma-apply-lookandfeel >/dev/null 2>&1; then
        echo "[0/5] Switching back to default Breeze Dark theme..."
        plasma-apply-lookandfeel -a org.kde.breezedark.desktop || true
    fi
    if command -v kwriteconfig6 >/dev/null 2>&1; then
        kwriteconfig6 --file kdeglobals --group KDE --key widgetStyle Breeze || true
    fi
fi

echo "[1/5] Removing Color Schemes..."
rm -f "$HOME/.local/share/color-schemes/NocturneGlass.colors"
rm -f "$HOME/.local/share/color-schemes/NocturneGlassDark.colors"
rm -f "$HOME/.local/share/color-schemes/NocturneGlassLight.colors"
rm -f "$HOME/.local/share/color-schemes/NocturneSlateDark.colors"
rm -f "$HOME/.local/share/color-schemes/NocturneSlateLight.colors"

echo "[2/5] Removing Konsole colorschemes & profiles..."
rm -f "$HOME/.local/share/konsole/NocturneGlass.colorscheme"
rm -f "$HOME/.local/share/konsole/NocturneGlass.profile"
rm -f "$HOME/.local/share/konsole/NocturneGlassDark.colorscheme"
rm -f "$HOME/.local/share/konsole/NocturneGlassDark.profile"
rm -f "$HOME/.local/share/konsole/NocturneGlassLight.colorscheme"
rm -f "$HOME/.local/share/konsole/NocturneGlassLight.profile"
rm -f "$HOME/.local/share/konsole/NocturneSlateDark.colorscheme"
rm -f "$HOME/.local/share/konsole/NocturneSlateDark.profile"
rm -f "$HOME/.local/share/konsole/NocturneSlateLight.colorscheme"
rm -f "$HOME/.local/share/konsole/NocturneSlateLight.profile"

echo "[3/5] Removing Plasma Styles, Plasmoids & Global Themes..."
rm -rf "$HOME/.local/share/plasma/desktoptheme/nocturne-glass"
rm -rf "$HOME/.local/share/plasma/desktoptheme/nocturne-glass-dark"
rm -rf "$HOME/.local/share/plasma/desktoptheme/nocturne-glass-light"
rm -rf "$HOME/.local/share/plasma/desktoptheme/nocturne-slate-dark"
rm -rf "$HOME/.local/share/plasma/desktoptheme/nocturne-slate-light"
rm -rf "$HOME/.local/share/plasma/look-and-feel/org.custom.nocturneglass"
rm -rf "$HOME/.local/share/plasma/plasmoids/org.custom.nocturneglass.calendar"
rm -rf "$HOME/.local/share/plasma/plasmoids/org.custom.nocturneglass.weather"
rm -rf "$HOME/.local/share/plasma/look-and-feel/io.github.ngcsontrh.nocturneglass"
rm -rf "$HOME/.local/share/plasma/look-and-feel/io.github.ngcsontrh.nocturneglass.dark"
rm -rf "$HOME/.local/share/plasma/look-and-feel/io.github.ngcsontrh.nocturneglass.light"
rm -rf "$HOME/.local/share/plasma/plasmoids/io.github.ngcsontrh.nocturneglass.calendar"
rm -rf "$HOME/.local/share/plasma/plasmoids/io.github.ngcsontrh.nocturneglass.weather"
rm -rf "$HOME/.local/share/plasma/look-and-feel/io.github.ngcsontrh.nocturneslate.dark"
rm -rf "$HOME/.local/share/plasma/look-and-feel/io.github.ngcsontrh.nocturneslate.light"
rm -rf "$HOME/.local/share/plasma/plasmoids/io.github.ngcsontrh.nocturneslate.calendar"
rm -rf "$HOME/.local/share/plasma/plasmoids/io.github.ngcsontrh.nocturneslate.weather"
rm -rf "$HOME/.local/share/plasma/plasmoids/io.github.ngcsontrh.nocturneslate.notifications"
rm -rf "$HOME/.local/share/plasma/plasmoids/io.github.ngcsontrh.nocturneslate.control"

echo "[4/5] Removing local KDecoration3 plugin & environment.d config..."
rm -f "$HOME/.local/lib64/qt6/plugins/org.kde.kdecoration3/nocturneglass.so"
rm -f "$HOME/.local/lib/qt6/plugins/org.kde.kdecoration3/nocturneglass.so"
rm -f "$HOME/.local/lib64/qt6/plugins/org.kde.kdecoration3/nocturneslate.so"
rm -f "$HOME/.local/lib/qt6/plugins/org.kde.kdecoration3/nocturneslate.so"
rmdir --ignore-fail-on-non-empty "$HOME/.local/lib64/qt6/plugins/org.kde.kdecoration3" 2>/dev/null || true
rmdir --ignore-fail-on-non-empty "$HOME/.local/lib/qt6/plugins/org.kde.kdecoration3" 2>/dev/null || true
rm -f "$HOME/.config/environment.d/10-nocturneglass-kdeco.conf"
rm -f "$HOME/.config/environment.d/10-nocturneslate-kdeco.conf"

echo "[5/5] Clearing Plasma theme cache for nocturne-slate / nocturne-glass..."
rm -f "$HOME/.cache/plasma_theme_nocturne-glass"*.kcache
rm -f "$HOME/.cache/plasma_theme_nocturne-slate"*.kcache

# Warn if a system-wide copy exists (never runs sudo automatically)
for sys_so in \
    "/usr/lib64/qt6/plugins/org.kde.kdecoration3/nocturneglass.so" \
    "/usr/lib/qt6/plugins/org.kde.kdecoration3/nocturneglass.so" \
    "/usr/lib64/qt6/plugins/org.kde.kdecoration3/nocturneslate.so" \
    "/usr/lib/qt6/plugins/org.kde.kdecoration3/nocturneslate.so"; do
    if [[ -f "$sys_so" ]]; then
        echo ""
        echo "Warning: Found a system-wide plugin copy at: $sys_so"
        echo "Remove it manually with: sudo rm -f \"$sys_so\""
    fi
done

echo ""
echo "Uninstall complete!"
if [[ "$RESET_THEME" == false ]]; then
    echo "Tip: Run with --reset to switch back to Breeze Dark + Breeze widget style automatically,"
    echo "     or run: plasma-apply-lookandfeel -a org.kde.breezedark.desktop"
fi
echo "Log out and log back in (Wayland) so KWin drops the old QT_PLUGIN_PATH and plugin."
