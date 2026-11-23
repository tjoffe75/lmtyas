# Phase 5: Release - Context

**Gathered:** 2026-11-23
**Status:** Ready for planning

<domain>
## Phase Boundary

lmtyas becomes publicly installable from CurseForge for WoW: Forever and works the first time. The phase covers:
- automated packaging and publishing on a tag push (BigWigsMods packager via GitHub Actions), with CI quality gates
- a code license and a separate story-content license shipped in the package, plus a Blizzard UI Add-On Development Policy compliance check
- a README and a CurseForge description
- a release checklist that passes on a live Forever client against the CI-built zip

Requirements: REL-01, REL-02, REL-03. This phase adds **no new in-game features or UI**.

</domain>

<decisions>
## Implementation Decisions

### Licenses (REL-02)
- **D-01:** The code license is **MIT**, in the root `LICENSE` file (copyright tjoffe75, 2026).
- **D-02:** The bundled story text (the 8 lore retellings and the starter story) is licensed **CC BY-NC 4.0**, in `Stories/LICENSE`.
- **D-03:** Both license files ship in the release zip. The README explains the split: code is MIT, story text is CC BY-NC 4.0.
- **D-04:** The README and the story license note carry a short **fan-work / trademark notice**: "Warcraft and its lore are trademarks of Blizzard Entertainment; these are original fan retellings, sources cited in each story's background sheet." The planned verbatim check (`tools/check_verbatim.py`) backs the claim of "no copied text".

### CurseForge listing & version (REL-01)
- **D-05:** The first public version is **v1.0.0** with release type **Release**.
- **D-06:** The packager publishes to **CurseForge and GitHub Releases**. Wago is not included. GitHub uses the built-in `GITHUB_TOKEN`.
- **D-07:** The **GitHub repo becomes public** at release. `.planning/` stays in history and becomes visible, which is accepted. Add `## X-Website: https://github.com/tjoffe75/lmtyas` to the TOC, along with `## X-License` and `## X-Curse-Project-ID` once the project exists.
- **D-08:** **Claude drafts** the CurseForge description: features, `/lmtyas`, the compartment entry, keybinds, import markup basics, branching, the library, settings, the license split and the fan-work notice. Claude also drafts a **screenshot shot list**. The **owner** creates the CurseForge project, pastes the text, takes the screenshots, adds the `CF_API_TOKEN` repo secret and supplies the project ID. These steps are human checkpoints in the plan.
- **D-09:** The README is rewritten for public readers. It is currently a one-line stub. The CF description and the README can share most of their text.

### CI pipeline & gates (REL-01)
- **D-10:** GitHub Actions has two jobs. A **check** job runs on every push and PR. A **release** job runs only on `v*` tag pushes, `needs: check`, and runs `BigWigsMods/packager@v2`.
- **D-11:** The check job gates on four things, and any failure blocks the publish:
  - luacheck, including the `read_globals` that are missing for the 4.1 UI APIs (39 undefined-global warnings in `UI_Style.lua` and `UI_Settings.lua`; see 04.1-REVIEW-FIX.md)
  - the Lua spec suite via `tools/luatest.py`, in both normal and `--release` modes
  - `tools/check_static.py`
  - `tools/check_verbatim.py`

  This means luacheck must be clean before release.
- **D-12:** The **packager zip is the source of truth** for releases. `tools/build.py` stays for local dev zips. Add a **parity check**: the CI-built zip contents must match the release allowlist, so that `Dev/`, `tests/`, `tools/`, `.planning/` and the probe-only TOC, Bindings and XML blocks never ship. `.pkgmeta` and the `#@do-not-package@` blocks must produce the same file set as `build.py` release mode.
- **D-13:** Rollout order:
  1. Tag **`v1.0.0-beta1`**, which publishes as beta to CurseForge and GitHub.
  2. Run the live checklist on that CI-built zip.
  3. Tag **`v1.0.0`** only after the checklist passes.

  If the checklist finds a bug, fix it and tag `beta2`, and so on.

### Release checklist & first run (REL-03)
- **D-14:** **Fresh install:**
  1. Back up `WTF\Account\...\SavedVariables\lmtyas.lua` and the per-character `lmtyas.lua`.
  2. Delete them and delete the addon folder. This is the owner's normal flow.
  3. Install the **beta1 zip downloaded from CurseForge**.
  4. Check the first login: no Lua errors, no "out of date" warning, the window opens through `/lmtyas` and the compartment entry, and the starter and bundled stories are available with default settings.
  5. Restore the backup afterwards.
- **D-15:** **Cold client restart:** make progress, create an imported story and change settings, then fully quit and restart the client. All of that data must still be there.
- **D-16:** The **full outdoor send matrix** covers:
  - line types: say, emote text and animation lines
  - inputs: button click, and keybind with the window both shown and hidden
  - content: one bundled story told through, one branching pick (Choose binds), and one line edited before sending

  It also checks that one press sends at most one message. Test keybinds use **numpad 1-9** (owner preference).
- **D-17:** **Non-ASCII 255-byte test:** import a story with Swedish åäö lines near or over 255 bytes (2-byte characters) and at least one line with 3-byte characters (— or “ ” quotes). Confirm that the byte counter is correct, splitting and refusal happen at a UTF-8 boundary, and the sent text is not mangled.
- **D-18:** **"Works the first time" needs no new UI.** No first-run chat hint and no tutorial. Onboarding lives in the README and the CurseForge description. The fresh-install test only verifies an error-free, usable default state.
- **D-19:** The checklist is written as a checklist document in the phase directory and run by the owner as a human UAT checkpoint. Claude prepares the test story (non-ASCII) as an importable text block.

### Claude's Discretion
- Exact workflow YAML layout, how luacheck and Lua are installed in CI (e.g. `lunarmodules/luacheck@v1` or `leafo/gh-actions-lua`), and the Python version for the tools.
- How the parity check is implemented. One option is a CI step that lists the packager's output directory and compares it with `build.py`'s allowlist.
- The wording of the policy-compliance check, which is a short documented review against Blizzard's UI Add-On Development Policy: free, readable or unobfuscated code, no ads or donation prompts in game, no paid features.
- Whether to tidy the 4.1 info items IN-01..IN-04. Do this only if it is trivial and low-risk; it is not required.

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Requirements & scope
- `.planning/ROADMAP.md` §"Phase 5: Release": goal and the three success criteria
- `.planning/REQUIREMENTS.md`: REL-01, REL-02 and REL-03
- `.planning/PROJECT.md`: constraints (policy, content licensing, no libraries) and Out of Scope

### Stack / packaging guidance
- `CLAUDE.md` §"Technology Stack": TOC fields (X-Curse-Project-ID, X-License, X-Website), BigWigsMods packager v2.7.0+ (`@v2`), the `.pkgmeta` ignore list, the luacheck setup and the Forever `16???` game type mapping
- `.planning/research/STACK.md` and `.planning/research/PITFALLS.md`: the research behind the stack section and release pitfalls

### Existing build & checks
- `.pkgmeta`: current packager ignore list
- `tools/build.py`: release and dev zip builder (allowlist and `#@do-not-package@` stripping, D-19/D-20 from Phase 1)
- `tools/luatest.py`, `tools/check_static.py`, `tools/check_verbatim.py`, `tools/verbatim_sources.json`: the gates to run in CI
- `tests/test_build.py`, `tests/probe_release_spec.lua`: existing release-build assertions to extend for parity
- `.luacheckrc`: needs `read_globals` for the 4.1 UI APIs
- `.planning/phases/04.1-gui-design/04.1-REVIEW-FIX.md`: list of open IN-01..IN-04 items and the luacheck warnings

### Prior decisions that constrain release content
- `.planning/phases/04-bundled-lore-library/04-CONTEXT.md` D-09/D-20: no verbatim Blizzard or wiki text, and sources live in the background sheets
- `.planning/phases/01-probe-first-campfire-line/01-PROBE-REPORT.md`: send design contract the outdoor matrix verifies

### External
- https://github.com/BigWigsMods/packager: README for env vars (`CF_API_TOKEN`, `GITHUB_OAUTH`/`GITHUB_TOKEN`), tag → release type rules
- Blizzard UI Add-On Development Policy (check the current text at research time)
- https://creativecommons.org/licenses/by-nc/4.0/: story license text

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `tools/build.py`: already strips `#@do-not-package@` TOC and XML blocks and substitutes `@project-version@` from `git describe`. It is the reference for what a release zip should contain.
- `tools/luatest.py --release`: runs the specs against the release build, so the CI check job can call it directly.
- `.pkgmeta`: already has `package-as: lmtyas` and ignores `.planning`, `Dev`, `tests`, `tools`, `dist`, `.venv` and `CLAUDE.md`.

### Established Patterns
- Dev-only code lives in `Dev/` (`Probe.lua`, `TestStories.lua`) and in TOC and `Bindings.xml` `#@do-not-package@` blocks. Check that the probe binds (`BINDING_NAME_LMTYAS_PROBE_A/B/C`) are inside those blocks so they never reach the released Key Bindings UI.
- The tools are stdlib-only Python, run from `.venv` locally. CI needs only a plain Python setup.
- The owner installs from a fresh zip: they delete the old addon and unzip. Always give the exact zip path or URL (memory: install-from-zip).

### Integration Points
- New: `.github/workflows/*.yml`, `LICENSE`, `Stories/LICENSE`, the rewritten `README.md`, TOC `X-*` fields, `.luacheckrc` read_globals, a CurseForge description draft and shot list (planning artifacts), and a release checklist doc.
- `.pkgmeta` probably needs no change, other than confirming that the LICENSE files and README are packaged (README is not ignored).

</code_context>

<specifics>
## Specific Ideas

- Use a beta-first rollout (`v1.0.0-beta1` → checklist → `v1.0.0`) so the live checklist runs on the exact CurseForge-built artifact.
- The non-ASCII test uses Swedish åäö plus 3-byte punctuation (— “ ”).
- Test keybinds use numpad 1-9.

</specifics>

<deferred>
## Deferred Ideas

- A first-run chat hint or onboarding inside the addon: rejected for v1 (D-18). Revisit if users report confusion.
- Wago publishing: revisit later if there is demand.
- Stripping `.planning/` from public history: not wanted; the repo goes public as is.

### Reviewed Todos (not folded)
- `phase01-review-hardening.md` (Harden the send path per phase-01 code review, WR-01..05): **close as done**. Phase 2 covered it through PLAY-06 and PLAY-07. The release send matrix re-tests the send path anyway. The planner may move the todo to done.

</deferred>

---

*Phase: 05-release*
*Context gathered: 2026-11-23*
