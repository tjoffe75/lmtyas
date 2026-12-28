"""What tools/sim_check.py makes of the simulator's output. The simulator itself is not needed."""
import pathlib
import sys
import unittest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent / "tools"))
import sim_check  # noqa: E402


class Judge(unittest.TestCase):
    def test_all_well(self):
        self.assertEqual(sim_check.judge("noise\nSIM ok a\nSIM ok b\nSIM done\n"), (2, []))

    def test_listed_as_frame_text(self):
        out = '  "SIM ok a" [FontString] (1x1) text="SIM ok a" font="x"\n  "SIM done" [FontString] text="SIM done" font="x"\n'
        self.assertEqual(sim_check.judge(out), (1, []))

    def test_failed_check_and_lua_error(self):
        passed, problems = sim_check.judge("SIM ok a\nSIM FAIL b\nSIM error c stack traceback: d\nSIM done")
        self.assertEqual((passed, problems), (1, ["FAIL b", "error c"]))

    def test_stopped_early(self):
        _, problems = sim_check.judge("SIM ok a\n[exec-lua] error: Lua error: boom")
        self.assertEqual(len(problems), 1)
        self.assertIn("boom", problems[0])

    def test_nothing_checked(self):
        self.assertEqual(sim_check.judge("SIM done"), (0, ["checked nothing"]))

    def test_error_report(self):
        self.assertEqual(sim_check.judge_errors("[]"), [])
        self.assertEqual(sim_check.judge_errors('[{"message": "a: b\\nstack", "count": 1}, {"message": "Lua Error: a: b\\nstack", "count": 1}]'), ["a: b"])
        self.assertEqual(sim_check.judge_errors(""), ["no error report"])


if __name__ == "__main__":
    unittest.main()
