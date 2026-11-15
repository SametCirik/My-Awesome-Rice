# SC-AwesomeWM Rice

<p align="center">
  <a href="./README.md">
    <img src="[https://cdnjs.cloudflare.com/ajax/libs/flag-icon-css/3.5.0/flags/4x3/gb.svg](https://cdnjs.cloudflare.com/ajax/libs/flag-icon-css/3.5.0/flags/4x3/gb.svg)" alt="English" width="40">
  </a>
  &nbsp;&nbsp;|&nbsp;&nbsp;
  <a href="./README_tr.md">
    <img src="[https://cdnjs.cloudflare.com/ajax/libs/flag-icon-css/3.5.0/flags/4x3/tr.svg](https://cdnjs.cloudflare.com/ajax/libs/flag-icon-css/3.5.0/flags/4x3/tr.svg)" alt="Türkçe" width="40">
  </a>
  &nbsp;&nbsp;|&nbsp;&nbsp;
  <a href="./README_ja.md">
    <img src="[https://cdnjs.cloudflare.com/ajax/libs/flag-icon-css/3.5.0/flags/4x3/jp.svg](https://cdnjs.cloudflare.com/ajax/libs/flag-icon-css/3.5.0/flags/4x3/jp.svg)" alt="日本語" width="40">
  </a>
</p>

<p align="center">
  <img src="[https://img.shields.io/badge/OS-Arch%20Linux-1793D1?logo=arch-linux&logoColor=white](https://img.shields.io/badge/OS-Arch%20Linux-1793D1?logo=arch-linux&logoColor=white)" alt="Arch Linux">
  <img src="[https://img.shields.io/badge/WM-AwesomeWM-535d6c?logo=lua&logoColor=white](https://img.shields.io/badge/WM-AwesomeWM-535d6c?logo=lua&logoColor=white)" alt="AwesomeWM">
  <img src="[https://img.shields.io/badge/GUI-Java%20Swing-ED8B00?logo=openjdk&logoColor=white](https://img.shields.io/badge/GUI-Java%20Swing-ED8B00?logo=openjdk&logoColor=white)" alt="Java">
</p>

This repository contains a high-performance **AwesomeWM** configuration built from scratch with an ultra-low memory footprint (~108 MB RSS / ~6.5 MB Lua Heap). Built around a dark theme (`#111111`), neon orange accents (`#FF8800`), and **Courier Prime / Noto Sans JP** typography, this rice is engineered to maximize CPU and RAM efficiency without sacrificing cyberpunk aesthetics.

---

## 1. What is AwesomeWM?

AwesomeWM is a highly configurable, next-generation dynamic tiling window manager for X11.

- Unlike bloated desktop environments, it runs zero unnecessary background daemons.
- Entirely configured and extended in **Lua**, allowing you to assemble your desktop environment like LEGO blocks from the ground up.

---

## 2. Key Features

Going far beyond a vanilla AwesomeWM setup, this configuration integrates custom desktop widgets, zero-leak surface caching, and external management tools:

- **Tag #1 Smart Hibernation Architecture (Zero Background Load):** All desktop dashboard widgets, animations, and hardware pollers run **exclusively when Tag #1 is active**. Switching to Tag #2–#9 immediately stops all timers (`gears.timer`), flushes GIF frame buffers from RAM, and hides `cava`, guaranteeing 0% background CPU overhead.
- **Hardware Monitor (`desktop_sysmon.lua`):** Displays CPU, RAM (accurate `MemAvailable` calculation), Disk, and Thermal sensor stats via radial `arcchart` gauges, featuring an 80°C danger alert and a >100°C **"Meltdown"** visual warning mode.
- **Pure Lua + Pango/Cairo Matrix Digital Rain (`desktop_matrix.lua`):** A lightweight 11x38 grid Japanese Katakana/Hiragana digital rain rendered directly onto a Cairo canvas with deterministic stream hashing and cached Pango layouts.
- **Special Days GIF Engine (`desktop_gif.lua`):** Custom `GdkPixbuf` animation widget that checks `Awesome-JSONs/special_days.json` to play date-specific GIFs on holidays or special events, falling back to a default animation on regular days.
- **JSON-Driven Shortcuts & Java Swing GUI (`ShortcutManager.java`):** Hardcoded `rc.lua` keybindings have been replaced with `Awesome-JSONs/shortcuts.json` and a dependency-free Lua JSON loader (`shortcut_manager.lua`). Includes a standalone **Java Swing GUI** with live key capture and duplicate conflict detection (`Check Conflicts`).
- **Dual-Island Wibar & Collapsible Systray:** The top bar is split into two floating islands. The system tray remains collapsed by default, turning neon orange on new notifications and expanding on click (`>`).
- **Zero-Fork Status Widgets:** Wi-Fi (`/proc/net/wireless`), Battery (`/sys/class/power_supply/BAT0/capacity`), and Uptime (`/proc/uptime`) read kernel virtual files directly in pure Lua without spawning shell subprocesses, paired with Cairo surface caching (`icon_cache`).
- **Standalone Clock, Calendar & Media Dashboard:** Features a `playerctl` media controller (`desktop_music.lua`), digital clock (`desktop_clock.lua`), text calendar (`desktop_calendar.lua`), and system info box (`desktop_info.lua`) adorned with the Berserk Brand of Sacrifice.
- **SC-Rofi Control Center:** A centered, semi-transparent control hub (`Super + Shift + D`) offering Caffeine Mode (disables `xautolock`/DPMS), Network/Audio management, and a dynamic wallpaper switcher.
- **Frameless Cava Illusion & SC-Avatar Rules:** Seamless desktop audio visualizer via a borderless background Alacritty rule (`cava_desktop`) and sticky on-top window rules for `sc-avatar` (BongoCat).

---

## 3. Installation

Designed primarily for Arch Linux and Arch-based distributions.

### A. Install Dependencies

Install core packages from the official repositories (`pacman`):

```bash
sudo pacman -S alacritty awesome brightnessctl cava earlyoom fcitx5 file-roller gvfs jdk-openjdk playerctl picom rofi spectacle thunar tumbler udiskie wireplumber xautolock yazi zram-generator
```

Install `betterlockscreen` via an AUR helper (`yay` or `paru`):

```bash
yay -S betterlockscreen
```

### B. Clone & Apply the Configuration

```bash
# Back up your existing configuration
mv ~/.config/awesome ~/.config/awesome.bak

# Clone the repository and move it to ~/.config/awesome
git clone https://github.com/SametCirik/SC-AwesomeWM.git ~/SC-AwesomeWM
mv ~/SC-AwesomeWM ~/.config/awesome
```

Reload AwesomeWM using `Super + Ctrl + R` to activate the theme.

---

## 4. Custom Modules & Tools

### A. Shortcut Manager (Java Swing GUI & JSON)

All keybindings live in `Awesome-JSONs/shortcuts.json`. To launch the visual editor:

```bash
cd ~/.config/awesome
javac ShortcutManager.java
java ShortcutManager
```

- **Add / Edit / Duplicate / Delete:** Manage `global` and `client` shortcuts effortlessly.
- **Capture Key:** Press keys directly in the dialog to bind them.
- **Check Conflicts:** Automatically scan for duplicate modifier + key combinations.
- Save your changes and press `Super + Ctrl + R` to apply immediately.

### B. Special Days GIF Configuration (`special_days.json`)

The desktop GIF widget loads animations from `~/.config/awesome/Awesome-GIFs/`. You can schedule custom GIFs for specific dates (`"MM-DD": "filename.gif"`) by editing `Awesome-JSONs/special_days.json`:

```json
{
  "01-01": "ascii-donut.gif",
  "10-10": "ascii-fire.gif"
}
```

On non-matching days, it plays the default `GIF_FILE` defined in `desktop_gif.lua` (`fire.gif`).

### C. SC-Rofi Control Center (`Super + Shift + D`)

- **Caffeine Mode:** Blocks `xautolock` and X11 DPMS screen blanking with a single click.
- **Network & Audio:** Manage Wi-Fi connections and PipeWire/PulseAudio sinks.
- **Dynamic Wallpaper Engine:** Automatically scans `~/.config/awesome/Awesome-Wallpapers/`. Drop any image into this folder to make it selectable from SC-Rofi.

---

## 5. RAM & Kernel Optimization Guide (Recommended)

While AwesomeWM's Lua garbage collector is configured to run every 30 seconds in `rc.lua`, applying the following kernel virtual memory tuning prevents premature swap thrashing and I/O freezes on systems using ZRAM + disk swap:

### A. Tune `swappiness` & Cache Pressure

Create `/etc/sysctl.d/99-swappiness.conf`:

```bash
sudo nano /etc/sysctl.d/99-swappiness.conf
```

Paste the following parameters:

```ini
vm.swappiness=15
vm.vfs_cache_pressure=50
vm.page-cluster=0
```

Apply immediately:

```bash
sudo sysctl --system
```

### B. Cava Framerate & Color Sync (`~/.config/cava/config`)

Cap Cava at 30 FPS to minimize Xorg/Picom compositing overhead and lock the neon orange gradient:

```ini
[general]
framerate = 30

[color]
gradient = 1
gradient_color_1 = '#FF8800'
gradient_color_2 = '#aa5500'
```

Reload Cava on the fly with `pkill -USR1 cava`.

---

## 6. Optional Component Configurations

### A. Alacritty (`~/.config/alacritty/alacritty.toml`)

```toml
[window]
padding = { x = 12, y = 12 }
opacity = 0.85
blur = true

[font]
normal = { family = "Courier Prime", style = "Regular" }
size = 10.0

[colors.cursor]
text = "#111111"
cursor = "#FF8800"
```

### B. Picom (`~/.config/picom/picom.conf`)

```ini
backend = "glx";
glx-no-stencil = true;
glx-copy-from-front = false;

corner-radius = 10;

blur-method = "dual-kawase";
blur-strength = 5;
blur-background = true;
```

---

## 7. Default Keyboard Shortcuts

The primary modifier key is `Super (Mod4 / Windows)`. All bindings can be customized via `Awesome-JSONs/shortcuts.json`.

| Shortcut | Action | Scope |
| :--- | :--- | :--- |
| `Super + Return` | Open Terminal | Global |
| `Super + D` | Open Rofi Application Launcher | Global |
| `Super + Shift + D` | Open SC-Rofi Control Center | Global |
| `Super + E` | Open Thunar File Manager (GUI) | Global |
| `Super + Shift + E` | Open Yazi File Manager (TUI) | Global |
| `Super + W` | Show AwesomeWM Main Menu | Global |
| `Super + P` | Show Menubar | Global |
| `Super + R` | Run Prompt | Global |
| `Super + X` | Lua Execute Prompt | Global |
| `Print` or `Super + F12` | Take Screenshot (`spectacle`) | Global |
| `F1` | Show Hotkeys Help Popup | Global |
| `F9` / `F10` / `F11` | Mute / Volume Down / Volume Up (`XF86Audio*` supported) | Global |
| `Super + F6` / `Super + F8` | Brightness Down / Up (`brightnessctl`) | Global |
| `Super + Ctrl + Shift + J` | Toggle Japanese Keyboard (`fcitx5-remote -t`) | Global |
| `Super + J` / `Super + K` | Focus Next / Previous Client | Global |
| `Super + Shift + J` / `K` | Swap with Next / Previous Client | Global |
| `Super + H` / `Super + L` | Decrease / Increase Master Width Factor | Global |
| `Super + Space` | Select Next Layout | Global |
| `Super + 1..9` | View Tag #1 - #9 | Global |
| `Super + Shift + 1..9` | Move Focused Client to Tag #1 - #9 | Global |
| `Super + F` | Toggle Fullscreen | Client |
| `Super + M` | (Un)Maximize Client | Client |
| `Super + N` / `Super + Ctrl + N` | Minimize / Restore Minimized Client | Client |
| `Super + Ctrl + Space` | Toggle Floating | Client |
| `Super + T` | Toggle Keep on Top | Client |
| `Super + Shift + C` | Close Focused Client | Client |
| `Super + Ctrl + R` | Reload AwesomeWM | Global |
| `Super + Shift + Q` | Quit AwesomeWM | Global |

---

## 8. Uninstallation

```bash
rm -rf ~/.config/awesome
# Restore backup if available:
mv ~/.config/awesome.bak ~/.config/awesome
```

---

## 9. Forking & Contributing

Feel free to fork this repository, customize it, or submit Pull Requests:

- **Wi-Fi Menu Fixes:** Submit improvements for the top-right Wi-Fi popup widget to the `wifi-bug-fix` branch.
- **SC-Rofi Modules:** Contribute new shell scripts or modules to the `sc-rofi-modules` branch.

---

## 10. License

Licensed under the **MIT License**. See `LICENCE` for full details.

---

## 11. Screenshots

<p align="center">
  <img width="1920" height="1080" alt="Screenshot 1" src="[https://github.com/user-attachments/assets/d0500c7b-a700-48da-9af7-12c1be61f1d5](https://github.com/user-attachments/assets/d0500c7b-a700-48da-9af7-12c1be61f1d5)" />
  <br>
  <img width="1920" height="1080" alt="Screenshot 2" src="[https://github.com/user-attachments/assets/afd23489-85a3-467b-a1ef-ce62828bf441](https://github.com/user-attachments/assets/afd23489-85a3-467b-a1ef-ce62828bf441)" />
  <br>
  <img width="1920" height="1080" alt="Screenshot 3" src="[https://github.com/user-attachments/assets/81fa8476-a72d-41bc-a43a-00730ab34293](https://github.com/user-attachments/assets/81fa8476-a72d-41bc-a43a-00730ab34293)" />
  <br>
  <img width="1920" height="1080" alt="Screenshot 4" src="[https://github.com/user-attachments/assets/859f0faf-98ae-49ab-96bc-881ab32f8cdd](https://github.com/user-attachments/assets/859f0faf-98ae-49ab-96bc-881ab32f8cdd)" />
  <br>
  <img width="1920" height="1080" alt="Screenshot 5" src="[https://github.com/user-attachments/assets/f12f3853-b382-4730-ba65-98a29d916c3d](https://github.com/user-attachments/assets/f12f3853-b382-4730-ba65-98a29d916c3d)" />
</p>
