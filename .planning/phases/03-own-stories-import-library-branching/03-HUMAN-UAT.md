---
status: complete
phase: 03-own-stories-import-library-branching
source: [03-06-PLAN.md, 03-01..03-05 SUMMARY in-game notes]
started: 2026-11-20
updated: 2026-11-21T16:30:03
---

Test keybinds use NUMPAD1..NUMPAD9 (owner preference). Dev zip (includes `d:branch` and `/lmtyas load <id>`):
`E:\Egna_appar\lmtyas\dist\lmtyas-5ff2464-dirty-dev.zip`

Assumptions proven here: A3 (C_Timer debounce on Forever), A4 (multi-line paste line endings), A9 (3-button Replace / Save as new popup).

## Current Test

[testing complete]

## Tests

### 1. Install dev zip
expected: Delete the `lmtyas` folder in `World of Warcraft\_forever_\Interface\AddOns`, unzip `E:\Egna_appar\lmtyas\dist\lmtyas-5ff2464-dirty-dev.zip` there, fully restart the client (new files in the TOC). Enable BugSack or `/console scriptErrors 1`. The addon loads with no Lua errors.
proves: 03-01..03-05
result: pass

### 2. Choose option keybinds
expected: In Key Bindings, "Choose option 1".."Choose option 9" appear under "Let Me Tell You A Story" with no default keys. Bind them to NUMPAD1..NUMPAD9 (D-11). NUMPAD1-5 hold Send/Prev/Skip/Restart/Show from Phase 2: either (a) move those to other keys (suggestion: NUMPAD0 Send, NUMPADDECIMAL Prev, NUMPADPLUS Skip, NUMPADMINUS Restart, NUMPADDIVIDE Show/hide) or (b) bind Choose option to SHIFT-NUMPAD1..9. Record the key choice.
proves: BRANCH-02
result: pass
note: key choice (a/b) not stated by owner

### 3. Branching with window shown (outdoors)
expected: `/lmtyas load d:branch`. Send lines until the choice: prompt row reads CHOICE, three numbered option rows appear below, Send shows "Pick an option", counter ends with "+". Send says "Pick an option first". Press Choose option 2: nothing sent, the fox branch appears, unchosen branches never show. At the second choice, picking by clicking an option row works.
proves: BRANCH-01, BRANCH-02
result: pass
note: side issue logged in Gaps (header buttons overlap)

### 4. Back across a choice
expected: On the first line after a pick press Prev: the choice reopens with its options, abandoned lines disappear; picking another option works. Clicking an answered CHOICE row reopens it too. Restart clears all picks. `/reload` mid-branch: same branch, same line.
proves: BRANCH-03
result: pass

### 5. Branching with window hidden
expected: Hide the prompter, tell d:branch with keybinds only: at the choice chat lists the prompt and "1) ... 2) ..."; Choose option N prints "Picked N: ..."; a Choose key with no active choice does nothing.
proves: BRANCH-02
result: pass

### 6. Import window and live preview
expected: `/lmtyas import`. Paste the sample story below (copied from Notepad, Windows line endings, A4). Scrolling works in the paste box; about 0.3 s after you stop typing the preview updates (A3): badges SAY/EMOTE/NOTE/ANIM/SECTION/CHOICE/OPTION/GOTO/HEADING, summary "0 errors, N warnings". Adding a line `/dance` gives red "/dance is not a storyteller animation" and Save is disabled; removing it re-enables Save. A 300-byte line gives a byte warning. The window can be dragged and resized.
proves: IMP-01, IMP-02, IMP-03, A3, A4
result: pass
note: Save stayed disabled until a title was entered (by design, importNeedTitle)

### 7. Save and tell imported story
expected: Enter a title and Save: window closes and the prompter shows the new story. Telling it outdoors works including the choice; Background shows the `## Names` section.
proves: IMP-03, IMP-04
result: pass
note: new story loaded in prompter directly after Save (owner confirmed)

### 8. Title clash
expected: Import another text with the same title: a dialog with Replace, Save as new and Cancel appears (A9). Save as new creates "Title (2)"; doing it again with Replace overwrites.
proves: IMP-04, A9
result: pass

### 9. Story Library and switching
expected: Click Library on the prompter header (fits, title still reads) and try `/lmtyas library`. Your stories (newest first) and Bundled are listed with line counts, "branch" tags and "line N" for started stories. Telling another story mid-story shows "Switch story? You're on line N of ..."; accept; telling the first story again resumes at its line and branch.
proves: LIB-01
result: pass
note: header button overlap tracked as gap from test 3

### 10. Edit text and delete
expected: Select your story, Edit text: import window opens with its title and text; change a line you have not reached and Save: you stay on your line. Delete "Title (2)" (confirm dialog). Deleting the story you are telling makes the prompter fall back to "Embers and Roads".
proves: LIB-01, IMP-04
result: pass

### 11. Persistence and Escape
expected: Fully exit and restart the client: own stories are in the library, positions kept. Escape closes the Library window; Escape does not discard the import draft.
proves: IMP-04
result: pass

### 12. No Lua errors
expected: No Lua errors appeared during the whole session.
proves: all
result: pass

## Summary

total: 12
passed: 12
issues: 1  # side gap from test 3 (cosmetic)
pending: 0
skipped: 0

## Sample story for step 6

```
say: Come close, friends.
# Wait for the crowd to settle
*pokes the fire*
/e glances around the circle
/bow
? Which tale do they want?
-> The drowned bell @bell
-> The red fox @fox

@bell
They say a bell still rings under the lake...
-> @ending

@fox
A fox once outwitted a whole village...
-> @ending

@ending
/bow
Sleep well, and mind the embers.

@background
## Names
Old Marta, the bell-keeper of Lakeshire.
Reynard, the fox who laughed last.
```

## Gaps

```yaml
- truth: "Prompter header buttons (Background, Library) fit side by side without overlapping and the title still reads"
  status: fixed_pending_confirm
  fix: "quick 261121-mye, commit 574bb42, dev zip lmtyas-574bb42-dirty-dev.zip"
  reason: "User reported (during test 3): har upptäckt dock att knappen back och libiry överlappar varandra (the Background and Library buttons overlap)"
  severity: cosmetic
  test: 3
  related_test: 9
  root_cause: "Both header buttons anchor RIGHT to UI.counterText LEFT -8: Library at UI.lua:57 and Background at UI_Sheet.lua:95, so they stack on the same spot. UI_Sheet then re-anchors the title to the Background button, which hides the clash with Library."
  artifacts: [UI.lua:54-63, UI_Sheet.lua:90-98]
  missing: ["Background button anchored left of the Library button (RIGHT to UI.libraryButton LEFT -8) so the row reads title | Background | Library | counter; check it fits at UI.MIN_W = 360"]
```
