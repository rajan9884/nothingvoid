//@ pragma IconTheme Rice
// own icon theme, not qtengine: not loaded — Qt searches only hicolor, and kcalc etc. empty circles (#11)
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Pipewire
import "bar"
import "buds"
import "cal"
import "charms"
import "clip"
import "deck"
import "glyph"
import "home"
import "launcher"
import "power"
import "prefs"
import "quick"
import "settings"
import "shot"
import "wall"
import "keys"
import "polkit"

// glyph: rice in nothing os spirit. Home on wallpaper, bar, launcher, quick settings,
// Glyph bars at edges instead of OSD, notification island, power menu, settings, deck (dashboard bottom), clipboard, charms (emoji and symbols), screenshots, wallpaper. Lock — separate process (lock.qml).
// Switches with demonshot via `rice switch` / Rice app — hypr binds shared (shell:*), each shell takes its own
ShellRoot {
    id: shell

    function callPanel(loader, fn) {
        if (!loader.active) loader.active = true;
        if (loader.item) loader.item[fn]();
    }

    Launcher { id: launcher }
    Quick {
        id: quick
        onPowerRequested: callPanel(powerL, "open")
        onSettingsRequested: callPanel(prefsL, "open")
        onPortalRequested: Sys.openPortal()
    }
    // Lazy-load modal overlays on first use so idle qs RAM/GPU stays lean
    Loader { id: powerL; active: false; source: "power/Power.qml" }
    Loader { id: prefsL; active: false; source: "prefs/Prefs.qml" }
    Connections { target: prefsL.item; function onWallRequested() { callPanel(wallsL, "open"); } }
    Glyph {}
    Buds {}
    Loader { id: calL; active: false; source: "cal/Cal.qml" }
    Loader { id: clipL; active: false; source: "clip/Clip.qml" }
    Loader { id: charmsL; active: false; source: "charms/Charms.qml" }
    Deck { id: deck }
    Loader { id: shotL; active: false; source: "shot/Shot.qml" }
    Loader { id: wallsL; active: false; source: "wall/Walls.qml" }
    Loader { id: keysL; active: false; source: "keys/Keys.qml" }
    PolkitAgent { id: polkitAgent }

    Variants {
        model: Quickshell.screens
        Scope {
            id: s
            required property var modelData
            Back { screen: s.modelData }
            // bar and home can be removed from screen (settings → display), wallpaper stays. Hide home surface when windows occupy workspace to save fullscreen GPU buffers.
            Home { screen: s.modelData; visible: Theme.scr(s.modelData.name, "home") && (Hyprland.monitorFor(s.modelData)?.activeWorkspace?.toplevels.values.length ?? 0) === 0 }
            Hot { screen: s.modelData; onTriggered: quick.peek() }
            Bar {
                screen: s.modelData
                visible: Theme.scr(s.modelData.name, "bar")
                onMarkClicked: launcher.toggle()
                onTrayClicked: quick.toggle()
                onPowerClicked: callPanel(powerL, powerL.item?.visible ? "close" : "open")
                onClockClicked: callPanel(calL, "toggle")
            }
        }
    }

// hypr like demonshot: its Rules (settings/Rules.qml, same ~/.config/demonshot/rules.json) sets monitor, input,
// motion, night and hypridle; on top Theme.apply — own border colors, rounding and kitty. We call it on theme change
    Component.onCompleted: {
        hypr();
        if (Theme.state.paint) Theme.apps(); // rice start sets links to term/ — color must be returned
        Rules.night();
        Rules.idle();
    }
    // what lives in hypr config. It re-reads it itself: saved any hypr file (live links — git pull and branch switch), hyprctl reload —
// branch), hyprctl reload — returns variables.lua defaults: demonshot borders, monitor, input, animations. Overlay ours again.
// hyprctl eval configreloaded doesn't send — no loop. Night and hypridle — own processes, reload doesn't touch them
    function hypr() {
        Rules.monitor();
        Rules.input();
        Rules.motion();
        Theme.apply();
    }
    Connections {
        target: Hyprland
        function onRawEvent(e) { if (e.name === "configreloaded") shell.hypr(); }
    }
    // screen connected — its scale and hertz from prefs → display (Rules.store.outs)
    Connections {
        target: Quickshell
        function onScreensChanged() { Rules.monitor(true); }
    }
    Connections {
        target: Theme
        function onGreysChanged() { paint.restart(); }
    }
// theme or color changed (style, new wallpaper) — windows, kitty, gtk and qt. In 300 ms: new wallpaper tones don't come immediately,
// and gtk not worth poking twice
    Timer { id: paint; interval: 300; onTriggered: { Theme.apply(); Theme.apps(); } }
    // wallpaper tones (Theme.pick) — here, not in Theme: lock loads it, it has ready ones from glyph.json. Empty — wallpaper copy not
    // loaded (grays give 16 colors): old tones remain. New wallpaper — from first tone
    ColorQuantizer {
        source: Theme.url(Theme.wallSrc(Theme.wall))
        depth: 4
        rescaleSize: 64
        onColorsChanged: {
            if (!colors.length) return;
            const t = Theme.pick(colors);
            if (t.join() === Theme.state.tones.join()) return;
            Theme.state.tones = t;
            Theme.state.paintAt = 0;
        }
    }
    Connections {
        target: Theme.state
        function onRoundingChanged() { Theme.apply(); }
    }
    // ultra mode toggles blur and shadows over settings — windows repaint (hertz and motion set by Rules.setMode itself).
    // Game — same plus animations
    Connections {
        target: Rules.store
        function onUltraChanged() { Theme.apply(); }
        function onGameChanged() { Rules.motion(); Theme.apply(); }
    }

    // Launcher opens only on Super+Space (shell:menu). Super tap removed.
    // launcherArm/launcherInterrupt kept so demonshot shell compat stubs don't error
    Shortcut { name: "launcher"; description: "launcher (unused — use Super+Space)"; onPressed: {} }
    Shortcut { name: "launcherArm"; description: "stub — no-op"; onPressed: {} }
    Shortcut { name: "launcherInterrupt"; description: "stub — no-op"; onPressed: {} }
    // Super+Space → deck / bottom dashboard
    Shortcut { name: "altar"; description: "deck: bottom dashboard"; onPressed: deck.toggle() }
    Shortcut { name: "quick"; description: "quick settings"; onPressed: quick.toggle() }
    Shortcut { name: "ward"; description: "quick settings"; onPressed: quick.toggle() } // Super+N at demonshot — same toggles
    Shortcut { name: "settings"; description: "settings"; onPressed: callPanel(prefsL, "toggle") }
    Shortcut { name: "power"; description: "power menu"; onPressed: callPanel(powerL, powerL.item?.visible ? "close" : "open") }
    Shortcut { name: "shot"; description: "screenshot"; onPressed: callPanel(shotL, "open") }
    Shortcut { name: "pact"; description: "vpn: cloudflare warp"; onPressed: Sys.toggleVpn() }
    Shortcut { name: "clip"; description: "clipboard"; onPressed: callPanel(clipL, "toggle") }
    Shortcut { name: "charms"; description: "emoji, kaomoji, symbols"; onPressed: callPanel(charmsL, "toggle") }
    Shortcut { name: "wall"; description: "wallpapers"; onPressed: callPanel(wallsL, "toggle") }
    Shortcut { name: "menu"; description: "app launcher menu"; onPressed: launcher.toggle() }
    Shortcut { name: "keys"; description: "keybindings cheatsheet"; onPressed: callPanel(keysL, "toggle") }
    Shortcut { name: "game"; description: "game mode"; onPressed: Rules.store.game = !Rules.store.game }
    // screen recording shortcuts — keybinds call these so UI and keybinds share the same toggleRec() logic
    Shortcut { name: "rec";       description: "record full screen + audio"; onPressed: { Theme.state.recArea = 0; Theme.state.recAudio = 1; Sys.toggleRec(); } }
    Shortcut { name: "recSilent"; description: "record full screen, no audio"; onPressed: { Theme.state.recArea = 0; Theme.state.recAudio = 0; Sys.toggleRec(); } }
    Shortcut { name: "recRegion"; description: "record region, no audio";     onPressed: { Theme.state.recArea = 1; Theme.state.recAudio = 0; Sys.toggleRec(); } }

    component Shortcut: GlobalShortcut { appid: "shell" }
}
