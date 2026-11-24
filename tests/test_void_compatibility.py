import json
import os
from pathlib import Path
import subprocess
import unittest

ROOT = Path(__file__).resolve().parent.parent


class TestVoidCompatibility(unittest.TestCase):
    def test_bash_syntax_install(self):
        install_script = ROOT / "install.sh"
        res = subprocess.run(["bash", "-n", str(install_script)], capture_output=True, text=True)
        self.assertEqual(res.returncode, 0, f"Syntax error in install.sh: {res.stderr}")

    def test_sh_syntax_rice(self):
        rice_script = ROOT / "config" / "quickshell" / "rice" / "rice"
        res = subprocess.run(["sh", "-n", str(rice_script)], capture_output=True, text=True)
        self.assertEqual(res.returncode, 0, f"Syntax error in rice script: {res.stderr}")

    def test_all_link_sources_exist(self):
        """Verify that every source defined in install.sh LINKS array exists in the repo."""
        install_script = ROOT / "install.sh"
        with open(install_script, "r", encoding="utf-8") as f:
            lines = f.readlines()

        in_links = False
        link_sources = []
        for line in lines:
            line = line.strip()
            if line.startswith("LINKS=("):
                in_links = True
                continue
            if in_links and line == ")":
                break
            if in_links and line and not line.startswith("#"):
                clean = line.strip('"').strip("'")
                parts = clean.split()
                if len(parts) >= 2:
                    src = parts[0].replace("$G", "config/quickshell/glyph")
                    link_sources.append(src)

        for src in link_sources:
            full_path = ROOT / src
            self.assertTrue(full_path.exists(), f"Source path in LINKS missing: {full_path}")

    def test_scripts_executable(self):
        """All scripts in config/scripts and bin should be executable."""
        scripts_dir = ROOT / "config" / "scripts"
        for script in scripts_dir.iterdir():
            if script.is_file():
                self.assertTrue(os.access(script, os.X_OK), f"Script not executable: {script}")

        bin_dir = ROOT / "bin"
        if bin_dir.exists():
            for script in bin_dir.iterdir():
                if script.is_file():
                    self.assertTrue(os.access(script, os.X_OK), f"Bin script not executable: {script}")

    def test_aliases_contain_void_commands(self):
        """config/shell/aliases must contain XBPS power aliases and service toggles."""
        aliases_file = ROOT / "config" / "shell" / "aliases"
        content = aliases_file.read_text(encoding="utf-8")
        for expected in ["alias xi=", "alias xu=", "alias xclean=", "alias vp-sync=", "docker-on", "ssh-on", "warp-on"]:
            self.assertIn(expected, content, f"Missing alias: {expected}")

    def test_execs_lua_calls_void_audio_init(self):
        """execs.lua must invoke void-audio-init on Hyprland startup."""
        execs_lua = ROOT / "config" / "hypr" / "hyprland" / "execs.lua"
        content = execs_lua.read_text(encoding="utf-8")
        self.assertIn("void-audio-init", content)

    def test_keybinds_rec_region(self):
        """keybinds.lua must bind shell:recRegion."""
        keybinds_lua = ROOT / "config" / "hypr" / "hyprland" / "keybinds.lua"
        content = keybinds_lua.read_text(encoding="utf-8")
        self.assertIn("shell:recRegion", content)

    def test_quick_qml_smooth_scrolling(self):
        """Quick.qml notifications ListView must have pixelAligned and WheelHandler for smooth scrolling."""
        quick_qml = ROOT / "config" / "quickshell" / "glyph" / "quick" / "Quick.qml"
        content = quick_qml.read_text(encoding="utf-8")
        self.assertIn("pixelAligned: true", content)
        self.assertIn("WheelHandler", content)

    def test_sys_qml_safe_rec(self):
        """Sys.qml must check slurp selection before starting gpu-screen-recorder."""
        sys_qml = ROOT / "config" / "quickshell" / "glyph" / "Sys.qml"
        content = sys_qml.read_text(encoding="utf-8")
        self.assertIn("SEL=$(slurp", content)


    def test_void_execs_lua_handles_libexec(self):
        """execs.lua must check /usr/libexec for polkit and geoclue."""
        execs_lua = ROOT / "config" / "hypr" / "hyprland" / "execs.lua"
        content = execs_lua.read_text(encoding="utf-8")
        self.assertIn("/usr/libexec/polkit-gnome-authentication-agent-1", content)
        self.assertIn("/usr/libexec/geoclue-2.0/demos/agent", content)

    def test_power_qml_void_commands(self):
        """Power.qml must support loginctl suspend/poweroff/reboot."""
        power_qml = ROOT / "config" / "quickshell" / "glyph" / "power" / "Power.qml"
        content = power_qml.read_text(encoding="utf-8")
        self.assertIn("loginctl", content)
        self.assertIn("suspend", content)
        self.assertIn("poweroff", content)
        self.assertIn("reboot", content)

    def test_sys_qml_elogind_inhibit(self):
        """Sys.qml must check elogind-inhibit."""
        sys_qml = ROOT / "config" / "quickshell" / "glyph" / "Sys.qml"
        content = sys_qml.read_text(encoding="utf-8")
        self.assertIn("elogind-inhibit", content)

    def test_rules_json_and_glyph_json(self):
        """Generated rules.json and glyph.json if present must be valid JSON."""
        home = Path.home()
        rules_json = home / ".config" / "demonshot" / "rules.json"
        if rules_json.exists():
            with open(rules_json, "r") as f:
                data = json.load(f)
            self.assertIsInstance(data, dict)

        glyph_json = home / ".local" / "state" / "rice" / "glyph.json"
        if glyph_json.exists():
            with open(glyph_json, "r") as f:
                data = json.load(f)
            self.assertIsInstance(data, dict)

    def test_btop_glyph_theme_has_red_accent(self):
        """btop glyph.theme must feature Nothing Red (#D71921) accents."""
        theme_file = ROOT / "config" / "quickshell" / "glyph" / "term" / "btop" / "themes" / "glyph.theme"
        content = theme_file.read_text(encoding="utf-8")
        self.assertIn('theme[hi_fg]="#D71921"', content)
        self.assertIn('theme[selected_bg]="#D71921"', content)
        self.assertIn('theme[proc_misc]="#D71921"', content)
        self.assertIn('theme[cpu_end]="#D71921"', content)

    def test_rules_lua_floating_video_and_pdf(self):
        """rules.lua must define floating rules for video players and PDF viewers."""
        rules_lua = ROOT / "config" / "hypr" / "hyprland" / "rules.lua"
        content = rules_lua.read_text(encoding="utf-8")
        self.assertIn("float_video", content)
        self.assertIn("float_pdf", content)
        self.assertIn("mpv", content)
        self.assertIn("org.gnome.Evince", content)

    def test_mpv_and_imv_configs(self):
        """mpv and imv configs must exist with Nothing OS font and color styling."""
        mpv_conf = ROOT / "config" / "mpv" / "mpv.conf"
        imv_conf = ROOT / "config" / "imv" / "config"
        self.assertTrue(mpv_conf.exists())
        self.assertTrue(imv_conf.exists())
        self.assertIn("Space Grotesk", mpv_conf.read_text(encoding="utf-8"))
        self.assertIn("Space Grotesk", imv_conf.read_text(encoding="utf-8"))

    def test_void_backlight_persistence(self):
        """void-backlight script must exist, be executable, and support save/restore."""
        backlight_script = ROOT / "bin" / "void-backlight"
        self.assertTrue(backlight_script.exists())
        self.assertTrue(os.access(backlight_script, os.X_OK))
        res = subprocess.run(["bash", "-n", str(backlight_script)], capture_output=True, text=True)
        self.assertEqual(res.returncode, 0, f"Bash syntax error: {res.stderr}")

    def test_portal_and_env_configs(self):
        """portals.conf and env.lua must contain correct desktop integration settings."""
        portals_conf = ROOT / "config" / "xdg-desktop-portal" / "portals.conf"
        env_lua = ROOT / "config" / "hypr" / "hyprland" / "env.lua"
        execs_lua = ROOT / "config" / "hypr" / "hyprland" / "execs.lua"
        self.assertTrue(portals_conf.exists())
        self.assertIn("default=hyprland;gtk;", portals_conf.read_text(encoding="utf-8"))
        self.assertIn("MOZ_ENABLE_WAYLAND", env_lua.read_text(encoding="utf-8"))
        self.assertIn("dbus-update-activation-environment", execs_lua.read_text(encoding="utf-8"))
        self.assertIn("void-backlight restore", execs_lua.read_text(encoding="utf-8"))

    def test_sddm_glyph_theme(self):
        """SDDM glyph theme must exist with metadata, theme configuration, and Main.qml."""
        sddm_dir = ROOT / "config" / "sddm" / "glyph"
        self.assertTrue((sddm_dir / "Main.qml").exists())
        self.assertTrue((sddm_dir / "metadata.desktop").exists())
        self.assertTrue((sddm_dir / "theme.conf").exists())
        metadata = (sddm_dir / "metadata.desktop").read_text(encoding="utf-8")
        self.assertIn("Name=glyph", metadata)
        self.assertIn("Theme-Id=glyph", metadata)



if __name__ == "__main__":
    unittest.main()
