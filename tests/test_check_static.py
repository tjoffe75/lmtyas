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


class TidyTest(unittest.TestCase):
    def tidy(self, files):
        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp).resolve()
            for name, text in files.items():
                (root / name).parent.mkdir(parents=True, exist_ok=True)
                (root / name).write_text(text, encoding="utf-8")
            return tool.check_tidy(root, [f for f in files if f.startswith("Core/")])

    def body(self, lines, head="local function f()"):
        return head + "\n" + "  x()\n" * (lines - 2) + "end\n"

    def test_a_function_may_be_as_long_as_the_limit(self):
        self.assertEqual(self.tidy({"Core/A.lua": self.body(tool.MAX_FUNCTION_LINES)}), [])

    def test_a_longer_function_is_named_by_its_first_line(self):
        n = tool.MAX_FUNCTION_LINES + 1
        for head in ("local function f()", "function A:B()", 'x:SetScript("OnClick", function()'):
            errs = self.tidy({"Core/A.lua": "local a = 1\n" + self.body(n, head)})
            self.assertEqual(errs, [f"Core/A.lua:2: function of {n} lines (at most {n - 1})"])

    def test_tests_and_tools_may_have_long_functions(self):
        self.assertEqual(self.tidy({"tests/a_spec.lua": self.body(200)}), [])

    def test_plan_numbers_are_found_everywhere(self):
        for text in ("-- why (" + "D" + "-07)", "-- " + "WR" + "-01: why", "-- why (" + "04" + ".4)"):
            for f in ("Core/A.lua", "tests/a_spec.lua", "tools/a.py", "Dev/P.lua"):
                self.assertEqual(self.tidy({f: "\n" + text + "\n"}), [f"{f}:2: plan number"])

    def test_other_words_with_numbers_are_fine(self):
        self.assertEqual(self.tidy({"Core/A.lua": "-- UTF-8, 0.4 s, version 1.60.1, a-1\n"}), [])



class RulesForGoodCodeTest(unittest.TestCase):
    def test_a_file_says_at_the_top_what_it_is_for(self):
        job = "-- The strip above the pages.\n"
        for good in (job, "local _, ns = ...\n\n" + job + "local Strip = {}\n", "local A = ns.A\n" + job + "\nfunction A.B() end\n"):
            self.assertEqual(tool.check_job({"UI/A.lua": good}), [], good)
        for bad in ("", "local _, ns = ...\n", "ns.A = {}\n" + job, "local _, ns = ...\n-- Adds one.\nlocal function add() end\n"):
            self.assertEqual(tool.check_job({"UI/A.lua": bad}), ["UI/A.lua: say at the top what this file is for"], bad)
        self.assertEqual(tool.check_job({"Stories/A.lua": "x()\n"}), [])

    def test_a_long_file_is_a_reminder(self):
        n = tool.LONG_FILE
        self.assertEqual(tool.long_files({"UI/A.lua": "x\n" * n}), [])
        self.assertEqual(tool.long_files({"UI/A.lua": "x\n" * (n + 1)}), [f"UI/A.lua: {n + 1} lines. Does it still have one job?"])

    def test_only_the_player_uses_the_cursor(self):
        code = "local at = ns.Cursor.index\n"
        for f in ("Core/Cursor.lua", "Core/Player.lua", "Core/PlayerEcho.lua"):
            self.assertEqual(tool.check_cursor({f: code}), [])
        self.assertEqual(tool.check_cursor({"UI/A.lua": code}), ["UI/A.lua: must not use ns.Cursor"])
        self.assertEqual(tool.check_cursor({"UI/A.lua": "-- ns.Cursor\n"}), [])

    def text(self, code, name="UI/A.lua"):
        return len(tool.check_text({name: code}, {"Core/Copy.lua"}))

    def test_text_for_the_player_outside_copy_is_found(self):
        for code in ('return { "Give it a title." }', 'x = "You have " .. n .. " stories; delete one."',
                     'fs:SetText("Tell")', 'ns.Print( "saved")'):
            self.assertEqual(self.text(code), 1, code)
            self.assertEqual(self.text(code, "Core/Copy.lua"), 0)
            self.assertEqual(self.text(code, "Stories/A.lua"), 0)

    def test_other_strings_are_fine(self):
        for code in ('fs:SetText("")', 'fs:SetText(Copy.tell)', 'fs:SetText(n .. ".")', 'x = "If asked..."',
                     'x = { "Elwynn Forest", "Westfall" }', '-- as in "Give it a title."', 'b:SetPoint("LEFT", a, "RIGHT")'):
            self.assertEqual(self.text(code), 0, code)

    def unused(self, sources, extra="", allowed=()):
        return tool.check_unused(sources, extra, dict.fromkeys(allowed, "why"))

    def test_a_function_that_nothing_uses_is_found(self):
        src = "function A.Old()\nend\nfunction A:Used()\nend\n-- Old is not used\n"
        self.assertEqual(self.unused({"Core/A.lua": src, "UI/B.lua": "A:Used()"}), ["Core/A.lua: nothing uses A.Old"])
        self.assertEqual(self.unused({"Core/A.lua": src, "UI/B.lua": "A:Used()"}, "<Binding>A.Old()</Binding>"), [])

    def test_a_text_that_nothing_shows_is_found(self):
        src = 'ns.Copy = {\n  shown = "a",\n  old = "b",\n}\n'
        self.assertEqual(self.unused({"Core/Copy.lua": src, "UI/B.lua": "Copy.shown"}), ["Core/Copy.lua: nothing uses Copy.old"])

    def test_an_exception_that_is_not_needed_any_more_is_an_error(self):
        src = {"Core/A.lua": "function A.F()\nend\n"}
        self.assertEqual(self.unused(src, allowed=["A.F"]), [])
        self.assertEqual(self.unused(src, "A.F", ["A.F"]), ["check_static.py: UNUSED_ALLOWED does not need A.F"])
        self.assertEqual(self.unused({}, allowed=["A.Gone"]), ["check_static.py: UNUSED_ALLOWED does not need A.Gone"])


if __name__ == "__main__":
    unittest.main()
