local vars = require("variables")

-- Environment PATH: ensure user local bin and nothingvoid bin are in PATH
local home = os.getenv("HOME") or "/home/rajan"
local current_path = os.getenv("PATH") or "/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
hl.env("PATH", home .. "/.local/bin:" .. home .. "/nothingvoid/bin:" .. current_path)

-- Themes
hl.env("QT_QPA_PLATFORMTHEME", "qtengine")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")
hl.env("XCURSOR_THEME", vars.cursorTheme)
hl.env("XCURSOR_SIZE", vars.cursorSize)

-- Toolkit backends (pure Wayland, X11 disabled)
hl.env("GDK_BACKEND", "wayland")
hl.env("QT_QPA_PLATFORM", "wayland")
hl.env("SDL_VIDEODRIVER", "wayland")
hl.env("CLUTTER_BACKEND", "wayland")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "wayland")
hl.env("MOZ_ENABLE_WAYLAND", "1")

-- XDG specifications
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")

-- VA-API: Intel Iris Xe needs iHD driver (intel-media-driver package)
hl.env("LIBVA_DRIVER_NAME", "iHD")

-- Others
hl.env("_JAVA_AWT_WM_NONREPARENTING", "1")
