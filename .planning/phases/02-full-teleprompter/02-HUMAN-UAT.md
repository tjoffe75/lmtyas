---
status: complete
phase: 02-full-teleprompter
source: [02-09-PLAN.md, 02-01..02-08 SUMMARY in-game notes]
started: 2026-11-20
updated: 2026-11-20
---

# Phase 2 Human UAT: campfire session

Test keybinds use NUMPAD1..NUMPAD9 (owner preference). Use the dev build (it includes the test stories `d:long` and `d:nobg` and `/lmtyas load <id>`).

RESEARCH assumptions proven here: A1 (synchronous ADDON_ACTION_BLOCKED), A3 (SetMaxBytes byte counting), A4 (Esc in a focused EditBox), A7 (read-only sheet selection/copy), A8 (minimap collector), A9 (no italic face in stock fonts), A12 (StaticPopup on 1.60.1).

| # | Step | Proves | Result |
|---|------|--------|--------|
| 1 | Deploy the dev build via the junction and fully restart the client (new TOC files and SavedVariablesPerCharacter). Enable BugSack or `/console scriptErrors 1`. | 02-05, 02-08 | pass |
| 2 | Key Bindings: section "Let Me Tell You A Story" lists Show / hide window, Send next line, Previous line, Skip line, Restart story (no default keys). Bind NUMPAD1 Send next, NUMPAD2 Previous, NUMPAD3 Skip, NUMPAD4 Restart, NUMPAD5 Show / hide. | 02-02 (Phase 1 G-01 header) | pass |
| 3 | Minimap: book button on the minimap edge, opens/closes the prompter, drags around the edge; collected by OneForAll when enabled; `/lmtyas minimap` hides, again shows; AddOn Compartment entry still works. | A8, 02-05 | pass |
| 4 | List (outdoors, starter story): opening note grey above the gold current line (list follows the gold line, ScrollToElementDataIndex); passed lines dim, upcoming normal; badges SAY/EMOTE/ANIM/NOTE; emote rows show your name. Tell the whole story with NUMPAD1: one line per press, notes never cost a press; after line 7 the "Pause here" note stays undimmed just above the gold line (D-07a). No row turns red or orange during a normal telling (no false echo rollbacks at ECHO_TIMEOUT 1.5 s, hand-typed /say while a line is pending behaves sanely). | 02-01, 02-07 | pass |
| 4a | **D-07 deviation: grey notes without italics (A9).** Note rows are grey with the NOTE badge but NOT italic, because the stock fonts have no italic face. Accept or Reject (a rejection is a gap). | A9, 02-01 | Accept |
| 5 | `/lmtyas load d:long`: the ~315-byte line shows as two rows with a red "part 1/2, N bytes" flag, the 210-byte line shows an orange byte count; sending each part takes one press and chat shows no broken characters (4-byte character near byte 255). | 02-01, Split | pass |
| 6 | Navigation: NUMPAD2/NUMPAD3 and the < > buttons move only between sendable lines; clicking a row makes it current and sends nothing; clicking a note selects the next line. NUMPAD4 mid-story shows "Restart from line 1?"; at line 1 or at the end it restarts at once. | A12, 02-02 | pass |
| 7 | Edit: click Edit on the current say line, change the text, watch the counter (orange from 200, red above 255); paste å/ä/ö text near 255 bytes and note whether typing stops at 255 bytes (A3). Enter keeps the edit and marks the row "(edited)" without sending (also check the multi-line EditBox newline-strip fallback); NUMPAD1 sends the edited text; Esc in the edit box cancels the edit and does not close the prompter (A4). | A3, A4, 02-04 | pass |
| 8 | Background: the sheet docks to the right (left near the right screen edge); scrolling works; select a name and Ctrl+C, paste into chat input (A7); typing in it changes nothing. The Background button and the sheet's close X close the sheet alone. `/lmtyas load d:nobg` shows "This story has no background sheet." | A7, 02-03 | pass |
| 8a | **D-13: Esc closes prompter and sheet together.** Esc does not close the sheet alone (a deviation from the must-have; the sheet is a child of the prompter, a sheet-only Esc would need a combat-restricted keyboard handler). Accept or Reject (a rejection is a gap). | 02-03 | Accept |
| 8b | Starter background text review (below): approve it or give corrections. | D-14 | pass |
| 9 | Blocked send: outdoors run `/run C_Timer.After(1, LMTYAS_SendNext)`: current row red, status "Not sent: chat is blocked here...", position unchanged (A1); next NUMPAD1 sends normally. | A1, 02-06 | pass |
| 10 | Window: drag the corner grip to the smallest size (about 360x240) and larger; list reflows; move the window. `/reload`: same place, size, open state and line ("Resumed at line N."). Close the window, `/reload`: stays closed. Log out and back in: same line. | 02-05, 02-08 | pass |
| 11 | No Lua errors appeared during the session. | all | pass |

## Starter background text (current draft, "Embers and Roads")

**Names**
The narrator is unnamed and speaks as "I".
The lantern has no name.
There are no character names to remember.

**Places**
The unremembered road, found on no map.
The lone lantern at its end.
No real Azeroth places appear.

**Facts**
An original campfire warm-up, not a lore retelling.
It takes about two minutes to tell.
Expect one question: who lit the lantern?

**If asked...**
Who lit the lantern? "No one I ever met."
Where is the road? "Wherever you stop looking for it."
Is it a true story? "It is true by the fire."

**Sources**
Original text written for lmtyas by tjoffe75. No outside sources.

Owner decision: approved as drafted, no corrections to Stories/Starter.lua.

## Summary

total: 11 steps plus owner decisions 4a, 8a, 8b
passed: 11 (all steps), decisions 4a Accept, 8a Accept, 8b approved
issues: 1 (step 7, found and resolved during the session)
pending: 0

Session: dev zip lmtyas-818d6b0-dirty-dev.zip, full client restart, WoW: Forever. Owner response: "approved".

RESEARCH assumptions confirmed in-game: A1, A3, A4, A7, A8, A9, A12 (all confirmed by the owner's all-pass result).

## Gaps

No open gaps. No step failed at the end of the session and no decision was rejected.

### Issues found during UAT (resolved)

- Step 7 (inline Edit): clicking Edit did nothing. Root cause: ScrollBox `FullUpdate()` recalculates extents but does not re-run the element initializer on already-shown frames, so `BeginEdit` never placed or showed the EditBox and `SetFocus` hit a hidden box. Fixed in commit 818d6b0 (`UI:BeginEdit`/`EndEdit` call `self.list:ReinitializeFrames()` after `FullUpdate`; `tests/edit_spec.lua` asserts both). Owner retested: step 7 passes.
