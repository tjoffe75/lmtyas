"""Static checks: TOC sanity, Bindings XML, forbidden-API scan (stdlib only)."""
import argparse
import pathlib
import re
import sys
import xml.dom.minidom

ROOT = pathlib.Path(__file__).resolve().parent.parent
FORBIDDEN = ["C_Timer", "NewTicker", "NewTimer", "OnUpdate", "coroutine", "DoEmote", "loadstring"]
# Tokens allowed per file: the minimap drag OnUpdate only repositions the button.
ALLOWED = {"Minimap.lua": {"OnUpdate"}, "Echo.lua": {"C_Timer"}, "UI_Import.lua": {"C_Timer"}}
NO_SEND_FILES = {"Minimap.lua", "Echo.lua", "Parse.lua", "Own.lua", "UI_Import.lua", "UI_Library.lua", "Voice.lua", "Catalog.lua", "UI_Style.lua", "UI_Settings.lua", "UI_Welcome.lua"}
# Raw control bytes in a Lua file are always an escape sequence that was expanded by mistake.
CONTROL = re.compile(rb"[\x00-\x08\x0b\x0c\x0e-\x1f\x7f]")
SKIP_DIRS = {"Dev", "tests", "tools", ".venv", "dist", ".git", ".planning"}


def strip_comments(src):
    src = re.sub(r"--\[(=*)\[.*?\]\1\]", "", src, flags=re.S)
    return re.sub(r"--[^\n]*", "", src)


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--root", type=pathlib.Path, default=ROOT)
    root = ap.parse_args(argv).root.resolve()
    errs = []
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
    b = root / "Bindings.xml"
    if b.exists():
        try:
            xml.dom.minidom.parse(str(b))
        except Exception as e:  # noqa: BLE001
            errs.append(f"Bindings.xml is malformed: {e}")
    files = list(root.glob("*.lua"))
    stories = root / "Stories"
    if stories.is_dir():
        files += list(stories.rglob("*.lua"))
    for p in files:
        if any(part in SKIP_DIRS for part in p.relative_to(root).parts[:-1]):
            continue
        for n, raw in enumerate(p.read_bytes().split(b"\n"), 1):
            if CONTROL.search(raw):
                errs.append(f"{p.relative_to(root)}:{n}: control byte")
        code = strip_comments(p.read_text(encoding="utf-8"))
        if p.name in NO_SEND_FILES:
            for tok in ("SendChatMessage", "PerformEmote"):
                if tok in code:
                    errs.append(f"{p.relative_to(root)}: must not use {tok}")
        for tok in FORBIDDEN:
            if tok in ALLOWED.get(p.name, set()):
                continue
            if tok in code:
                errs.append(f"{p.relative_to(root)}: forbidden token {tok}")
        if re.search(r"(?<![\w.])SendChatMessage\(", code):
            errs.append(f"{p.relative_to(root)}: bare SendChatMessage(")
    for e in errs:
        print(e)
    return 1 if errs else 0


if __name__ == "__main__":
    sys.exit(main())
