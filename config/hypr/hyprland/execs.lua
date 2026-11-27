local vars = require("variables")
local fn   = require("hyprland.functions")

hl.on("hyprland.start", function()
    -- Export Wayland/toolkit env to D-Bus/systemd so launcher/D-Bus-activated apps use Wayland too
    hl.exec_cmd(
        "dbus-update-activation-environment --systemd "
        .. "WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE XDG_SESSION_DESKTOP "
        .. "QT_QPA_PLATFORMTHEME QT_QPA_PLATFORM QT_WAYLAND_DISABLE_WINDOWDECORATION QT_AUTO_SCREEN_SCALE_FACTOR "
        .. "GDK_BACKEND SDL_VIDEODRIVER CLUTTER_BACKEND ELECTRON_OZONE_PLATFORM_HINT MOZ_ENABLE_WAYLAND "
        .. "LIBVA_DRIVER_NAME _JAVA_AWT_WM_NONREPARENTING XCURSOR_THEME XCURSOR_SIZE"
    )

    -- Shell: the one selected in rice
    hl.exec_cmd(vars.rice .. " start")

    -- in nested session system daemons already run outside
    if vars.nested then return end

    -- Authentic Void audio stack (PipeWire, WirePlumber, PipeWire-Pulse, ALSA mixer)
    hl.exec_cmd("sh -c 'command -v void-audio-init >/dev/null 2>&1 && exec void-audio-init'")

    -- Keyring (polkit authentication agent is built into Quickshell glyph/polkit)
    hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")

    -- Bluetooth pairing agent: handles PIN/confirmation prompts for pairing.
    -- Its SNI tray icon is filtered out in bar/SysTray.qml — bar uses Quickshell.Bluetooth natively.
    -- Autostart duplicate suppressed via ~/.config/autostart/blueman.desktop (Hidden=true).
    hl.exec_cmd("blueman-applet")

    -- Clipboard history
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")

    -- Auto delete trash 30 days old
    hl.exec_cmd("trash-empty 30")

    -- Cursors
    hl.exec_cmd("hyprctl setcursor " .. vars.cursorTheme .. " " .. vars.cursorSize)
    hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-theme " .. vars.cursorTheme)
    hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-size " .. vars.cursorSize)

    -- Location provider
    local geoclue_agent = "/usr/libexec/geoclue-2.0/demos/agent"
    local f_geoclue = io.open(geoclue_agent, "r")
    if f_geoclue then
        f_geoclue:close()
    else
        geoclue_agent = "/usr/lib/geoclue-2.0/demos/agent"
    end
    hl.exec_cmd(geoclue_agent)

    -- Forward bluetooth media commands to MPRIS
    hl.exec_cmd("mpris-proxy")

    -- hypridle brings up shell (Rules.idle): timings from house rules → ~/.config/demonshot/hypridle.conf
end)

-- Resizer listener
hl.on("window.title", function(win)
    local d = {
        hl.dsp.window.float({ action = "on", window = win }),
        hl.dsp.window.center({ window = win }),
    }
    local pip = fn.move_actions(win) or {}

    fn.resizer(win, "Bitwarden", 20, 54, d, true)
    fn.resizer(win, "Picture[- ]in[- ][Pp]icture", 0, 0, pip, false)
end)

hl.on("window.open", function(win)
    local d = {
        hl.dsp.window.float({ action = "on", window = win }),
        hl.dsp.window.center({ window = win }),
    }
    local pip = fn.move_actions(win) or {}

    fn.resizer(win, "Bitwarden", 20, 54, d, true)
    fn.resizer(win, "Picture[- ]in[- ][Pp]icture", 0, 0, pip, false)
end)
