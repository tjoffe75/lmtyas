# Phase 2: Full Teleprompter - Context

**Gathered:** 2026-11-20
**Status:** Ready for planning

<domain>
## Phase Boundary

The Phase 1 single-line prompter grows into the full teleprompter. It shows the whole story as a scrolling list with channel badges, a byte warning, inline teller-only notes and a docked background sheet. The teller can go back, skip, jump, restart and edit the current line before sending. Long lines are split safely. A blocked send is shown and rolled back, never silently skipped. The position and window state survive `/reload` and relog.

Requirements: PLAY-03, PLAY-04, PLAY-05, PLAY-06, PLAY-07, PROMPT-01, PROMPT-02, PROMPT-03, PROMPT-04, PROMPT-05. Three folded todos are also in scope (see Folded Todos).

Not in this phase: import, library browser and branching (Phase 3); bundled lore stories, filters and duplicate-to-customize (Phase 4); inserting improvised lines; packaging and release (Phase 5).

</domain>

<decisions>
## Implementation Decisions

### Prompter list and navigation
- **D-01:** The window shows the **full story as a scrolling list** (ScrollBox + DataProvider). Already-sent lines are dimmed, the current (next-to-send) line is highlighted gold, and upcoming lines use normal text. The list auto-scrolls so the current line sits about one third from the top and several upcoming lines stay visible. This replaces the Phase 1 single-line plus `Next:` layout.
- **D-02:** Each row keeps the Phase 1 display rules: a channel badge (`SAY` / `EMOTE` / `ANIM` / `NOTE`), the emote shown with the player's name prepended (Phase 1 D-03, display only), and anim lines shown by friendly name (Phase 1 D-08). Long text wraps within the row.
- **D-03:** **A single click on a row makes it the current line.** A click never sends anything.
- **D-04:** New keybinds **Previous line**, **Skip line** and **Restart story** are added to `Bindings.xml`, next to Send next and Toggle. They have no default keys (Phase 1 D-22). The prompter also has matching buttons (`<` / `>` and Restart).
- **D-05:** Restart asks for confirmation (`Restart from line 1?`) **only when mid-story**, that is past line 1 and not finished. It applies to both the button and the keybind. There is no prompt at line 1 or at the end of the story.
- **D-06:** The window **resizes freely** from a corner grip, with a minimum of about 360x240. The list reflows to the width. Position and size are saved (PROMPT-05).

### Notes and byte counter
- **D-07:** Note lines appear **inline in the list** in a distinct grey style with the NOTE badge (no italics: stock fonts have no italic face; owner accepted 2026-11-20, custom font possible in Phase 4.1) and are never sent. **The cursor passes over notes automatically.** One Send press sends the next say, emote or anim line, and notes never use up a press. This changes Phase 1, where a note took a press labelled "Continue". Back and Skip also land only on sendable lines. Clicking a note row should select the next sendable line after it (Claude's discretion).
- **D-07a:** (decided at plan time, 2026-11-20) The **run of note lines directly before the current line stays undimmed** (normal note style, not the "already sent" dim), and the auto-scroll anchors so that note run stays visible above the gold line. These are the stage directions the teller reads right before the next line.
- **D-08:** The byte counter is **shown only near or over the limit**. It appears from about 200 bytes in orange, and red or flagged on rows that came from an automatic split. Otherwise it is hidden to keep the list clean. The inline edit box always shows a live counter.

### Edit before send
- **D-09:** Editing is **inline in the current row**. An edit button on the row (and optionally a keybind) turns the row into an EditBox with a live byte counter. **Enter keeps the edit and does not send.** Esc cancels it. The teller then presses Send as usual.
- **D-10:** An edit is a **session override** with a small "edited" marker on the row. It survives back and forward navigation, is used when that line is sent, and is cleared after it is sent, on restart, on a story switch and on `/reload`. The saved story never changes (PLAY-04).
- **D-11:** Editing changes **text only**. The kind (say or emote) stays the same. Anim lines cannot be edited as text. Note lines cannot be edited either, since they are never sent.
- **D-12:** Inserting new improvised lines is **not** part of Phase 2. Improvised lines go through normal chat. See Deferred.

### Background sheet
- **D-13:** The background sheet (PROMPT-04) opens as a **side panel docked to the right of the prompter**. A `Background` button toggles it, and the sheet alone closes with that button or its X. Esc closes the prompter and the sheet together (a sheet-only Esc handler is combat-restricted; owner accepted 2026-11-20). The prompter and the sheet are visible at the same time.
- **D-14:** Data shape: a story gets an optional `background` field holding a **list of titled free-text sections**, `{ { heading = "Names", text = "..." }, ... }`, for example Names, Places, Facts, If asked..., Sources. The panel renders them as headed, scrolling text. When a story has no background, the button is disabled or shows an empty-state message.
- **D-15:** Sheet text is shown in a **read-only, selectable EditBox**, so the teller can highlight and Ctrl+C a name, fact or URL.

### Blocked sends
- **D-16:** Say and emote presses **advance immediately**, which keeps the teller's rhythm. If `ADDON_ACTION_BLOCKED` (for lmtyas) arrives, or no own chat echo arrives within about 1 s, the cursor **snaps back** to that line, the row turns red, and the status line explains why (for example `Not sent: chat is blocked here`). The next press retries. The lockdown pre-check (`InChatMessagingLockdown`, guarded) and pcall errors fail at once without advancing. Anim lines have no echo signal per the probe, so they are verified only by "no throw".
- **D-17:** Echo matching uses the Phase 1 own-echo evidence: `CHAT_MSG_SAY` or `CHAT_MSG_EMOTE` from the player, with the sent text, at 0.12–0.28 s. The planner or researcher must define the timeout, how pending sends are tracked when the teller presses again before an echo arrives, and how a rollback then works.

### Resume and story changes
- **D-18:** The resume position (story id and line) is stored **per character** in `LMTYAS_CharDB`.
- **D-19:** Changes are detected with a **content fingerprint** of the story's lines. On a mismatch, lmtyas looks for the saved line's text in the new version. If found, it resumes there with `Story was updated — resumed at line N`. If not, it starts at line 1 with `Story changed — starting from the beginning`. This fulfils PLAY-05.
- **D-20:** After `/reload`, lmtyas restores the **position plus the window state**: size, position and whether it was shown. Edit overrides do not survive (D-10).

### Long-line splitting (PLAY-06)
- **D-21:** Say and emote lines over 255 bytes become **extra prompter rows** when the story is loaded. They are split on UTF-8 and word boundaries, and each part takes its own press. Parts are never sent in a burst. `|` and control characters are sanitized. Split rows are visibly marked (D-08). The validator treats over-limit lines as warnings, which become splits, rather than silently sending them (WR-01).

### Claude's Discretion
- Exact colours, row padding, fonts, list and button layout, the edit-button affordance and the confirm-dialog mechanism (StaticPopup or a custom one), all consistent with the Phase 1 UI-SPEC style.
- The fingerprint algorithm, the echo timeout value and the pending-send bookkeeping (D-17).
- The split marker text (for example `(1/2)`) and exactly where the split happens.
- Whether `background` needs a schema bump. The preference is to stay on schema 1 with an optional field, if the validator allows it without migration.
- A short background sheet for the starter story "Embers and Roads", so the feature has real content to show. Claude drafts it, and the owner reviews it.
- Whether the minimap button and keybind header follow Phase 1 copy conventions.

### Folded Todos
- **Harden the send path (`phase01-review-hardening`)**: WR-01 (over-255 lines are sent unchecked, now split per D-21), WR-02 (an empty story crashes the UI, so Validate must require at least one sendable line and Render must handle a nil line), WR-03 (guard `C_ChatInfo.InChatMessagingLockdown` with an existence check or pcall), WR-04 (wrap each event listener in pcall and report through `geterrorhandler`), WR-05 (a blocked send advances, fixed by D-16), and IN-01 to IN-04 in `01-REVIEW.md`.
- **Keybinding header (`keybinding-header`)**: give lmtyas its own clearly labelled section in Forever's Key Bindings UI, using an explicit `category` and `header` in `Bindings.xml`. This matters more now because D-04 adds three more binds. Verify it in-game.
- **Minimap button (`minimap-button`)**: a native draggable minimap button, with no LibDBIcon or LibDataBroker. Its position is saved in SavedVariables, it toggles the prompter, and it must be collectable by minimap-collector addons such as OneForAll. Keep the AddOn Compartment entry as well. The owner folded this in, although it is not part of a Phase 2 requirement.

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Phase 1 contract and evidence
- `.planning/phases/01-probe-first-campfire-line/01-PROBE-REPORT.md` §Send Design Contract — hardware-event rules, `ADDON_ACTION_BLOCKED` failure signal, own-echo timing, `PerformEmote` returns false on success, anim not HW-gated
- `.planning/phases/01-probe-first-campfire-line/01-CONTEXT.md` — Phase 1 decisions still in force (D-01..D-08 emote and anim display, D-19..D-22 build and keybinds)
- `.planning/phases/01-probe-first-campfire-line/01-UI-SPEC.md` — visual and copy baseline that the new prompter extends
- `.planning/phases/01-probe-first-campfire-line/01-REVIEW.md` — WR-01..WR-05 and IN-01..IN-04 (folded)
- `.planning/phases/01-probe-first-campfire-line/01-RESEARCH.md` — send-path patterns, test-stub approach, pitfalls

### Folded todos
- `.planning/todos/pending/phase01-review-hardening.md`
- `.planning/todos/pending/keybinding-header.md`
- `.planning/todos/pending/minimap-button.md`

### Project-level
- `.planning/PROJECT.md`, `.planning/REQUIREMENTS.md` (PLAY-03..07, PROMPT-01..05), `.planning/ROADMAP.md` §Phase 2
- `.planning/research/STACK.md`, `.planning/research/ARCHITECTURE.md`, `.planning/research/PITFALLS.md`
- `CLAUDE.md` — no libraries, ScrollBox/DataProvider, MenuUtil, Settings API, no timers in the send path, SavedVariables in ADDON_LOADED

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `Story.lua`: `Validate`, `Sanitize`, `BadgeFor`, `DisplayText`, `ANIM_NAMES`, and `LinearLines` (start node only). Extend it for split rows, `background` and a fingerprint.
- `Player.lua`: an in-memory cursor with `Load`, `Next` and `Restart`, firing `CURSOR_CHANGED` and `SEND_FAILED`. It needs Prev, Skip, JumpTo, the note auto-pass, the edit-override map, pending-send rollback and persistence.
- `Sender.lua`: one action per call, pcall-wrapped, with an unguarded lockdown check (WR-03). It already returns a structured result `{ok, sent, kind, reason, detail}`.
- `UI.lua`: a fixed 400x272 `BasicFrameTemplateWithInset` window with title, counter, badge, line, next, send, restart and status. Status copy lives in `ns.Copy` and colours in `COLORS`. Most of the body is replaced by the list.
- `DB.lua`: `LMTYAS_DB` schema 1 initialised on ADDON_LOADED. Per-character `LMTYAS_CharDB` needs the same defensive init.
- `tests/wowstub.lua` plus the `*_spec.lua` files and `tools/luatest.py`: an offline test harness to extend.

### Established Patterns
- `local _, ns = ...` namespace, the `ns.Events` bus (`On` / `Fire`) and `ns.RegisterEvent`.
- Sending happens synchronously inside the binding or OnClick handler (`LMTYAS_SendNext` global), with no timers. Timers are fine for echo timeouts and rollback, since they never send.
- SavedVariables are untrusted, so check their shape on load.

### Integration Points
- `Bindings.xml` (new binds plus header), `lmtyas.toc` (`SavedVariablesPerCharacter: LMTYAS_CharDB` if not already declared, plus any new files), `Stories/Starter.lua` (background sheet), and `tools/build.py` (new files in the release zip).

</code_context>

<specifics>
## Specific Ideas

- The list should feel like a real teleprompter: the teller always sees what they just said (dimmed), what comes now (gold) and what follows.
- Notes are read as they scroll by and never cost a press.
- Clicking around the list must never send anything by accident.
- **Function first, look later:** Phase 2 uses a plain Blizzard-default style. A custom look comes in Phase 4.1 (GUI Design). Keep all visual code in the UI layer, driven by `ns.Events`, so Phase 4.1 can restyle it without touching Story, Player or Sender.

</specifics>

<deferred>
## Deferred Ideas

- Inserting improvised one-off lines into the running story (beyond PLAY-04). Possible later phase or v1.x editor (EDIT-01).
- Changing a line's kind (say ↔ emote) while editing.
- A font-size or text-scale setting for the prompter.
- Restoring edit overrides across `/reload`.

</deferred>

---

*Phase: 02-full-teleprompter*
*Context gathered: 2026-11-20*
