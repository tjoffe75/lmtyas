---
status: unconfirmed
phase: 05-release
source: [05-01-PLAN.md, 05-02-PLAN.md, 05-03-PLAN.md, 05-04-PLAN.md]
started: 2026-12-27
updated: 2026-12-27
---

Test keybinds use NUMPAD1..NUMPAD9 (owner preference).

Artifact: the CurseForge file for `v1.0.0-beta1`, project https://wow.curseforge.com/projects/1910488 (Files).
Fallback if CurseForge has not approved it yet: https://github.com/tjoffe75/lmtyas/releases/download/v1.0.0-beta1/lmtyas-v1.0.0-beta1-forever.zip
Never test a zip from the local `dist` folder: this checklist is about the file users get.

Game folder on this machine: `D:\Blizzard\World of Warcraft\_forever_`

## Current Test

[testing complete]

## Unconfirmed

The owner reported these tests as passed. On 2026-12-28 the game folder showed no trace of them: the `lmtyas` folder was deleted on 2026-12-14, and lmtyas last saved data there on 2026-12-13. The client saves that data at every logout and `/reload`. The results therefore count as unconfirmed, and the features are tested in `05-release/05-CHECKLIST-BETA3.md`.

## Tests

### 1. Artifact check
expected: The zip holds one `lmtyas` folder. `lmtyas\lmtyas.toc` has `## Version: v1.0.0-beta1` and `## Interface: 16001`. `LICENSE` and `Stories\LICENSE` are there; there is no `Dev` folder. On CurseForge the file shows game version WoW: Forever (1.60.1) and type Beta.
proves: REL-01, REL-02, D-13
result: unconfirmed (owner reported pass)

### 2. Fresh install
expected: Quit the client. In `D:\Blizzard\World of Warcraft\_forever_\WTF\Account`, move every `lmtyas.lua` and `lmtyas.lua.bak` (one pair in `<ACCOUNT>\SavedVariables`, one pair per character) to a dated backup folder, keeping the folder structure. Delete any old `lmtyas` folder in `Interface\AddOns` and unzip the beta there. Start the client with BugSack enabled.
- No Lua errors, and the AddOns list does not mark lmtyas as out of date.
- Exactly one welcome line in chat on the first login, and none after `/reload`.
- `/lmtyas`, the minimap button and the AddOn Compartment entry each open and close the window.
- The Library shows the starter story and 8 lore retellings. Settings are at their defaults.
- `/lmtyas help` lists the toggle, library, import, settings, minimap, keys and reset commands.
proves: REL-03, D-14, D-18
result: unconfirmed (owner reported pass)

### 3. Send matrix outdoors
expected: Bind Send next line NUMPAD1, Previous line NUMPAD2, Skip line NUMPAD3, Show / hide window NUMPAD4, Choose option 1-3 NUMPAD7-9. Stand outdoors and tell "Hogger of the Riverpaw" from start to end.
- a) A say line is sent with the button.
- b) A say line is sent with the keybind, window shown.
- c) A say line is sent with the keybind, window hidden.
- d) An emote text line is sent.
- e) An animation line plays without a target.
- f) A choice is picked with a Choose keybind, and nothing is sent by the pick itself.
- g) A line is edited before sending, and the edited text is what appears in chat.
- h) No press sends more than one message. Press fast on a few lines and check the chat log.
proves: REL-03, D-16
result: unconfirmed (owner reported pass)

### 4. Set up the restart test
expected: Open `/lmtyas import`. Type the title `Åsa vid elden - UTF-8 test` in the Title field (the title is not part of the text). Paste everything from `E:\Egna_appar\lmtyas\.planning\phases\05-release\05-TEST-STORY-NONASCII.txt`. The preview shows 0 errors and 3 warnings (lines 2, 3 and 5 are sent as 2 messages). Save. Then tell a bundled story to about the middle and note the line number, and change background opacity and text size.
proves: D-15 setup
result: unconfirmed (owner reported pass)

### 5. Cold client restart
expected: Quit the client completely (not `/reload`), start it and log in on the same character. The imported story is in the Library, the bundled story resumes at the noted line, and opacity and text size are kept.
proves: REL-03, D-15
result: unconfirmed (owner reported pass)

### 6. Non-ASCII 255-byte test
<!-- Computed with the addon's own Parse.Run and Story.Split:
line 1 (A): say,   247 bytes, 1 row
line 2 (B): say,   310 bytes, rows 252 + 57  (0-based byte 254 is the first byte of a 2-byte character)
line 3 (C): say,   307 bytes, rows 253 + 53  (0-based byte 254 is the first byte of a 3-byte character)
line 4 (D): emote, 184 bytes, 1 row
line 5 (F): say,   273 bytes, rows 254 + 19  (no spaces, so the cut must fall between two characters)
line 6 (E): say,     5 bytes, 1 row
-->
expected: Tell the imported story outdoors. It has 9 rows. Press Edit on a row to see its byte counter (Esc cancels).

| Row | Text | Bytes |
|-----|------|-------|
| 1 | Så var det. Åsa satte sig ... | 247 |
| 2, 3 | Åh, Över ängarna ... / för att följa ... | 252, 57 |
| 4, 5 | “Vem där?” ... / — “då ska du ... | 253, 53 |
| 6 | (emote) drar kåpan tätare ... | 184 |
| 7, 8 | Ååäöåäö ... / åäöåäöåäö! | 254, 19 |
| 9 | Slut. | 5 |

- The counters match the table, and split rows are marked part 1/2 and part 2/2.
- All rows arrive in chat with å ä ö, — and “ ” intact, with no `?` or box characters. Look closely at the end of row 7 and the start of row 8.
- Restart the story, edit row 1 and type until the counter passes 255. It turns red, and Enter is refused with a "Too long" message.
proves: REL-03, D-17
result: unconfirmed (owner reported pass)

### 7. Restore the backup
expected: Quit the client. Move the backed-up files back, or keep the new data. Note which one here.
proves: D-14
result: unconfirmed (owner reported pass)

## Changes for the next run

The results above belong to `v1.0.0-beta1`. Phases 4.3 to 4.7 changed the addon, so `v1.0.0` needs a new beta (`v1.0.0-beta3` or later: beta2 has no phase 4.6 or 4.7) and a new run of every test on that file, with these differences:

- Test 1: the version line shows the new beta, and the zip contains the folders `Core`, `UI` and `Stories`, with `UI\Welcome.lua`, and no `.lua` file directly in `lmtyas`.
- Test 2: the first login shows the welcome window instead of a chat line. It does not come back after `/reload`, and `/lmtyas welcome` opens it. `/lmtyas help` also lists welcome.
- Test 3: the buttons are named Back, Skip and Restart, and Send shows its key. The key binding names are unchanged.
- New test, rehearsal: press Rehearse outdoors and go through a story with a choice. The lines appear only in your own chat, marked `[Rehearsal]`, with no chat bubble and no animation. End rehearsal returns to the line you were on, and the next Send is public.
- Test 3, after the last line: Send becomes Choose next story and opens the Library. The Send key then sends nothing and opens no window.
- Test 3, with an untold story in Tonight: Send becomes Next: and its title. A click opens that story and sends nothing, also on a fast double click.
- Test 4: Edit text, Duplicate and Delete are under More... in the Library. Zone, tone, faction, suits and tags are folded under Details in Import.
- New test, gear: it replaces the Keys button and opens Settings and Key bindings.
- New test, update from beta1: with `v1.0.0-beta1` installed, save an own story, stop in the middle of a story and set the text size and a key. Quit the client, delete the old `lmtyas` folder in `Interface\AddOns` (never `WTF`), unzip the new beta and start. No Lua errors, and the story, the line, the text size and the key are as before. The files moved to folders, so a `/reload` is not enough.
- New test, row hints: pointing at a line shows in the status line what a click does, and the click does that.
- New test, audience: another player's `/say`, `/e` and emote show above the buttons and go away after 30 seconds. Your own lines do not. The reading line above Send fills and never sends. Both can be turned off in Settings.
- New test, Library: Here in and the zone's name comes first and follows you to another zone. Favourites are shared by your characters, Tonight is not, and both are there after a cold restart.
- Test 4: More... in the Library also has Copy as text and Copy all my stories.
- New test, campfire: sit down at a fire with all lmtyas windows closed. The box shows after a few seconds, once per fire, never in combat or with an lmtyas window open, and it sends nothing. The setting turns it off.
- New test, copy and paste: a story copied as text and pasted into Import has the same title, details and text. A backup of all own stories lists the right result for each before Save, and overwrites nothing.
- New test, text boxes: the text in Import, Copy as text, Background and a line being edited starts at the left. A story title too long for the prompter ends with "...", and pointing at it shows all of it.

## Gate

- Every test passes: the owner replies "approved - tag v1.0.0".
- Any issue: record it under the test. Claude fixes it, publishes the next beta (`v1.0.0-beta2`), and the checklist is run again on that file (D-13).

## Outcome

All 7 tests passed on `v1.0.0-beta1` (owner report, 2026-12-27). `v1.0.0` is NOT approved: the owner wants more changes first. Do not tag it. Changes to the addon code need a new beta and a new run of this checklist.
