---
phase: 01-probe-first-campfire-line
verified: 2026-11-20T12:00:00Z
status: human_needed
score: 5/5 must-haves verified
overrides_applied: 0
human_verification:
  - test: "Click the AddOn Compartment entry in game"
    expected: "Window toggles. Registration was verified in game; the click was not exercised because OneForAll hides the button."
    why_human: "Needs the live client and a visible compartment button"
  - test: "Confirm where the Key Bindings header appears in Forever's UI"
    expected: "Header 'Let Me Tell You A Story' with Send next line / Show-hide entries is findable"
    why_human: "Client UI behaviour; bindings themselves work (numpad)"
  - test: "Send the starter story indoors"
    expected: "Same one-line-per-press behaviour, or a clear refusal"
    why_human: "Not tested; INDOORS_DIFFERS=unknown"
---

# Phase 1: Probe & First Campfire Line Verification Report

**Phase Goal:** The teller's character can tell a short placeholder story at a real campfire outdoors, one line per press, using a send design proven by in-game tests
**Status:** human_needed (no code gaps; three non-blocking in-game follow-ups)

## Observable Truths

| # | Truth (ROADMAP SC) | Status | Evidence |
|---|---|---|---|
| 1 | Loads from plain lmtyas.toc (16001), no out-of-date warning; `/lmtyas` and compartment open/close | VERIFIED (compartment click human-pending) | `lmtyas.toc` has `## Interface: 16001`, no suffix; `/lmtyas` slash in Core.lua:54-55; compartment funcs in TOC and Entry.lua defined as globals; owner confirmed no out-of-date flag, compartment registration verified in game |
| 2 | Written probe report answers the in-game questions; send design follows it | VERIFIED | 01-PROBE-REPORT.md (owner-approved) has Q1-Q12 table and Send Design Contract. Sender.lua matches it: `ANIM_TARGET_ARG="none"`, PerformEmote return ignored (Q3), no deferral. Unrun items (Q6c, slash/editbox/compartment paths, indoors, campfire) are recorded as skipped, not guessed |
| 3 | Outdoors, one line per press via button or keybind (window shown or hidden), at most one chat message | VERIFIED | `Player.Next` calls `Sender.Send` once; Sender makes a single C_ChatInfo call; `LMTYAS_SendNext` bound in Bindings.xml and works hidden (prints status); owner campfire test approved |
| 4 | Say as /say, gesture as /e text, animation via built-in emote never targeting | VERIFIED | Sender.lua: say -> `SendChatMessage(text,"SAY")`, emote -> "EMOTE", anim -> whitelisted token + `"none"` target arg (probe #21 shows untargeted); owner approved SAY/EMOTE/ANIM at campfire |
| 5 | Nothing sent without a press: no timer, auto-play, queue | VERIFIED | grep: `C_Timer`/`OnUpdate` appear only in `Dev/Probe.lua`, which release build excludes (TOC do-not-package block, `--release` spec passes). No retry/queue in Sender/Player |

**Score:** 5/5

## Offline checks run

`luatest.py` 6 specs 0 failures; `luatest.py --release` 6 specs 0 failures; `check_static.py` clean; `tests/test_build.py` 3 tests OK. No TBD/FIXME/XXX markers in addon code.

## Requirements Coverage

| ID | Status | Evidence |
|---|---|---|
| FND-01 | SATISFIED | Plain TOC 16001; owner saw no out-of-date flag |
| FND-02 | SATISFIED (compartment click unexercised) | `/lmtyas` and toggle keybind work; compartment registered in game, handler wired to `ns.UI:Toggle` |
| FND-03 | SATISFIED | Probe report approved; Sender follows contract |
| PLAY-01 | SATISFIED | Button + keybind, hidden-window path in `LMTYAS_SendNext` |
| PLAY-02 | SATISFIED | Three kinds routed by Sender; anim untargeted |
| PLAY-08 | SATISFIED | No timers in shipped code |
| VOICE-01 | SATISFIED | SAY / EMOTE on the player's own character |

All 7 IDs are in REQUIREMENTS.md and marked Complete. No orphaned Phase 1 requirements (PLAY-03..07 and VOICE-02 map to later phases).

## Code review warnings (01-REVIEW.md, 0 critical, 5 warnings)

None unmeets a must-have for Phase 1. The bundled starter story passes validation and has no line over 230 characters, so WR-01 (over-255-byte lines) and WR-02 (empty story) cannot be hit by shipped content; both are hardening and overlap with PLAY-06 (Phase 2). WR-05 (blocked sends still advance) is a documented, owner-approved Phase 1 limitation mapped to PLAY-07 (Phase 2). WR-03 (unguarded `InChatMessagingLockdown`) worked in game on this client; recommend a guard as cheap hardening. WR-04 (listener isolation) is robustness only. Recommended: carry all five into Phase 2 backlog.

## Anti-Patterns

| File | Pattern | Severity |
|---|---|---|
| Sender.lua:10 / UI.lua | Dead target-warning code (IN-02) | Info |
| Entry.lua | `no_story` shows misleading copy (IN-03) | Info |

## Human verification (non-blocking)

Compartment click, Key Bindings header location and indoor behaviour were not exercised by the owner. They do not block the stated goal (outdoor campfire, one line per press, which the owner approved): the slash command and keybind give working open/close paths, and registration of the compartment entry was verified. Treat as acceptable follow-ups; the owner's wish for a native minimap button is a backlog item.

## Gaps Summary

No gaps. Phase goal is achieved in code and by owner in-game acceptance; status is human_needed only because three in-game checks remain unexercised.

_Verifier: Claude (gsd-verifier)_
