"""Pictures for the CurseForge page: the addon's own windows, drawn by wow-ui-sim on an empty stage.

Usage: python tools/gallery.py [--only NAME ...] [--sim DIR] [--wow DIR]

Every scene in tools/sim/gallery/ becomes dist/gallery/NAME.png (1920 x 1080). Look at them before
use. They show the real windows, but they are not taken in the game. See tools/sim_check.py.
"""
import argparse
import concurrent.futures
import os
import pathlib
import sys
import tempfile

import build
import sim_check as sim

SCENES = sim.SCENARIOS / "gallery"
OUT = sim.ROOT / "dist" / "gallery"


def draw(run, path):
    code = run.work / path.name
    parts = [sim.SCENARIOS / "prelude.lua", SCENES / "stage.lua", path]
    code.write_text("\n".join(p.read_text(encoding="utf-8") for p in parts) + '\nreport("done")\n', encoding="utf-8")
    shot = OUT / (path.stem + ".png")
    shot.unlink(missing_ok=True)
    rc, out, err = run.call(path.stem, [
        "--exec-lua", "@" + str(code), "--delay", "700", "screenshot", "--png",
        "--width", "1920", "--height", "1080", "-o", str(shot), "--dump-tree", "LMTSimResults"])
    problems = sim.judge(out + "\n" + err)[1]
    if rc != 0 or not shot.is_file():
        problems.append("no picture")
    return path.stem, problems


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--sim", type=pathlib.Path, default=pathlib.Path(os.environ.get("LMTYAS_SIM", sim.ROOT.parent / "wow-ui-sim")))
    ap.add_argument("--wow", type=pathlib.Path)
    ap.add_argument("--only", nargs="+", metavar="NAME")
    args = ap.parse_args()
    exe = args.sim.resolve() / "wow-sim.exe"
    if not exe.is_file():
        raise SystemExit(f"gallery: no simulator at {exe}")
    paths = [p for p in sorted(SCENES.glob("*.lua")) if p.name != "stage.lua" and (not args.only or p.stem in args.only)]
    OUT.mkdir(parents=True, exist_ok=True)
    failed = 0
    with tempfile.TemporaryDirectory(prefix="lmtyas-gallery-") as tmp:
        work = pathlib.Path(tmp)
        sim.unpack(build.build(sim.ROOT, False), work / "AddOns")
        run = sim.Runner(exe, work / "AddOns", work, args.wow, 150)
        with concurrent.futures.ThreadPoolExecutor(3) as pool:
            for name, problems in pool.map(lambda p: draw(run, p), paths):
                print(("FAIL " if problems else "ok   ") + name)
                for problem in problems:
                    print("     " + problem)
                failed += bool(problems)
    print(f"gallery: {len(paths)} pictures, {failed} failed: {OUT}")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
