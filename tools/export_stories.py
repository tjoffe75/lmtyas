"""Export registered bundled lore stories for owner review (D-09).

Loads the addon under lupa exactly like tools/luatest.py, then writes either a JSON
array (--json) or one readable Markdown file per story (--md).

Usage:
  python tools/export_stories.py --json [--story b:x] [--all]
  python tools/export_stories.py --md [--out DIR] [--story b:x] [--all]

--all also includes the b:starter story. Stdlib plus lupa only.
"""
import argparse
import json
import pathlib
import re
import sys

TOOLS = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(TOOLS))

from luatest import ROOT, toc_lua_files  # noqa: E402

DEFAULT_OUT = ROOT / ".planning" / "phases" / "04-bundled-lore-library" / "drafts"
WIKI = "https://warcraft.wiki.gg/wiki/"
URL_RE = re.compile(r"https://warcraft\.wiki\.gg/wiki/\S+")


def to_py(value):
    """Convert a Lua table to Python (array tables become lists, others dicts with sorted keys)."""
    if value is None or isinstance(value, (bool, int, float, str)):
        return value
    keys = list(value.keys())
    if keys and all(isinstance(k, int) for k in keys) and sorted(keys) == list(range(1, len(keys) + 1)):
        return [to_py(value[k]) for k in range(1, len(keys) + 1)]
    return {str(k): to_py(value[k]) for k in sorted(keys, key=str)}


def load_runtime():
    from lupa.lua51 import LuaRuntime

    lua = LuaRuntime(unpack_returned_tuples=True)
    lua.execute((ROOT / "tests" / "wowstub.lua").read_text(encoding="utf-8"))
    loader = lua.eval("function(p) local f, e = loadfile(p) return {f, e} end")
    ns = lua.eval("{}")
    for rel in toc_lua_files(False) or []:
        res = loader(str(ROOT / rel))
        chunk, err = res[1], res[2]
        if chunk is None:
            raise RuntimeError(f"cannot load {rel}: {err}")
        chunk("lmtyas", ns)
    lua.execute('LMTYAS_DB = nil; LMTYAS_CharDB = nil; WowStub.Fire("ADDON_LOADED", "lmtyas")')
    return lua, ns


def parse_sources(background):
    out = []
    for sec in background:
        if sec.get("heading") != "Sources":
            continue
        for line in sec.get("text", "").split("\n"):
            m = URL_RE.search(line)
            if not m:
                continue
            title = line[: m.start()].strip()
            title = re.sub(r"\s*[-:]\s*$", "", title).strip()
            out.append({"title": title, "url": m.group(0).rstrip(".,;)")})
    return out


def build_record(story, path_min, path_max):
    nodes, texts = [], []
    py = to_py(story)
    background = py.get("background") or []
    for name in sorted(py["nodes"]):
        node = py["nodes"][name]
        nodes.append({"name": name, **node})
        for i, line in enumerate(node.get("lines", []), 1):
            if line.get("text"):
                texts.append({"where": f"{name} line {i}", "kind": line["kind"], "text": line["text"]})
            for key, v in sorted((line.get("variants") or {}).items()):
                texts.append({"where": f"{name} line {i} [{key}]", "kind": "variant", "text": v})
        choice = node.get("choice")
        if choice:
            texts.append({"where": f"{name} choice prompt", "kind": "choice", "text": choice["prompt"]})
            for k, opt in enumerate(choice["options"], 1):
                texts.append({"where": f"{name} choice option {k}", "kind": "choice", "text": opt["label"]})
    for sec in background:
        if sec.get("heading") == "Sources":
            continue
        for k, line in enumerate(sec.get("text", "").split("\n"), 1):
            texts.append({"where": f"background {sec['heading']} {k}", "kind": "background", "text": line})
    return {
        "id": py["id"],
        "title": py["title"],
        "meta": py.get("meta") or {},
        "sources": parse_sources(background),
        "texts": texts,
        "nodes": nodes,
        "background": background,
        "pathMin": path_min,
        "pathMax": path_max,
    }


def export(story_id=None, include_starter=False):
    """Return export records for registered b: stories (sorted by id)."""
    lua, ns = load_runtime()
    library = ns["Library"]
    story_lib = ns["Story"]
    records = []
    for sid in sorted(k for k in library.keys() if isinstance(k, str) and k.startswith("b:")):
        story = library[sid]
        meta = story["meta"]
        if not include_starter and meta is not None and meta["starter"]:
            continue
        if story_id and sid != story_id:
            continue
        lo, hi = story_lib.PathRange(story)
        records.append(build_record(story, lo, hi))
    return records


def render_md(rec):
    meta = rec["meta"]
    out = [f"# {rec['title']} ({rec['id']})", ""]
    out += ["| Field | Value |", "| --- | --- |"]
    for key in sorted(meta):
        val = meta[key]
        if isinstance(val, list):
            val = ", ".join(str(v) for v in val)
        out.append(f"| {key} | {val} |")
    out += ["", f"Length: {rec['pathMin']} to {rec['pathMax']} sendable lines", ""]
    for node in rec["nodes"]:
        out += [f"## Section: {node['name']}", ""]
        for i, line in enumerate(node.get("lines", []), 1):
            kind = line["kind"].upper()
            if line["kind"] == "anim":
                out.append(f"{i}. {kind}: {line.get('token')}")
                continue
            out.append(f"{i}. {kind}: {line.get('text')}")
            for key, v in sorted((line.get("variants") or {}).items()):
                out.append(f"    - [{key}] {v}")
        choice = node.get("choice")
        if choice:
            out += ["", f"? {choice['prompt']}"]
            for opt in choice["options"]:
                out.append(f"-> {opt['label']} @{opt['target']}")
        if node.get("next"):
            out += ["", f"goto @{node['next']}"]
        out.append("")
    for sec in rec["background"]:
        out += [f"## {sec['heading']}", "", sec["text"], ""]
    return "\n".join(out)


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--json", action="store_true", help="print a JSON array")
    ap.add_argument("--md", action="store_true", help="write one Markdown file per story")
    ap.add_argument("--out", default=str(DEFAULT_OUT), help="output directory for --md")
    ap.add_argument("--story", help="limit to one story id, e.g. b:hogger")
    ap.add_argument("--all", action="store_true", help="include the b:starter story")
    args = ap.parse_args(argv)
    if not args.json and not args.md:
        ap.error("pick --json or --md")
    records = export(args.story, args.all)
    if args.json:
        print(json.dumps(records, indent=2, ensure_ascii=False))
    if args.md:
        out = pathlib.Path(args.out)
        out.mkdir(parents=True, exist_ok=True)
        for rec in records:
            path = out / (rec["id"].replace(":", "_") + ".md")
            path.write_text(render_md(rec), encoding="utf-8")
            print(f"wrote {path}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
