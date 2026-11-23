# Phase 5: Release - Pattern Map

**Mapped:** 2026-11-23
**Files analyzed:** 14 (new or modified)
**Analogs found:** 9 / 14 (the other 5 are static text or external-format files)

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|-------------------|------|-----------|----------------|---------------|
| `.github/workflows/ci.yml` | config (CI) | batch / event-driven | none in repo; use RESEARCH.md skeleton (lines 132-171) | no analog |
| `tools/check_package.py` | utility (gate) | batch / transform (zip compare) | `tools/check_static.py` (gate style) + `tools/build.py` (zip and TOC handling) | role-match |
| `tools/requirements.txt` | config | n/a | none | no analog |
| `tools/build.py` (modify: `LICENSE*` rglob) | utility | file-I/O | itself, lines 65-73 | exact |
| `tests/test_build.py` (extend: Stories/LICENSE) | test | file-I/O | itself, `make_fixture` and `test_release` | exact |
| `.luacheckrc` (modify) | config | n/a | itself, lines 4, 48-64 | exact |
| `tests/voice_spec.lua` (rename shadowed local, line ~182) | test | n/a | itself | exact |
| `lmtyas.toc` (add X-* fields) | config | n/a | itself, lines 1-12 | exact |
| `.pkgmeta` (confirm, likely no change) | config | n/a | itself | exact |
| `LICENSE` (MIT) | docs | static | none | no analog |
| `Stories/LICENSE` (CC BY-NC 4.0 + fan-work notice) | docs | static | none | no analog |
| `README.md` (rewrite) | docs | static | none (current file is one line, `# lmtyas`) | no analog |
| `.planning/phases/05-release/05-CHECKLIST.md` (release checklist UAT) | docs (UAT) | human checkpoint | `.planning/phases/04.1-gui-design/04.1-HUMAN-UAT.md` | exact |
| `.planning/phases/05-release/05-POLICY-REVIEW.md`, CF description draft, shot list, non-ASCII test story | docs | static | table format in RESEARCH.md lines 235-244 | partial |

## Pattern Assignments

### `tools/check_package.py` (utility, batch/transform)

**Analog:** `tools/check_static.py` for the gate structure (collect `errs`, print each, `return 1 if errs else 0`). `tools/build.py` for TOC/zip handling and the argparse `main(argv=None)` shape.

**Header and gate pattern** (check_static.py lines 1-5, 20-22, 71-77):
```python
"""Static checks: TOC sanity, Bindings XML, forbidden-API scan (stdlib only)."""
import pathlib
import re
import sys
ROOT = pathlib.Path(__file__).resolve().parent.parent
...
def main():
    errs = []
    ...
    for e in errs:
        print(e)
    return 1 if errs else 0


if __name__ == "__main__":
    sys.exit(main())
```

**TOC line-check pattern** (check_static.py lines 25-34): per-line `startswith("## Interface:")`, then `split(":", 1)[1].strip()`. Reuse it for the packaged-TOC assertions (Interface 16001, no `@project-version@`, no `do-not-package`).

**Marker regexes to reuse or mirror** (build.py lines 15-16):
```python
TOC_BLOCK = re.compile(r"^[ \t]*#@do-not-package@.*?^[ \t]*#@end-do-not-package@[^\n]*\n?", re.S | re.M)
XML_BLOCK = re.compile(r"[ \t]*<!--@do-not-package@-->.*?<!--@end-do-not-package@-->[^\n]*\n?", re.S)
```

**Zip read pattern** (tests/test_build.py lines 59-63; build.py lines 79-81):
```python
with zipfile.ZipFile(zips[0]) as zf:
    return _Z({n: zf.read(n) for n in zf.namelist()})
```

**Parity core** (RESEARCH.md lines 296-304) is the algorithm. Locate `.release/lmtyas-*.zip` (packager) and `dist/lmtyas-*.zip` excluding `*-dev.zip` (build.py names it `lmtyas-{version}{suffix}.zip`, build.py line 78). Drop `lmtyas/CHANGELOG.md` from the packager set. Normalize CRLF and the `## Version:` line before comparing. Add the forbidden-path and required-file assertions independent of build.py (RESEARCH.md lines 189-190).

**Test:** add a `tests/test_check_package.py` unittest in the style of `tests/test_build.py` (tempdir fixture plus `subprocess.run([sys.executable, ...], capture_output=True, text=True)`, lines 52-56). Use the existing `make_fixture` shape.

---

### `tools/build.py` (modify, file-I/O)

**Current code to change** (lines 65-73):
```python
extras = []
if (root / "README.md").is_file():
    extras.append(root / "README.md")
extras += [p for p in root.glob("LICENSE*") if p.is_file()]
```
Change `root.glob("LICENSE*")` to `root.rglob("LICENSE*")`. Guard it against `dist/`, `.venv/`, `.planning/`, `tests/` and `tools/`. The rglob must not pick up LICENSE files inside `.venv` site-packages. Safer is an explicit list: `root/"LICENSE"` plus `root/"Stories"/"LICENSE"`, or filter by skipping those dirs. The `Media` handling at lines 69-71 is the existing pattern for a subfolder (`rglob("*")` limited to one dir). Following it, use `(root/"Stories").glob("LICENSE*")`.

---

### `tests/test_build.py` (extend)

**Fixture pattern** (lines 36-49): `make_fixture` writes files into a tempdir. Add `(root/"LICENSE")` and `(root/"Stories")/"LICENSE"` to it, then in `test_release` (lines 78-100) assert `lmtyas/LICENSE` and `lmtyas/Stories/LICENSE` are in `names`. The existing md assertion (lines 90-91, `mds == ["lmtyas/README.md"]`) is unaffected because LICENSE has no `.md` suffix. Add a `.venv/LICENSE` decoy next to the existing `.venv/x.txt` (line 43) to prove a venv LICENSE is not packaged.

---

### `.luacheckrc` (modify)

**Existing structure to extend** (lines 4, 48-64):
```lua
exclude_files = {".venv/**", "tools/**", "dist/**", "tests/wowstub.lua"}
...
read_globals = {
  "CreateFrame", "UIParent", "GameTooltip",
  ...
  "Minimap", "GetCursorPosition", "geterrorhandler", "Enum",
}

files["tests/**"] = {
  read_globals = { "WowStub", "T" },
  globals = { "WowStub", "T", "LMTYAS_DB", "LMTYAS_CharDB", "StaticPopupDialogs", "C_ChatInfo", "C_RestrictedActions", "Enum" },
}
```
Changes (RESEARCH.md lines 210-229):
- `exclude_files`: add `".release/**"`.
- `read_globals` (one line, same comma style): `"Settings", "CreateColor", "GameFontHighlight", "CreateFont", "GameFontNormalSmall", "MinimalSliderWithSteppersMixin", "GameFontNormal", "GameFontDisable"`.
- `files["tests/**"].globals`: add `"Settings"` (mutated, so `globals` not `read_globals`) and `"LMTYASSheetFrame", "LMTYASLibrarySheetFrame", "LMTYASLibraryFrame", "LMTYASImportFrame"`.
- Do not touch the main `globals` table.
- Rename the shadowing `text` local at `tests/voice_spec.lua:182` (W431 against line 135).

---

### `lmtyas.toc` (modify)

**Header block style** (lines 1-12): `## Key: value`, no blank lines before the file list at line 13. Add after `## Category`/`## IconTexture` and before `## SavedVariables`, or at the end of the header:
```
## X-Website: https://github.com/tjoffe75/lmtyas
## X-License: MIT (code), CC BY-NC 4.0 (story text)
## X-Curse-Project-ID: <id supplied by owner>
```
**Constraint:** `tools/check_static.py` lines 25-34 only inspects `## Interface:`, `## SavedVariables:` and `## SavedVariablesPerCharacter:` by exact prefix. The new lines do not collide. Keep `## SavedVariables: LMTYAS_DB` exact (`SavedVariablesPerCharacter` starts with the same prefix; the check uses `"## SavedVariables:"` with the colon, so it is safe). `tools/build.py` lines 41-45 skip `#` lines, and `## ...` starts with `#`, so X-fields are not read as files. `X-Curse-Project-ID` must be committed before the beta tag (Pitfall 3).

---

### `.github/workflows/ci.yml` (config, event-driven)

**No analog in repo.** Use the RESEARCH.md skeleton (lines 132-171) verbatim. Command lines map directly to the tool usage strings:
- `tools/luatest.py` usage line 3: `luatest.py [--release]`. It imports `from lupa.lua51 import LuaRuntime` (line 9), so the CI install is `pip install -r tools/requirements.txt` containing `lupa==2.8`.
- `check_static.py` has no args. `check_verbatim.py` has argparse (line 158-163): see the `--offline` and `--self-test` options in Pitfall 6. Read `check_verbatim.py` lines 158-214 before deciding on the online or self-test split.
- Both jobs need `fetch-depth: 0`. The packager `check` step uses `with: { args: -d }`. The release job sets `permissions: { contents: write }` and env `CF_API_TOKEN`, `GH_API_TOKEN`.
- Order matters. luacheck runs before the packager (so `.release/` is not linted, but also exclude it in `.luacheckrc`). `build.py` runs after the packager, then `check_package.py`.

---

### `tools/requirements.txt` (new)

Single line: `lupa==2.8`.

---

### `.planning/phases/05-release/05-CHECKLIST.md` (UAT doc)

**Analog:** `.planning/phases/04.1-gui-design/04.1-HUMAN-UAT.md`

**Frontmatter and preamble pattern** (lines 1-10):
```markdown
---
status: complete
phase: 04.1-gui-design
source: [04.1-01-PLAN.md, ...]
started: 2026-11-22
updated: 2026-11-23
---

Test keybinds use NUMPAD1..NUMPAD9 (owner preference). Dev zip (includes ...):
`E:\Egna_appar\lmtyas\dist\lmtyas-f6281aa-dirty-dev.zip`
```
Use `status: pending` initially. State the artifact as the CurseForge or GitHub-Release beta1 download, plus a step to confirm the packaged TOC `## Version:` reads `v1.0.0-beta1`. Always give the exact zip path or URL (memory note on install-from-zip).

**Per-test pattern** (lines 12-27):
```markdown
## Current Test
[testing complete]

## Tests

### 1. Install dev zip
expected: Delete the old `lmtyas` folder in `World of Warcraft\_forever_\Interface\AddOns`, unzip ... fully restart the client, enable BugSack or `/console scriptErrors 1`. No Lua errors ...
proves: all plans
result: pass (owner approved)
```
Tests to write: D-14 fresh install (backup, delete SavedVariables, install beta1), D-15 cold restart, D-16 send matrix (say, emote, anim; click and keybind shown/hidden; branching Choose; edited line; one message per press), D-17 non-ASCII 255-byte (include the importable story block), plus a CF game-version check (Pitfall 9). Use `expected:`, `proves:` (REL-03, D-xx) and `result:` fields.

---

### Docs: `LICENSE`, `Stories/LICENSE`, `README.md`, CF description, policy review

No code analog. Notes:
- `LICENSE` is standard MIT text, "Copyright (c) 2026 tjoffe75". `Stories/LICENSE` is CC BY-NC 4.0 (link to the official legal code, add the D-04 fan-work notice).
- `.pkgmeta` ignores `CLAUDE.md` but not `*.md` generally. README ships (intended). Keep CF description, shot list, policy review and the test story under `.planning/phases/05-release/` so they never ship (Pitfall 1).
- Policy review table: copy the 8-row table format from RESEARCH.md lines 235-244.

## Shared Patterns

### Stdlib-only Python tools
**Source:** `tools/build.py` lines 7-13, `tools/check_static.py` lines 1-5
**Apply to:** `tools/check_package.py`. Only `argparse`, `pathlib`, `re`, `sys`, `zipfile`, `subprocess`. Module docstring with Usage line, `ROOT = pathlib.Path(__file__).resolve().parent.parent`, `sys.exit(main())`.

### Gate exit codes
**Source:** `tools/check_static.py` lines 71-77: print each error, return 1 on any. CI treats non-zero as a block of the release job.

### Build-marker stripping contract
**Source:** `tools/build.py` lines 15-16 and `lmtyas.toc` lines 43-46 and `tests/test_build.py` lines 17-31 (`#@do-not-package@` / `<!--@do-not-package@-->` fixtures). The packager honors the same markers (RESEARCH.md line 180). Parity depends on this.

### Dev-only skip dirs
**Source:** `tools/check_static.py` line 14: `SKIP_DIRS = {"Dev", "tests", "tools", ".venv", "dist", ".git", ".planning"}`. Mirror this list as the forbidden-path list in `check_package.py` (plus `.github`, `types`, `.release`).

### Test style for tools
**Source:** `tests/test_build.py` (unittest, tempdir fixture, subprocess). Run in CI via `python -m unittest discover tests` or `python tests/test_build.py`. Note that the proposed ci.yml in RESEARCH.md does not yet run `tests/test_build.py`; the planner should add that step.

## No Analog Found

| File | Role | Data Flow | Reason |
|------|------|-----------|--------|
| `.github/workflows/ci.yml` | CI config | event-driven | No workflows exist (`.github/` absent); use RESEARCH.md skeleton |
| `tools/requirements.txt` | config | n/a | No requirements file exists |
| `LICENSE`, `Stories/LICENSE` | license text | static | Standard external texts |
| `README.md` | docs | static | Current file is a one-line stub |
| CF description, shot list, policy review, non-ASCII story | docs | static | Content drafted from RESEARCH.md and CONTEXT.md D-08 |

## Metadata

**Analog search scope:** repo root, `tools/`, `tests/`, `.planning/phases/04.1-gui-design/`
**Files read:** build.py, check_static.py (partial), luatest.py (head), test_build.py, .luacheckrc, .pkgmeta, lmtyas.toc, 04.1-HUMAN-UAT.md (head)
**Pattern extraction date:** 2026-11-23
**Open item for planner:** `check_verbatim.py` lines 158-214 were not read; read them before wiring its CI step. A pending todo `phase01-review-hardening.md` sits in `.planning/todos/pending/` and may be moved to `completed/` (CONTEXT.md deferred section).
