local vars = require("variables")
local fn   = require("hyprland.functions")

hl.on("hyprland.start", function()
    -- Sync Wayland and desktop environment to DBus
    hl.exec_cmd("dbus-update-activation-environment --all")

    -- in nested session system daemons already run outside
    if vars.nested then return end

    -- Authentic Void audio stack (PipeWire, WirePlumber, PipeWire-Pulse, ALSA mixer)
    -- Must start before desktop shell and clients so PipeWire sockets & sinks exist
    hl.exec_cmd(os.getenv("HOME") .. "/.local/bin/void-audio-init")

    -- Restore hardware display brightness state
    hl.exec_cmd("void-backlight restore")

    -- Shell: the one selected in rice
    hl.exec_cmd(vars.rice .. " start")

    -- Keyring and auth
    hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")
    local polkit_agent = "/usr/libexec/polkit-gnome-authentication-agent-1"
    local f_polkit = io.open(polkit_agent, "r")
    if f_polkit then
        f_polkit:close()
    else
        polkit_agent = "/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1"
    end
    hl.exec_cmd(polkit_agent)

    -- Bluetooth agent: without it BlueZ won't ask pairing code, and headphones like Ear (3) won't pair from Quick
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
