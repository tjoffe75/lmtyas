"""Build lmtyas release / dev zips (stdlib only).

Usage: python tools/build.py [--dev] [--root PATH]
Release strips #@do-not-package@ blocks and ships an allowlist only (D-19).
--dev keeps those blocks and Dev/ files (D-20).
"""
import argparse
import pathlib
import re
import subprocess
import sys
import xml.dom.minidom
import zipfile

TOC_BLOCK = re.compile(r"^[ \t]*#@do-not-package@.*?^[ \t]*#@end-do-not-package@[^\n]*\n?", re.S | re.M)
XML_BLOCK = re.compile(r"[ \t]*<!--@do-not-package@-->.*?<!--@end-do-not-package@-->[^\n]*\n?", re.S)


def get_version(root):
    try:
        out = subprocess.run(
            ["git", "describe", "--tags", "--always", "--dirty"],
            cwd=root, capture_output=True, text=True, check=True,
        ).stdout.strip()
        return out or "0.0.0-local"
    except (OSError, subprocess.CalledProcessError):
        return "0.0.0-local"


def build(root, dev):
    root = pathlib.Path(root).resolve()
    version = get_version(root)
    toc_path = root / "lmtyas.toc"
    if not toc_path.exists():
        raise SystemExit("build: lmtyas.toc not found")
    toc = toc_path.read_text(encoding="utf-8")
    if not dev:
        toc = TOC_BLOCK.sub("", toc)
    toc = toc.replace("@project-version@", version)

    listed = []
    for raw in toc.splitlines():
        line = raw.strip()
        if line and not line.startswith("#"):
            listed.append(line.replace("\\", "/"))
    for f in listed:
        if not (root / f).is_file():
            raise SystemExit(f"build: TOC lists missing file {f}")

    entries = {"lmtyas/lmtyas.toc": toc.encode("utf-8")}
    for f in listed:
        entries["lmtyas/" + f] = (root / f).read_bytes()

    bindings = root / "Bindings.xml"
    if bindings.exists():
        text = bindings.read_text(encoding="utf-8")
        if not dev:
            text = XML_BLOCK.sub("", text)
        try:
            xml.dom.minidom.parseString(text.encode("utf-8"))
        except Exception as e:  # noqa: BLE001
            raise SystemExit(f"build: packaged Bindings.xml is not valid XML: {e}")
        entries["lmtyas/Bindings.xml"] = text.encode("utf-8")

    extras = []
    if (root / "README.md").is_file():
        extras.append(root / "README.md")
    extras += [p for p in root.glob("LICENSE*") if p.is_file()]
    stories = root / "Stories"
    if stories.is_dir():
        extras += [p for p in stories.glob("LICENSE*") if p.is_file()]
    media = root / "Media"
    if media.is_dir():
        extras += [p for p in media.rglob("*") if p.is_file()]
    for p in extras:
        entries["lmtyas/" + p.relative_to(root).as_posix()] = p.read_bytes()

    dist = root / "dist"
    dist.mkdir(exist_ok=True)
    suffix = "-dev" if dev else ""
    out = dist / f"lmtyas-{version}{suffix}.zip"
    with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
        for name in sorted(entries):
            z.writestr(name, entries[name])
    print(out)
    print(f"{len(entries)} entries")
    return out


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--dev", action="store_true")
    ap.add_argument("--root", default=str(pathlib.Path(__file__).resolve().parent.parent))
    args = ap.parse_args(argv)
    build(args.root, args.dev)
    return 0


if __name__ == "__main__":
    sys.exit(main())
