# Development Guide

Technical reference for modifying, building, and testing **Nocturne Slate** on KDE Plasma 6.

## Repository Structure

```text
color-schemes/       KDE Dark & Light .colors definitions
plasma-style/        Plasma desktoptheme SVGs (nocturne-slate-dark, nocturne-slate-light)
look-and-feel/       Global Theme packages (io.github.ngcsontrh.nocturneslate.{dark,light})
kdecoration/         C++20 KDecoration3 window decoration plugin + CMakeLists.txt
prebuilt/            Prebuilt linux-x86_64 KDecoration3 binary
konsole/             Konsole .colorscheme and .profile files
docs/                Developer documentation (DEVELOPMENT.md) & README preview images
install.sh           Source build & local ~/.local installer
install-prebuilt.sh  Prebuilt binary & local ~/.local installer
uninstall.sh         Local uninstaller (supports --reset)
```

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
