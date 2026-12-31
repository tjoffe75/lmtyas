"""Tests for tools/apply_draft.py."""
import pathlib
import sys
import unittest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent / "tools"))

import apply_draft  # noqa: E402

HEAD = 'ns.Story.Register({\n  rev = 1,\n  title = "T",\n'
PLAIN = HEAD + '  nodes = {\n    main = {\n      lines = {\n      },\n    },\n  },\n})\n'
CHOICE = HEAD + '''  nodes = {
    main = { choice = { options = {
          { label = "A \\"x\\"", target = "a" },
          { label = "B", target = "b" },
    } } },
    a = { next = "last" },
    b = { next = "last" },
    last = { },
  },
})
'''


class ApplyDraftTest(unittest.TestCase):
    def apply(self, source, draft):
        return apply_draft.rewrite(source, *apply_draft.parts_of("# S\n" + draft)["S"])

    def test_every_kind_of_line(self):
        out = self.apply(PLAIN, '> low\n* nods.\n! BOW\nHe said "hi".\n[Dwarf] Aye.\n[Orc] No.\nBye.\n')
        self.assertIn('rev = 2', out)
        self.assertIn('{ kind = "note", text = "low" },', out)
        self.assertIn('{ kind = "anim", token = "BOW" },', out)
        self.assertIn('{ kind = "say", text = "He said \\"hi\\".", variants = {\n          Dwarf = "Aye.",\n'
                      '          Orc = "No.",\n        } },\n        { kind = "say", text = "Bye." },', out)

    def test_a_choice_keeps_its_targets(self):
        out = self.apply(CHOICE, "Hi.\n? Which?\n## One\n1\n## Two\n2\n## (after every choice)\nEnd.\n")
        self.assertIn('prompt = "Which?"', out)
        self.assertIn('{ label = "Two", target = "b" }', out)
        self.assertEqual(out.count('next = "last"'), 2)

    def test_parts_that_do_not_fit_are_refused(self):
        for source, draft in ((CHOICE, "Hi.\n"), (PLAIN, "Hi.\n? Which?\n## One\n1\n"), (CHOICE, "Hi.\n? Which?\n## One\n1\n")):
            with self.assertRaises(ValueError):
                self.apply(source, draft)

    def test_options_written_as_questions_are_refused(self):
        with self.assertRaises(ValueError):
            self.apply(CHOICE, "Hi.\n? Which?\n? One\n? Two\n## One\n1\n## Two\n2\n## (after every choice)\nEnd.\n")


if __name__ == "__main__":
    unittest.main()
