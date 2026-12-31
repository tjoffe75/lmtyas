"""Tests for tools/check_voice.py."""
import pathlib
import sys
import unittest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent / "tools"))

import check_voice  # noqa: E402


def story(*lines):
    return [("say", line) for line in lines]


class CheckVoiceTest(unittest.TestCase):
    def names(self, stories):
        return [name for name, _, _ in check_voice.habits(stories)]

    def test_a_habit_in_every_story_is_reported(self):
        stories = {str(i): story("They say it's haunted.", "I wouldn't go up there after dark myself.", "Would any of you go up there at night?") for i in range(5)}
        self.assertEqual(self.names(stories), ["they say, some say"])

    def test_a_habit_in_few_stories_is_not(self):
        stories = {str(i): story("It's a fine evening for a walk along the wall.", "Would any of you go up there at night?") for i in range(9)}
        stories["one"] = story("They say it's haunted up there, and I wouldn't go.", "Would any of you go up there at night?")
        self.assertEqual(self.names(stories), [])

    def test_notes_and_emotes_are_not_speech(self):
        stories = {"a": story("It's a fine evening for a walk along the wall.", "Would any of you go up there at night?") + [("note", "They say so."), ("emote", "nods, friends.")]}
        self.assertEqual(self.names(stories), [])

    def test_a_question_in_quotes_is_not_for_the_listeners(self):
        self.assertTrue(check_voice.asks_the_listeners_nothing(story('"Who are you?" he said.')))
        self.assertFalse(check_voice.asks_the_listeners_nothing(story("What would you have done?")))

    def test_a_first_line_about_the_teller_is_seen(self):
        self.assertTrue(check_voice.starts_with_the_teller(story("I lend money.", "She eats him!")))
        self.assertFalse(check_voice.starts_with_the_teller(story("She eats him!", "I lend money.")))

    def test_miming_is_seen_in_emotes_only(self):
        self.assertTrue(check_voice.mimes_a_missing_thing([("emote", "stirs a pot that is not there.")]))
        self.assertFalse(check_voice.mimes_a_missing_thing(story("He held an invisible jug.")))

    def test_a_phrase_is_counted_once_a_story(self):
        many = {str(i): story("at the end of it all", "at the end of it all") for i in range(check_voice.PHRASE_STORIES)}
        self.assertIn("at the end of", [p for p, _ in check_voice.phrases(many)])
        many.pop("0")
        self.assertEqual(check_voice.phrases(many), [])

    def test_a_draft_is_read(self):
        draft = "# A\n> low\n* nods.\nHello.\n[Dwarf] Aye.\n! BOW\n? Which?\n## One\nThis.\n\n# B\nThat.\n"
        self.assertEqual(check_voice.read_draft(draft), {
            "A": [("note", "low"), ("emote", "nods."), ("say", "Hello."), ("anim", "BOW"), ("prompt", "Which?"), ("say", "This.")],
            "B": [("say", "That.")]})

    def test_the_shipped_stories_are_found(self):
        self.assertIn("Hogger", check_voice.shipped())


if __name__ == "__main__":
    unittest.main()
