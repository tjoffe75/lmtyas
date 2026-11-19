---
phase: 01-probe-first-campfire-line
plan: 02
subsystem: testing
tags: [lua, wow-addon, probe, hardware-event, dev-tooling]

requires:
  - phase: 01-01
    provides: ns.Events, ns.RegisterEvent, ns.SlashHandlers, ADDON_LOADED_PRE, ns.CompartmentHook, zip builder
provides:
  - Dev-only in-game probe harness (Dev/Probe.lua) covering Q1-Q9 and the Q7 input paths
  - Copyable /lmtyas probe dump for returning evidence
  - Dev zip with the probe, release zip without it
affects: [01-03, 01-05]

tech-stack:
  added: []
  patterns: ["spec first-line marker '-- mode: dev|release'", "dev code inside do-not-package blocks in TOC and Bindings.xml"]

key-files:
  created: [Dev/Probe.lua, tests/probe_spec.lua, tests/probe_release_spec.lua]
  modified: [lmtyas.toc, Bindings.xml, tools/luatest.py, tests/wowstub.lua]

key-decisions:
  - "Cold-start first read hooks ADDON_LOADED_PRE (before DB:Init); the counter is bumped on DB_READY, after the raw read"
  - "Probe.Clear and Probe.DumpText are plain functions (no self) to satisfy luacheck; colon calls still work"

requirements-completed: [FND-03]

duration: 30min
completed: 2026-11-19
---

# Phase 1 Plan 02: Probe harness Summary

**Dev-only probe (Dev/Probe.lua) that runs each hardware-event test case only on a user action, logs structured evidence to LMTYAS_DB.probe, and returns it via a copyable dump.**

## Dev zip for Plan 03
`E:\Egna_appar\lmtyas\dist\lmtyas-157d06f-dirty-dev.zip` ("dirty" is only the pre-existing uncommitted `.planning/config.json`). Rebuild with `.venv/Scripts/python tools/build.py --dev` if the commit changes. The release zip (`tools/build.py`) has no `Dev/`, no probe TOC line and no probe bindings; its Bindings.xml parses.

## Cases and input paths
Case ids: Q1 (say), Q2 (emote), Q3a (animation, target "none"), Q3b (animation, no target arg), Q4-say, Q4-emote, Q4-anim (sent from a 0 s timer), Q4-late (say at 0.5 s), Q5 (animation at 0.5 s), Q6a (say+say), Q6b (say+emote), Q6c (say+anim), Q6d (anim+say), Q6e (emote+emote), Q7-say, Q7-emote, Q7-anim, Q9-mark (writes a cold-start marker, sends nothing).

| Input path | How | Cases |
|---|---|---|
| button | panel buttons (path "button") | every case except Q7-* |
| binding | `LMTYAS_PROBE_A/B/C` in Bindings.xml, works with windows hidden | Q7-say / Q7-emote / Q7-anim |
| slash | `/lmtyas probe run <case>` (case-insensitive) | any |
| editbox | type say/emote/anim in the "Q7 box" and press Enter | Q7-say / Q7-emote / Q7-anim |
| compartment | `/lmtyas probe armcompartment say\|emote\|anim`, then one compartment click (one-shot) | Q7-* |

Other subcommands: `/lmtyas probe` (panel), `dump`, `clear`, `tag <label>`. Q11/Q12/campfire distinction is via `tag`.

## Task Commits
1. Task 1 RED: b45154c (failing spec, luatest mode marker, stub additions)
2. Task 1 GREEN: 52b1e06 (probe engine)
3. Task 2: 157d06f (panel, input paths, dump window, bindings)

## Verification
luatest default and `--release` 0 failures (3 specs; release mode runs `probe_release_spec` and skips `probe_spec`), check_static OK, luacheck 0 warnings, dev/release zip assertions OK. No `PLAYER_LOGIN` or `OnUpdate` in Dev/Probe.lua. All `SendChatMessage`/`PerformEmote` calls are in `execAction`, reached only from `Probe:Run` (immediately or from the deliberate Q4/Q5 timers).

## Deviations from Plan
**1. [Rule 3 - Blocking] Stub and runner extensions.** `tests/wowstub.lua` gained `timerDelays`, `time`/`date` and a controllable `GetTime`; `tools/luatest.py` gained the `-- mode: dev|release` first-line marker (the plan allowed a marker). `tests/probe_release_spec.lua` added for the `--release` assertions. Commit b45154c.

**2. [Rule 1 - Bug] luacheck warnings.** Unused `self` and an undefined font global; fixed with plain functions and `_G["GameFontHighlightSmall"]`. Commits 52b1e06, 157d06f.

Out of scope: `.planning/config.json` left uncommitted as instructed.

## Known Stubs
None. Real-client behavior (panel layout, `SetFontObject` with the global font, arg positions of chat events [ASSUMED A2]) is verified in Plan 03.

## Self-Check: PASSED
