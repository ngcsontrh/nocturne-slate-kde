# Nocturne Slate

A translucent **Dark** (smoked slate) and **Light** (frosted slate) theme with adaptive cyan/teal accents for KDE Plasma 6.

It uses native **Breeze** for Qt apps so dark/light switching stays in sync with zero extra style engines, while Plasma panels, window decorations, Konsole, and both companion widgets share a frosted slate look that adapts automatically to your active color scheme.

![Nocturne Slate Dark Preview](docs/preview-dark.png)

![Nocturne Slate Light Preview](docs/preview-light.png)

## What's Included

- **Global Themes (Dark & Light)** — Color schemes, Plasma styles, and window decoration defaults
- **Window Decoration** — Frosted titlebars, borders, and subtle shadows that follow your dark/light palette
- **Nocturne Slate Calendar** — Stacked taskbar clock with a collapsible calendar popup on panels, and an always-expanded clock + calendar card on the desktop
- **Nocturne Slate Weather** — Live weather powered by [Open-Meteo](https://open-meteo.com/) (no API key required) with global city search, hourly and 5-day forecasts, `°C`/`°F` toggle, and an always-expanded desktop layout
- **Konsole Profiles** — Matching Dark and Light profiles with blurred translucent backgrounds

## Install

Everything installs inside `~/.local` and `~/.config` (no `sudo` required).

### Option 1: Prebuilt (`linux-x86_64`)

1. Download and extract the release archive, or clone this repository.
2. Run the installer:
   ```bash
   chmod +x install-prebuilt.sh
   ./install-prebuilt.sh
   ```
3. **Log out and log back in** so KDE picks up the local window decoration plugin.

> If your system uses a different Qt/KDecoration ABI or prevents loading local plugins, use **Option 2** below.

### Option 2: Build from Source

Install the build dependencies for your distro:

- **Fedora**: `sudo dnf install cmake extra-cmake-modules gcc-c++ qt6-qtbase-devel kf6-kcoreaddons-devel kdecoration-devel`
- **Arch / EndeavourOS**: `sudo pacman -S cmake extra-cmake-modules qt6-base kcoreaddons kdecoration`
- **Debian / Ubuntu**: `sudo apt install cmake extra-cmake-modules qt6-base-dev libkf6coreaddons-dev libkdecorations3-dev`

Then run:

```bash
chmod +x install.sh
./install.sh
```

**Log out and log back in** after installing.

## Usage

### Apply the Theme

```bash
plasma-apply-lookandfeel -a io.github.ngcsontrh.nocturneslate.dark   # Dark
plasma-apply-lookandfeel -a io.github.ngcsontrh.nocturneslate.light  # Light
```

Or open **System Settings → Colors & Themes → Global Theme** and select **Nocturne Slate Dark** or **Nocturne Slate Light**. Leave **Desktop and window layout** unchecked to keep your existing panels and widgets.

### Add Widgets

Right-click your panel or desktop → **Add or Manage Widgets…** and drag **Nocturne Slate Calendar** or **Nocturne Slate Weather**:

- **On a panel (taskbar):** Appears as a compact icon/clock and opens a popup when clicked.
- **On the desktop:** Displays the full always-expanded card view at matching `340×500` proportions.

### Optional Extras

For matching icons and terminal font:

- **Fedora**: `sudo dnf install papirus-icon-theme papirus-icon-theme-dark papirus-icon-theme-light jetbrains-mono-fonts`

## Uninstall

```bash
chmod +x uninstall.sh
./uninstall.sh          # Remove theme files, local plugin, and caches
./uninstall.sh --reset  # Also revert to Breeze Dark
```

## Contributing & License

For architecture, local development, and testing instructions, see [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md).

Licensed under the [GNU General Public License v3.0](LICENSE).
