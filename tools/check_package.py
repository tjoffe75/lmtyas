"""Package parity and forbidden-content gate (stdlib only).

Usage: python tools/check_package.py [--packager-zip P] [--build-zip B]
Compares the BigWigsMods packager zip (.release/) with the tools/build.py
release zip (dist/). Differences allowed: CHANGELOG.md, CRLF line endings in
text files (TEXT_SUFFIXES), and the "## Version:" line. Also fails on dev-only
paths or probe content in either zip. Exit 0 ok, 1 errors, 2 missing input.
"""
import argparse
import pathlib
import re
import sys
import zipfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
PREFIX = "lmtyas/"
CHANGELOG = "lmtyas/CHANGELOG.md"
TOC_NAME = "lmtyas/lmtyas.toc"
BINDINGS_NAME = "lmtyas/Bindings.xml"
FORBIDDEN_DIRS = ("Dev/", "tests/", "tools/", ".planning/", ".github/", "dist/", "types/", ".release/", ".venv/")
FORBIDDEN_TEXT = ("PROBE", "Dev\\", "Dev/", "do-not-package", "@project-version@")
REQUIRED = (TOC_NAME, "lmtyas/LICENSE", "lmtyas/Stories/LICENSE", "lmtyas/README.md")
# The packager ships text files as CRLF; build.py ships the repo bytes as they are.
TEXT_SUFFIXES = (".lua", ".md", ".toc", ".txt", ".xml")
VERSION_LINE = re.compile(r"^## Version:.*$", re.M)


def newest(pattern_dir, exclude_dev):
    found = [p for p in pattern_dir.glob("lmtyas-*.zip") if not (exclude_dev and p.name.endswith("-dev.zip"))]
    return max(found, key=lambda p: p.stat().st_mtime) if found else None


def read_zip(path):
    with zipfile.ZipFile(path) as z:
        return {n: z.read(n) for n in z.namelist() if not n.endswith("/")}


def norm(name, data):
    if name.endswith(TEXT_SUFFIXES):
        data = data.replace(b"\r\n", b"\n")
    if name == TOC_NAME:
        data = VERSION_LINE.sub("## Version: X", data.decode("utf-8", "replace")).encode("utf-8")
    return data


def check_content(label, files, errs):
    for n in files:
        if not n.startswith(PREFIX):
            errs.append(f"{label}: entry outside lmtyas/: {n}")
            continue
        if n[len(PREFIX):].startswith(FORBIDDEN_DIRS):
            errs.append(f"{label}: forbidden path {n}")
    for n in REQUIRED:
        if n not in files:
            errs.append(f"{label}: missing required {n}")
    for n in (TOC_NAME, BINDINGS_NAME):
        if n in files:
            text = files[n].decode("utf-8", "replace")
            for bad in FORBIDDEN_TEXT:
                if bad in text:
                    errs.append(f"{label}: {n} contains forbidden text {bad!r}")
    if TOC_NAME in files:
        lines = files[TOC_NAME].replace(b"\r\n", b"\n").decode("utf-8", "replace").split("\n")
        if "## Interface: 16001" not in lines:
            errs.append(f"{label}: {TOC_NAME} lacks '## Interface: 16001'")


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--packager-zip")
    ap.add_argument("--build-zip")
    args = ap.parse_args(argv)
    pk = pathlib.Path(args.packager_zip) if args.packager_zip else newest(ROOT / ".release", False)
    bd = pathlib.Path(args.build_zip) if args.build_zip else newest(ROOT / "dist", True)
    print(f"packager zip: {pk}")
    print(f"build zip:    {bd}")
    for label, p in (("packager", pk), ("build", bd)):
        if p is None or not pathlib.Path(p).is_file():
            print(f"SETUP: {label} zip not found ({p})")
            return 2
    a, b = read_zip(pk), read_zip(bd)
    a.pop(CHANGELOG, None)
    b.pop(CHANGELOG, None)
    errs = []
    for n in sorted(set(a) - set(b)):
        errs.append(f"only in packager zip: {n}")
    for n in sorted(set(b) - set(a)):
        errs.append(f"only in build zip: {n}")
    for n in sorted(set(a) & set(b)):
        if norm(n, a[n]) != norm(n, b[n]):
            errs.append(f"content differs: {n}")
    check_content("packager", a, errs)
    check_content("build", b, errs)
    for e in errs:
        print(e)
    if errs:
        return 1
    print(f"check_package: OK ({len(a)} files)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
