---
status: pending
phase: 03-own-stories-import-library-branching
source: [03-06-PLAN.md, 03-01..03-05 SUMMARY in-game notes]
started: 2026-11-20
updated: 2026-11-20
---

# Phase 3 Human UAT: campfire session with own stories, library and branching

Test keybinds use NUMPAD1..NUMPAD9 (owner preference). Dev zip (includes `d:branch` and `/lmtyas load <id>`):

`E:\Egna_appar\lmtyas\dist\lmtyas-5ff2464-dirty-dev.zip`

Assumptions proven here: A3 (C_Timer debounce on Forever), A4 (multi-line paste line endings), A9 (3-button Replace / Save as new popup).

| # | Step | Proves | Result |
|---|------|--------|--------|
| 1 | Install: delete the `lmtyas` folder in `World of Warcraft\_forever_\Interface\AddOns`, unzip `E:\Egna_appar\lmtyas\dist\lmtyas-5ff2464-dirty-dev.zip` there, fully restart the client (new files in the TOC). Enable BugSack or `/console scriptErrors 1`. | 03-01..03-05 | pending |
| 2 | Key Bindings: "Choose option 1".."Choose option 9" appear under "Let Me Tell You A Story" with no default keys. Bind them to NUMPAD1..NUMPAD9 (D-11). NUMPAD1-5 hold Send/Prev/Skip/Restart/Show from Phase 2: record either (a) move those to other keys (suggestion: NUMPAD0 Send, NUMPADDECIMAL Prev, NUMPADPLUS Skip, NUMPADMINUS Restart, NUMPADDIVIDE Show/hide) or (b) bind Choose option to SHIFT-NUMPAD1..9. Key choice: ____ | BRANCH-02 | pending |
| 3 | Branching, window shown (outdoors): `/lmtyas load d:branch`. Send lines until the choice: prompt row reads CHOICE, three numbered option rows appear below, Send shows "Pick an option", counter ends with "+". Send says "Pick an option first". Press Choose option 2: nothing sent, the fox branch appears, unchosen branches never show. Pick at the second choice by clicking an option row. | BRANCH-01, BRANCH-02 | pending |
| 4 | Back across a choice: on the first line after a pick press Prev: the choice reopens with its options, abandoned lines disappear; pick another option. Click an answered CHOICE row: it reopens too. Restart clears all picks. `/reload` mid-branch: same branch, same line. | BRANCH-03 | pending |
| 5 | Window hidden: hide the prompter, tell d:branch with keybinds only: at the choice chat lists the prompt and "1) ... 2) ..."; Choose option N prints "Picked N: ..."; a Choose key with no active choice does nothing. | BRANCH-02 | pending |
| 6 | Import: `/lmtyas import`. Paste the sample story below (copied from Notepad, Windows line endings, A4). Scrolling works in the paste box; about 0.3 s after you stop typing the preview updates (A3): badges SAY/EMOTE/NOTE/ANIM/SECTION/CHOICE/OPTION/GOTO/HEADING, summary "0 errors, N warnings". Add a line `/dance`: red "/dance is not a storyteller animation", Save disabled; remove it. Add a 300-byte line: byte warning. Drag and resize the window. | IMP-01, IMP-02, IMP-03, A3, A4 | pending |
| 7 | Save: enter a title and Save: window closes and the prompter shows the new story. Tell it outdoors including the choice; open Background and see the `## Names` section. | IMP-03, IMP-04 | pending |
| 8 | Title clash: import another text with the same title: dialog with Replace, Save as new and Cancel appears (A9). Save as new creates "Title (2)"; doing it again with Replace overwrites. | IMP-04, A9 | pending |
| 9 | Library: click Library on the prompter header (fits, title still reads) and try `/lmtyas library`. Your stories (newest first) and Bundled listed with line counts, "branch" tags and "line N" for started stories. Tell another story mid-story: "Switch story? You're on line N of ..." appears; accept; Tell the first story again: it resumes at its line and branch. | LIB-01 | pending |
| 10 | Edit text: select your story, Edit text: import window opens with its title and text; change a line you have not reached and Save: you stay on your line. Delete "Title (2)" (confirm dialog). Delete the story you are telling: prompter falls back to "Embers and Roads". | LIB-01, IMP-04 | pending |
| 11 | Persistence: fully exit and restart the client: own stories in the library, positions kept (IMP-04). Escape closes the Library window; Escape does not discard the import draft. | IMP-04 | pending |
| 12 | No Lua errors appeared during the session. | all | pending |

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

(none recorded yet)
