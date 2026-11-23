# Phase 5: Release - Research

**Researched:** 2026-11-23
**Domain:** GitHub Actions + BigWigsMods packager release pipeline for a WoW: Forever addon (CurseForge), licensing, compliance, live UAT checklist
**Confidence:** HIGH (packager behavior was verified by reading `release.sh` and by running it on a clone of this repo; luacheck was run locally)

## Summary

The pipeline is small and low risk. `BigWigsMods/packager@v2` (v2.7.0, released 2026-11-05) already maps TOC `16001` to game type `forever`. The CurseForge game ID for `forever` in `release.sh` is `88568`. I ran `release.sh -d -z` on a clone of this repo (local clone with an annotated tag `v1.0.0-beta1`, no upload). It produced exactly the expected file set. `Dev/`, `tests/`, `tools/`, `.planning/`, the probe TOC lines and the three `LMTYAS_PROBE_*` bindings were all absent. The TOC `## Version:` line was `v1.0.0-beta1`.

Compared with `tools/build.py` release mode, the **only differences** were:
1. The packager adds a generated `CHANGELOG.md`.
2. The packager converts `lmtyas.toc` and `Bindings.xml` to CRLF line endings.
3. `build.py` only copies `LICENSE*` from the repo root. `Stories/LICENSE` (D-02) would be missed by `build.py` but is picked up by the packager. `build.py` must be fixed so the two stay equal.

All 39 luacheck warnings in the source are the missing `read_globals`. Luacheck reports 55 warnings in total. The other 16 are in `tests/` and are also blockers for a clean gate (see Luacheck State).

**Primary recommendation:** Use one `ci.yml` with a `check` job (luacheck docker action, `pip install lupa==2.8`, luatest in both modes, check_static, check_verbatim, and `packager -d` followed by a new `tools/check_package.py` parity check) and a tag-gated `release` job (`needs: check`, `permissions: contents: write`, packager with `CF_API_TOKEN` and `GH_API_TOKEN`). Run the packager in dry-run mode (`-d`) inside the check job on every push, so parity is proven before any tag is pushed.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- **D-01:** The code license is **MIT**, in the root `LICENSE` file (copyright tjoffe75, 2026).
- **D-02:** The bundled story text (the 8 lore retellings and the starter story) is licensed **CC BY-NC 4.0**, in `Stories/LICENSE`.
- **D-03:** Both license files ship in the release zip. The README explains the split: code is MIT, story text is CC BY-NC 4.0.
- **D-04:** The README and the story license note carry a short **fan-work / trademark notice**: "Warcraft and its lore are trademarks of Blizzard Entertainment; these are original fan retellings, sources cited in each story's background sheet." The planned verbatim check (`tools/check_verbatim.py`) backs the claim of "no copied text".
- **D-05:** The first public version is **v1.0.0** with release type **Release**.
- **D-06:** The packager publishes to **CurseForge and GitHub Releases**. Wago is not included. GitHub uses the built-in `GITHUB_TOKEN`.
- **D-07:** The **GitHub repo becomes public** at release. `.planning/` stays in history and becomes visible, which is accepted. Add `## X-Website: https://github.com/tjoffe75/lmtyas` to the TOC, along with `## X-License` and `## X-Curse-Project-ID` once the project exists.
- **D-08:** **Claude drafts** the CurseForge description (features, `/lmtyas`, compartment entry, keybinds, import markup basics, branching, library, settings, license split, fan-work notice) and a **screenshot shot list**. The **owner** creates the CurseForge project, pastes the text, takes screenshots, adds the `CF_API_TOKEN` repo secret and supplies the project ID. These steps are human checkpoints in the plan.
- **D-09:** The README is rewritten for public readers (currently a one-line stub). The CF description and the README can share most of their text.
- **D-10:** GitHub Actions has two jobs. A **check** job runs on every push and PR. A **release** job runs only on `v*` tag pushes, `needs: check`, and runs `BigWigsMods/packager@v2`.
- **D-11:** The check job gates on four things, and any failure blocks the publish: luacheck (including the missing `read_globals` for 4.1 UI APIs), the Lua spec suite via `tools/luatest.py` in both normal and `--release` modes, `tools/check_static.py`, and `tools/check_verbatim.py`. Luacheck must be clean before release.
- **D-12:** The **packager zip is the source of truth** for releases. `tools/build.py` stays for local dev zips. Add a **parity check**: the CI-built zip contents must match the release allowlist, so that `Dev/`, `tests/`, `tools/`, `.planning/` and the probe-only TOC, Bindings and XML blocks never ship.
- **D-13:** Rollout: tag `v1.0.0-beta1` (publishes as beta), run the live checklist on that CI-built zip, tag `v1.0.0` only after the checklist passes. If the checklist finds a bug, fix it and tag `beta2`, and so on.
- **D-14:** Fresh install test (back up and delete SavedVariables and the addon folder, install the **beta1 zip downloaded from CurseForge**, check first login, restore the backup).
- **D-15:** Cold client restart test: progress, an imported story and settings survive a full client quit and restart.
- **D-16:** Full outdoor send matrix: say, emote text and animation lines; button click and keybind with the window shown and hidden; one bundled story told through, one branching pick (Choose binds), one line edited before sending; at most one message per press. Test keybinds use **numpad 1-9**.
- **D-17:** Non-ASCII 255-byte test: Swedish åäö lines near or over 255 bytes, plus at least one line with 3-byte characters (— or “ ”). Confirm the byte counter, UTF-8-boundary splitting or refusal, and that the sent text is not mangled.
- **D-18:** No new UI for "works the first time": no first-run chat hint, no tutorial. Onboarding lives in the README and the CurseForge description.
- **D-19:** The checklist is a document in the phase directory, run by the owner as a human UAT checkpoint. Claude prepares the non-ASCII test story as an importable text block.

### Claude's Discretion
- Exact workflow YAML layout, how luacheck and Lua are installed in CI, and the Python version for the tools.
- How the parity check is implemented.
- The wording of the policy-compliance check (a short documented review against Blizzard's UI Add-On Development Policy).
- Whether to tidy the 4.1 info items IN-01..IN-04 (only if trivial and low-risk; not required).

### Deferred Ideas (OUT OF SCOPE)
- A first-run chat hint or onboarding inside the addon (rejected for v1, D-18).
- Wago publishing.
- Stripping `.planning/` from public history.
- Todo `phase01-review-hardening.md`: close as done (covered by PLAY-06 and PLAY-07); the planner may move it to done.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| REL-01 | Tag push builds with the packager via GitHub Actions and publishes to CurseForge for Forever | Workflow skeleton, env vars, tag-to-release-type rules, TOC X-Curse-Project-ID requirement, fetch-depth 0 |
| REL-02 | Package ships a code license plus a separate story-content license and complies with the Blizzard policy | Policy rules (8 items) and the mapping to this addon; license file placement; `build.py` fix for `Stories/LICENSE`; parity check |
| REL-03 | Release checklist passes on a live Forever client | The checklist runs on the CurseForge-downloaded beta zip; how CI zip equals what the owner installs; the pitfalls below |
</phase_requirements>

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Quality gates (luacheck, specs, static, verbatim) | GitHub Actions `check` job | Local `.venv` runs | Same commands locally and in CI |
| Packaging and publishing | Packager (`release` job) | `tools/build.py` for local dev zips only | D-12: packager zip is the source of truth |
| Package-content parity | New `tools/check_package.py` (Python, stdlib) | CI step after `packager -d` | Compares the packager output with `build.py` release output |
| License and policy compliance | Static repo files (`LICENSE`, `Stories/LICENSE`, README) | Documented review in the phase directory | No runtime code involved |
| Live verification | Owner on Forever client | Checklist document | The client is the only place the send rules are enforced |

## Standard Stack

### Core
| Tool | Version | Purpose | Why Standard |
|------|---------|---------|--------------|
| BigWigsMods/packager (action `@v2`) | v2.7.0 (2026-11-05) [VERIFIED: gh release list] | Build zip, publish to CF and GitHub | Forever support since v2.6.0 (`16???` maps to `forever`) [VERIFIED: release.sh lines 212, 228] |
| `actions/checkout` | v7.0.1 [VERIFIED: gh release view] | Checkout with full history | Packager needs tags and history |
| `actions/setup-python` | v7.1.0 [VERIFIED: gh release view] | Python for tools | Tools are stdlib plus lupa |
| `lunarmodules/luacheck@v1` | luacheck 1.2.0 (docker image `ghcr.io/lunarmodules/luacheck:v1.2.0`) [VERIFIED: action.yml via gh api] | Lint | Default `args` is `.`, so it reads `.luacheckrc` |
| `lupa` | 2.8 (already in `.venv`) [VERIFIED: pip index + .venv] | Lua 5.1 runtime for `luatest.py` | `from lupa.lua51 import LuaRuntime` bundles Lua 5.1, so **no separate Lua interpreter or leafo/gh-actions-lua is needed** |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| `lunarmodules/luacheck@v1` (docker) | `luacheck.exe` / luarocks | Docker action is simplest on ubuntu runners |
| `leafo/gh-actions-lua` | none | Not needed. lupa bundles Lua 5.1 |

**Installation (CI):** `pip install lupa==2.8` (pin it; there is no `requirements.txt` today, so add `tools/requirements.txt` containing `lupa==2.8`). Python 3.11 matches the owner's machine (3.11 is on PATH locally). Any 3.11 or 3.12 works because the tools are stdlib-only. [ASSUMED: lupa 2.8 ships linux wheels for the chosen Python; verify on the first CI run]

## Package Legitimacy Audit

No new external packages are introduced. `lupa` is already a project dependency used by the tools (pip lists 2.8). It is a pip package; slopcheck was not run.

| Package | Registry | Source | slopcheck | Disposition |
|---------|----------|--------|-----------|-------------|
| lupa 2.8 | PyPI | existing project dep | not run | Approved (already in use); planner pins the version |
| Actions (`BigWigsMods/packager`, `lunarmodules/luacheck`, `actions/*`) | GitHub | official orgs | n/a | Approved. Pin to major tags as the packager docs recommend |

## Architecture Patterns

### Pipeline Diagram

```
push / PR / tag v*
        |
        v
  job: check (every event)
    checkout (fetch-depth: 0)
    luacheck (docker action)
    setup-python + pip install lupa==2.8
    luatest.py ; luatest.py --release ; check_static.py ; check_verbatim.py
    packager `-d` (dry-run: zip in .release/, no upload)
    build.py (release zip in dist/)
    check_package.py  -- compares .release/lmtyas/ against dist zip + forbidden-path scan
        |  (all green)
        v
  job: release (only refs/tags/v*, needs: check, permissions: contents: write)
    checkout (fetch-depth: 0)
    BigWigsMods/packager@v2   -> CurseForge (forever) + GitHub Release
        beta tag  -> CF "beta" + GitHub prerelease
        v1.0.0    -> CF "release"
```

### Workflow skeleton (`.github/workflows/ci.yml`)

```yaml
name: CI
on:
  push:
    branches: [main]
    tags: ['v*']
  pull_request:

jobs:
  check:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
        with: { fetch-depth: 0 }
      - uses: lunarmodules/luacheck@v1
      - uses: actions/setup-python@v7
        with: { python-version: '3.11' }
      - run: pip install -r tools/requirements.txt
      - run: python tools/luatest.py
      - run: python tools/luatest.py --release
      - run: python tools/check_static.py
      - run: python tools/check_verbatim.py
      - uses: BigWigsMods/packager@v2
        with: { args: -d }
      - run: python tools/build.py
      - run: python tools/check_package.py

  release:
    if: startsWith(github.ref, 'refs/tags/v')
    needs: check
    runs-on: ubuntu-latest
    permissions: { contents: write }
    env:
      CF_API_TOKEN: ${{ secrets.CF_API_TOKEN }}
      GH_API_TOKEN: ${{ secrets.GITHUB_TOKEN }}
    steps:
      - uses: actions/checkout@v7
        with: { fetch-depth: 0 }
      - uses: BigWigsMods/packager@v2
```

[CITED: github.com/BigWigsMods/packager/wiki/GitHub-Actions-workflow] shows `actions/checkout` with `fetch-depth: 0` and `permissions: contents: write`. The wiki still uses the deprecated `CF_API_KEY` and `GITHUB_OAUTH` names. `release.sh` (lines 506-510) prefers `CF_API_TOKEN` and `GH_API_TOKEN`, and accepts the old names as "deprecated" [VERIFIED: release.sh]. Use the new names.

### Packager facts (all [VERIFIED: release.sh v2.7.0 + dry run on a local clone])
- **Release type from tag:** no tag means alpha. A tag containing `alpha` means alpha. A tag containing `beta` means beta. Any other tag means release. So `v1.0.0-beta1` is beta and `v1.0.0` is release. The CF payload sends `releaseType`, and GitHub gets `"prerelease": true` for non-release.
- **Flags:** `-d` skips upload. `-z` skips zip creation. `-r DIR` sets the output dir (default `.release/`). `-g forever` is not needed, because TOC `16001` auto-detects `forever`. Do **not** pass `-S` (split TOC); it errors with only one interface version.
- **Output:** `.release/lmtyas/` (the package dir, from `package-as`) and `.release/lmtyas-<version>.zip`. Version is the tag (`v1.0.0-beta1`, with the `v`). The TOC `## Version:` becomes `v1.0.0-beta1`.
- **Needs an upload target:** CF upload reads `## X-Curse-Project-ID:` from the TOC (release.sh line 1351), or `-p ID`. Without it, nothing is published to CF. If the CF upload fails, the script aborts and skips GitHub (`exit 1` before `upload_github`).
- **`#@do-not-package@`** blocks in TOC are removed (including the marker lines). `<!--@do-not-package@-->` blocks in XML are removed. Confirmed: the `Dev\*.lua` TOC lines and the three PROBE bindings do **not** appear in the packaged output. The probe binds are inside the XML block (Bindings.xml lines 44-54), so they never reach the Key Bindings UI.
- **Extras the packager adds:** a generated `CHANGELOG.md` from the git log (unless a manual changelog is configured in `.pkgmeta`), and CRLF line endings on text files such as the TOC and `Bindings.xml`.
- **`.pkgmeta` ignore:** everything not listed is packaged. Any new top-level file or folder (for example `docs/`, a CurseForge description draft or `*.md` notes) **ships unless added to `ignore:`**. This is what the parity check catches.
- **Tools needed on the runner:** `jq` and `zip` (the script skips upload without `jq`). Both are preinstalled on `ubuntu-latest` [ASSUMED]. The action also runs `setup-packager.sh`.
- **Local dry run on Windows is not available out of the box** (no `jq` or `zip` in this environment); the dry run in CI is the practical check.

### Parity check design (`tools/check_package.py`, stdlib only)
1. Locate the packager zip `.release/lmtyas-*.zip` and the `build.py` release zip `dist/lmtyas-*.zip` (exclude `*-dev.zip`).
2. Compare **file sets** after dropping `CHANGELOG.md` (packager-only). Fail on any other difference.
3. For byte comparison, normalize `\r\n` to `\n` for `.toc` and `Bindings.xml`, and blank the `## Version:` line (on untagged commits `git describe --dirty` and the packager's alpha version can differ). Everything else (Lua files) should compare byte-for-byte; the dry run showed `diff --strip-trailing-cr` clean for every file except `CHANGELOG.md`.
4. **Forbidden-content assertions** (independent of `build.py`, so a bug in both cannot hide): no path starting with `Dev/`, `tests/`, `tools/`, `.planning/`, `.github/`, `dist/`, `types/`; no `PROBE` and no `Dev\` in `lmtyas.toc` or `Bindings.xml`; `LICENSE` and `Stories/LICENSE` are present; `README.md` is present; `lmtyas.toc` has `## Interface: 16001`, no `@project-version@` left, and no `do-not-package` marker.
5. Fix `tools/build.py` so it includes **every** `LICENSE*` file (use `root.rglob("LICENSE*")`, or add `Stories/LICENSE` explicitly). Today `root.glob("LICENSE*")` only covers the repo root, so parity would fail on `Stories/LICENSE`. Extend `tests/test_build.py` to cover that.

### TOC additions (D-07)
Add to `lmtyas.toc`: `## X-Website: https://github.com/tjoffe75/lmtyas`, `## X-License: MIT (code), CC BY-NC 4.0 (story text)` and `## X-Curse-Project-ID: <id>` (after the owner creates the project). `tools/check_static.py` checks the Interface, SavedVariables and per-character lines, so make sure the new lines do not break its expectations. [ASSUMED: the planner should run check_static after the TOC edit]

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Zip + CF/GitHub upload | Custom upload scripts | Packager | Handles game-version IDs, release type, changelog, GitHub release assets |
| Lua linting | Custom regex | luacheck | Already configured |
| Lua runtime in CI | apt Lua or `leafo/gh-actions-lua` | `lupa` wheel | Already what `luatest.py` imports |
| CC license text | Own wording | Official CC BY-NC 4.0 legal code / link | License text should be exact |
| MIT license text | Own wording | Standard MIT text | Same |

## Luacheck State (run locally with luacheck 1.2.0 `luacheck.exe`)

Total: **55 warnings / 0 errors in 59 files**. [VERIFIED: local run]

**Source (39 warnings, all W113 undefined variable).** Add to `read_globals`:

| Global | Count | File |
|--------|-------|------|
| `Settings` | 13 | UI_Settings.lua |
| `CreateColor` | 12 | UI_Style.lua |
| `GameFontHighlight` | 5 | UI_Style.lua |
| `CreateFont` | 3 | UI_Style.lua |
| `GameFontNormalSmall` | 2 | UI_Style.lua |
| `MinimalSliderWithSteppersMixin` | 2 | UI_Settings.lua |
| `GameFontNormal` | 1 | UI_Style.lua |
| `GameFontDisable` | 1 | UI_Style.lua |

**Tests (16 additional warnings, not mentioned in 04.1-REVIEW-FIX.md).** These also fail the check job, because `exclude_files` only excludes `tests/wowstub.lua`:
- `tests/chrome_spec.lua`: undefined `LMTYASSheetFrame`, `LMTYASLibrarySheetFrame`, `LMTYASLibraryFrame`, `LMTYASImportFrame` (10 warnings).
- `tests/settings_spec.lua`: undefined `Settings` (3 reads) and mutating `Settings` (2 warnings, W112).
- `tests/voice_spec.lua:182`: W431 shadowing upvalue `text` from line 135 (rename the inner local).
- Fix: add those four frame names and `Settings` to the `files["tests/**"]` `globals` list (mutation requires `globals`, not `read_globals`) and rename the shadowing local. Do not weaken the main `globals`.

Also add `.release/**` to `exclude_files`, so the check job stays clean if the packager runs first. In the proposed workflow luacheck runs before the packager, but a local run after a dry run would otherwise lint the packaged copy.

## Blizzard UI Add-On Development Policy (current text)

Source: [CITED: us.forums.blizzard.com/en/wow/t/ui-add-on-development-policy/24534]. The page shows no edit date; the dated notes are from 2009 (initial 2009-03-20, enforcement 2009-05-19). Treat the text as the current policy, and have the owner re-read it before release. [ASSUMED: no revision since]

| # | Rule | lmtyas status |
|---|------|---------------|
| 1 | Add-ons must be free of charge | Free, MIT + CC BY-NC. No paid tier |
| 2 | Code must be completely visible (no obfuscation) | Plain Lua shipped as-is; GitHub public |
| 3 | Must not negatively impact realms or other players (excessive chat use, disk loading, frame rate) | One chat message per hardware event; no timers or automated sends; `check_static.py` forbids `C_Timer` and `OnUpdate` outside the allowed lines |
| 4 | No advertisements | None in game. The README and CF page may link the GitHub repo |
| 5 | No donation solicitation in game (donations belong on the add-on's website) | None in game. If the owner adds a donation link, keep it on the CF page or README, never in the addon UI |
| 6 | No offensive or objectionable material (ESRB "T" level) | Stories are lore retellings. The owner should skim the 9 stories for this |
| 7 | Abide by the WoW ToU and EULA | One-press-one-line design follows the hardware-event rule |
| 8 | Blizzard may disable add-on functionality | Note only |

Compliance review output: a short table like the one above, saved in the phase directory (for example `05-POLICY-REVIEW.md`).

Fan-content note: Blizzard also publishes a separate fan content or IP policy. It was not fetched in this research, so the trademark wording in D-04 stays as the owner decided. [ASSUMED]

## Common Pitfalls

### Pitfall 1: Packager ships files you did not mean to ship
**What goes wrong:** Every non-ignored file is packaged. A new top-level `docs/` or a CF description draft ends up in the CF download.
**How to avoid:** Keep drafts under `.planning/`. The parity check lists the exact file set, so a new file fails CI until it is allowlisted or ignored.

### Pitfall 2: `Stories/LICENSE` missing from `build.py` zips
**What goes wrong:** `build.py` copies only root `LICENSE*`, so the two zips differ, or the story license is missing from the dev zip the owner tests.
**How to avoid:** Fix `build.py` (see Parity check design, step 5).

### Pitfall 3: Missing `X-Curse-Project-ID` or `CF_API_TOKEN`
**What goes wrong:** The packager does not upload to CurseForge (no project ID), or fails on the upload. If the CF upload fails the script exits before the GitHub release.
**How to avoid:** The owner creates the CF project, sets the secret `CF_API_TOKEN` and gives the ID **before** `v1.0.0-beta1` is tagged. These are human checkpoints (D-08). Add the TOC line in a commit before the tag.

### Pitfall 4: Tag on a commit that CI has not seen
**What goes wrong:** The release job runs `needs: check` on the tag commit, so the gates always run. But the `-d` dry run only proves parity for that commit.
**How to avoid:** Tag only from a commit that has a green `check` run on `main`.

### Pitfall 5: Shallow clone
**What goes wrong:** Without `fetch-depth: 0` the packager cannot see tags, so the version becomes a hash and the build is an alpha. `build.py` uses `git describe --tags` too.
**How to avoid:** `fetch-depth: 0` in both jobs.

### Pitfall 6: `check_verbatim.py` needs the network
**What goes wrong:** It fetches `warcraft.wiki.gg` pages into `tools/.cache/`, which is gitignored and so empty in CI. With `--offline` it exits 2 (setup error). If the wiki blocks GitHub runner IPs or is down, the gate fails the release for a reason unrelated to the code. [ASSUMED: runner access to the wiki API; first CI run tells]
**How to avoid:** Run it online in CI. If the first run shows it is flaky or blocked, keep `--self-test` as the push and PR check and run the full online check only in the tag path (still gating the release job), or let the owner run it locally before tagging. Decide after the first CI result; document the fallback in the plan.

### Pitfall 7: Windows line endings and parity
**What goes wrong:** A naive byte compare of the packager TOC and `build.py` TOC fails (CRLF vs LF). **How to avoid:** Normalize CR in the parity check (see design).

### Pitfall 8: The owner tests the wrong artifact
**What goes wrong:** The owner installs the local `dist/` zip instead of the CurseForge download, and the checklist does not cover the packager output.
**How to avoid:** D-14 already says to use the CurseForge-downloaded beta zip. Put the download link and the verification of the TOC `## Version:` line (must read `v1.0.0-beta1`) in the checklist. CF moderation of a brand-new project may delay when files appear for download. [ASSUMED] Fallback: download the zip from the GitHub Release page, which the packager publishes as well (same file).

### Pitfall 9: Interface version mapping on CurseForge
**What goes wrong:** If CF does not list a matching game version for 16001, `release.sh` falls back to the nearest lower or highest listed version (lines ~2918-2921), which might show the wrong game version on the CF page.
**How to avoid:** After beta1, check the file's game version on CurseForge shows WoW: Forever. [ASSUMED: CF lists Forever versions; game ID 88568 is in `release.sh`]

## Code Examples

### Packager dry run, local (needs bash, jq, zip, git)
```bash
git tag -a v1.0.0-beta1 -m test
bash release.sh -d -z        # builds .release/lmtyas/ without zipping or uploading
```
Note: `-z` skips the zip; the folder `.release/lmtyas/` is what the parity check can read. In CI use `-d` only (zip is created), so the check can inspect the zip the owner will download.

### Parity core (Python sketch)
```python
import pathlib, zipfile, re
def names(z): return {n for n in zipfile.ZipFile(z).namelist() if not n.endswith('/')}
pk = names(packager_zip) - {"lmtyas/CHANGELOG.md"}
bd = names(build_zip)
assert pk == bd, (pk ^ bd)
norm = lambda b: re.sub(rb"^## Version:.*$", b"## Version: X", b.replace(b"\r\n", b"\n"), flags=re.M)
```

## State of the Art

| Old | Current | Impact |
|-----|---------|--------|
| `CF_API_KEY`, `GITHUB_OAUTH` | `CF_API_TOKEN`, `GH_API_TOKEN` (old names still accepted) | Use the new names |
| Classic-only `_Classic.toc` suffix | `16???` maps to `forever`; plain `lmtyas.toc` works | No TOC suffix needed |

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | lupa 2.8 has linux wheels for Python 3.11 on `ubuntu-latest` | Standard Stack | CI install fails; use another Python or pin to a version with wheels |
| A2 | `jq` and `zip` are preinstalled on `ubuntu-latest` | Packager facts | Packager skips upload (script prints "Skipping upload because jq was not found"); add `apt-get install` step |
| A3 | `warcraft.wiki.gg` is reachable from GitHub runners | Pitfall 6 | check_verbatim gate fails; use the fallback |
| A4 | The Blizzard policy has not been revised since the forum page was last edited | Policy section | Compliance table out of date; owner re-reads |
| A5 | CF moderation may delay the first file download | Pitfall 8 | Use the GitHub Release asset instead |
| A6 | CF lists a Forever game version matching 16001 | Pitfall 9 | Wrong game version label; fix on CF page or re-tag |
| A7 | Blizzard fan content policy wording needs no change | Policy section | Owner adjusts D-04 wording |

## Open Questions

1. **Should `check_verbatim.py` gate every push or only tags?** Decide after the first online run (Pitfall 6).
2. **Does the packager's generated `CHANGELOG.md` belong in the package?** It is harmless and the parity check whitelists it. To suppress it, add `manual-changelog` to `.pkgmeta` with a real `CHANGELOG.md`. Recommendation: keep it generated for v1.
3. **IN-01..IN-04 tidy-up:** skip unless a luacheck fix touches the same lines (IN-01 unused `C.gold` may produce a luacheck warning only if it is a local; the run showed none).

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Python | tools | yes (local) | 3.11 | none needed |
| lupa | luatest, export_stories | yes (`.venv`) | 2.8 | none |
| luacheck | local lint | no (not on PATH); `luacheck.exe` v1.2.0 downloadable from GitHub release | 1.2.0 | CI docker action |
| jq, zip | local packager dry run | no | none | Dry run in CI only |
| gh CLI | repo and release management | yes | authenticated; repo `tjoffe75/lmtyas` is **PRIVATE** | The owner makes it public (D-07) before or at release |

**Note:** the repo is currently private. GitHub Actions free minutes apply to private repos; going public (D-07) has no impact on the workflow. The CF project and `CF_API_TOKEN` secret are owner-only steps.

## Security Domain

Mostly not applicable (no runtime code changes). Relevant controls:

| Concern | Control |
|---------|---------|
| Secret leakage | Only `CF_API_TOKEN` as a repo secret; `GITHUB_TOKEN` is built in and scoped with `permissions: contents: write` on the release job only. Never echo secrets |
| Supply chain | Pin actions to major tags from official orgs; pin `lupa==2.8` |
| Public history | The repo goes public with `.planning/` visible (accepted in D-07). The owner should skim the history for private data (user names, local paths) before flipping visibility. `git log` in this repo contains Claude co-author lines only; no secrets seen, but a full secret scan was not run [ASSUMED] |
| Tag trigger | Only the repo owner can push tags; do not run the release job on PRs (`if: startsWith(github.ref, 'refs/tags/v')`) |

## Sources

### Primary (HIGH)
- `BigWigsMods/packager` `release.sh` (master, v2.7.0): env vars, tag-to-release-type, game type mapping, flags, CF upload payload, GitHub prerelease flag. Plus a real dry run on a local clone of this repo.
- github.com/BigWigsMods/packager README and wiki "GitHub Actions workflow": flags, `#@do-not-package@`, workflow, `fetch-depth: 0`.
- `lunarmodules/luacheck` `action.yml` (docker image v1.2.0). `gh release view` for actions versions.
- Local runs: luacheck 1.2.0 (55 warnings), `luatest.py --release` (29 specs, 0 failures), `check_static.py` (exit 0), `tests/test_build.py` (3 OK).
- us.forums.blizzard.com/en/wow/t/ui-add-on-development-policy/24534: policy text.

### Secondary (MEDIUM)
- Engadget and other 2009 coverage of the policy (search result summaries, consistent with the forum text).

## Metadata

**Confidence breakdown:**
- Standard stack and packager behavior: HIGH (source read and dry run executed)
- Parity design: HIGH (file-set diff measured: only `CHANGELOG.md` and CRLF differ)
- Luacheck inventory: HIGH (run locally)
- Policy text: MEDIUM-HIGH (forum page has no recent edit date)
- CI environment details (jq/zip, wheels, wiki reachability): MEDIUM, confirmed on the first CI run

**Research date:** 2026-11-23
**Valid until:** about 30 days (packager and actions versions move)
