import pathlib
import subprocess
import sys
import tempfile
import unittest

TOOL = pathlib.Path(__file__).resolve().parent.parent / "tools" / "check_static.py"

TOC = b"""## Interface: 16001
## SavedVariables: LMTYAS_DB
## SavedVariablesPerCharacter: LMTYAS_CharDB

Core.lua
Stories\\Tale.lua
"""


class CheckStaticTest(unittest.TestCase):
    def check(self, core=b"local x = 1\n", tale=b"local y = 2\n"):
        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp)
            (root / "Stories").mkdir()
            (root / "lmtyas.toc").write_bytes(TOC)
            (root / "Core.lua").write_bytes(core)
            (root / "Stories" / "Tale.lua").write_bytes(tale)
            r = subprocess.run([sys.executable, str(TOOL), "--root", str(root)], capture_output=True, text=True)
            return r.returncode, r.stdout

    def test_clean_tree_passes(self):
        self.assertEqual(self.check(), (0, ""))

    def test_tab_and_line_endings_pass(self):
        self.assertEqual(self.check(core=b"local x = 1\r\n\tlocal y = 2\r\n")[0], 0)

    def test_escaped_bytes_pass(self):
        self.assertEqual(self.check(core=b'local p = "[%z\\1-\\31\\127]"\n')[0], 0)

    def test_control_byte_is_reported_with_file_and_line(self):
        for byte in (b"\x00", b"\x01", b"\x19", b"\x1f", b"\x7f"):
            code, out = self.check(tale=b"local a = 1\nlocal p = '" + byte + b"'\n")
            self.assertEqual(code, 1)
            self.assertIn("Tale.lua:2: control byte", out)

    def test_forbidden_token_is_reported(self):
        code, out = self.check(core=b"C_Timer.After(1, f)\n")
        self.assertEqual(code, 1)
        self.assertIn("forbidden token C_Timer", out)


if __name__ == "__main__":
    unittest.main()
