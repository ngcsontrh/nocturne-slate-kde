#!/usr/bin/env bash
set -euo pipefail

RESET_THEME=false
if [[ "${1:-}" == "--reset" ]]; then
    RESET_THEME=true
fi

echo "Uninstalling Nocturne Glass (local ~/.local & ~/.config install)..."

if [[ "$RESET_THEME" == true ]]; then
    if command -v plasma-apply-lookandfeel >/dev/null 2>&1; then
        echo "[0/6] Switching back to default Breeze Dark theme..."
        plasma-apply-lookandfeel -a org.kde.breezedark.desktop || true
    fi
    if command -v kwriteconfig6 >/dev/null 2>&1; then
        kwriteconfig6 --file kdeglobals --group KDE --key widgetStyle Breeze || true
    fi
fi

echo "[1/6] Removing Color Schemes..."
rm -f "$HOME/.local/share/color-schemes/NocturneGlass.colors"
rm -f "$HOME/.local/share/color-schemes/NocturneGlassLight.colors"

echo "[2/6] Removing Konsole colorschemes & profiles..."
rm -f "$HOME/.local/share/konsole/NocturneGlass.colorscheme"
rm -f "$HOME/.local/share/konsole/NocturneGlass.profile"
rm -f "$HOME/.local/share/konsole/NocturneGlassLight.colorscheme"
rm -f "$HOME/.local/share/konsole/NocturneGlassLight.profile"

echo "[3/6] Removing Plasma Styles, Plasmoids & Global Themes..."
rm -rf "$HOME/.local/share/plasma/desktoptheme/nocturne-glass"
rm -rf "$HOME/.local/share/plasma/desktoptheme/nocturne-glass-light"
rm -rf "$HOME/.local/share/plasma/look-and-feel/org.custom.nocturneglass"
rm -rf "$HOME/.local/share/plasma/plasmoids/org.custom.nocturneglass.calendar"
rm -rf "$HOME/.local/share/plasma/plasmoids/org.custom.nocturneglass.weather"
rm -rf "$HOME/.local/share/plasma/look-and-feel/io.github.ngcsontrh.nocturneglass"
rm -rf "$HOME/.local/share/plasma/look-and-feel/io.github.ngcsontrh.nocturneglass.light"
rm -rf "$HOME/.local/share/plasma/plasmoids/io.github.ngcsontrh.nocturneglass.calendar"
rm -rf "$HOME/.local/share/plasma/plasmoids/io.github.ngcsontrh.nocturneglass.weather"

echo "[4/6] Removing Kvantum themes & active reference..."
rm -rf "$HOME/.config/Kvantum/NocturneGlass" "$HOME/.config/Kvantum/NocturneGlassLight"
if [[ -f "$HOME/.config/Kvantum/kvantum.kvconfig" ]] && grep -qE '^theme=NocturneGlass(Light)?$' "$HOME/.config/Kvantum/kvantum.kvconfig"; then
    rm -f "$HOME/.config/Kvantum/kvantum.kvconfig"
fi
rmdir --ignore-fail-on-non-empty "$HOME/.config/Kvantum" 2>/dev/null || true

echo "[5/6] Removing local KDecoration3 plugin & environment.d config..."
rm -f "$HOME/.local/lib64/qt6/plugins/org.kde.kdecoration3/nocturneglass.so"
rm -f "$HOME/.local/lib/qt6/plugins/org.kde.kdecoration3/nocturneglass.so"
rmdir --ignore-fail-on-non-empty "$HOME/.local/lib64/qt6/plugins/org.kde.kdecoration3" 2>/dev/null || true
rmdir --ignore-fail-on-non-empty "$HOME/.local/lib/qt6/plugins/org.kde.kdecoration3" 2>/dev/null || true
rm -f "$HOME/.config/environment.d/10-nocturneglass-kdeco.conf"

echo "[6/6] Clearing Plasma theme cache for nocturne-glass..."
rm -f "$HOME/.cache/plasma_theme_nocturne-glass"*.kcache

# Warn if a system-wide copy exists (never runs sudo automatically)
for sys_so in \
    "/usr/lib64/qt6/plugins/org.kde.kdecoration3/nocturneglass.so" \
    "/usr/lib/qt6/plugins/org.kde.kdecoration3/nocturneglass.so"; do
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
