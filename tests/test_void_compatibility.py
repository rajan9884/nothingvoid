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
        """All scripts in config/scripts should be executable."""
        scripts_dir = ROOT / "config" / "scripts"
        for script in scripts_dir.iterdir():
            if script.is_file():
                self.assertTrue(os.access(script, os.X_OK), f"Script not executable: {script}")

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


if __name__ == "__main__":
    unittest.main()
