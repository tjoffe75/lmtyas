"""Warn when the bundled stories start to sound like one another (stdlib plus lupa).

Usage: python tools/check_voice.py [--draft FILE]

Counts habits of speech over all stories, and phrases that come back in many of them. A habit is
fine in a few stories and a tic in most, so every habit has a limit: the share of stories that may
have it. --draft reads new texts (see read_draft) and puts them in place of the shipped ones.
It only warns: whether a story holds its listeners is for a reader to say, with the questions in
.planning/STORY-GUIDE.md.
"""
import argparse
import collections
import re
import sys

from export_stories import ROOT, load_runtime, to_py

SENTENCE_END = re.compile(r"(?<=[.!?])[\"']?\s+")
WORD = re.compile(r"[a-z']+")
CONTRACTION = re.compile(r"\b\w+(?:n't|'(?:ll|re|ve|d|m))\b|\b(?:it|that|he|she|there|what|who)'s\b", re.I)
PHRASE_WORDS = 4
PHRASE_STORIES = 6
DRAFT_KINDS = {">": "note", "*": "emote", "!": "anim", "?": "prompt"}


def said(lines):
    return [text for kind, text in lines if kind == "say"]


def any_line(pattern):
    found = re.compile(pattern, re.I)
    return lambda lines: any(found.search(text) for text in said(lines))


def last_line(pattern):
    found = re.compile(pattern, re.I)
    return lambda lines: bool(found.search(said(lines)[-1]))


def many_joined(lines):
    """A third of the lines or more have a sentence that starts with And, But or So."""
    joined = [t for t in said(lines) if re.search(r"(?:^|[.!?] )(?:And|But|So)\b", t)]
    return len(joined) * 3 >= len(said(lines))


def no_contractions(lines):
    return not any(CONTRACTION.search(text) for text in said(lines))


def short_last_sentence(lines):
    return len(SENTENCE_END.split(said(lines)[-1])[-1].split()) <= 5


def starts_with_the_teller(lines):
    return bool(re.match(r"(?:I|I'm|I've|I'd|I'll|My)\b", said(lines)[0]))


def asks_the_listeners_nothing(lines):
    """No question to the listeners. A question inside quotes is asked by someone in the tale."""
    asked = re.compile(r"\b(?:you|your|anybody|anyone|who)\b[^.!?]*\?", re.I)
    return not any(asked.search(re.sub(r'"[^"]*"', "", text)) for text in said(lines))


def mimes_a_missing_thing(lines):
    missing = re.compile(r"\b(?:that is|that are|they are) not (?:there|wearing|holding)\b|\binvisible\b")
    return any(kind == "emote" and missing.search(text) for kind, text in lines)


# What it is, how to see it, and the share of the stories that may have it.
HABITS = [
    ("And, But or So starts a sentence in a third of the lines", many_joined, 0.25),
    ("not one contraction", no_contractions, 0.20),
    ("ends with advice to the listener", last_line(r"\b(?:if|when|next time) (?:you|any of you)\b|\bdo not\b"), 0.15),
    ("ends on a sentence of five words or fewer", short_last_sentence, 0.35),
    ("calls the listeners friends", any_line(r"(?:^|, |[.!?] )friends[,.!?]"), 0.20),
    ("they say, some say", any_line(r"\b(?:they|some|people|folk) say\b"), 0.20),
    ("nobody, no one", any_line(r"\b(?:nobody|no one)\b"), 0.45),
    ("it was not this, it was that", any_line(r"\b(?:it|that) (?:was not|wasn't|is not|isn't) [^.!?]*[.,] (?:it|that)(?:'s| was| is)\b"), 0.15),
    ("I will tell you", any_line(r"\bI(?:'ll| will) (?:not )?tell you\b"), 0.20),
    ("I'll give him that, credit where it's due", any_line(r"\bgive (?:him|her|them) that\b|\bcredit where\b"), 0.05),
    ("if you ask me", any_line(r"\bif you ask me\b"), 0.05),
    ("thing is", any_line(r"\bthing is\b"), 0.08),
    ("the first line is about the teller", starts_with_the_teller, 0.30),
    ("asks the listeners nothing", asks_the_listeners_nothing, 0.35),
    ("mimes with a thing that is not there", mimes_a_missing_thing, 0.15),
]


def habits(stories):
    """(habit, names of the stories that have it, how many may) for every habit over its limit."""
    out = []
    for name, has, share in HABITS:
        names = sorted(n for n, lines in stories.items() if said(lines) and has(lines))
        if len(names) > share * len(stories):
            out.append((name, names, int(share * len(stories))))
    return out


def phrases(stories):
    """(phrase, names) for every run of words that is said in PHRASE_STORIES stories or more."""
    seen = collections.defaultdict(set)
    for name, lines in stories.items():
        for text in said(lines):
            words = WORD.findall(text.lower())
            for i in range(len(words) - PHRASE_WORDS + 1):
                seen[" ".join(words[i:i + PHRASE_WORDS])].add(name)
    return sorted((p, sorted(n)) for p, n in seen.items() if len(n) >= PHRASE_STORIES)


def shipped():
    """{file name: [(kind, text)]} for the stories in Stories/, race lines left out."""
    _, ns = load_runtime()
    library = ns.Library
    by_id = {str(k): to_py(library[k]) for k in library.keys()}
    out = {}
    for path in sorted((ROOT / "Stories").glob("*.lua")):
        story = by_id[re.search(r'\bid = "([^"]+)"', path.read_text(encoding="utf-8"))[1]]
        order = [story["start"]] + [n for n in story["nodes"] if n != story["start"]]
        ends = [n for n in order if "choice" not in story["nodes"][n] and "next" not in story["nodes"][n]]
        order = [n for n in order if n not in ends] + ends
        out[path.stem] = [(line["kind"], line.get("text") or line.get("token"))
                          for n in order for line in story["nodes"][n]["lines"]]
    return out


def read_draft(text):
    """{file name: [(kind, text)]} from a draft.

    "# Name" starts a story and "## label" a part of it. A line that starts with > is a note, *
    an emote, ! an animation, ? the question of a choice and [Race] a line for that race.
    Everything else is said.
    """
    out, lines = {}, None
    for line in filter(None, text.splitlines()):
        if line.startswith("# "):
            lines = out.setdefault(line[2:].strip(), [])
        elif not line.startswith(("## ", "[")):
            kind = DRAFT_KINDS.get(line[0], "say")
            lines.append((kind, line if kind == "say" else line[2:]))
    return out


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--draft", help="new texts to put in place of the shipped ones")
    args = parser.parse_args()
    stories = shipped()
    if args.draft:
        with open(args.draft, encoding="utf-8") as f:
            draft = read_draft(f.read())
        unknown = sorted(set(draft) - set(stories))
        if unknown:
            print("check_voice: no such story: " + ", ".join(unknown))
            return 1
        stories.update(draft)
    worn, again = habits(stories), phrases(stories)
    for name, names, limit in worn:
        print(f"WARN {name}: {len(names)} stories, {limit} may: {', '.join(names)}")
    for phrase, names in again:
        print(f'WARN "{phrase}" in {len(names)} stories: {", ".join(names)}')
    print(f"check_voice: {len(stories)} stories, {len(worn)} habits over the limit, {len(again)} phrases")
    return 0


if __name__ == "__main__":
    sys.exit(main())
