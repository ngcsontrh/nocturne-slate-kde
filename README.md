# Nocturne Glass (KDE Plasma 6.8.4, Wayland)

A **smoked slate** frosted-glass theme with cyan `#00e5ff` accents for KDE Plasma 6.8.4 (Wayland). **Kvantum is required** so Dolphin, System Settings, and other QtWidgets applications get translucent blurred glass backgrounds while keeping text and icons crisp.

![Nocturne Glass QML6 Preview](docs/preview.png)

## Components

- **Color Scheme**: `color-schemes/NocturneGlass.colors`
- **Kvantum Theme (required)**: `kvantum/NocturneGlass/` (`NocturneGlass.svg`, `NocturneGlass.kvconfig`, `NocturneGlass.colors`)
- **Plasma Style (SVG)**: `plasma-style/nocturne-glass/` (vertical panel, popups, Windows 11–style taskbar pill/minimized states in `tasks.svg`, `plasmoidheading.svg`, `button.svg`, `viewitem.svg`, `arrows.svg`, `calendar.svg`)
- **Calendar Plasmoid (QML)**: `plasmoids/io.github.ngcsontrh.nocturneglass.calendar/` (standalone stacked `h:mm / M/d` vertical taskbar clock, frosted-glass calendar flyout, and **Focus** countdown timer)
- **Weather Plasmoid (QML)**: `plasmoids/io.github.ngcsontrh.nocturneglass.weather/` (standalone widget powered by **Open-Meteo** — no API key required — featuring global city autocomplete dropdown, hourly & 5-day forecast, `°C`/`°F` toggle, persistent location, request cancellation, 10s timeouts, and offline error messages)
- **Window Decoration (KDecoration3)**: `kdecoration/` + prebuilt `prebuilt/linux-x86_64/nocturneglass.so`
- **Konsole**: `konsole/` (`Opacity=0.82`, `Blur=true`)
- **Global Theme**: `look-and-feel/io.github.ngcsontrh.nocturneglass/` (`widgetStyle=kvantum`, `library=nocturneglass`)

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
4. Apply the theme:
   ```bash
   plasma-apply-lookandfeel -a io.github.ngcsontrh.nocturneglass
   ```
   *(Or select **Nocturne Glass** in **System Settings → Colors & Themes → Global Theme**.)*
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
