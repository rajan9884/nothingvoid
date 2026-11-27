<div align="center">

<img src="assets/title.svg" width="760" alt="NothingVoid: a Nothing OS rice for Hyprland + Quickshell tailored for Void Linux">

# NothingVoid

Black, white dots, one red. Nothing OS rice for Hyprland + Quickshell, engineered and tailored natively for **Void Linux** (runit + XBPS).

<br>

![NothingVoid desktop](screenshots/desktop.png)

</div>

<div align="center"><img src="assets/divider-dots.svg" width="720" alt=""></div>

<h2 align="center">Void Linux Tailoring & Enhancements</h2>

- **Native Void Execution**: Dynamically detects Void's `/usr/libexec` hierarchy for `geoclue2` location daemon with fallback paths, while using Quickshell's built-in Nothing-themed Polkit agent (`glyph/polkit`).
- **Elogind & Runit Session Management**: Native power menu actions (Sleep, Shutdown, Reboot, Lock) and idle suspend via `loginctl` / `elogind-inhibit` / `zzz`, plus on-demand Cloudflare WARP toggling (`void-warp` / runit / systemd), removing hard `systemctl` dependencies.
- **XBPS Package Management**: Tailored installer utilizing Void's `xbps-install` for packages, managing library dependencies cleanly without Arch-specific AUR wrappers.
- **Runit & Udev Services**: Pre-configured integration with `runit` services (`dbus`, `polkitd`, `NetworkManager`, `bluetoothd`, `power-profiles-daemon`, `thermald`, `zramen`, `udevd`, `sddm`, with `elogind` D-Bus-activated) and dynamic AC/battery power profile switching via udev rules.
- **Intelligent Symlinking**: Safe configuration deployment with automatic timestamped backups (`~/.dots-backup-*`), cleanly replacing legacy monolithic symlinks without corrupting existing rices.

<div align="center"><img src="assets/divider-dots.svg" width="720" alt=""></div>

<h2 align="center">What's inside</h2>

| | | |
|---|---|:---:|
| **Bar** | launcher, workspaces, clock, tray | |
| **Home** | clock, greeting, widgets (cava as a round Glyph Matrix), dot grid | |
| **Glyph** | screen edges as OSD: volume, brightness, notifications, progress | |
| **Launcher** | apps, style, tray, calculator | `Super` `Space` |
| **Quick** | quick settings, game mode, media, notifications; also opens from the right edge | `Super` `Ctrl` `A` |
| **Deck** | dashboard from the bottom edge | `Super` `Space` |
| **Prefs** | settings, bar and home layout, audio devices | `Super` `I` |
| **Shot** | screenshots, editor, recording | `Print` |
| **Clip** | clipboard history | `Super` `Ctrl` `V` |
| **Charms** | emoji, kaomoji, symbols | `Super` `.` |
| **Walls** | wallpapers as dots | `Super` `Shift` `W` |
| **VPN** | Cloudflare WARP toggle | `Super` `P` |
| **Cal** | calendar, focus timer | click the clock |
| **Buds** | Nothing / CMF earbuds and headphones: battery, model-specific ANC | |
| **Power** | power menu | `Super` `Esc` |
| **Lock** | lock screen | `Super` `L` |
| **Style** | Nothing monochrome (black, white, red), wallpaper dynamic tones, or palettes (Catppuccin, Rosé Pine, Gruvbox, Nord, Dracula, Tokyo Night, Everforest, Kanagawa) | Prefs → Style |

<div align="center"><img src="assets/divider-dots.svg" width="720" alt=""></div>

<h2 align="center">Installation</h2>

```sh
# Clone or navigate to nothingvoid
git clone https://github.com/rajan9884/nothingvoid ~/nothingvoid
cd ~/nothingvoid

# Full install: XBPS packages + runit services + udev rules + symlinks
./install.sh

# Or symlinks only (if packages and services are already in place):
./install.sh --links

# Or services and udev rules only:
./install.sh --services

# Or SDDM greeter theme only (requires sddm installed):
./install.sh --sddm
```

<div align="center"><img src="assets/divider-dots.svg" width="720" alt=""></div>

<h2 align="center">Void Linux Dependencies (XBPS)</h2>

| Category | Void Linux Packages |
|---|---|
| **Compositor & Shell** | `hyprland`, `hypridle`, `quickshell`, `xdg-desktop-portal-hyprland`, `xdg-desktop-portal-gtk`, `jq`, `curl`, `python3`, `libqalculate` |
| **System & Daemons** | `geoclue2`, `elogind`, `NetworkManager`, `bluez`, `blueman`, `pipewire`, `wireplumber`, `upower`, `power-profiles-daemon`, `thermald`, `zramen`, `wireless-regdb`, `udisks2`, `gvfs`, `gvfs-mtp`, `ntfs-3g`, `exfatprogs`, `brightnessctl`, `libnotify`, `playerctl` |
| **Capture & Media** | `grim`, `slurp`, `swappy`, `ImageMagick`, `libvips`, `gpu-screen-recorder`, `mesa-vulkan-intel`, `intel-media-driver`, `libva-utils`, `Vulkan-Tools`, `cliphist`, `wl-clipboard`, `imv`, `mpv`, `evince` |
| **Terminal & Utilities** | `kitty`, `zsh`, `starship`, `fastfetch`, `btop`, `cava`, `eza`, `zoxide`, `direnv`, `lazygit`, `yazi`, `tmux`, `neovim`, `trash-cli`, `fzf`, `bat`, `fd`, `ripgrep`, `gum`, `tesseract-ocr`, `tesseract-ocr-eng`, `poppler-utils` |
| **Look & Fonts** | `qtengine`, `zed/`, `tmux/`, `imv/`, `mpv/`, `*-flags.conf`, `nerd-fonts-symbols-ttf`, `noto-fonts-cjk-sans`, `noto-fonts-emoji`, `papirus-icon-theme`, custom glyph fonts (included in repo) |

<div align="center"><img src="assets/divider-dots.svg" width="720" alt=""></div>

<h2 align="center">License</h2>

[GPL-3.0](LICENSE). Fonts are under the [OFL](config/fonts/OFL.txt), cava shaders keep their MIT headers.
Nothing, Nothing OS and Glyph are trademarks of Nothing Technology Ltd; this is an independent fan project tailored for Void Linux.
