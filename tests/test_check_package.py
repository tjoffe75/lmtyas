import pathlib
import subprocess
import sys
import tempfile
import unittest
import zipfile

CHECK = pathlib.Path(__file__).resolve().parent.parent / "tools" / "check_package.py"

TOC = "## Interface: 16001\n## Title: T\n## Version: v1\n\nCore.lua\n"
BINDINGS = '<Bindings>\n  <Binding name="LMTYAS_TOGGLE">\n    LMTYAS_Toggle()\n  </Binding>\n</Bindings>\n'


def base_files():
    return {
        "lmtyas/lmtyas.toc": TOC.encode(),
        "lmtyas/Core.lua": b"-- core\n",
        "lmtyas/Bindings.xml": BINDINGS.encode(),
        "lmtyas/README.md": b"# r\n",
        "lmtyas/LICENSE": b"MIT License\n",
        "lmtyas/Stories/LICENSE": b"CC BY-NC 4.0\n",
    }


def crlf(b):
    return b.replace(b"\n", b"\r\n")


class CheckPackageTests(unittest.TestCase):
    def run_check(self, pk, bd):
        with tempfile.TemporaryDirectory() as d:
            d = pathlib.Path(d)
            paths = []
            for name, files in (("pk.zip", pk), ("bd.zip", bd)):
                p = d / name
                with zipfile.ZipFile(p, "w") as z:
                    for n, data in files.items():
                        z.writestr(n, data)
                paths.append(str(p))
            return subprocess.run(
                [sys.executable, str(CHECK), "--packager-zip", paths[0], "--build-zip", paths[1]],
                capture_output=True, text=True,
            )

    def test_identical(self):
        r = self.run_check(base_files(), base_files())
        self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
        self.assertIn("check_package: OK", r.stdout)

    def test_packager_changelog(self):
        pk = base_files()
        pk["lmtyas/CHANGELOG.md"] = b"x"
        self.assertEqual(self.run_check(pk, base_files()).returncode, 0)

    def test_both_changelog_differ(self):
        pk, bd = base_files(), base_files()
        pk["lmtyas/CHANGELOG.md"] = b"a"
        bd["lmtyas/CHANGELOG.md"] = b"b"
        self.assertEqual(self.run_check(pk, bd).returncode, 0)

    def test_crlf_and_version(self):
        pk = base_files()
        pk["lmtyas/lmtyas.toc"] = crlf(TOC.replace("v1", "v1.0.0-beta1").encode())
        pk["lmtyas/Bindings.xml"] = crlf(BINDINGS.encode())
        r = self.run_check(pk, base_files())
        self.assertEqual(r.returncode, 0, r.stdout)

    def test_crlf_in_all_text_files(self):
        # The packager ships text files as CRLF; build.py ships the repo bytes.
        pk = base_files()
        for n in ("lmtyas/Core.lua", "lmtyas/README.md", "lmtyas/lmtyas.toc", "lmtyas/Bindings.xml"):
            pk[n] = crlf(pk[n])
        r = self.run_check(pk, base_files())
        self.assertEqual(r.returncode, 0, r.stdout)

    def test_crlf_does_not_hide_content_change(self):
        pk = base_files()
        pk["lmtyas/Core.lua"] = b"-- other\r\n"
        r = self.run_check(pk, base_files())
        self.assertEqual(r.returncode, 1)
        self.assertIn("content differs: lmtyas/Core.lua", r.stdout)

    def test_binary_is_compared_exactly(self):
        pk, bd = base_files(), base_files()
        pk["lmtyas/Media/icon.tga"] = b"\x00\r\n\x01"
        bd["lmtyas/Media/icon.tga"] = b"\x00\n\x01"
        r = self.run_check(pk, bd)
        self.assertEqual(r.returncode, 1)
        self.assertIn("content differs: lmtyas/Media/icon.tga", r.stdout)

    def test_extra_file(self):
        pk = base_files()
        pk["lmtyas/notes.md"] = b"n"
        r = self.run_check(pk, base_files())
        self.assertEqual(r.returncode, 1)
        self.assertIn("lmtyas/notes.md", r.stdout)

    def test_content_differs(self):
        pk = base_files()
        pk["lmtyas/Core.lua"] = b"-- other\n"
        r = self.run_check(pk, base_files())
        self.assertEqual(r.returncode, 1)
        self.assertIn("lmtyas/Core.lua", r.stdout)

    def test_forbidden_path(self):
        pk, bd = base_files(), base_files()
        pk["lmtyas/Dev/Probe.lua"] = bd["lmtyas/Dev/Probe.lua"] = b"x"
        self.assertEqual(self.run_check(pk, bd).returncode, 1)

    def test_probe_in_bindings(self):
        pk, bd = base_files(), base_files()
        pk["lmtyas/Bindings.xml"] = bd["lmtyas/Bindings.xml"] = b'<Binding name="LMTYAS_PROBE_A"/>\n'
        self.assertEqual(self.run_check(pk, bd).returncode, 1)

    def test_unsubstituted_version(self):
        pk, bd = base_files(), base_files()
        toc = (TOC + "## X: @project-version@\n").encode()
        pk["lmtyas/lmtyas.toc"] = bd["lmtyas/lmtyas.toc"] = toc
        self.assertEqual(self.run_check(pk, bd).returncode, 1)

    def test_do_not_package_in_toc(self):
        pk, bd = base_files(), base_files()
        toc = (TOC + "#@do-not-package@\n").encode()
        pk["lmtyas/lmtyas.toc"] = bd["lmtyas/lmtyas.toc"] = toc
        self.assertEqual(self.run_check(pk, bd).returncode, 1)

    def test_missing_stories_license(self):
        pk, bd = base_files(), base_files()
        del pk["lmtyas/Stories/LICENSE"]
        del bd["lmtyas/Stories/LICENSE"]
        self.assertEqual(self.run_check(pk, bd).returncode, 1)

    def test_wrong_interface(self):
        pk, bd = base_files(), base_files()
        toc = TOC.replace("16001", "11508").encode()
        pk["lmtyas/lmtyas.toc"] = bd["lmtyas/lmtyas.toc"] = toc
        self.assertEqual(self.run_check(pk, bd).returncode, 1)

    def test_missing_zip(self):
        r = subprocess.run(
            [sys.executable, str(CHECK), "--packager-zip", "nonexistent.zip", "--build-zip", "nonexistent.zip"],
            capture_output=True, text=True,
        )
        self.assertEqual(r.returncode, 2)


if __name__ == "__main__":
    unittest.main()
