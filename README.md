# Nocturne Glass (KDE Plasma 6.8.4, Wayland)

A **smoked slate** (Dark) and **frosted glass** (Light) theme with adaptive cyan/teal accents for KDE Plasma 6.8.4 (Wayland). **Kvantum is required** so Dolphin, System Settings, and other QtWidgets applications get translucent blurred glass backgrounds while keeping text and icons crisp. Both plasmoids and the `KDecoration3` window decoration automatically adapt to your active Dark/Light color scheme.

![Nocturne Glass Dark Preview](docs/preview.png)

![Nocturne Glass Light Preview](docs/preview-light.png)

## Components

- **Color Schemes (Dark & Light)**: `color-schemes/NocturneGlass.colors`, `color-schemes/NocturneGlassLight.colors`
- **Kvantum Themes (required)**: `kvantum/NocturneGlass/`, `kvantum/NocturneGlassLight/`
- **Plasma Styles (SVG)**: `plasma-style/nocturne-glass/` (dark), `plasma-style/nocturne-glass-light/` (light)
- **Calendar Plasmoid (QML, auto-adaptive)**: `plasmoids/io.github.ngcsontrh.nocturneglass.calendar/` (standalone stacked `h:mm / M/d` taskbar clock, frosted-glass calendar flyout, and **Focus** countdown timer — automatically adapts to dark/light system color schemes via `Kirigami.Theme`)
- **Weather Plasmoid (QML, auto-adaptive)**: `plasmoids/io.github.ngcsontrh.nocturneglass.weather/` (powered by **Open-Meteo** — no API key required — global city autocomplete, hourly & 5-day forecast, `°C`/`°F` toggle, persistent location, request cancellation, 10s timeouts, offline error messages, and automatic dark/light adaptation)
- **Window Decoration (KDecoration3, auto-adaptive)**: `kdecoration/` + prebuilt `prebuilt/linux-x86_64/nocturneglass.so` (automatically adapts titlebar, buttons, borders, and shadow to the active dark/light `QPalette`)
- **Konsole**: `konsole/` (`NocturneGlass` & `NocturneGlassLight`, blurred translucent backgrounds)
- **Global Themes**: `look-and-feel/io.github.ngcsontrh.nocturneglass/` (dark) & `look-and-feel/io.github.ngcsontrh.nocturneglass.light/` (light)

---

## Option 1: Install Prebuilt — 100% `~/.local` & `~/.config` (`linux-x86_64`)

1. Install **Kvantum** (required — the installer exits early if missing):
   ```bash
   sudo dnf install kvantum
   ```
2. Extract and run the installer (no `sudo` needed):
   ```bash
   unzip nocturne-glass-prebuilt-linux-x86_64.zip
   cd nocturne-glass
   chmod +x install-prebuilt.sh
   ./install-prebuilt.sh
   ```
3. **Log out and log back in** (Wayland) so systemd loads `QT_PLUGIN_PATH` and KWin discovers the local `KDecoration3` plugin.
4. Apply the theme (Dark or Light):
   ```bash
   plasma-apply-lookandfeel -a io.github.ngcsontrh.nocturneglass        # Dark
   plasma-apply-lookandfeel -a io.github.ngcsontrh.nocturneglass.light  # Light
   ```
   *(Or select **Nocturne Glass** / **Nocturne Glass Light** in **System Settings → Colors & Themes → Global Theme**. For QtWidgets apps in light mode, select `NocturneGlassLight` in **Kvantum Manager**.)*
5. Add widgets to your panel: right-click the panel → **Add or Manage Widgets…** → drag **Nocturne Glass Calendar** and **Nocturne Glass Weather** onto the taskbar.
6. *(Optional)* Recommended icons and Konsole font:
   ```bash
   sudo dnf install papirus-icon-theme jetbrains-mono-fonts
   ```

> **Tips:** Adjust window translucency in **Kvantum Manager → Configure Active Theme → Reduce window opacity** (default `22%`). `kwin_wayland` 6.8.4 loads `nocturneglass.so` from `~/.local/lib64/qt6/plugins/org.kde.kdecoration3/` via `QT_PLUGIN_PATH`; if your SELinux or system policy prevents local loading, copy `nocturneglass.so` into `/usr/lib64/qt6/plugins/org.kde.kdecoration3/`. Note: `prebuilt/linux-x86_64/nocturneglass.so` is built against Plasma 6.8.4 / Qt 6 — if your distro ships a different Qt/KDecoration3 ABI, use Option 2 below to build from source.

---

## Option 2: Build from Source

Install Kvantum and build dependencies:

- **Fedora**: `sudo dnf install kvantum cmake extra-cmake-modules gcc-c++ qt6-qtbase-devel kf6-kcoreaddons-devel kdecoration-devel`
- **Arch / EndeavourOS**: `sudo pacman -S kvantum cmake extra-cmake-modules qt6-base kcoreaddons kdecoration`
- **Debian / Ubuntu**: `sudo apt install qt6-style-kvantum cmake extra-cmake-modules qt6-base-dev libkf6coreaddons-dev libkdecorations3-dev`

```bash
chmod +x install.sh
./install.sh
```

Then log out and log back in, and apply the theme:

```bash
plasma-apply-lookandfeel -a io.github.ngcsontrh.nocturneglass
```

---

## Uninstall (no `sudo` needed)

```bash
chmod +x uninstall.sh
./uninstall.sh          # Remove all theme files, Kvantum theme, local KDecoration3 plugin & caches
./uninstall.sh --reset  # Also revert to Breeze Dark + widgetStyle=Breeze
```

---

## License

This project is licensed under the [GNU General Public License v3.0](LICENSE) (GPL-3.0).
