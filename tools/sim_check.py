"""Run the addon in wow-ui-sim, outside the game: Lua errors, behaviour and pictures (stdlib only).

Usage: python tools/sim_check.py [--zip PATH] [--sim DIR] [--wow DIR] [--jobs N] [--only NAME ...]

Builds a dev zip (or takes --zip), unpacks a copy to a temporary folder and runs every scenario in
tools/sim/ against it. Pictures go to dist/sim/. The game's own files are only read.
The simulator is https://github.com/Osso/wow-ui-sim (Forever package), by default in the folder
wow-ui-sim next to this repository, or LMTYAS_SIM. The game is found through --wow or
WOW_INSTALL_PATH, otherwise by the simulator itself.

It cannot show what only the real client knows: the campfire effect, the clipboard, keyboard focus,
and whether chat is let through outdoors.
"""
import argparse
import concurrent.futures
import json
import os
import pathlib
import re
import subprocess
import sys
import tempfile
import time
import zipfile

import build

ROOT = pathlib.Path(__file__).resolve().parent.parent
SCENARIOS = ROOT / "tools" / "sim"
SHOTS = ROOT / "dist" / "sim"
# The simulator lags behind the game; the installed interface is the one that matters.
COMMON = ["--allow-ui-version-mismatch", "--no-saved-vars"]
LISTED = re.compile(r'\btext="(SIM [^"]*)"')
HOOK = b"\nLMT_NS = select(2, ...)\n"


def judge(output):
    """Returns (passed checks, problems) from what a scenario printed."""
    passed, problems, done = 0, [], False
    for line in output.splitlines():
        listed = LISTED.search(line)
        line = listed.group(1) if listed else line.strip()
        if line.startswith("SIM ok "):
            passed += 1
        elif line.startswith(("SIM FAIL ", "SIM error ")):
            problems.append(line[4:].split(" stack traceback:")[0])
        elif line == "SIM done":
            done = True
    if not done:
        tail = [x.strip() for x in output.splitlines() if "rror" in x and "errors during loading" not in x]
        problems.append("stopped before the end" + (": " + tail[-1] if tail else ""))
    elif not passed:
        problems.append("checked nothing")
    return passed, problems


def judge_errors(stdout):
    """Problems from the simulator's JSON list of Lua errors."""
    try:
        found = json.loads(stdout)
    except ValueError:
        return ["no error report"]
    # The simulator lists each error twice, once with this prefix.
    return sorted({e["message"].splitlines()[0].removeprefix("Lua Error: ") for e in found})


class Runner:
    def __init__(self, exe, addons, work, wow, timeout):
        self.exe, self.addons, self.work, self.timeout = exe, addons, work, timeout
        self.env = dict(os.environ, WOW_SIM_NO_SOUND="1")
        if wow:
            self.env["WOW_INSTALL_PATH"] = str(wow)

    def call(self, name, args):
        cmd = [str(self.exe), *COMMON, "--addons-path", str(self.addons),
               "--session-wtf-path", str(self.work / ("wtf-" + name)), *args]
        try:
            r = subprocess.run(cmd, cwd=self.exe.parent, env=self.env, stdin=subprocess.DEVNULL,
                               capture_output=True, timeout=self.timeout)
        except subprocess.TimeoutExpired:
            return None, "", f"no answer in {self.timeout} seconds"
        return r.returncode, r.stdout.decode("utf-8", "replace"), r.stderr.decode("utf-8", "replace")

    def load(self):
        code, out, err = self.call("load", ["lua-errors"])
        problems = judge_errors(out)
        if "Loaded: 1/1 addons" not in out + err and "lmtyas (lua=" not in out + err:
            problems.append("the addon was not loaded")
        if problems == ["no error report"] or code is None:
            problems.append((err.strip().splitlines() or ["?"])[-1][:300])
        return "load", 1 if not problems else 0, problems

    def scenario(self, path):
        code = self.work / path.name
        code.write_text((SCENARIOS / "prelude.lua").read_text(encoding="utf-8")
                        + path.read_text(encoding="utf-8") + '\nreport("done")\n', encoding="utf-8")
        args = ["--exec-lua", "@" + str(code)]
        shot = SHOTS / (path.stem[5:] + ".png") if path.stem.startswith("view_") else None
        if shot:
            args += ["--delay", "700", "screenshot", "--png", "--width", "1366", "--height", "768", "-o", str(shot),
                     "--dump-tree", "LMTSimResults"]
        else:
            args += ["dump-tree", "-f", "LMTYASOfferFrame"]
        rc, out, err = self.call(path.stem, args)
        passed, problems = judge(out + "\n" + err)
        if rc != 0:
            problems.append(f"the simulator ended with {rc}")
        if shot and not shot.is_file():
            problems.append("no picture")
        return path.stem, passed, problems


def unpack(zip_path, addons):
    with zipfile.ZipFile(zip_path) as z:
        z.extractall(addons)
    with open(addons / "lmtyas" / "Core" / "Core.lua", "ab") as f:
        f.write(HOOK)


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--zip", type=pathlib.Path)
    ap.add_argument("--sim", type=pathlib.Path, default=pathlib.Path(os.environ.get("LMTYAS_SIM", ROOT.parent / "wow-ui-sim")))
    ap.add_argument("--wow", type=pathlib.Path)
    ap.add_argument("--jobs", type=int, default=3)
    ap.add_argument("--timeout", type=int, default=150)
    ap.add_argument("--only", nargs="+", metavar="NAME")
    args = ap.parse_args(argv)

    exe = args.sim.resolve() / "wow-sim.exe"
    if not exe.is_file():
        raise SystemExit(f"sim_check: no simulator at {exe}")
    paths = sorted(p for p in SCENARIOS.glob("*.lua") if p.name != "prelude.lua")
    if args.only:
        unknown = set(args.only) - {p.stem for p in paths}
        if unknown:
            raise SystemExit("sim_check: no scenario " + ", ".join(sorted(unknown)))
        paths = [p for p in paths if p.stem in args.only]
    zip_path = args.zip or build.build(ROOT, True)

    SHOTS.mkdir(parents=True, exist_ok=True)
    for p in paths:
        (SHOTS / (p.stem[5:] + ".png")).unlink(missing_ok=True)
    start, failed = time.time(), 0
    with tempfile.TemporaryDirectory(prefix="lmtyas-sim-") as tmp:
        work = pathlib.Path(tmp)
        unpack(zip_path, work / "AddOns")
        run = Runner(exe, work / "AddOns", work, args.wow, args.timeout)
        # Alone and first: after a game update this run fills the simulator's cache for the others.
        results = [run.load()]
        with concurrent.futures.ThreadPoolExecutor(max(1, args.jobs)) as pool:
            results += pool.map(run.scenario, paths)
    for name, passed, problems in results:
        print(f"{'FAIL' if problems else 'ok  '} {name} ({passed})")
        for problem in problems:
            print("       " + problem)
        failed += bool(problems)
    print(f"sim_check: {len(results)} runs, {failed} failed, {time.time() - start:.0f} s. Pictures: {SHOTS}")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
