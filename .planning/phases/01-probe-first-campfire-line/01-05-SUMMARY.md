---
phase: 01-probe-first-campfire-line
plan: 05
subsystem: send-path-and-prompter
tags: [lua, wow-addon, keybind, prompter, campfire]

requires:
  - phase: 01-03
    provides: approved probe report (Send Design Contract)
  - phase: 01-04
    provides: Story/Sender/Player engine and starter story
provides:
  - LMTYAS_SendNext entry point and LMTYAS_SEND_NEXT binding (binding-body, no default key)
  - ns.Copy canonical UI strings
  - Prompter rendering (badges, counter, Next row, button states, status copy, end state)
  - Release zip verified at an outdoor campfire on WoW: Forever
affects: [phase-02]

key-files:
  created: [tests/ui_spec.lua]
  modified: [Sender.lua, Entry.lua, Bindings.xml, UI.lua, tests/wowstub.lua, tests/sender_player_spec.lua, .planning/phases/01-probe-first-campfire-line/01-UI-SPEC.md]

key-decisions:
  - "Anim success = pcall did not throw; PerformEmote's false return is ignored (probe Q3)"
  - "D-06 target warning code kept but off (ANIM_TARGET_WARNING=false) because arg 'none' stays untargeted"
  - "One synchronous Player:Next() per press; no timers, retries or debounce"

requirements-completed: [PLAY-01, PLAY-02, PLAY-08, VOICE-01, FND-03]

completed: 2026-11-20
---

# Phase 1 Plan 05: Send path and prompter Summary

**The window, the Send next line button and the LMTYAS_SEND_NEXT keybind now tell the starter story one line per press (SAY, EMOTE, untargeted ANIM, NOTE), approved by the owner at an outdoor campfire.**

## Send Design Contract used

INPUT_PATH=binding-body, ANIM_TARGET_ARG=none, ANIM_TARGET_WARNING=no, FAILURE_SIGNAL=event:ADDON_ACTION_BLOCKED (Phase 1 behaves as none: advance when the call does not throw, status says "Sent"), MULTI_ACTION_PER_PRESS=yes (v1 stays one action per press, D-05), PERFORMEMOTE_NEEDS_HW=no, EMOTE_FORMAT=server-prefixes-name.

## Task Commits

1. Task 1, send path per probe report: f80b30c
2. Task 2, prompter rendering, status copy, UI-SPEC overrides: 86f9549
3. Task 3, owner campfire check: approved (no code)

Release zip installed for the campfire test: `E:\Egna_appar\lmtyas\dist\lmtyas-86f9549-dirty.zip`

## Deviations from Plan

**[Rule 1 - Bug] PerformEmote return value.** `C_ChatInfo.PerformEmote` returns false even on success, so the old `ret ~= true` check would have rejected every animation line. Anim success is now "pcall did not throw". The test stub returns false on success. Commit f80b30c.

## Owner campfire result (Task 3): APPROVED

- Steps 2-7 passed ("allt annat fungerar"): release zip loaded; Numpad 1 = Send next line, Numpad 2 = Show/hide; SAY, EMOTE, ANIM, NOTE, hidden-window keybind, no idle sends, finish state and Restart story accepted.
- Step 1 (FND-01/FND-02 basics): no out-of-date flag and no red Lua errors (none reported). Compartment: registered (verified; `AddonCompartmentFrame` shown and its registeredAddons lists "Let Me Tell You A Story"), click not exercised in game because the owner's OneForAll minimap collector appears to hide or collect the button. No minimap icon is by design (compartment only).
- Key Bindings header location: bindings work (numpad); header location not confirmed.
- Indoors (step 8): not tested.

## Follow-ups / backlog (not implemented)

- Owner wish: a native draggable minimap button (no libs) that minimap-collector addons such as OneForAll can gather.
- Confirm the Key Bindings header location in Forever's UI.
- Test indoors behavior; exercise the compartment click.
- Convention: in-game test keybinds use NUMPAD1..9 (1 = send next, 2 = toggle).
- Phase 2: PLAY-07 echo / ADDON_ACTION_BLOCKED confirmation.

## Known Stubs

None.

## Self-Check: PASSED

Commits f80b30c and 86f9549 exist; offline specs (default and --release), check_static and luacheck pass.
