import importlib.util
import pathlib
import tempfile
import unittest

REPO = pathlib.Path(__file__).resolve().parent.parent
spec = importlib.util.spec_from_file_location("check_static", REPO / "tools" / "check_static.py")
tool = importlib.util.module_from_spec(spec)
spec.loader.exec_module(tool)

HEAD = """## Interface: 16001
## SavedVariables: LMTYAS_DB
## SavedVariablesPerCharacter: LMTYAS_CharDB

"""
FILES = ["Root.lua", "Core/Send.lua", "Core/Logic.lua", "UI/Window.lua", "Stories/Tale.lua"]
DEV = "#@do-not-package@\nDev\\Probe.lua\n#@end-do-not-package@\n"


class CheckStaticTest(unittest.TestCase):
    def check(self, changed=None, toc=FILES, allowed=None, send=("Core/Send.lua",)):
        files = {f: b"local x = 1\n" for f in FILES}
        files["Core/Send.lua"] = b"C_ChatInfo.SendChatMessage(m)\n"
        files["Dev/Probe.lua"] = b"C_Timer.After(1, f)\n"
        files["tests/a_spec.lua"] = b"DoEmote()\n"
        files[".venv/lib/x.lua"] = b"DoEmote()\n"
        files.update(changed or {})
        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp).resolve()
            for name, data in files.items():
                (root / name).parent.mkdir(parents=True, exist_ok=True)
                (root / name).write_bytes(data)
            lines = "".join(f.replace("/", "\\") + "\n" for f in toc)
            (root / "lmtyas.toc").write_text(HEAD + lines + DEV, encoding="utf-8")
            return tool.check(root, allowed or {}, set(send))

    def test_clean_tree_passes_and_counts_every_toc_file(self):
        errs, files = self.check()
        self.assertEqual(errs, [])
        self.assertEqual(files, sorted(FILES))

    def test_forbidden_token_is_found_in_every_folder(self):
        for f in FILES:
            errs, _ = self.check({f: b"C_Timer.After(1, f)\n"})
            self.assertEqual(errs, [f + ": forbidden token C_Timer"])

    def test_token_is_allowed_by_full_path_only(self):
        code = b"C_Timer.After(1, f)\n"
        self.assertEqual(self.check({"UI/Window.lua": code}, allowed={"UI/Window.lua": {"C_Timer"}})[0], [])
        files = FILES + ["Core/Window.lua"]
        errs, _ = self.check({"Core/Window.lua": code}, toc=files, allowed={"UI/Window.lua": {"C_Timer"}})
        self.assertEqual(errs, ["Core/Window.lua: forbidden token C_Timer"])

    def test_only_the_send_file_may_send(self):
        for tok in (b"SendChatMessage", b"PerformEmote"):
            errs, _ = self.check({"UI/Window.lua": b"C_ChatInfo." + tok + b"(m)\n"})
            self.assertEqual(errs, ["UI/Window.lua: must not use " + tok.decode()])

    def test_code_that_runs_by_itself_may_not_ask_for_a_send(self):
        for ask in (b"LMTYAS_SendNext()", b"ns.Sender.Send(x)", b"ns.Player:Next()", b"Player.Next()"):
            for tok in ("C_Timer", "OnUpdate"):
                code = tok.encode() + b" = 1\n" + ask + b"\n"
                errs, _ = self.check({"UI/Window.lua": code}, allowed={"UI/Window.lua": {tok}})
                self.assertEqual(errs, ["UI/Window.lua: runs by itself, so it must not ask for a line to be sent"])
            self.assertEqual(self.check({"UI/Window.lua": ask + b"\n"})[0], [])
        code = b"C_Timer.After(1, f)\nPlayer.NextSendable(1)\n"
        self.assertEqual(self.check({"UI/Window.lua": code}, allowed={"UI/Window.lua": {"C_Timer"}})[0], [])

    def test_file_missing_from_the_toc_is_reported_and_still_scanned(self):
        errs, files = self.check({"UI/New.lua": b"DoEmote()\n"})
        self.assertEqual(errs, ["UI/New.lua: not listed in lmtyas.toc", "UI/New.lua: forbidden token DoEmote"])
        self.assertIn("UI/New.lua", files)

    def test_toc_line_without_a_file_is_reported(self):
        errs, _ = self.check(toc=FILES + ["UI/Gone.lua"])
        self.assertEqual(errs, ["lmtyas.toc lists missing file UI/Gone.lua"])

    def test_rule_for_a_missing_file_is_an_error(self):
        errs, _ = self.check(allowed={"Old.lua": {"C_Timer"}})
        self.assertEqual(errs, ["check_static.py: rule for missing file Old.lua"])
        errs, _ = self.check({"Core/Send.lua": b"\n"}, send=("Sender.lua",))
        self.assertEqual(errs, ["check_static.py: rule for missing file Sender.lua"])

    def test_tabs_line_endings_and_escapes_pass(self):
        self.assertEqual(self.check({"Root.lua": b'local x = 1\r\n\tlocal p = "[%z\\1-\\31\\127]"\r\n'})[0], [])

    def test_control_byte_is_reported_with_file_and_line(self):
        for byte in (b"\x00", b"\x01", b"\x19", b"\x1f", b"\x7f"):
            errs, _ = self.check({"Stories/Tale.lua": b"local a = 1\nlocal p = '" + byte + b"'\n"})
            self.assertEqual(errs, ["Stories/Tale.lua:2: control byte"])

    def test_the_repository_scan_covers_the_toc(self):
        _, files = tool.check(REPO, tool.ALLOWED, tool.SEND_FILES)
        toc = (REPO / "lmtyas.toc").read_text(encoding="utf-8").splitlines()
        want = sorted(ln.replace("\\", "/") for ln in toc if ln.endswith(".lua") and not ln.startswith(("#", "Dev")))
        self.assertGreater(len(want), 25)
        self.assertEqual(files, want)


if __name__ == "__main__":
    unittest.main()
