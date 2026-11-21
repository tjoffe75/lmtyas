---
phase: 04-bundled-lore-library
plan: 02
subsystem: content-review-pipeline
tags: [lua, python, lupa, verbatim-check, cc-by-sa]

requires:
  - phase: 04-bundled-lore-library
    provides: Voice, variants, ValidateMeta, PathRange (plan 04-01)
provides:
  - tests/bundled_spec.lua offline lore rules (checkLore) with fixture self-tests and EXPECTED_LORE gate
  - tools/export_stories.py (JSON and Markdown drafts for owner review)
  - tools/check_verbatim.py (6-gram FAIL / 4-gram WARN against cited wiki pages)
affects: [04-06, 04-07, 04-08 content plans]

key-files:
  created: [tests/bundled_spec.lua, tools/export_stories.py, tools/check_verbatim.py, tools/verbatim_sources.json]
  modified: [.gitignore]

key-decisions:
  - "Specs end with return T.failures() so luatest counts assertion failures"
  - "Wiki cache lives in tools/.cache/ and is git-ignored (CC BY-SA text never committed)"

requirements-completed: [CONT-01, CONT-02, CONT-03]

duration: 20min
completed: 2026-11-21
---

# Phase 4 Plan 02: Review Pipeline Summary

**Every bundled lore story is now gated offline (length, shape, metadata, background, round-trip safety), exportable as readable Markdown, and checkable against its cited wiki pages for verbatim 6-word runs.**

## Accomplishments
- tests/bundled_spec.lua: `checkLore` enforces 15-40 sendable lines per telling, start "main", title <= 52 bytes, lowercase node names, author tjoffe75, tone/zones/faction/summary, at least one variant, 255-byte limits on base and variants, background headings in order with a wiki Sources URL, clean background lines, no "@" in choice text, and identical row shape across 12 voice contexts. 1 good fixture plus 25 bad-rule fixtures prove each rule fires; the loop over shipped `b:` lore stories is empty today; `EXPECTED_LORE = 0`.
- tools/export_stories.py: loads the addon under lupa, exports `b:` stories (`--all` adds the starter) as JSON or per-story Markdown with variants, choices, background and path length.
- tools/check_verbatim.py: fetches cited pages (generic User-Agent, 20 s timeout, cache, `--offline`), FAILs on shared 6-grams (allowlist aware), WARNs on 4-grams with non-proper-noun words, `--self-test` offline.
- tools/verbatim_sources.json with `extras` and `allow`; `.gitignore` gains `tools/.cache/`.

## Task Commits
1. Task 1: offline bundled lore rules - 9314ecb
2. Task 2: export and verbatim tools - a0c2f02

## Verification
- luatest default and --release: 24 specs, 0 failures; luacheck and check_static clean.
- `check_verbatim.py --self-test` exit 0; `export_stories.py --json` prints `[]`; `--all --md` writes `b_starter.md` containing "Embers and Roads".
- The network fetch path is not exercised (no lore stories exist yet); it runs first in plan 04-06.

## Deviations from Plan
None - plan executed as written. The "row count differs" fixture uses an oversized variant, which Validate also rejects; the rule still fires, and the row-shape comparison stays as a second guard.

## Known Stubs
None.

## Self-Check: PASSED
