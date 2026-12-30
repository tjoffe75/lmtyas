"""Verbatim check: bundled story text against the wiki pages it cites.

Wiki text is CC BY-SA, so no bundled story may copy it. Every text of a story (base
lines, variants, choices, background) is compared against the cited pages. Any shared
run of 6 words FAILS; shared 4-word runs with a non-proper-noun word WARN.

Usage:
  python tools/check_verbatim.py [--story b:x] [--offline] [--self-test]

Exit 0 clean, 1 on any FAIL, 2 on setup errors. Fetched pages are cached in
tools/.cache/ (git-ignored, never committed). Stdlib only (export needs lupa).
"""
import argparse
import hashlib
import json
import pathlib
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

TOOLS = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(TOOLS))

CACHE = TOOLS / ".cache"
CONFIG = TOOLS / "verbatim_sources.json"
API = "https://warcraft.wiki.gg/api.php"
USER_AGENT = "lmtyas-review/1.0"
WAITS = (15, 30, 60, 60, 60)  # seconds, when the wiki asks us to slow down
LONGEST_WAIT = 120
FAIL_N = 6
WARN_N = 4


def words(text):
    return re.findall(r"[a-z0-9']+", text.lower())


def cased_words(text):
    """(lowercase word, starts with uppercase) pairs, aligned with words()."""
    out = []
    for m in re.finditer(r"[A-Za-z0-9']+", text):
        out.append((m.group(0).lower(), m.group(0)[0].isupper()))
    return out


def grams(ws, n):
    return [tuple(ws[i:i + n]) for i in range(len(ws) - n + 1)]


def longest_run(a_words, b_words):
    """Length of the longest common contiguous run of words."""
    best = 0
    prev = [0] * (len(b_words) + 1)
    for i in range(1, len(a_words) + 1):
        cur = [0] * (len(b_words) + 1)
        for j in range(1, len(b_words) + 1):
            if a_words[i - 1] == b_words[j - 1]:
                cur[j] = prev[j - 1] + 1
                if cur[j] > best:
                    best = cur[j]
        prev = cur
    return best


def allow_set(allow):
    out = set()
    for entry in allow:
        out.update(words(entry))
    return out


def find_fails(text, source_words_list, allow):
    """6-grams of text shared with any source, ignoring grams made only of allowlisted words."""
    ws = words(text)
    src = set()
    for sw in source_words_list:
        src.update(grams(sw, FAIL_N))
    hits = []
    for g in grams(ws, FAIL_N):
        if g in src and not all(w in allow for w in g):
            hits.append(" ".join(g))
    return hits


def find_warns(text, source_words_list, allow):
    """Shared 4-grams that contain at least one word not capitalised in the story text."""
    cw = cased_words(text)
    ws = [w for w, _ in cw]
    src = set()
    for sw in source_words_list:
        src.update(grams(sw, WARN_N))
    hits = []
    for i in range(len(ws) - WARN_N + 1):
        g = tuple(ws[i:i + WARN_N])
        if g not in src or all(w in allow for w in g):
            continue
        if any(not cw[i + k][1] for k in range(WARN_N)):
            hits.append(" ".join(g))
    return hits


def page_name(url):
    return urllib.parse.unquote(url.split("/wiki/", 1)[1]).replace("_", " ").split("#")[0]


def cache_path(title):
    return CACHE / (hashlib.sha1(title.encode("utf-8")).hexdigest() + ".txt")


class Refused(Exception):
    """The wiki still says "too many requests" after all the waiting."""


def read_url(req, sleep=time.sleep):
    """The body of a request. Waits as long as the server asks when it says 429."""
    for wait in WAITS + (None,):
        try:
            with urllib.request.urlopen(req, timeout=20) as resp:
                return resp.read()
        except urllib.error.HTTPError as exc:
            if exc.code != 429:
                raise
            asked = exc.headers.get("Retry-After", "")
        if wait is None:
            break
        if asked.isdigit():
            wait = max(wait, int(asked))
        if wait > LONGEST_WAIT:
            break
        print(f"the wiki asks us to slow down: waiting {wait} s", flush=True)
        sleep(wait)
    raise Refused("the wiki refuses more requests for now; run again later (fetched pages are kept)")


def fetch_page(title, offline):
    path = cache_path(title)
    if path.exists():
        return path.read_text(encoding="utf-8")
    if offline:
        raise LookupError(f"page not cached (offline): {title}")
    query = urllib.parse.urlencode({
        "action": "query", "prop": "extracts", "explaintext": 1,
        "redirects": 1, "format": "json", "titles": title,
    }, quote_via=urllib.parse.quote)
    req = urllib.request.Request(f"{API}?{query}", headers={"User-Agent": USER_AGENT})
    try:
        data = json.loads(read_url(req).decode("utf-8"))
    except Refused:
        raise
    except Exception as exc:  # noqa: BLE001
        raise LookupError(f"fetch failed for {title}: {exc}") from exc
    pages = (data.get("query") or {}).get("pages") or {}
    text = "\n".join(p.get("extract", "") for p in pages.values())
    if not text.strip():
        raise LookupError(f"no text returned for {title}")
    CACHE.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8")
    return text


def self_test():
    allow = allow_set(["Stalvan Mistmantle", "Raven Hill Cemetery"])
    src = [words("The old miller crept down into the cellar at night and wept.")]
    same = "He said the old miller crept down into the cellar again."
    assert find_fails(same, src, allow), "identical 6-word run must FAIL"
    para = "A miller, ageing and fearful, slipped below to his cellar in darkness."
    assert not find_fails(para, src, allow), "paraphrase must pass"
    names = [words("Stalvan Mistmantle of Raven Hill Cemetery watched.")]
    assert not find_fails("Stalvan Mistmantle of Raven Hill Cemetery watched", names, set(words("Stalvan Mistmantle of Raven Hill Cemetery watched"))), \
        "allowlisted run must not FAIL"
    assert find_fails("Stalvan Mistmantle of Raven Hill Cemetery watched", names, set()), \
        "same run without allowlist must FAIL"
    # 4-gram warn only when a lowercase word is involved
    assert find_warns("the old miller crept away", src, allow), "shared lowercase 4-gram warns"
    assert not find_warns("Raven Hill Cemetery Stalvan", [words("raven hill cemetery stalvan")], set()), \
        "all-capitalised 4-gram does not warn"
    assert longest_run(words("a b c d e"), words("x b c d y")) == 3
    assert longest_run(words("a b"), words("c d")) == 0
    assert longest_run([], words("c d")) == 0
    assert page_name("https://warcraft.wiki.gg/wiki/Stalvan_Mistmantle") == "Stalvan Mistmantle"
    print("check_verbatim self-test: OK")
    return 0


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--story", help="check one story id, e.g. b:hogger")
    ap.add_argument("--offline", action="store_true", help="use the page cache only")
    ap.add_argument("--self-test", action="store_true", help="run built-in offline asserts")
    args = ap.parse_args(argv)
    if args.self_test:
        return self_test()

    from export_stories import export

    config = json.loads(CONFIG.read_text(encoding="utf-8")) if CONFIG.exists() else {}
    extras = config.get("extras", {})
    allow = allow_set(config.get("allow", []))

    records = export(args.story)
    if not records:
        print("no bundled lore stories to check")
        return 0

    status = 0
    for rec in records:
        urls = [s["url"] for s in rec["sources"]] + list(extras.get(rec["id"], []))
        if not urls:
            print(f"{rec['id']}: SETUP no source pages (cite wiki URLs or add extras)")
            status = max(status, 2)
            continue
        source_words, setup_error = [], False
        for url in dict.fromkeys(urls):
            try:
                source_words.append(words(fetch_page(page_name(url), args.offline)))
            except LookupError as exc:
                print(f"{rec['id']}: SETUP {exc}")
                setup_error = True
            except Refused as exc:
                print(f"{rec['id']}: SETUP {exc}")
                return 2
        if setup_error:
            status = max(status, 2)
            continue
        fails = warns = 0
        longest = 0
        for t in rec["texts"]:
            ws = words(t["text"])
            for sw in source_words:
                longest = max(longest, longest_run(ws, sw))
            for hit in find_fails(t["text"], source_words, allow):
                print(f"{rec['id']}: FAIL {t['where']}: \"{hit}\"")
                fails += 1
            for hit in find_warns(t["text"], source_words, allow):
                print(f"{rec['id']}: WARN {t['where']}: \"{hit}\"")
                warns += 1
        print(f"{rec['id']}: longest shared run {longest} words, {fails} FAIL, {warns} WARN")
        if fails:
            status = 1 if status != 2 else 2
    return status


if __name__ == "__main__":
    sys.exit(main())
