# Development Guide

Technical reference for modifying, building, and testing **Nocturne Slate** on KDE Plasma 6.

## Repository Structure

```text
color-schemes/       KDE Dark & Light .colors definitions
plasma-style/        Plasma desktoptheme SVGs (nocturne-slate-dark, nocturne-slate-light)
look-and-feel/       Global Theme packages (io.github.ngcsontrh.nocturneslate.{dark,light})
plasmoids/
  io.github.ngcsontrh.nocturneslate.calendar/   QML clock & calendar widget
  io.github.ngcsontrh.nocturneslate.weather/    QML Open-Meteo weather widget
kdecoration/         C++20 KDecoration3 window decoration plugin + CMakeLists.txt
prebuilt/            Prebuilt linux-x86_64 KDecoration3 binary
konsole/             Konsole .colorscheme and .profile files
docs/                Developer documentation (DEVELOPMENT.md) & README preview images
install.sh           Source build & local ~/.local installer
install-prebuilt.sh  Prebuilt binary & local ~/.local installer
uninstall.sh         Local uninstaller (supports --reset)
```

## Plasmoid Architecture

Both plasmoids follow the same separation of concerns:

- `contents/code/*Utils.js` — Pure `.pragma library` JS modules with no Qt/KDE dependencies (date grid math, Open-Meteo URL builders, parsers, and formatters).
- `contents/ui/*Controller.qml` — State, timers, and network/configuration logic.
- `contents/ui/Theme.qml` — Adaptive color tokens driven by `isLight`, computed in `main.qml` from `Kirigami.Theme.backgroundColor` relative luminance.
- `contents/ui/CompactView.qml` — Compact representation for horizontal and vertical panels.
- `contents/ui/DesktopView.qml` — Always-expanded card layout for the desktop (`340×500 px`, min `320×460 px`).
- `contents/ui/main.qml` — Switches representations based on `Plasmoid.formFactor`:
  - `PlasmaCore.Types.Planar` (desktop) → `preferredRepresentation: fullRepresentation` loading `DesktopView.qml`.
  - `Horizontal` / `Vertical` (panel) → `preferredRepresentation: compactRepresentation` with the flyout popup.

### Keeping Desktop Widgets Visually Aligned

Both `DesktopView.qml` files intentionally share:

- Dimensions: `implicitWidth: 340`, `implicitHeight: 500`, `Layout.minimumWidth: 320`, `Layout.minimumHeight: 460`
- Outer margins: `14 px`
- Surface tokens: `cardBg`, `cardBorder`, and `barTrackBg` with matching dark/light RGBA values

When adjusting either widget's desktop layout or card palette, keep the companion `Theme.qml` and `DesktopView.qml` in sync.

### Weather API & Configuration

`io.github.ngcsontrh.nocturneslate.weather` persists user settings in `contents/config/main.xml` (`cityName`, `cityRegion`, `latitude`, `longitude`, `useFahrenheit`) and uses Open-Meteo endpoints with no API key:

- Forecast: `https://api.open-meteo.com/v1/forecast`
- Geocoding autocomplete: `https://geocoding-api.open-meteo.com/v1/search`

## Building KDecoration3

Requirements (`kdecoration/CMakeLists.txt`):

- CMake ≥ 3.22, C++20 compiler
- `ECM` ≥ 6.0.0
- `Qt6` ≥ 6.7 (`Core`, `Gui`)
- `KF6` ≥ 6.0 (`CoreAddons`)
- `KDecoration3`

Manual build:

```bash
LOCAL_PLUGIN_ROOT="$HOME/.local/lib64/qt6/plugins" # or ~/.local/lib/qt6/plugins
cmake -S kdecoration -B kdecoration/build \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_INSTALL_PREFIX="$HOME/.local" \
  -DKDE_INSTALL_PLUGINDIR="$LOCAL_PLUGIN_ROOT"
cmake --build kdecoration/build -j"$(nproc)"
cmake --install kdecoration/build
```

The installer scripts also write `~/.config/environment.d/10-nocturneslate-kdeco.conf` with `QT_PLUGIN_PATH` so `kwin_wayland` discovers the local plugin on login. If SELinux or distro policy blocks `~/.local` plugin loading, install `nocturneslate.so` into `/usr/lib64/qt6/plugins/org.kde.kdecoration3/`.

To update the prebuilt binary:

```bash
cp kdecoration/build/bin/nocturneslate.so prebuilt/linux-x86_64/nocturneslate.so
```

## Testing & Linting

### Quick Syntax Check (Local or Container)

On a system with Qt 6 and Plasma 6 installed (or inside a Fedora container with `qt6-qtdeclarative`, `qt6-qtdeclarative-devel`, `kf6-kirigami`, `libplasma`, `plasma-desktop`, `xorg-x11-server-Xvfb`):

```bash
# Lint QML files
/usr/lib64/qt6/bin/qmllint \
  plasmoids/io.github.ngcsontrh.nocturneslate.calendar/contents/ui/*.qml \
  plasmoids/io.github.ngcsontrh.nocturneslate.weather/contents/ui/*.qml
```

Note that `PlasmoidItem` files (`main.qml`) will report unqualified outer-ID warnings unless `pragma ComponentBehavior: Bound` is added; focus on layout/type errors such as `Quick.layout-positioning` or syntax failures.

### Testing Plasmoids Directly

After running `./install.sh` or `./install-prebuilt.sh`:

```bash
plasmawindowed io.github.ngcsontrh.nocturneslate.calendar
plasmawindowed io.github.ngcsontrh.nocturneslate.weather
```

To verify `DesktopView.qml` behavior in a real Plasma session, drag both widgets onto the desktop and confirm they render immediately in full view at equal width (`340×500`), while panel instances remain compact and toggle their flyouts on click.

### Headless Rendering in Docker (Fedora)

When working outside a KDE desktop environment, you can validate compilation and render previews in a Fedora container with `xvfb-run` and `/usr/lib64/qt6/bin/qml`:

- Pass `required property` values via `Loader.setSource(url, { controller, theme })`.
- Run `QT_QPA_PLATFORM=offscreen /usr/lib64/qt6/bin/qml` for headless component assertions and `Qt.createComponent(...)` checks against `main.qml`.
- Wrap GUI screenshot harnesses with `xvfb-run -a -s "-screen 0 1280x800x24"`.
