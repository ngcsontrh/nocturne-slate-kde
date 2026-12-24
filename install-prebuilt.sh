#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PREBUILT_SO="$ROOT_DIR/prebuilt/linux-x86_64/nocturneglass.so"

if [[ ! -f "$PREBUILT_SO" ]]; then
    echo "Error: Prebuilt plugin not found at $PREBUILT_SO" >&2
    exit 1
fi

echo "[1/4] Installing Color Schemes (Dark & Light)..."
mkdir -p "$HOME/.local/share/color-schemes"
rm -f "$HOME/.local/share/color-schemes/NocturneGlass.colors"
cp -f "$ROOT_DIR/color-schemes/NocturneGlassDark.colors" "$HOME/.local/share/color-schemes/"
cp -f "$ROOT_DIR/color-schemes/NocturneGlassLight.colors" "$HOME/.local/share/color-schemes/"

echo "[2/4] Installing Konsole colorschemes & profiles..."
mkdir -p "$HOME/.local/share/konsole"
rm -f "$HOME/.local/share/konsole/NocturneGlass.colorscheme" \
      "$HOME/.local/share/konsole/NocturneGlass.profile"
cp -f "$ROOT_DIR/konsole/NocturneGlassDark.colorscheme" "$HOME/.local/share/konsole/"
cp -f "$ROOT_DIR/konsole/NocturneGlassDark.profile" "$HOME/.local/share/konsole/"
cp -f "$ROOT_DIR/konsole/NocturneGlassLight.colorscheme" "$HOME/.local/share/konsole/"
cp -f "$ROOT_DIR/konsole/NocturneGlassLight.profile" "$HOME/.local/share/konsole/"

echo "[3/4] Installing Plasma Styles, Plasmoids & Global Themes..."
mkdir -p "$HOME/.local/share/plasma/desktoptheme" "$HOME/.local/share/plasma/look-and-feel" "$HOME/.local/share/plasma/plasmoids"
rm -rf "$HOME/.local/share/plasma/desktoptheme/nocturne-glass" \
       "$HOME/.local/share/plasma/desktoptheme/nocturne-glass-dark" \
       "$HOME/.local/share/plasma/desktoptheme/nocturne-glass-light" \
       "$HOME/.local/share/plasma/look-and-feel/org.custom.nocturneglass" \
       "$HOME/.local/share/plasma/plasmoids/org.custom.nocturneglass.calendar" \
       "$HOME/.local/share/plasma/plasmoids/org.custom.nocturneglass.weather" \
       "$HOME/.local/share/plasma/look-and-feel/io.github.ngcsontrh.nocturneglass" \
       "$HOME/.local/share/plasma/look-and-feel/io.github.ngcsontrh.nocturneglass.dark" \
       "$HOME/.local/share/plasma/look-and-feel/io.github.ngcsontrh.nocturneglass.light" \
       "$HOME/.local/share/plasma/plasmoids/io.github.ngcsontrh.nocturneglass.calendar" \
       "$HOME/.local/share/plasma/plasmoids/io.github.ngcsontrh.nocturneglass.weather"
cp -r "$ROOT_DIR/plasma-style/nocturne-glass-dark" "$HOME/.local/share/plasma/desktoptheme/"
cp -r "$ROOT_DIR/plasma-style/nocturne-glass-light" "$HOME/.local/share/plasma/desktoptheme/"
cp -r "$ROOT_DIR/look-and-feel/io.github.ngcsontrh.nocturneglass.dark" "$HOME/.local/share/plasma/look-and-feel/"
cp -r "$ROOT_DIR/look-and-feel/io.github.ngcsontrh.nocturneglass.light" "$HOME/.local/share/plasma/look-and-feel/"
cp -r "$ROOT_DIR/plasmoids/io.github.ngcsontrh.nocturneglass.calendar" "$HOME/.local/share/plasma/plasmoids/"
cp -r "$ROOT_DIR/plasmoids/io.github.ngcsontrh.nocturneglass.weather" "$HOME/.local/share/plasma/plasmoids/"

if command -v kwriteconfig6 >/dev/null 2>&1; then
    kwriteconfig6 --file kdeglobals --group KDE --key widgetStyle Breeze
fi

echo "[4/4] Installing prebuilt KDecoration3 plugin locally (~/.local, no sudo)..."
if [[ -d /usr/lib64/qt6/plugins ]]; then
    LOCAL_PLUGIN_ROOT="$HOME/.local/lib64/qt6/plugins"
    SYS_PLUGIN_ROOT="/usr/lib64/qt6/plugins"
else
    LOCAL_PLUGIN_ROOT="$HOME/.local/lib/qt6/plugins"
    SYS_PLUGIN_ROOT="/usr/lib/qt6/plugins"
fi

mkdir -p "$LOCAL_PLUGIN_ROOT/org.kde.kdecoration3" "$HOME/.config/environment.d"
install -m 0755 "$PREBUILT_SO" "$LOCAL_PLUGIN_ROOT/org.kde.kdecoration3/nocturneglass.so"
printf 'QT_PLUGIN_PATH=%s:%s\n' "$LOCAL_PLUGIN_ROOT" "$SYS_PLUGIN_ROOT" > "$HOME/.config/environment.d/10-nocturneglass-kdeco.conf"

echo ""
echo "Done! Log out and log back in (Wayland), then apply:"
echo "  plasma-apply-lookandfeel -a io.github.ngcsontrh.nocturneglass.dark   # Dark"
echo "  plasma-apply-lookandfeel -a io.github.ngcsontrh.nocturneglass.light  # Light"
