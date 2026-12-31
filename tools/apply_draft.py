"""Put the new texts of a draft into the story files (stdlib only).

Usage: python tools/apply_draft.py DRAFT [--stories DIR]

The draft is written as check_voice.read_draft says. In a story with a choice the parts come in the
order of its options, and a part called "(after every choice)" is the one they all lead to. Only
the lines, the choice's question and its labels change, and rev goes up by one: title, summary and
background are edited by hand.
"""
import argparse
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
KINDS = {">": "note", "*": "emote", "!": "anim"}
RACE_LINE = re.compile(r"\[(\w+)\] (.*)")
TARGET = re.compile(r'\{ label = "(?:[^"\\]|\\.)*", target = "(\w+)" \}')
NODES = "  nodes = {\n"


def quoted(text):
    return '"' + text.replace("\\", "\\\\").replace('"', '\\"') + '"'


def parts_of(text):
    """{story: (question or None, [(label, lines)])}; the first part has no label."""
    out = {}
    for line in filter(None, text.splitlines()):
        if line.startswith("# "):
            name = line[2:].strip()
            out[name] = (None, [("", [])])
        elif line.startswith("? "):
            if out[name][0]:
                raise ValueError(f"{name} has two questions: an option is written as ## label")
            out[name] = (line[2:], out[name][1])
        elif line.startswith("## "):
            out[name][1].append((line[3:], []))
        else:
            out[name][1][-1][1].append(line)
    return out


def lua_lines(lines):
    out = []
    for line in lines:
        race = RACE_LINE.match(line)
        if race:
            if not out[-1].endswith("= {") and not out[-1].startswith("          "):
                out[-1] = out[-1].removesuffix(" },") + ", variants = {"
            out.append(f"          {race[1]} = {quoted(race[2])},")
            continue
        if out and out[-1].startswith("          "):
            out.append("        } },")
        kind = KINDS.get(line[0], "say")
        field = "token" if kind == "anim" else "text"
        out.append(f'        {{ kind = "{kind}", {field} = {quoted(line if kind == "say" else line[2:])} }},')
    if out and out[-1].startswith("          "):
        out.append("        } },")
    return out


def node(name, lines, after=()):
    return [f"    {name} = {{", "      lines = {", *lua_lines(lines), "      },", *after, "    },"]


def rewrite(source, question, parts):
    """The story file with the lines of the draft in it."""
    head, old = source.split(NODES)
    head = re.sub(r"\brev = (\d+)", lambda m: f"rev = {int(m[1]) + 1}", head, count=1)
    targets = TARGET.findall(old)
    if len(parts) != (len(targets) + 2 if targets else 1) or bool(question) != bool(targets):
        raise ValueError("the parts of the draft do not match the choice in the story")
    if not targets:
        out = node("main", parts[0][1])
    else:
        end = re.search(r'next = "(\w+)"', old)[1]
        options = [f"          {{ label = {quoted(label)}, target = \"{target}\" }}," for (label, _), target in zip(parts[1:], targets)]
        out = node("main", parts[0][1], ["      choice = {", f"        prompt = {quoted(question)},",
                                         "        options = {", *options, "        },", "      },"])
        for (_, lines), target in zip(parts[1:], targets):
            out += node(target, lines, [f'      next = "{end}",'])
        out += node(end, parts[-1][1])
    return head + NODES + "\n".join(out) + "\n  },\n})\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("draft")
    parser.add_argument("--stories", default=ROOT / "Stories", type=pathlib.Path)
    args = parser.parse_args()
    try:
        draft = parts_of(pathlib.Path(args.draft).read_text(encoding="utf-8"))
    except ValueError as err:
        print(f"apply_draft: {err}")
        return 1
    new = {}
    for name, (question, parts) in draft.items():
        path = args.stories / f"{name}.lua"
        try:
            new[path] = rewrite(path.read_text(encoding="utf-8"), question, parts)
        except (OSError, ValueError) as err:
            print(f"apply_draft: {name}: {err}")
            return 1
    for path, text in new.items():
        path.write_text(text, encoding="utf-8", newline="\n")
    print(f"apply_draft: {len(new)} stories")
    return 0


if __name__ == "__main__":
    sys.exit(main())
