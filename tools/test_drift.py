"""Tests for tools/drift.py on a fake AddOns folder.

python3 -m unittest discover -s tools
"""
import json
import os
import subprocess
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
SCRIPT = os.path.join(HERE, "drift.py")
sys.path.insert(0, HERE)
import drift  # noqa: E402


class Drift(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addons = os.path.join(self.tmp.name, "AddOns")
        self.state = os.path.join(self.tmp.name, "drift.json")
        self.put("DialogueUI/DialogueUI.toc", "## Title: X\n## Version: 1.0.7 c\n")
        self.put("UALLF/UALLF.toc", "## Version: 1.0.23\n")
        for rel in drift.HASHED:
            self.put(rel, "-- " + rel + "\n")

    def tearDown(self):
        self.tmp.cleanup()

    def put(self, rel, text):
        path = os.path.join(self.addons, rel)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w", encoding="utf-8") as f:
            f.write(text)

    def run_drift(self, *args, cwd=None):
        return subprocess.run([sys.executable, SCRIPT, "--addons", self.addons, "--state", self.state, *args],
                              cwd=cwd or self.tmp.name, capture_output=True, text=True)

    def test_unchanged_is_exit_0_and_silent(self):
        self.assertEqual(self.run_drift("--update").returncode, 0)
        out = self.run_drift()
        self.assertEqual((out.returncode, out.stdout), (0, ""), out.stderr)

    def test_one_line_per_change(self):
        self.run_drift("--update")
        self.put("UALLF/UALLF.toc", "## Version: 1.0.24\n")
        self.put("UALLF/QuestHooks.lua", "-- new\n")
        os.remove(os.path.join(self.addons, "UALLF/CastBarHooks.lua"))
        out = self.run_drift()
        self.assertEqual(out.returncode, 1)
        self.assertEqual(sorted(out.stdout.splitlines()), sorted([
            "UALLF version: 1.0.23 -> 1.0.24",
            "UALLF/QuestHooks.lua: changed",
            "UALLF/CastBarHooks.lua: " + self.recorded("UALLF/CastBarHooks.lua") + " -> missing",
        ]))

    def recorded(self, rel):
        with open(self.state, encoding="utf-8") as f:
            return json.load(f)["sha1 " + rel]

    def test_state_holds_only_versions_and_sha1(self):
        self.run_drift("--update")
        with open(self.state, encoding="utf-8") as f:
            data = json.load(f)
        for key, value in data.items():
            if key.startswith("sha1 "):
                self.assertRegex(value, r"^[0-9a-f]{40}$")
            else:
                self.assertTrue(key.startswith("version "), key)
                self.assertLess(len(value), 20)

    def test_no_state_yet_reports_everything(self):
        out = self.run_drift()
        self.assertEqual(out.returncode, 1)
        self.assertEqual(len(out.stdout.splitlines()), len(drift.VERSIONS) + len(drift.HASHED))

    def test_runs_from_another_folder(self):
        self.run_drift("--update")
        self.assertEqual(self.run_drift(cwd=os.path.dirname(HERE)).returncode, 0)

    def test_missing_addons_folder_is_exit_2(self):
        out = subprocess.run([sys.executable, SCRIPT, "--addons", os.path.join(self.tmp.name, "nope"),
                              "--state", self.state], capture_output=True, text=True)
        self.assertEqual(out.returncode, 2)

    def test_update_refuses_an_empty_folder(self):
        empty = os.path.join(self.tmp.name, "Empty")
        os.makedirs(empty)
        out = subprocess.run([sys.executable, SCRIPT, "--addons", empty, "--state", self.state, "--update"],
                             capture_output=True, text=True)
        self.assertEqual(out.returncode, 2)
        self.assertFalse(os.path.exists(self.state))

    def test_tracked_state_is_valid(self):
        with open(drift.STATE, encoding="utf-8") as f:
            data = json.load(f)
        self.assertEqual(set(data), set(drift.snapshot(self.addons)))


if __name__ == "__main__":
    unittest.main()
