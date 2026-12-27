"""Run tests/*_spec.lua under lupa (Lua 5.1) with the WoW stub.

Usage: .venv/Scripts/python tools/luatest.py [--release]
"""
import glob
import pathlib
import sys

from lupa.lua51 import LuaRuntime

ROOT = pathlib.Path(__file__).resolve().parent.parent


def toc_lua_files(release):
    toc = ROOT / "lmtyas.toc"
    if not toc.exists():
        return None
    out, skipping = [], False
    for raw in toc.read_text(encoding="utf-8").splitlines():
        line = raw.strip()
        if line.startswith("#@do-not-package@"):
            skipping = release or skipping
            continue
        if line.startswith("#@end-do-not-package@"):
            skipping = False
            continue
        if skipping or not line or line.startswith("#"):
            continue
        line = line.replace("\\", "/")
        if line.lower().endswith(".lua"):
            out.append(line)
    return out


def main():
    release = "--release" in sys.argv
    specs = sorted(glob.glob(str(ROOT / "tests" / "*_spec.lua")))
    if not specs:
        print("luatest: no specs found")
        return 1
    files = toc_lua_files(release)
    if files is None:
        print("luatest: lmtyas.toc not found")
        return 1
    failed = 0
    for spec in specs:
        # Optional first-line marker: "-- mode: dev" (skipped under --release)
        # or "-- mode: release" (runs only under --release).
        with open(spec, encoding="utf-8") as fh:
            first = fh.readline().strip()
        if first == "-- mode: dev" and release:
            continue
        if first == "-- mode: release" and not release:
            continue
        lua = LuaRuntime(unpack_returned_tuples=True)
        lua.execute((ROOT / "tests" / "wowstub.lua").read_text(encoding="utf-8"))
        _lf = lua.eval("function(p) local f, e = loadfile(p) return {f, e} end")

        def loadfile(path, _lf=_lf):
            r = _lf(path)
            return r[1], r[2]

        ns = lua.eval("{}")
        for f in files:
            chunk, err = loadfile(str(ROOT / f))
            if chunk is None:
                print(f"luatest: cannot load {f}: {err}")
                failed += 1
                continue
            try:
                chunk("lmtyas", ns)
            except Exception as e:  # noqa: BLE001
                print(f"luatest: error in {f}: {e}")
                failed += 1
        chunk, err = loadfile(spec)
        if chunk is None:
            print(f"luatest: cannot load {spec}: {err}")
            failed += 1
            continue
        try:
            chunk("lmtyas", ns)
        except Exception as e:  # noqa: BLE001
            print(f"luatest: error in {spec}: {e}")
            failed += 1
        # Read the counter itself: a spec that forgets "return T.failures()" must still fail the run.
        failed += int(lua.eval("T._fail"))
        errs = lua.eval("WowStub.errors")
        for k in range(1, len(errs) + 1):
            print(f"luatest: listener error in {pathlib.Path(spec).name}: {errs[k]}")
            failed += 1
    print(f"{len(specs)} specs, {failed} failures")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
