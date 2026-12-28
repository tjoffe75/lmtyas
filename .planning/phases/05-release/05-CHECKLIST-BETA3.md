---
status: testing
phase: 05-release
source: [05-CHECKLIST.md, 05-05-PLAN.md]
started: 2026-12-28
updated: 2026-12-28
---

The release checklist for `v1.0.0-beta3`. The beta1 results stay in 05-CHECKLIST.md. This list replaces 05-CHECKLIST-BETA2.md, which has no recorded results.

Artifact: the CurseForge file for `v1.0.0-beta3`, project https://wow.curseforge.com/projects/1910488 (Files).
Fallback if CurseForge has not approved it yet: https://github.com/tjoffe75/lmtyas/releases/download/v1.0.0-beta3/lmtyas-v1.0.0-beta3-forever.zip
Beta1, for test 2: https://github.com/tjoffe75/lmtyas/releases/download/v1.0.0-beta1/lmtyas-v1.0.0-beta1-forever.zip
Never test a zip from the local `dist` folder: this checklist is about the file users get.

Game folder on this machine: `D:\Blizzard\World of Warcraft\_forever_`. Test keybinds use NUMPAD1..NUMPAD9.

The file work can be done by a script. Quit the game before each step:

| Test | Command |
|------|---------|
| 1 | `powershell -ExecutionPolicy Bypass -File tools\beta_test.ps1 check` |
| 2, first half | `powershell -ExecutionPolicy Bypass -File tools\beta_test.ps1 beta1` |
| 2, second half | `powershell -ExecutionPolicy Bypass -File tools\beta_test.ps1 beta3` |
| 3 | `powershell -ExecutionPolicy Bypass -File tools\beta_test.ps1 fresh` |
| 14 | `powershell -ExecutionPolicy Bypass -File tools\beta_test.ps1 restore` |

It uses the GitHub files. For the file from CurseForge, add `-Beta3Zip <path>` to check and beta3. Backups go to `E:\Egna_appar\lmtyas-beta-test` and are never deleted.

The in-game results of phases 4.3 to 4.7 and beta1 are unconfirmed, so for those features this list is the first confirmed run.

## Current Test

number: 1
name: Artifact check
awaiting: owner

## Tests

### 1. Artifact check
expected: The zip holds one `lmtyas` folder with the folders `Core`, `UI` and `Stories`, and no `.lua` file directly in `lmtyas`. `lmtyas.toc` has `## Version: v1.0.0-beta3` and `## Interface: 16001`. `LICENSE` and `Stories\LICENSE` are there; there is no `Dev` folder. On CurseForge the file shows game version WoW: Forever (1.60.1) and type Beta.
proves: REL-01, REL-02, D-13
result:

### 2. Update from beta1
expected: Install beta1. Save an own story, stop in the middle of a story, and set the text size and NUMPAD1 as the Send key. Quit the client, delete the `lmtyas` folder in `Interface\AddOns` (never `WTF`), unzip beta3 and start. No Lua errors, and the story, the line, the text size and the key are as before.
proves: D-15, the move to folders
result:

### 3. Fresh install
expected: Quit the client. In `WTF\Account`, move every `lmtyas.lua` and `lmtyas.lua.bak` (one pair in `<ACCOUNT>\SavedVariables`, one pair per character) to a dated backup folder, keeping the folder structure. Start the client.
- No Lua errors, and the AddOns list does not mark lmtyas as out of date.
- The welcome window opens on the first login and not after `/reload`. `/lmtyas welcome` opens it again.
- `/lmtyas`, the minimap button and the AddOn Compartment entry each open and close the window.
- The Library shows the starter story and 8 lore retellings. Settings are at their defaults.
- `/lmtyas help` lists the toggle, library, import, settings, minimap, keys, welcome and reset commands.
proves: REL-03, D-14, D-18
result:

### 4. Send matrix outdoors
expected: Bind Send next line NUMPAD1, Previous line NUMPAD2, Skip line NUMPAD3, Show / hide window NUMPAD4, Choose option 1-3 NUMPAD7-9. The Send button shows its key. Stand outdoors and tell "Hogger of the Riverpaw" from start to end.
- a) A say line is sent with the button.
- b) A say line is sent with the key, window shown.
- c) A say line is sent with the key, window hidden.
- d) An emote text line is sent.
- e) An animation line plays without a target.
- f) A choice is picked with a Choose key, and nothing is sent by the pick itself.
- g) A line is edited before sending, and the edited text is what appears in chat.
- h) No press sends more than one message. Press fast on a few lines and check the chat log.
- i) After the last line, with nothing in Tonight, Send becomes Choose next story and opens the Library. The Send key then sends nothing and opens no window.
proves: REL-03, D-16
result:

### 5. Rehearsal
expected: Press Rehearse outdoors and go through a story with a choice. The lines appear only in your own chat, marked `[Rehearsal]`, with no chat bubble and no animation. End rehearsal returns to the line you were on, and the next Send is public.
proves: rehearsal sends nothing
result:

### 6. Gear, row hints and menus
expected: The gear opens Settings and Key bindings. Pointing at a line shows in the status line what a click does, and the click does that without sending. More... in the Library holds Edit text, Duplicate, Delete, Copy as text and Copy all my stories. Details in Import folds out zone, tone, faction, suits and tags.
proves: phases 4.3 and 4.4
result:

### 7. Set up the restart test
expected: Open `/lmtyas import`. Type the title `Zoë’s café - UTF-8 test` in the Title field. Paste everything from `E:\Egna_appar\lmtyas\.planning\phases\05-release\05-TEST-STORY-BETA2.txt`. The preview shows 0 errors and 3 warnings (lines 2, 3 and 5 are sent as 2 messages). Save. Then tell a bundled story to about the middle and note the line number, and change background opacity and text size.
proves: D-15 setup
result:

### 8. Cold client restart
expected: Quit the client completely (not `/reload`), start it and log in on the same character. The imported story is in the Library, the bundled story resumes at the noted line, and opacity and text size are kept.
proves: REL-03, D-15
result:

### 9. Non-ASCII 255-byte test
expected: Tell the imported story outdoors. It has 9 rows. Press Edit on a row to see its byte counter (Esc cancels).

| Row | Text | Bytes |
|-----|------|-------|
| 1 | Zoë kept a small café ... | 244 |
| 2, 3 | Over the façade ... / ééééééééééé, like a door ... | 235, 79 |
| 4, 5 | “Who goes there?” ... / ———— for the dead ... | 244, 57 |
| 6 | (emote) pulls the cloak tighter ... | 171 |
| 7, 8 | Whooooôéèê ... / ôéèêôéèêô! | 254, 19 |
| 9 | The end. | 8 |

- The counters match the table, and split rows are marked part 1/2 and part 2/2.
- All rows arrive in chat with é ë ô ç, — and “ ” intact, with no `?` or box characters. Look closely at the end of row 7 and the start of row 8.
- Restart the story, edit row 1 and type until the counter passes 255. It turns red, and Enter is refused with a "Too long" message.
proves: REL-03, D-17
result:

### 10. Audience and reading time
expected: Outdoors with the prompter open, another player uses `/say`, `/e` and a ready-made emote. Each shows above the buttons and is gone after 30 seconds. Your own lines do not show. The thin line above Send fills after a sent line and never sends anything. Settings turns each of them off.
proves: AUD-01, POLISH-01
result:

### 11. Zone, favourites and Tonight
expected: In Elwynn Forest, Westfall or Duskwood, the Library shows "Here in" and the zone's name above the other stories. Star one story and put two in Tonight. After the last line of the first, Send becomes "Next:" and the title of the second: a click, also a fast double click, opens it and sends nothing. After a cold restart the star and Tonight are still there.
proves: ZONE-01, LIB-05
result:

### 12. At the fire
expected: With every lmtyas window closed, and at least 10 minutes after a told line or after `/reload`, sit down at a campfire outdoors. The box shows after a few seconds and goes away by itself. It does not come back at the same fire, does not show in combat or with the prompter open, and sends nothing. With "Offer a story at a campfire" off in Settings, a new fire shows no box.
proves: CAMP-01
result:

### 13. Copy, backup and text boxes
expected: Copy an own story with More..., Copy as text, and paste it into Import: title, details and text are the same. Copy all my stories, delete one, and paste the backup: Import lists New for that one and Already here for the rest, and Save brings back only the deleted one. The text in Import, Copy as text, Background and a line being edited starts at the left. A title too long for the prompter ends with "...", and pointing at it shows all of it.
proves: SHARE-01
result:

### 14. Restore the backup
expected: Quit the client. Move the backed-up files back, or keep the new data. Note which one here.
proves: D-14
result:

## Gate

- Every test passes and the owner wants to release: the owner replies "approved - tag v1.0.0".
- Any issue: record it under the test. It is fixed, and the checklist is run again on the next beta (D-13).
- Any change to the addon code after beta3 also needs a new beta and a new run.
