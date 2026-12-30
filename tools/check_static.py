"""Static checks: TOC sanity, Bindings XML, forbidden-API scan, tidy code (stdlib only)."""
import collections
import pathlib
import re
import sys
import xml.dom.minidom

ROOT = pathlib.Path(__file__).resolve().parent.parent
FORBIDDEN = ["C_Timer", "NewTicker", "NewTimer", "OnUpdate", "coroutine", "DoEmote", "loadstring"]
# Paths from the repository root. A path that does not exist is an error, so that a moved or
# renamed file cannot switch a rule off.
# Tokens allowed per file: the minimap drag OnUpdate only repositions the button.
ALLOWED = {"UI/Minimap.lua": {"OnUpdate"}, "Core/Echo.lua": {"C_Timer"},
           "Core/Audience.lua": {"C_Timer"}, "Core/Campfire.lua": {"C_Timer"},
           "UI/Offer.lua": {"OnUpdate"}, "UI/Import.lua": {"C_Timer"}, "UI/Pace.lua": {"OnUpdate"}}
# Code that runs by itself may not even ask for a line to be sent.
BY_ITSELF = ("C_Timer", "NewTicker", "NewTimer", "OnUpdate")
ASKS_TO_SEND = re.compile(r"LMTYAS_SendNext|\bSender\b|\bPlayer\s*[:.]\s*Next\b")
# The only files that may send chat.
SEND_FILES = {"Core/Sender.lua"}
# Raw control bytes in a Lua file are always an escape sequence that was expanded by mistake.
CONTROL = re.compile(rb"[\x00-\x08\x0b\x0c\x0e-\x1f\x7f]")
# Not shipped. Folders that start with a dot are skipped too.
SKIP_DIRS = {"Dev", "tests", "tools", "dist", "types"}

# A longer function does more than one thing: give its parts names of their own.
MAX_FUNCTION_LINES = 60
# Numbers from the planning notes mean nothing to a reader of the code: say why instead.
PLAN_ID = re.compile(r"(?<![\w-])(?:D|WR|SC|CR|IN|LIB|CONT|T)-\d|\(0?4\.\d")
FUNCTION = re.compile(r"\bfunction\b")
# What counts is that a file has one clear job. A file longer than this is worth a look, nothing more.
LONG_FILE = 600
# The files where text for the player may stand: Copy, and the messages that Parse and Story build
# from parts next to the rule they explain.
TEXT_FILES = {"Core/Copy.lua", "Core/Parse.lua", "Core/Story.lua", "Core/StoryCheck.lua"}
STRING = r'"(?:\\.|[^"\\\n])*"'
SENTENCE = re.compile(r'"[^"]*[A-Za-z][^"]* [^"]*[A-Za-z0-9)][.!?]"')
SHOWN = re.compile(r"\b(?:SetText|SetFormattedText|Print|AddLine)\(\s*(" + STRING + ")")
# Names that nothing in the addon uses, and why they stay.
UNUSED_ALLOWED = {"Player.PendingCount": "the tests ask how many lines wait for their echo"}
DEFINED = re.compile(r"^function (\w+(?:\.\w+)*)[.:](\w+)\(", re.M)
COPY_KEY = re.compile(r"^  (\w+) = ", re.M)


def strip_comments(src):
    src = re.sub(r"--\[(=*)\[.*?\]\1\]", "", src, flags=re.S)
    return re.sub(r"--[^\n]*", "", src)


def skipped(rel):
    top = rel.split("/")[0]
    return "/" in rel and (top in SKIP_DIRS or top.startswith("."))


def check(root, allowed, send_files):
    """Returns (errors, scanned paths). Scans every Lua file that is in the TOC or on disk."""
    errs = []
    listed = set()
    toc = root / "lmtyas.toc"
    if not toc.exists():
        errs.append("lmtyas.toc is missing")
    else:
        text = toc.read_text(encoding="utf-8")
        lines = text.splitlines()
        iface = [ln for ln in lines if ln.startswith("## Interface:")]
        if not iface or iface[0].split(":", 1)[1].strip() != "16001":
            errs.append("lmtyas.toc: first '## Interface' must be 16001")
        sv = [ln for ln in lines if ln.startswith("## SavedVariables:")]
        if not sv or sv[0].split(":", 1)[1].strip() != "LMTYAS_DB":
            errs.append("lmtyas.toc: '## SavedVariables:' must be exactly LMTYAS_DB")
        svc = [ln for ln in lines if ln.startswith("## SavedVariablesPerCharacter:")]
        if not svc or svc[0].split(":", 1)[1].strip() != "LMTYAS_CharDB":
            errs.append("lmtyas.toc: '## SavedVariablesPerCharacter:' must be exactly LMTYAS_CharDB")
        for raw in lines:
            line = raw.strip()
            if not line or line.startswith("#"):
                continue
            f = line.replace("\\", "/")
            if not (root / f).exists():
                errs.append(f"lmtyas.toc lists missing file {f}")
            if f.lower() == "bindings.xml":
                errs.append("lmtyas.toc must not list Bindings.xml (auto-loaded)")
            if f.lower().endswith(".lua") and not f.startswith("Dev/"):
                listed.add(f)
    b = root / "Bindings.xml"
    if b.exists():
        try:
            xml.dom.minidom.parse(str(b))
        except Exception as e:  # noqa: BLE001
            errs.append(f"Bindings.xml is malformed: {e}")
    on_disk = {p.relative_to(root).as_posix() for p in root.glob("*.lua")}
    for d in root.iterdir():
        if d.is_dir() and not skipped(d.name + "/"):
            on_disk |= {p.relative_to(root).as_posix() for p in d.rglob("*.lua")}
    for f in sorted(on_disk - listed):
        errs.append(f"{f}: not listed in lmtyas.toc")
    for f in sorted((set(allowed) | set(send_files)) - on_disk):
        errs.append(f"check_static.py: rule for missing file {f}")
    files = sorted(on_disk | {f for f in listed if (root / f).is_file()})
    for f in files:
        data = (root / f).read_bytes()
        for n, raw in enumerate(data.split(b"\n"), 1):
            if CONTROL.search(raw):
                errs.append(f"{f}:{n}: control byte")
        code = strip_comments(data.decode("utf-8"))
        if f not in send_files:
            for tok in ("SendChatMessage", "PerformEmote"):
                if tok in code:
                    errs.append(f"{f}: must not use {tok}")
        for tok in FORBIDDEN:
            if tok in code and tok not in allowed.get(f, set()):
                errs.append(f"{f}: forbidden token {tok}")
        if any(tok in code for tok in BY_ITSELF) and ASKS_TO_SEND.search(code):
            errs.append(f"{f}: runs by itself, so it must not ask for a line to be sent")
        if re.search(r"(?<![\w.])SendChatMessage\(", code):
            errs.append(f"{f}: bare SendChatMessage(")
    return errs, files


def long_functions(src):
    """(first line, length) of each function at the left margin that is too long."""
    out, start = [], None
    for n, line in enumerate(strip_comments(src).splitlines(), 1):
        if line[:1].strip() == "":
            continue
        if start and line.startswith("end"):
            if n - start + 1 > MAX_FUNCTION_LINES:
                out.append((start, n - start + 1))
            start = None
        elif FUNCTION.search(line) and not re.search(r"\bend\b", line):
            start = n
    return out


def check_tidy(root, files):
    """Length of the functions in the shipped files, and plan numbers in every Lua and Python file."""
    errs = []
    for f in files:
        for n, length in long_functions((root / f).read_text(encoding="utf-8")):
            errs.append(f"{f}:{n}: function of {length} lines (at most {MAX_FUNCTION_LINES})")
    extra = {p.relative_to(root).as_posix() for d in ("Dev", "tests", "tools") for s in ("*.lua", "*.py")
             for p in (root / d).rglob(s) if not any(x.startswith(".") for x in p.relative_to(root).parts)}
    for f in sorted(set(files) | extra):
        for n, line in enumerate((root / f).read_text(encoding="utf-8").splitlines(), 1):
            if PLAN_ID.search(line):
                errs.append(f"{f}:{n}: plan number")
    return errs


def says_its_job(src):
    """The first comment comes before the code (local names may stand above it) and is not about a function."""
    lines = src.splitlines()
    first = next((n for n, ln in enumerate(lines) if ln.strip() and not re.match(r"local (?!function)", ln)), None)
    if first is None or not lines[first].startswith("--"):
        return False
    after = next((ln for ln in lines[first:] if not ln.startswith("--")), "")
    return not FUNCTION.search(after)


def check_job(sources):
    """Every file has one job, and says at the top what it is. A story says it with its title."""
    return [f"{f}: say at the top what this file is for" for f, src in sorted(sources.items())
            if not f.startswith("Stories/") and not says_its_job(src)]


def long_files(sources):
    """A reminder and no error: a long file may be right, but look whether it still has one job."""
    counts = {f: len(src.splitlines()) for f, src in sorted(sources.items()) if not f.startswith("Stories/")}
    return [f"{f}: {n} lines. Does it still have one job?" for f, n in counts.items() if n > LONG_FILE]


def check_cursor(sources):
    """The cursor belongs to the Player: everything else asks ns.Player."""
    return [f"{f}: must not use ns.Cursor" for f, src in sorted(sources.items())
            if "ns.Cursor" in strip_comments(src) and not re.match(r"Core/(?:Cursor|Player\w*)\.lua$", f)]


def check_text(sources, text_files):
    """Text for the player that stands outside the files made for it."""
    errs = []
    for f, src in sorted(sources.items()):
        if f in text_files or f.startswith("Stories/"):
            continue
        for n, line in enumerate(src.splitlines(), 1):
            code = re.sub(r"--.*", "", line)
            found = [s for s in re.findall(STRING, code) if SENTENCE.fullmatch(s)]
            found += [s for s in SHOWN.findall(code) if re.search("[A-Za-z]", s) and s not in found]
            errs += [f"{f}:{n}: text for the player belongs in Core/Copy.lua: {s}" for s in found]
    return errs


def check_unused(sources, extra, allowed):
    """Functions of a module and texts in Copy that nothing uses. extra: Bindings.xml and the TOC."""
    code = {f: strip_comments(src) for f, src in sources.items()}
    count = collections.Counter(re.findall(r"\w+", " ".join([*code.values(), extra])))
    names = {}
    for f, src in code.items():
        names.update({f"{owner}.{name}": (f, name) for owner, name in DEFINED.findall(src)})
        if f == "Core/Copy.lua":
            names.update({f"Copy.{key}": (f, key) for key in COPY_KEY.findall(src)})
    unused = {full for full, (_, name) in names.items() if count[name] < 2}
    errs = [f"{names[full][0]}: nothing uses {full}" for full in sorted(unused - set(allowed))]
    return errs + [f"check_static.py: UNUSED_ALLOWED does not need {full}" for full in sorted(set(allowed) - unused)]


def main():
    errs, files = check(ROOT, ALLOWED, SEND_FILES)
    errs += check_tidy(ROOT, files)
    sources = {f: (ROOT / f).read_text(encoding="utf-8") for f in files}
    extra = "".join((ROOT / f).read_text(encoding="utf-8") for f in ("Bindings.xml", "lmtyas.toc"))
    errs += check_job(sources)
    errs += check_cursor(sources)
    errs += check_text(sources, TEXT_FILES)
    errs += check_unused(sources, extra, UNUSED_ALLOWED)
    for note in long_files(sources):
        print(f"note: {note}")
    for e in errs:
        print(e)
    print(f"check_static: {len(files)} files, {len(errs)} errors")
    return 1 if errs else 0


if __name__ == "__main__":
    sys.exit(main())
