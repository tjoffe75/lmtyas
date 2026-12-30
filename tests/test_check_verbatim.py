"""Tests for tools/check_verbatim.py: the wiki is asked again, politely, when it says 429."""
import io
import pathlib
import sys
import unittest
import urllib.error
from unittest import mock

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent / "tools"))
import check_verbatim as cv  # noqa: E402


def refusal(code=429, retry_after=None):
    headers = {} if retry_after is None else {"Retry-After": retry_after}
    return urllib.error.HTTPError("http://wiki", code, "no", headers, None)


class ReadUrl(unittest.TestCase):
    def read(self, *answers):
        waits = []
        with mock.patch("urllib.request.urlopen", side_effect=list(answers)), mock.patch("builtins.print"):
            try:
                return cv.read_url("http://wiki", waits.append), waits
            except cv.Refused:
                return None, waits

    def test_waits_and_asks_again(self):
        self.assertEqual(self.read(refusal(), io.BytesIO(b"page")), (b"page", [cv.WAITS[0]]))

    def test_waits_as_long_as_the_server_asks(self):
        self.assertEqual(self.read(refusal(retry_after="45"), io.BytesIO(b"page")), (b"page", [45]))

    def test_gives_up_after_the_last_wait(self):
        self.assertEqual(self.read(*[refusal() for _ in range(len(cv.WAITS) + 1)]), (None, list(cv.WAITS)))

    def test_does_not_wait_for_an_hour(self):
        self.assertEqual(self.read(refusal(retry_after="3600")), (None, []))

    def test_other_errors_are_not_retried(self):
        with self.assertRaises(urllib.error.HTTPError):
            self.read(refusal(404))


if __name__ == "__main__":
    unittest.main()
