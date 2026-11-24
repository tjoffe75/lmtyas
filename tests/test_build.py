import pathlib
import subprocess
import sys
import tempfile
import unittest
import xml.dom.minidom
import zipfile

BUILD = pathlib.Path(__file__).resolve().parent.parent / "tools" / "build.py"

TOC = """## Interface: 16001
## Title: T
## Version: @project-version@
## SavedVariables: LMTYAS_DB

Core.lua
#@do-not-package@
Dev\\Probe.lua
Dev\\TestStories.lua
#@end-do-not-package@
"""

BINDINGS = """<Bindings>
  <Binding name="LMTYAS_TOGGLE" header="LMTYAS">
    LMTYAS_Toggle()
  </Binding>
  <!--@do-not-package@-->
  <Binding name="LMTYAS_PROBE_A">
    LMTYAS_ProbeKey("A")
  </Binding>
  <!--@end-do-not-package@-->
</Bindings>
"""


def make_fixture(root, with_dev=True, toc=TOC):
    root = pathlib.Path(root)
    (root / "lmtyas.toc").write_text(toc, encoding="utf-8")
    (root / "Core.lua").write_text("-- core\n", encoding="utf-8")
    (root / "Bindings.xml").write_text(BINDINGS, encoding="utf-8")
    (root / "README.md").write_text("# r\n", encoding="utf-8")
    (root / "NOTES.md").write_text("# n\n", encoding="utf-8")
    for d in ("tests", "tools", ".planning", ".venv", ".github"):
        (root / d).mkdir()
        (root / d / "x.txt").write_text("x", encoding="utf-8")
    (root / "LICENSE").write_text("MIT License\n", encoding="utf-8")
    (root / "Stories").mkdir()
    (root / "Stories" / "LICENSE").write_text("CC BY-NC 4.0\n", encoding="utf-8")
    (root / ".venv" / "LICENSE").write_text("decoy", encoding="utf-8")
    (root / "tests" / "LICENSE").write_text("decoy", encoding="utf-8")
    if with_dev:
        (root / "Dev").mkdir()
        (root / "Dev" / "Probe.lua").write_text("-- probe\n", encoding="utf-8")
        (root / "Dev" / "TestStories.lua").write_text("-- stories\n", encoding="utf-8")


def run_build(root, dev=False):
    args = [sys.executable, str(BUILD), "--root", str(root)]
    if dev:
        args.append("--dev")
    return subprocess.run(args, capture_output=True, text=True)


def only_zip(root):
    zips = list((pathlib.Path(root) / "dist").glob("*.zip"))
    assert len(zips) == 1, zips
    with zipfile.ZipFile(zips[0]) as zf:
        return _Z({n: zf.read(n) for n in zf.namelist()})


class _Z:
    def __init__(self, data):
        self.data = data

    def namelist(self):
        return list(self.data)

    def read(self, name):
        return self.data[name]


class BuildTests(unittest.TestCase):
    def test_release(self):
        with tempfile.TemporaryDirectory() as d:
            make_fixture(d)
            r = run_build(d)
            self.assertEqual(r.returncode, 0, r.stderr)
            z = only_zip(d)
            names = z.namelist()
            self.assertTrue(all(n.startswith("lmtyas/") for n in names), names)
            for n in ("lmtyas/lmtyas.toc", "lmtyas/Core.lua", "lmtyas/Bindings.xml"):
                self.assertIn(n, names)
            for bad in ("/Dev/", "/tests/", "/tools/", ".planning", ".venv", ".github"):
                self.assertFalse(any(bad in n for n in names), bad)
            self.assertIn("lmtyas/LICENSE", names)
            self.assertIn("lmtyas/Stories/LICENSE", names)
            self.assertNotIn("lmtyas/.venv/LICENSE", names)
            self.assertNotIn("lmtyas/tests/LICENSE", names)
            mds = [n for n in names if n.endswith(".md")]
            self.assertEqual(mds, ["lmtyas/README.md"])
            toc = z.read("lmtyas/lmtyas.toc").decode()
            self.assertNotIn("Probe", toc)
            self.assertNotIn("TestStories", toc)
            self.assertFalse(any("TestStories" in n for n in names))
            self.assertNotIn("do-not-package", toc)
            self.assertNotIn("@project-version@", toc)
            b = z.read("lmtyas/Bindings.xml").decode()
            self.assertNotIn("PROBE_A", b)
            xml.dom.minidom.parseString(b)

    def test_dev(self):
        with tempfile.TemporaryDirectory() as d:
            make_fixture(d)
            r = run_build(d, dev=True)
            self.assertEqual(r.returncode, 0, r.stderr)
            z = only_zip(d)
            names = z.namelist()
            self.assertIn("lmtyas/Dev/Probe.lua", names)
            self.assertIn("lmtyas/Dev/TestStories.lua", names)
            self.assertIn("lmtyas/Stories/LICENSE", names)
            self.assertIn("-dev.zip", r.stdout)
            self.assertIn("Dev\\Probe.lua", z.read("lmtyas/lmtyas.toc").decode())
            b = z.read("lmtyas/Bindings.xml").decode()
            self.assertIn("PROBE_A", b)
            xml.dom.minidom.parseString(b)

    def test_missing_file_fails(self):
        with tempfile.TemporaryDirectory() as d:
            make_fixture(d, with_dev=False)
            r = run_build(d, dev=True)
            self.assertNotEqual(r.returncode, 0)
            self.assertIn("TOC lists missing file", r.stderr + r.stdout)


if __name__ == "__main__":
    unittest.main()
