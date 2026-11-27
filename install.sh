#!/usr/bin/env bash
# NothingVoid: Nothing OS rice for Hyprland + Quickshell tailored for Void Linux (and Arch compatible).
#   ./install.sh                   packages + services + symlinks
#   ./install.sh --links           symlinks only (on an already configured system)
#   ./install.sh --services        services and udev rules only (sudo)
#   ./install.sh --sddm            greeter theme only (sudo)
set -euo pipefail

DOTS="$(cd "$(dirname "$0")" && pwd)"
BACKUP="$HOME/.dots-backup-$(date +%F_%H-%M-%S)"

# Void Linux XBPS packages
XBPS=(
    # base & core
    base-devel git curl jq python3 python3-dbus dbus elogind polkit
    intel-ucode linux-firmware-intel sof-firmware wireless-regdb thermald zramen
    wayland wayland-protocols xorg-server-xwayland
    # session & desktop
    hyprland hypridle xdg-desktop-portal xdg-desktop-portal-hyprland xdg-desktop-portal-gtk
    sddm xorg-minimal quickshell gnome-keyring geoclue2 upower xdg-user-dirs firefox
    # graphics & vulkan
    mesa-dri mesa-vulkan-intel vulkan-loader Vulkan-Tools
    # audio, network, bluetooth & power
    pipewire wireplumber alsa-pipewire libspa-bluetooth lsp-plugins-lv2 alsa-utils playerctl
    NetworkManager bluez blueman power-profiles-daemon
    # utilities & IPC
    brightnessctl wl-clipboard cliphist grim slurp swappy ImageMagick libvips qalculate
    gpu-screen-recorder intel-media-driver libva-utils libnotify trash-cli
    inotify-tools socat udiskie udisks2 gvfs gvfs-mtp ntfs-3g exfatprogs os-prober wtype file xdg-utils psmisc procps-ng
    # terminal, CLI tools & developer environment
    kitty zsh zsh-autosuggestions zsh-syntax-highlighting zsh-completions
    fzf bat fd ripgrep gum tesseract-ocr tesseract-ocr-eng starship fastfetch btop cava eza zoxide direnv lazygit yazi tmux neovim
    lazydocker calcurse vsv yt-dlp nodejs github-cli chafa resvg ffmpegthumbnailer poppler-utils xz 7zip unzip
    # TUI audio manager
    wiremix
    # Qt6 runtime
    qt6-wayland qt6-declarative qt6-svg qt6-shadertools qt6-imageformats qt6ct
    # apps
    pavucontrol evince imv mpv
    # fonts & icons
    fontconfig nerd-fonts-symbols-ttf noto-fonts-cjk-sans noto-fonts-emoji papirus-icon-theme
)

# Arch Linux Pacman packages (for cross-distro compatibility)
PACMAN=(
    base-devel git curl jq python
    hyprland hypridle hyprsunset hyprpicker xdg-desktop-portal-hyprland xdg-desktop-portal-gtk
    sddm quickshell gnome-keyring geoclue upower xdg-user-dirs firefox
    pipewire pipewire-pulse pipewire-alsa wireplumber networkmanager bluez bluez-utils blueman power-profiles-daemon
    brightnessctl playerctl wl-clipboard cliphist grim slurp swappy imagemagick libvips libqalculate
    gpu-screen-recorder vulkan-intel intel-media-driver libva-utils ydotool libnotify trash-cli
    kitty zsh zsh-autosuggestions zsh-syntax-highlighting zsh-completions fzf bat fd ripgrep gum tesseract tesseract-data-eng starship fastfetch btop cava eza zoxide direnv lazygit yazi tmux neovim
    pavucontrol imv
    ttf-jetbrains-mono-nerd noto-fonts noto-fonts-cjk noto-fonts-emoji papirus-icon-theme adw-gtk-theme
)

G=config/quickshell/glyph
# repo path → path in $HOME
LINKS=(
    "config/hypr                                .config/hypr"
    "$G                                         .config/quickshell/glyph"
    "config/quickshell/rice                     .config/quickshell/rice"
    "config/quickshell/rice/rice                .local/bin/rice"
    "config/kitty                               .config/kitty"
    "config/qtengine                            .config/qtengine"
    "config/electron-flags.conf                 .config/electron-flags.conf"
    "config/helium-browser-flags.conf           .config/helium-browser-flags.conf"
    "$G/term/qtengine.colors                    .config/qtengine.colors"
    "$G/term/starship.toml                      .config/starship.toml"
    "$G/term/fastfetch                          .config/fastfetch"
    "$G/term/btop                               .config/btop"
    "$G/term/cava                               .config/cava"
    "$G/term/gtk-3.0/gtk.css                    .config/gtk-3.0/gtk.css"
    "$G/term/gtk-4.0/gtk.css                    .config/gtk-4.0/gtk.css"
    "config/fonts                               .local/share/fonts/glyph"
    # shell and configs
    "config/shell/zshrc                         .zshrc"
    "config/shell/zprofile                      .zprofile"
    "config/shell/bashrc                        .bashrc"
    "config/shell/aliases                       .bash_aliases"
    "config/shell/aliases                       .config/shell/aliases"
    "config/shell/env.sh                        .config/shell/env.sh"
    "config/shell/git-accounts.sh               .config/shell/git-accounts.sh"
    # git
    "config/git/gitconfig                       .gitconfig"
    "config/git/gitconfig-personal              .gitconfig-personal"
    "config/git/gitconfig-work                  .gitconfig-work"
    # tools and scripts
    "config/lazygit                             .config/lazygit"
    "config/yazi                                .config/yazi"
    "config/strata                              .config/strata"
    "config/nvim                                .config/nvim"
    "config/zed/settings.json                   .config/zed/settings.json"
    "config/zed/keymap.json                     .config/zed/keymap.json"
    "config/zed/tasks.json                      .config/zed/tasks.json"
    "config/zed/themes                          .config/zed/themes"
    "config/tmux                                .config/tmux"
    "config/mpv                                 .config/mpv"
    "config/imv                                 .config/imv"
    "config/mimeapps.list                       .config/mimeapps.list"
    "config/xdg-desktop-portal                  .config/xdg-desktop-portal"
    "config/scripts/fcs                         .local/bin/fcs"
    "config/scripts/ff                          .local/bin/ff"
    "config/scripts/ffd                         .local/bin/ffd"
    "config/scripts/git-switch-account          .local/bin/git-switch-account"
    "config/scripts/git-use-personal            .local/bin/git-use-personal"
    "config/scripts/git-use-work                .local/bin/git-use-work"
    "config/scripts/git-whoami                  .local/bin/git-whoami"
    "config/scripts/ocr-extract                 .local/bin/ocr-extract"
    "config/scripts/ttfx                        .local/bin/ttfx"
    "config/scripts/wifi-enterprise             .local/bin/wifi-enterprise"
    "config/scripts/power-profile-switch        .local/bin/power-profile-switch"
    "config/scripts/gsr-record                  .local/bin/gsr-record"
    # pipewire and authentic void audio stack
    "config/pipewire                            .config/pipewire"
    "config/wireplumber                         .config/wireplumber"
    "bin/void-audio-init                        .local/bin/void-audio-init"
    "bin/void-restart-audio                     .local/bin/void-restart-audio"
    "bin/void-audio-jack-monitor                .local/bin/void-audio-jack-monitor"
    "bin/void-audio-output-set-default          .local/bin/void-audio-output-set-default"
    "bin/void-audio-output-volume               .local/bin/void-audio-output-volume"
    "bin/void-audio-output-switch               .local/bin/void-audio-output-switch"
    "bin/void-audio-source-switch               .local/bin/void-audio-source-switch"
    "bin/void-audio-input-mute                  .local/bin/void-audio-input-mute"
    "bin/void-audio-input-set-default           .local/bin/void-audio-input-set-default"
    "bin/void-audio-output-sink                 .local/bin/void-audio-output-sink"
    # backlight state persistence
    "bin/void-backlight                         .local/bin/void-backlight"
    # on-demand service toggles & custom package management
    "bin/void-warp                              .local/bin/void-warp"
    "bin/void-ssh                               .local/bin/void-ssh"
    "bin/void-docker                            .local/bin/void-docker"
    "bin/void-optimize-services                 .local/bin/void-optimize-services"
    "bin/void-bluetooth-power                   .local/bin/void-bluetooth-power"
    "bin/vp-sync                                .local/bin/vp-sync"
    "bin/xbps-src                               .local/bin/xbps-src"
)

say() { printf '\e[38;2;215;25;33m●\e[0m %s\n' "$*"; }

as_root() {
    if [ -n "${SUDOPASS:-}" ]; then
        printf '%s\n' "$SUDOPASS" | sudo -S -v >/dev/null 2>&1 || true
    fi
    sudo "$@"
}

is_void() { [ -f /etc/os-release ] && grep -qi "void" /etc/os-release; }
is_arch() { [ -f /etc/os-release ] && grep -qi "arch" /etc/os-release; }

packages() {
    if is_void; then
        say "xbps-install (Void Linux)"
        local to_install=()
        for pkg in "${XBPS[@]}"; do
            if ! xbps-query "$pkg" >/dev/null 2>&1; then
                to_install+=("$pkg")
            fi
        done
        if [ ${#to_install[@]} -gt 0 ]; then
            say "installing missing packages: ${to_install[*]}"
            as_root xbps-install -Sy "${to_install[@]}" || say "xbps: some packages failed or already installed"
        else
            say "all required Void packages are already installed"
        fi
    elif is_arch; then
        say "pacman (Arch Linux)"
        as_root pacman -Syu --needed "${PACMAN[@]}"
    else
        say "unknown distro: skipping package installation (use --links for symlinks only)"
    fi
}

services() {
    say "services & udev rules"

    # Dynamic power profile switching on AC (performance) / Battery (balanced)
    as_root cp "$DOTS/config/scripts/power-profile-switch" /usr/local/bin/power-profile-switch
    as_root chmod +x /usr/local/bin/power-profile-switch
    as_root cp "$DOTS/config/udev/99-power-switch.rules" /etc/udev/rules.d/99-power-switch.rules
    if [ -d /etc/polkit-1/rules.d ]; then
        as_root cp "$DOTS/config/polkit/49-udisks2.rules" /etc/polkit-1/rules.d/49-udisks2.rules
        if is_arch; then
            as_root cp "$DOTS/config/polkit/49-warp-svc.rules" /etc/polkit-1/rules.d/49-warp-svc.rules
        fi
    fi

    # System backlight, audio, and SDDM Wayland D-Bus session helpers
    as_root ln -sfn "$DOTS/bin/void-backlight" /usr/local/bin/void-backlight
    as_root ln -sfn "$DOTS/bin/void-audio-init" /usr/local/bin/void-audio-init
    as_root ln -sfn "$DOTS/bin/void-wayland-session" /usr/local/bin/void-wayland-session

    # Symlink tesseract -> tesseract-ocr if needed
    if command -v tesseract-ocr >/dev/null 2>&1 && ! command -v tesseract >/dev/null 2>&1; then
        as_root ln -sf "$(command -v tesseract-ocr)" /usr/local/bin/tesseract
    fi

    # ydotool / uinput device access
    as_root sh -c 'printf "%s\n" '\''KERNEL=="uinput", SUBSYSTEM=="misc", TAG+="uaccess", OPTIONS+="static_node=uinput"'\'' > /etc/udev/rules.d/70-glyph-uinput.rules'
    as_root udevadm control --reload 2>/dev/null || true
    as_root udevadm trigger 2>/dev/null || true

    if is_void; then
        say "configuring runit services (Void Linux)"
        # Disable legacy greetd, broken seatd, and runit elogind (elogind is D-Bus-activated by dbus/sddm;
        # supervising it under runit conflicts with D-Bus activation and triggers a 1s restart loop)
        for legacy in greetd seatd elogind; do
            if [ -L "/var/service/$legacy" ]; then
                say "disabling redundant/conflicting service: $legacy"
                as_root rm -f "/var/service/$legacy"
            fi
        done
        local svs=(dbus polkitd NetworkManager bluetoothd power-profiles-daemon thermald zramen udevd sddm)
        for sv in "${svs[@]}"; do
            if [ -d "/etc/sv/$sv" ] && [ ! -L "/var/service/$sv" ]; then
                say "enabling service: $sv"
                as_root ln -sf "/etc/sv/$sv" /var/service/
            fi
        done
        # Ensure user is in required groups
        as_root usermod -aG video,audio,input "$USER" 2>/dev/null || true
    elif is_arch; then
        say "configuring systemd services (Arch Linux)"
        as_root systemctl enable NetworkManager bluetooth power-profiles-daemon
        systemctl is-enabled -q display-manager.service 2>/dev/null || as_root systemctl enable sddm 2>/dev/null || true
        systemctl --user enable pipewire-pulse.socket wireplumber ydotool 2>/dev/null || true
        as_root cp "$DOTS/config/systemd/power-profile-switch.service" /etc/systemd/system/power-profile-switch.service
        as_root systemctl daemon-reload 2>/dev/null || true
        as_root systemctl enable power-profile-switch.service 2>/dev/null || true
        as_root usermod -aG video "$USER" 2>/dev/null || true
    fi

    command -v xdg-user-dirs-update >/dev/null 2>&1 && xdg-user-dirs-update || true
}

links() {
    say "symlinks (old files → $BACKUP)"

    # Handle ~/.config/quickshell if it's currently a symlink to another rice
    if [ -L "$HOME/.config/quickshell" ]; then
        say "backing up legacy quickshell symlink"
        mkdir -p "$BACKUP/.config"
        mv "$HOME/.config/quickshell" "$BACKUP/.config/quickshell"
        mkdir -p "$HOME/.config/quickshell"
    fi

    local src dst
    for l in "${LINKS[@]}"; do
        read -r src dst <<<"$l"
        src="$DOTS/$src" dst="$HOME/$dst"
        if [ -e "$dst" ] || [ -L "$dst" ]; then
            [ "$(realpath "$dst" 2>/dev/null)" = "$(realpath "$src" 2>/dev/null)" ] && continue
            mkdir -p "$BACKUP/$(dirname "${dst#"$HOME"/}")"
            mv "$dst" "$BACKUP/${dst#"$HOME"/}"
        fi
        mkdir -p "$(dirname "$dst")"
        ln -s "$src" "$dst"
        echo "  $dst"
    done

    # State and shell switcher
    mkdir -p "$HOME/.config/demonshot" "${XDG_STATE_HOME:-$HOME/.local/state}/rice"
    : >> "$HOME/.config/demonshot/kitty.conf"
    echo glyph > "${XDG_STATE_HOME:-$HOME/.local/state}/rice/shell"
    mkdir -p "$HOME/Pictures/Wallpapers" # wallpaper picker reads from here
    fc-cache -f >/dev/null 2>&1 || true

    # Ensure gpu-screen-recorder kms server has direct capture capabilities
    if [ -f /usr/bin/gsr-kms-server ] && command -v setcap >/dev/null 2>&1; then
        as_root setcap cap_sys_admin+ep /usr/bin/gsr-kms-server 2>/dev/null || true
    fi

    # Dual-account github SSH config helper
    mkdir -p "$HOME/.ssh"
    if ! grep -q "Host github.com-personal" "$HOME/.ssh/config" 2>/dev/null; then
        cat <<'SSH_SNIP' >> "$HOME/.ssh/config"

# Personal Account
Host github.com-personal
  HostName github.com
  User git
  IdentityFile ~/.ssh/id_ed25519_personal

# Work Account
Host github.com-work
  HostName github.com
  User git
  IdentityFile ~/.ssh/id_ed25519_work
SSH_SNIP
    fi
    chmod 700 "$HOME/.ssh" 2>/dev/null || true
    chmod 600 "$HOME/.ssh/config" 2>/dev/null || true

    # Shell switch to zsh
    if command -v zsh >/dev/null 2>&1 && [ "${SHELL:-}" != "$(command -v zsh)" ]; then
        chsh -s "$(command -v zsh)" 2>/dev/null || sudo chsh -s "$(command -v zsh)" "$USER" 2>/dev/null || true
    fi

    # Dark mode, Nothing OS typography & GTK defaults
    if command -v gsettings >/dev/null 2>&1; then
        gsettings set org.gnome.desktop.interface color-scheme prefer-dark 2>/dev/null || true
        gsettings set org.gnome.desktop.interface gtk-theme adw-gtk3-dark 2>/dev/null || true
        gsettings set org.gnome.desktop.interface font-name 'Space Grotesk 11' 2>/dev/null || true
        gsettings set org.gnome.desktop.interface document-font-name 'Space Grotesk 11' 2>/dev/null || true
        gsettings set org.gnome.desktop.interface monospace-font-name 'JetBrainsMono Nerd Font 11' 2>/dev/null || true
        gsettings set org.gnome.desktop.interface accent-color red 2>/dev/null || true
    fi
    if command -v xdg-mime >/dev/null 2>&1; then
        xdg-mime default io.github.lgse.Strata.desktop inode/directory 2>/dev/null || true
        xdg-mime default io.github.lgse.Strata.desktop x-scheme-handler/trash 2>/dev/null || true
        xdg-mime default imv.desktop \
            image/png image/jpeg image/jpg image/webp image/gif image/bmp \
            image/svg+xml image/tiff image/avif image/heif image/jxl \
            image/qoi image/x-bmp image/x-png image/pjpeg image/x-farbfeld 2>/dev/null || true
    fi
}

greeter() {
    say "sddm: glyph theme"
    [ -d /usr/share/sddm/themes ] || { say "sddm isn't installed, skipping the theme"; return 0; }
    as_root rm -rf /usr/share/sddm/themes/glyph
    as_root cp -rT "$DOTS/config/sddm/glyph" /usr/share/sddm/themes/glyph
    as_root rm -f /usr/share/sddm/themes/glyph/fonts
    as_root cp -rT "$DOTS/config/fonts" /usr/share/sddm/themes/glyph/fonts
    as_root chmod -R a+rX /usr/share/sddm/themes/glyph
    as_root mkdir -p /etc/sddm.conf.d
    as_root sh -c 'printf "[Theme]\nCurrent=glyph\n\n[General]\nInputMethod=\n\n[Wayland]\nSessionCommand=/usr/local/bin/void-wayland-session\n" > /etc/sddm.conf.d/zz-glyph.conf'
    if grep -qsE '^\s*Current=' /etc/sddm.conf && ! grep -qsE '^\s*Current=glyph\s*$' /etc/sddm.conf; then
        say "/etc/sddm.conf sets its own theme and wins over conf.d: set Current=glyph there"
    fi
}

[ "$EUID" -eq 0 ] && { echo "run as your user, not root: sudo asks when it needs to"; exit 1; }

case "${1:-}" in
    --links) links ;;
    --services) services ;;
    --sddm) greeter ;;
    "")
        packages
        services
        links
        greeter
        say "NothingVoid installed successfully! Launch Hyprland to start your desktop."
        ;;
    *)
        echo "usage: $0 [--links | --services | --sddm]"
        exit 1
        ;;
esac
