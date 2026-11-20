# Phase 2: Full Teleprompter - Research

**Researched:** 2026-11-20
**Domain:** WoW addon UI (FrameXML ScrollBox/DataProvider, resizable frame, edit boxes), chat send failure handling, UTF-8 splitting in Lua 5.1, SavedVariables resume
**Confidence:** MEDIUM-HIGH (API surface verified against Gethe/wow-ui-source `forever` branch, build 1.60.1.70959; in-game behaviours flagged below)

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

**Prompter list and navigation**
- D-01: The window shows the full story as a scrolling list (ScrollBox + DataProvider). Already-sent lines are dimmed, the current (next-to-send) line is highlighted gold, and upcoming lines use normal text. The list auto-scrolls so the current line sits about one third from the top and several upcoming lines stay visible. This replaces the Phase 1 single-line plus `Next:` layout.
- D-02: Each row keeps the Phase 1 display rules: a channel badge (`SAY` / `EMOTE` / `ANIM` / `NOTE`), the emote shown with the player's name prepended (Phase 1 D-03, display only), and anim lines shown by friendly name (Phase 1 D-08). Long text wraps within the row.
- D-03: A single click on a row makes it the current line. A click never sends anything.
- D-04: New keybinds Previous line, Skip line and Restart story are added to `Bindings.xml`, next to Send next and Toggle. They have no default keys (Phase 1 D-22). The prompter also has matching buttons (`<` / `>` and Restart).
- D-05: Restart asks for confirmation (`Restart from line 1?`) only when mid-story, that is past line 1 and not finished. It applies to both the button and the keybind. There is no prompt at line 1 or at the end of the story.
- D-06: The window resizes freely from a corner grip, with a minimum of about 360x240. The list reflows to the width. Position and size are saved (PROMPT-05).

**Notes and byte counter**
- D-07: Note lines appear inline in the list in a distinct grey italic style and are never sent. The cursor passes over notes automatically. One Send press sends the next say, emote or anim line, and notes never use up a press. This changes Phase 1, where a note took a press labelled "Continue". Back and Skip also land only on sendable lines. Clicking a note row should select the next sendable line after it (Claude's discretion).
- D-08: The byte counter is shown only near or over the limit. It appears from about 200 bytes in orange, and red or flagged on rows that came from an automatic split. Otherwise it is hidden to keep the list clean. The inline edit box always shows a live counter.

**Edit before send**
- D-09: Editing is inline in the current row. An edit button on the row (and optionally a keybind) turns the row into an EditBox with a live byte counter. Enter keeps the edit and does not send. Esc cancels it. The teller then presses Send as usual.
- D-10: An edit is a session override with a small "edited" marker on the row. It survives back and forward navigation, is used when that line is sent, and is cleared after it is sent, on restart, on a story switch and on `/reload`. The saved story never changes (PLAY-04).
- D-11: Editing changes text only. The kind (say or emote) stays the same. Anim lines cannot be edited as text. Note lines cannot be edited either, since they are never sent.
- D-12: Inserting new improvised lines is not part of Phase 2. Improvised lines go through normal chat. See Deferred.

**Background sheet**
- D-13: The background sheet (PROMPT-04) opens as a side panel docked to the right of the prompter. A `Background` button toggles it, and it closes with that button or Esc. The prompter and the sheet are visible at the same time.
- D-14: Data shape: a story gets an optional `background` field holding a list of titled free-text sections, `{ { heading = "Names", text = "..." }, ... }`, for example Names, Places, Facts, If asked..., Sources. The panel renders them as headed, scrolling text. When a story has no background, the button is disabled or shows an empty-state message.
- D-15: Sheet text is shown in a read-only, selectable EditBox, so the teller can highlight and Ctrl+C a name, fact or URL.

**Blocked sends**
- D-16: Say and emote presses advance immediately, which keeps the teller's rhythm. If `ADDON_ACTION_BLOCKED` (for lmtyas) arrives, or no own chat echo arrives within about 1 s, the cursor snaps back to that line, the row turns red, and the status line explains why (for example `Not sent: chat is blocked here`). The next press retries. The lockdown pre-check (`InChatMessagingLockdown`, guarded) and pcall errors fail at once without advancing. Anim lines have no echo signal per the probe, so they are verified only by "no throw".
- D-17: Echo matching uses the Phase 1 own-echo evidence: `CHAT_MSG_SAY` or `CHAT_MSG_EMOTE` from the player, with the sent text, at 0.12-0.28 s. The planner or researcher must define the timeout, how pending sends are tracked when the teller presses again before an echo arrives, and how a rollback then works.

**Resume and story changes**
- D-18: The resume position (story id and line) is stored per character in `LMTYAS_CharDB`.
- D-19: Changes are detected with a content fingerprint of the story's lines. On a mismatch, lmtyas looks for the saved line's text in the new version. If found, it resumes there with `Story was updated — resumed at line N`. If not, it starts at line 1 with `Story changed — starting from the beginning`. This fulfils PLAY-05.
- D-20: After `/reload`, lmtyas restores the position plus the window state: size, position and whether it was shown. Edit overrides do not survive (D-10).

**Long-line splitting (PLAY-06)**
- D-21: Say and emote lines over 255 bytes become extra prompter rows when the story is loaded. They are split on UTF-8 and word boundaries, and each part takes its own press. Parts are never sent in a burst. `|` and control characters are sanitized. Split rows are visibly marked (D-08). The validator treats over-limit lines as warnings, which become splits, rather than silently sending them (WR-01).

### Claude's Discretion
- Exact colours, row padding, fonts, list and button layout, the edit-button affordance and the confirm-dialog mechanism (StaticPopup or a custom one), all consistent with the Phase 1 UI-SPEC style.
- The fingerprint algorithm, the echo timeout value and the pending-send bookkeeping (D-17).
- The split marker text (for example `(1/2)`) and exactly where the split happens.
- Whether `background` needs a schema bump. The preference is to stay on schema 1 with an optional field, if the validator allows it without migration.
- A short background sheet for the starter story "Embers and Roads", so the feature has real content to show. Claude drafts it, and the owner reviews it.
- Whether the minimap button and keybind header follow Phase 1 copy conventions.

### Folded Todos
- Harden the send path (`phase01-review-hardening`): WR-01 (over-255 lines sent unchecked, now split per D-21), WR-02 (empty story crashes the UI: Validate must require at least one sendable line and Render must handle a nil line), WR-03 (guard `C_ChatInfo.InChatMessagingLockdown`), WR-04 (wrap each event listener in pcall and report through `geterrorhandler`), WR-05 (blocked send advances, fixed by D-16), IN-01 to IN-04 in `01-REVIEW.md`.
- Keybinding header (`keybinding-header`): lmtyas gets its own clearly labelled section in Forever's Key Bindings UI via explicit `category` and `header` in `Bindings.xml`. Verify in-game.
- Minimap button (`minimap-button`): native draggable minimap button, no LibDBIcon/LibDataBroker, position saved in SavedVariables, toggles the prompter, collectable by minimap-collector addons such as OneForAll. Keep the AddOn Compartment entry.

### Deferred Ideas (OUT OF SCOPE)
- Inserting improvised one-off lines into the running story (beyond PLAY-04). Possible later phase or v1.x editor (EDIT-01).
- Changing a line's kind (say <-> emote) while editing.
- A font-size or text-scale setting for the prompter.
- Restoring edit overrides across `/reload`.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| PLAY-03 | Back, skip, jump, restart | Cursor model with notes auto-pass (Player section), Bindings (category fix), StaticPopup confirm |
| PLAY-04 | Edit current line, saved story unchanged | Override map in Player, plain multiline EditBox with SetMaxBytes(255); Enter via OnEnterPressed |
| PLAY-05 | Resume after /reload and relog, handle story change | LMTYAS_CharDB.resume + 32-bit polynomial fingerprint + text remap |
| PLAY-06 | Split >255 bytes on UTF-8/word boundaries; sanitize | Pure-Lua `Story.Split` (byte scan for continuation bytes 0x80-0xBF); playlist built at Load |
| PLAY-07 | Blocked sends show reason, no silent advance | Synchronous `ADDON_ACTION_BLOCKED` bracket + echo timeout + guarded pre-checks + rollback rules |
| PROMPT-01 | Whole story scrolling list, current highlighted | WowScrollBoxList + CreateScrollBoxListLinearView + extent calculator, ScrollToElementDataIndex |
| PROMPT-02 | Channel badge + byte counter near 255 | Row initializer, counter shown from 200 bytes |
| PROMPT-03 | Teller-only notes, distinct style, never sent | Notes are rows with kind "note"; Sender never called for them; cursor skips them |
| PROMPT-04 | Background sheet while telling | Docked child panel, read-only EditBox (OnTextChanged revert), `background` optional field |
| PROMPT-05 | Movable, resizable, persists | SetResizable + SetResizeBounds + StartSizing grip, geometry in LMTYAS_DB |
</phase_requirements>

## Summary

Phase 2 is a UI-heavy extension of a small, clean Phase 1 codebase (Core/DB/Story/Sender/Player/UI/Entry, about 500 lines, tests green: `6 specs, 0 failures`). All APIs needed exist natively on the Forever 1.60.1 client and were checked in the `forever` branch of wow-ui-source (build 70959): ScrollBox with `SetElementExtentCalculator` for variable-height wrapped rows, `SetElementInitializer("Button", fn)` (no XML templates needed), `SetResizable`/`SetResizeBounds`/`StartSizing`, `ScrollingEditBoxTemplate`, `StaticPopupDialogs`, `C_ChatInfo.InChatMessagingLockdown`, `C_RestrictedActions.GetAddOnRestrictionState`. No external libraries or packages are needed.

The riskiest design point is D-16/D-17 (advance immediately, roll back on failure). The key finding: `ADDON_ACTION_BLOCKED` is declared `SynchronousEvent = true` (docs, forever branch), so it fires inside the `SendChatMessage` call stack. Sender can set a flag in a handler and check it right after the pcall, turning the most common failure (hardware-event/taint block) into an immediate, timer-free "did not send" result that never advances. The echo timeout is then only a backstop for silent drops. Pending-send bookkeeping, nav-generation guard and late-echo recovery are specified below.

Other key findings: (1) the Keybindings UI groups bindings by the `category` attribute (read through `GetBinding`), not `header`, which explains the Phase 1 missing header; (2) `CHAT_MSG_SAY` is marked `SecretInChatMessagingLockdown`, so echo handling must guard with `issecretvalue`; (3) a read-only selectable EditBox has no `SetReadOnly` API, so use the text-revert trick; (4) ScrollBox re-runs the extent calculator on every `FullUpdate`, so call it after resize and after toggling edit mode.

**Primary recommendation:** Keep Story/Player/Sender pure and testable (playlist with splits, cursor with note auto-pass, pending/echo bookkeeping, fingerprint, persistence), and make UI.lua a pure subscriber of `ns.Events` using a ScrollBox with a measuring FontString for row heights. Wave the work: (1) Story/Player/Sender/DB logic + tests, (2) list UI + navigation/edit, (3) background sheet + resume/window persistence, (4) folded todos (bindings header, minimap button, review hardening).

## Architectural Responsibility Map

Single-process client addon; tiers are modules.

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Playlist build (split, sanitize), fingerprint | Story.lua (data) | — | Pure functions, offline testable |
| Cursor, notes auto-pass, edit overrides, pending sends, rollback, resume | Player.lua (logic) | DB.lua (persist) | Must not know about frames; fires `ns.Events` |
| Chat send, pre-checks, blocked-call detection | Sender.lua | Core (event registration) | One action per call, synchronous in hardware-event stack |
| List rendering, row edit, sheet, grip, confirm dialog | UI.lua (+ split files) | — | Visual code only, driven by `ns.Events` so Phase 4.1 can restyle |
| Window geometry persistence | UI.lua writes, DB.lua owns tables | LMTYAS_DB | Account-wide geometry |
| Resume position | Player.lua | LMTYAS_CharDB | Per character (D-18) |
| Keybinds | Bindings.xml + Entry.lua globals | — | Binding bodies call global functions |
| Minimap button | Separate `Minimap.lua` (UI layer) | LMTYAS_DB.minimap | Independent of the prompter |

## Standard Stack

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| Lua 5.1 + FrameXML (Forever 1.60.1, build 70959) | — | Everything | Project constraint: no libraries [VERIFIED: CLAUDE.md] |
| `WowScrollBoxList` + `CreateScrollBoxListLinearView` + `CreateDataProvider` | Blizzard_SharedXML | Story list | Native modern list; project mandates it [VERIFIED: wow-ui-source forever `Blizzard_SharedXML/Shared/Scroll/`] |
| `MinimalScrollBar` / `WowTrimScrollBar` | Blizzard_SharedXML | Scrollbar | Standard pairing via `ScrollUtil.InitScrollBoxListWithScrollBar` [VERIFIED: ScrollUtil.lua:137] |
| `ScrollingEditBoxTemplate` | Blizzard_SharedXML | Background sheet text (read-only trick) | Exists, has OnEnterPressed/OnEscapePressed callbacks [VERIFIED: ScrollTemplates.xml:21, ScrollTemplates.lua] |
| `StaticPopupDialogs` / `StaticPopup_Show` | Blizzard_StaticPopup | Restart confirm | Standard; Blizzard still defines dialogs with `OnAccept = function(dialog, data)` [VERIFIED: Keybindings.lua:12-23] |

### Supporting
| Item | Purpose | When to Use |
|------|---------|-------------|
| `PanelResizeButtonTemplate` (Blizzard) or a plain Button with `Interface\ChatFrame\UI-ChatIM-SizeGrabber-*` textures | Corner grip | `PanelResizeButtonTemplate` exists in SharedUIPanelTemplates.xml:1642 [VERIFIED]; a hand-made Button with the same textures and `StartSizing("BOTTOMRIGHT")` is equally fine and avoids depending on its mixin |
| `C_Timer.After` | Echo timeout only | Never in the send path (Phase 1 rule) |
| `C_RestrictedActions.GetAddOnRestrictionState(Enum.AddOnRestrictionType.Chat)` | Extra guarded pre-check | `Chat = 5`, `Active = 2` [VERIFIED: RestrictedActions*Documentation.lua] |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| ScrollBox list | `ScrollingMessageFrame` / one big FontString | Loses per-row click, per-row edit, variable state. Rejected. |
| StaticPopup confirm | Custom two-button frame | StaticPopup is simpler; own `StaticPopupDialogs["LMTYAS_RESTART"]` entry. Custom only if taint appears in-game. |
| `ScrollingEditBoxTemplate` for sheet | Plain EditBox inside `UIPanelScrollFrameTemplate` | Either works; the template is the modern path but its read-only behaviour needs in-game check |

**Installation:** none. No external packages; the "Package Legitimacy Audit" is not applicable (no packages recommended). Dev tooling already present: `.venv` with lupa (`tools/luatest.py`).

## Package Legitimacy Audit

No external packages are installed or recommended in this phase. `slopcheck` was not run. Packages removed: none. Packages flagged: none.

## Architecture Patterns

### System Architecture Diagram

```
 keybind / button click  (hardware event)
        |
        v
 LMTYAS_SendNext() --> Player.Next()
                          |  1. skip-notes already done (cursor always on sendable row or END)
                          |  2. row = playlist[cursor]; text = override[cursor] or row.text
                          |  3. register pending{seq,idx,kind,text,navGen}  (BEFORE the call)
                          v
                      Sender.Send(line)
                          | pre-checks: lockdown (guarded), Chat restriction (guarded)  --fail--> {ok=false, reason}
                          | blocked=false; pcall(C_ChatInfo.SendChatMessage / PerformEmote)
                          | ADDON_ACTION_BLOCKED (synchronous, arg1=="lmtyas") sets blocked=true inside the call
                          v
                      result {ok, sent, kind, reason}
                          |-- ok=false --> drop pending, cursor unchanged, fire SEND_FAILED
                          '-- ok=true  --> cursor -> next sendable (notes passed), clear override, fire CURSOR_CHANGED
                                           start echo timer (C_Timer.After, not a send)
 CHAT_MSG_SAY / CHAT_MSG_EMOTE (own guid, text match) --> confirm pending (FIFO), fire SEND_CONFIRMED
 echo timer fires, pending unconfirmed:
      cursor still == idx+1 and navGen unchanged --> rollback: cursor = idx, mark row red, SEND_FAILED(no_echo)
      otherwise                                   --> keep position, SEND_UNCONFIRMED (warn only)
 late echo after rollback and cursor still == idx --> advance again, status "arrived late"

 Player events (CURSOR_CHANGED, SEND_FAILED, SEND_CONFIRMED, STORY_LOADED, EDIT_CHANGED, RESUME_NOTICE)
        |
        v
 UI.lua: DataProvider(rows) + ScrollBox  <-- reflow on resize (FullUpdate), edit toggle, scroll to cursor
 Background sheet (child panel)        Minimap button      Window geometry -> LMTYAS_DB.ui
 Player -> LMTYAS_CharDB.resume {storyId, fp, index, kind, text}
```

### Recommended Project Structure
```
lmtyas/
├── Core.lua        # + pcall-wrapped listeners (WR-04)
├── DB.lua          # + LMTYAS_CharDB defensive init, ui geometry defaults
├── Story.lua       # + Split, BuildPlaylist, Fingerprint, background validation
├── Stories/Starter.lua   # + background sheet
├── Sender.lua      # + guarded pre-checks, blocked-flag bracket, textOverride arg
├── Player.lua      # + Prev/Skip/JumpTo/Restart/Edit/pending/rollback/resume
├── UI.lua          # window, list, buttons (may split: UI_List.lua, UI_Sheet.lua)
├── Minimap.lua     # native minimap button
├── Entry.lua       # globals for bindings, copy
└── Bindings.xml    # + LMTYAS_PREV, LMTYAS_SKIP, LMTYAS_RESTART, category fix
```
New files must be added to `lmtyas.toc` (build.py derives the zip allowlist from the TOC, so no build.py change is needed beyond that [VERIFIED: tools/build.py reads TOC]) and `tools/check_static.py` may need to know of them (check it).

### Pattern 1: Playlist (flat rows incl. splits), cursor always on a sendable row
**What:** `Story.BuildPlaylist(story)` returns rows `{ kind, text|token, src = original line index, part, parts, split = bool }`. Over-limit say/emote lines are replaced by N rows (`part = 1..N`). Notes are rows too. Player cursor `index` is a playlist index in `1..#rows+1` (`#rows+1` = finished) and always points to a sendable row (say/emote/anim) or to the end.
**Cursor helpers (pure, test first):**
- `nextSendable(i)` = first j > i with kind ~= "note" else `#rows+1`
- `prevSendable(i)` = last j < i with kind ~= "note" else nil
- `Load`: `index = nextSendable(0)`.
- `Next`: send row `index`; on ok `index = nextSendable(index)`.
- `Prev`: `index = prevSendable(index)` (from finished: last sendable); if nil, no-op with status "Already at the first line".
- `Skip`: `index = nextSendable(index)` without sending (no hardware event needed).
- `JumpTo(i)`: if row is note then `nextSendable(i)`, and if that is END use `prevSendable(i)`; else `i`.
- `Restart`: `index = nextSendable(0)`, clear overrides and pending-rollback state.
Every manual navigation increments `navGen` (see Pattern 3).

**Note visibility pitfall:** with auto-pass, a note sitting directly before the cursor is "behind" the cursor and would be dimmed and may scroll out above the one-third anchor, yet it is the stage direction the teller must read before the next line (e.g. "Pause here and let the fire crackle."). Recommendation: render a note as dimmed only when a sendable row after it has already been passed; scroll anchor = first row of the contiguous note run immediately preceding the cursor (not the cursor row itself). Planner: put this in the UI plan and the UAT.

### Pattern 2: UTF-8 / word-boundary split (pure Lua 5.1)
**What:** byte-scan, no external library. Continuation bytes are `0x80-0xBF`.
```lua
-- Source: standard UTF-8 structure; verify with tests incl. 2/3/4-byte chars at the cut point
local MAX = 255
local function isCont(b) return b and b >= 0x80 and b <= 0xBF end

function Story.Split(text, max)
  max = max or MAX
  local parts = {}
  text = Story.Sanitize(text)
  while #text > max do
    local cut = max                       -- candidate: keep bytes 1..cut
    while cut > 0 and isCont(text:byte(cut + 1)) do cut = cut - 1 end  -- never split inside a char
    -- prefer last ASCII space in the back half of the window
    local space
    for i = cut, math.floor(max / 2), -1 do
      if text:byte(i) == 32 then space = i; break end
    end
    if space then cut = space - 1 end
    if cut < 1 then cut = max; while cut > 0 and isCont(text:byte(cut + 1)) do cut = cut - 1 end end
    parts[#parts + 1] = (text:sub(1, cut):gsub("%s+$", ""))
    text = (text:sub(cut + 1):gsub("^%s+", ""))
  end
  if text ~= "" then parts[#parts + 1] = text end
  return parts
end
```
Notes: guarantee progress (cut >= 1) and no empty parts; a single token longer than 255 bytes falls back to a hard UTF-8-safe cut. Trailing/leading whitespace trimmed. A line of exactly 255 bytes is not split. The 255 limit applies to the text the addon passes; the server-added emote name prefix is not counted [ASSUMED]. Add a test with 4-byte emoji-range and 2-byte Swedish characters straddling byte 255.

### Pattern 3: Pending sends, echo matching, rollback (answers D-17)
**Send bracket (Sender):**
```lua
-- in Sender.lua; handler registered via ns.RegisterEvent
local inSend, blockedDuringSend = false, false
ns.RegisterEvent("ADDON_ACTION_BLOCKED", function(_, addon)
  if inSend and addon == "lmtyas" then blockedDuringSend = true end
end)
-- in Send(): inSend, blockedDuringSend = true, false
--   local pok, err = pcall(C_ChatInfo.SendChatMessage, text, chatType)
--   inSend = false
--   if blockedDuringSend then return {ok=false, sent=false, kind=kind, reason="blocked"} end
```
`ADDON_ACTION_BLOCKED` payload is `isTainted (cstring), function (cstring)`; the Phase 1 probe saw `lmtyas` and `UNKNOWN()`, so match on the addon name and the in-send flag, never on the function string. It is declared `SynchronousEvent = true`, so it fires inside the call [VERIFIED: RestrictedActionsDocumentation.lua:77-86]. The "synchronous = fires before pcall returns" reading is consistent with probe timings (0.01 s) but not directly probed with the flag pattern: add it to the in-game test list [ASSUMED for exact ordering].

**Pending queue (Player):**
- Before calling Sender for say/emote rows, create `pending = {seq, idx, kind, text (final sanitized text), navGen, t = GetTime(), state = "waiting"}` and append to a FIFO list. Register it BEFORE the call, because the own echo could in principle be dispatched synchronously; drop it if the result is not ok.
- Anim rows create no pending (no echo signal).
- **Echo handler** (`CHAT_MSG_SAY`, `CHAT_MSG_EMOTE`): arg1 text, arg12 guid. Guard: `if issecretvalue and (issecretvalue(text) or issecretvalue(guid)) then return end` (the events are `SecretInChatMessagingLockdown` [VERIFIED: ChatInfoDocumentation.lua]). Accept only `guid == UnitGUID("player")` (fallback to name compare only if the guid is unavailable; Phase 1 saw both work). Confirm the oldest waiting pending with the same kind and `text == pending.text`; if none has equal text, confirm the oldest waiting pending of that kind (server may normalise whitespace) and count it in a debug counter. EMOTE echo text carries no name or asterisks (probe #5), so compare against the stored text, not the display text.
- **Timeout:** `C_Timer.After(1.5, fn)` per pending (observed max echo 0.56 s; D-16 said "about 1 s"; 1.5 s keeps false rollbacks rare on a laggy realm while still feeling immediate). Make it a named constant `ECHO_TIMEOUT`. A false rollback costs a duplicate sentence, a missed rollback costs a skipped sentence, so lean generous.
- **On timeout** for a still-waiting pending `p`:
  - Rollback only if `cursor == nextSendable(p.idx)` (no further presses) and `p.navGen == navGen` (no Prev/Skip/Jump/Restart/Load since). Then `cursor = p.idx`, `p.state = "rolledBack"`, mark row `failed`, fire `SEND_FAILED` with reason `no_echo`. Pending later than `p` that are still waiting are also dropped (cursor moved back past them cannot happen: they imply the cursor is beyond `p`, so the first condition already fails).
  - Otherwise do not move the cursor (the teller has moved on; rewinding would reorder the story). Mark row `unconfirmed` and show "Line N may not have been sent".
- **Late echo** for a `rolledBack` pending while `cursor == p.idx` and `navGen` unchanged: advance again, clear the red state, status "Line N arrived late". If the teller has already re-pressed (a duplicate is possible), just clear the red state.
- Clear all pending on Load/Restart; manual navigation bumps `navGen` but leaves pending so status can still be reported.
- Timers never send anything, so the Phase 1 "no timers in the send path" rule holds. The test stub currently sets `timersForbidden = true`; specs for this logic must set it to false (`WowStub.timersForbidden = false` then `WowStub.RunTimers()`), and one spec must assert that `Sender.Send` itself never schedules a timer.

**Pre-checks before the call (all guarded, fail without advancing):**
```lua
local function chatBlockedReason()
  if C_ChatInfo and C_ChatInfo.InChatMessagingLockdown then
    local ok, v = pcall(C_ChatInfo.InChatMessagingLockdown)
    if ok and v then return "lockdown" end
  end
  if C_RestrictedActions and C_RestrictedActions.GetAddOnRestrictionState
     and Enum and Enum.AddOnRestrictionType and Enum.AddOnRestrictionState then
    local ok, s = pcall(C_RestrictedActions.GetAddOnRestrictionState, Enum.AddOnRestrictionType.Chat)
    if ok and s == Enum.AddOnRestrictionState.Active then return "restricted" end
  end
end
```
The second check is optional hardening: whether `Chat` restriction ever becomes Active in the campfire scenario is unverified [ASSUMED useful]; keep it guarded so an absent API cannot throw (WR-03).

### Pattern 4: Variable-height wrapped rows in a ScrollBox
```lua
-- Source: Blizzard_SharedXML/Shared/Scroll/ScrollBoxListView.lua (SetElementInitializer docs),
--         ScrollBoxLinearView.lua (SetElementExtentCalculator, CalculateExtents)
local scrollBox = CreateFrame("Frame", nil, frame, "WowScrollBoxList")
local scrollBar = CreateFrame("EventFrame", nil, frame, "MinimalScrollBar")
local view = CreateScrollBoxListLinearView(0, 0, 0, 0, 2)          -- top,bottom,left,right,spacing
view:SetElementInitializer("Button", function(row, data)
  if not row.created then row.created = true; BuildRow(row) end  -- one-time FontStrings etc.
  PopulateRow(row, data)                                          -- reads Player state each time
end)
view:SetElementExtentCalculator(function(dataIndex, data)
  measure:SetWidth(rowTextWidth())            -- hidden FontString with the same font object
  measure:SetText(DisplayText(data))
  return math.max(MIN_ROW, measure:GetStringHeight() + PAD)     -- plus edit-mode height if data.editing
end)
ScrollUtil.InitScrollBoxListWithScrollBar(scrollBox, scrollBar, view)
scrollBox:SetDataProvider(CreateDataProvider(rows))
-- after sizing ends or edit toggles:  scrollBox:FullUpdate(ScrollBoxConstants.UpdateImmediately)
-- state change only (cursor moved):   scrollBox:ReinitializeFrames()
-- scroll so current row sits 1/3 from top:
scrollBox:ScrollToElementDataIndex(idx, 0.33, 0, ScrollBoxConstants.NoScrollInterpolation)
```
Verified mechanics: `RecalculateExtent` recomputes every extent through the calculator on each `FullUpdate` [VERIFIED: ScrollBoxLinearView.lua:219-236]; `ScrollToOffsetWithAdjustment` places the element at `alignment` fraction of the viewport, so `0.33` gives the one-third anchor (`AlignBegin=0, AlignCenter=0.5, AlignEnd=1`) [VERIFIED: ScrollBox.lua:12-22, 415-418]; `ReinitializeFrames` re-runs initializers on visible rows [VERIFIED: ScrollBoxListView.lua:449]; `SetElementInitializer("Button", fn)` accepts a plain frame type, so no XML template is needed [VERIFIED: ScrollBoxListView.lua doc comment]. `ScrollToElementDataIndex` does nothing useful while the frame is hidden or zero-sized: re-scroll in the frame's `OnShow`.

**Resize handling:** `OnSizeChanged` fires continuously while dragging. Do not rebuild per event. During the drag let the ScrollBox's own layout run; on `OnMouseUp` of the grip (after `StopMovingOrSizing`) call `FullUpdate(UpdateImmediately)` and save geometry. (A throttled `C_Timer`-based update during drag is optional polish.)

### Pattern 5: Resizable window + persisted geometry
```lua
frame:SetResizable(true)
frame:SetResizeBounds(360, 240)             -- min w,h; max optional [VERIFIED: SimpleFrameAPIDocumentation.lua:1447]
grip:SetScript("OnMouseDown", function() frame:StartSizing("BOTTOMRIGHT") end)
grip:SetScript("OnMouseUp", function()
  frame:StopMovingOrSizing(); saveGeometry(); scrollBox:FullUpdate(ScrollBoxConstants.UpdateImmediately)
end)
-- saveGeometry: local p, _, rp, x, y = frame:GetPoint(1); db.ui = {point=p, relPoint=rp, x=x, y=y, w=frame:GetWidth(), h=frame:GetHeight()}
-- restore (in DB_READY): validate every field type, clamp w/h to bounds, fall back to defaults; frame:ClearAllPoints(); SetPoint(...)
```
Also save after the existing `OnDragStop` move. `StartSizing` is used by Blizzard (`FloatingChatFrame.xml:478`, `DamageMeterSessionWindow.lua:535`) [VERIFIED]. Restore geometry on `DB_READY`, never at file scope. Keep `SetClampedToScreen(true)`; validate that a restored size is not larger than `UIParent`.

### Pattern 6: Inline edit (D-09..D-11)
- Plain multi-line `EditBox` created inside the row (`CreateFrame("EditBox", nil, row)` with `SetMultiLine(true)`, `SetAutoFocus(false)`, font object, `SetMaxBytes(255)`), not a `ScrollingEditBoxTemplate`: row height is controlled by the calculator, so give the edit state a fixed extent (for example 4 lines) while editing.
- `OnEnterPressed` fires for multi-line edit boxes (Blizzard's own ScrollingEditBoxMixin relies on it, ScrollTemplates.lua:231) [VERIFIED]. Commit there, then `Sanitize` the text, which also strips any newline (control byte). An empty result cancels the edit.
- `OnEscapePressed` cancels and `ClearFocus()`. Esc is consumed by the focused edit box, so the main window does not close (it sits in `UISpecialFrames`) [ASSUMED standard behaviour; verify in-game].
- `SetMaxBytes(255)` keeps overrides within the limit so overrides never need splitting. It counts bytes [ASSUMED from the name; verify with a multi-byte character].
- Live counter: update in `OnTextChanged` using `#text`; orange from 200, red at 255.
- Override map keyed by playlist index; Player passes `{kind=row.kind, text=override}` to Sender, clears the entry on a successful send, restart and story switch. Overrides are in-memory only (D-10/D-20). Because the override is keyed by playlist row, editing a split part edits that part only.
- Editing changes row extent, so call `FullUpdate` on toggle. Disable the Send keybind? No: sending while editing is allowed and must use the committed override; cancel an open edit when Send is pressed (planner: define as "commit-if-nonempty then send" or "cancel then send", choose cancel for safety).

### Pattern 7: Read-only, selectable sheet text (D-15)
There is no `SetReadOnly` in the API docs [VERIFIED: grep of the documentation tables]. Use the standard trick: keep the full text in an upvalue, and in `OnTextChanged(self, userInput)` do `if userInput then self:SetText(full) end`; also `SetAutoFocus(false)`; selection and Ctrl+C still work. Escape `|` as `||` when setting text (control escapes would otherwise render as codes) and keep headings plain (for example `== Names ==`) so copied text carries no color codes. Put the EditBox in a `ScrollingEditBoxTemplate` (`CreateFrame("Frame", nil, panel, "ScrollingEditBoxTemplate")`, access `.ScrollBox.EditBox`) plus `MinimalScrollBar`, or in the older `UIPanelScrollFrameTemplate`; either way verify scrolling + selection in-game [ASSUMED].
Docking: anchor `sheet:SetPoint("TOPLEFT", frame, "TOPRIGHT", 2, 0)` (and BOTTOMLEFT to BOTTOMRIGHT). The main frame's `SetClampedToScreen` ignores the child, so when the prompter is near the right screen edge flip the sheet to the left side (check `frame:GetRight() + sheetW > UIParent:GetRight()` when opening and after moves). Make the sheet a child of the prompter so hiding the prompter (Esc, toggle) hides it; do not add it to `UISpecialFrames` (Esc would close both anyway). Remember the open/closed state of the sheet in `LMTYAS_DB.ui`.

### Pattern 8: Resume and fingerprint (PLAY-05)
```lua
-- 32-bit polynomial hash, pure arithmetic (no bit library needed; safe under lupa's Lua 5.1)
function Story.Fingerprint(lines)  -- over original story lines, not the playlist (splits are derived)
  local h = 5381
  for _, l in ipairs(lines) do
    local s = (l.kind or "?") .. "\1" .. (l.token or "") .. "\1" .. (l.text or "") .. "\2"
    for i = 1, #s do h = (h * 33 + s:byte(i)) % 4294967296 end
  end
  return h
end
```
`h * 33 + 255` stays far below 2^53, so doubles are exact. Store in `LMTYAS_CharDB.resume = { storyId, fp, index (playlist), kind, text, total }` on every cursor change (cheap table writes; no logout hook needed). Untrusted-shape checks on load (types, `index` integer within range).
On load: same fp and `index` in range -> resume silently. Fingerprint mismatch -> search the new playlist for the first row with identical `kind` and `text` at or nearest the old index; found -> resume there with `Story was updated — resumed at line N`; not found -> first sendable row with `Story changed — starting from the beginning`. Missing story id -> start at the default story silently. Fire `RESUME_NOTICE` so UI shows the message in the status line (not a print, unless the window is hidden: then print once).
Window shown state: save on explicit Show/Hide only and ignore `OnHide` after `PLAYER_LOGOUT` (set a `loggingOut` flag in a `PLAYER_LOGOUT` handler) so a teardown hide at reload does not overwrite `shown = true` [ASSUMED teardown behaviour; low cost guard]. Restore on `DB_READY` (or `PLAYER_LOGIN`).
TOC: add `## SavedVariablesPerCharacter: LMTYAS_CharDB`; initialise it defensively in `DB:Init` and add the global to `.luacheckrc`. `SavedVariablesPerCharacter` is loaded before `ADDON_LOADED` like the account table [CITED: warcraft.wiki.gg/wiki/TOC_format, STACK.md].

### Pattern 9: Bindings header (folded todo)
The Keybindings UI builds its sections from `GetBinding(i)` which returns `action, category, binding1, binding2`; sections are keyed by the category string, resolved through `_G[category]` if it is a global string [VERIFIED: Blizzard_SettingsDefinitions_Frame/Keybindings.lua:220-262]. Blizzard's own `Bindings.xml` (Blizzard_Commentator) puts `category="BINDING_HEADER_COMMENTATOR"` on every binding [VERIFIED]. The wiki documents `header` but not `category` [CITED: warcraft.wiki.gg/wiki/Bindings.xml], and Phase 1 used only `header`, matching the owner's "no visible header" report. Prescription:
```xml
<Binding name="LMTYAS_TOGGLE"       category="BINDING_HEADER_LMTYAS" header="LMTYAS">LMTYAS_Toggle()</Binding>
<Binding name="LMTYAS_SEND_NEXT"    category="BINDING_HEADER_LMTYAS">LMTYAS_SendNext()</Binding>
<Binding name="LMTYAS_PREV"         category="BINDING_HEADER_LMTYAS">LMTYAS_Prev()</Binding>
<Binding name="LMTYAS_SKIP"         category="BINDING_HEADER_LMTYAS">LMTYAS_Skip()</Binding>
<Binding name="LMTYAS_RESTART"      category="BINDING_HEADER_LMTYAS">LMTYAS_Restart()</Binding>
```
Keep `BINDING_HEADER_LMTYAS = "Let Me Tell You A Story"` as a global string (resolved for the section title) and add `BINDING_NAME_*` for each new binding; add the new globals to `.luacheckrc`. In-game verification is still required (human step) [MEDIUM]. Keep the probe bindings inside the `@do-not-package@` block and give them the same category in dev builds.

### Pattern 10: Native minimap button (folded todo)
Plain `Button` named `LMTYASMinimapButton`, parent `Minimap`, 31x31, `RegisterForDrag("LeftButton")`, position stored as an angle in `LMTYAS_DB.minimap.pos` (default ~225), placed on the minimap edge by `x = cos(a) * r, y = sin(a) * r` relative to `Minimap` centre using `Minimap:GetWidth()/2 + 5`. Left-click toggles the prompter, drag updates the angle from the cursor position (`GetCursorPosition()` divided by `Minimap:GetEffectiveScale()`). Use `Interface\Icons\INV_Misc_Book_09` (already the TOC icon) with the standard tracking-border texture. Collector compatibility: collectors that handle "anonymous" buttons scan Minimap children; OneForAll states it supports non-LibDBIcon buttons and persists raw pixel coordinates for them [CITED: curseforge.com/wow/addons/one-for-all-midnight-updated changelog via search], other collectors scan minimap child frames (Button Collector labels them "[No Lib]"). The exact detection rule of the owner's collector is not public in the sources found [LOW]: keep the button a direct child of `Minimap`, a real `Button`, with a stable global name, and test with OneForAll in-game. Add a `Settings`/slash option to hide it (`/lmtyas minimap`). The Forever minimap was reskinned in 1.60.1 [CITED: STACK.md]; do not assume the square/round shape global exists (`GetMinimapShape` may be nil): default to round [ASSUMED].

### Anti-Patterns to Avoid
- **Per-row `GetStringHeight` on live row frames to size rows:** rows are pooled; use a dedicated hidden measuring FontString in the calculator.
- **Rebuilding the DataProvider on every press:** rows are static; only `ReinitializeFrames` + scroll on cursor change. Rebuild only on story load/restart.
- **Reading cursor state inside rows without invalidation:** row visuals derive from Player state; call `ReinitializeFrames` on `CURSOR_CHANGED`/`SEND_FAILED`.
- **Matching `ADDON_ACTION_BLOCKED` without the in-send flag:** any blocked lmtyas action elsewhere would roll back a line.
- **Using `C_Timer` or `OnUpdate` to send, retry, or to "auto-resend" a rolled-back line.**
- **Sending notes through Sender:** Player must never call Sender for notes (Phase 1 did via `Sender.Send` returning ok for notes; remove that path and its Copy "Continue").
- **Anchoring to Blizzard unit/minimap-frame internals or reading `GetFrameStrata` of Blizzard frames** [CITED: CLAUDE.md].

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Scrolling list with pooling and scrollbar | Custom frame pool + OnMouseWheel | `WowScrollBoxList` + `MinimalScrollBar` | Pooling, extent, scroll math verified in wow-ui-source |
| Scroll position to anchor a row | Manual offset arithmetic | `ScrollToElementDataIndex(idx, 0.33, ...)` | Alignment math already implemented |
| Confirm dialog | Custom modal frame | `StaticPopupDialogs["LMTYAS_RESTART"]` + `StaticPopup_Show` | Standard, handles Esc/Enter |
| Window resizing | Manual mouse tracking | `SetResizable` / `SetResizeBounds` / `StartSizing` | Native, clamps to bounds |
| Settings/keybind UI | Custom key capture | `Bindings.xml` with category | Native Keybindings UI |
| Minimap-edge position math beyond cos/sin | Complex shape handling | Round only | Forever skin; keep it small |
| JSON/serialization | — | Not needed this phase | Story stays Lua tables |

**Key insight:** every hard UI problem in this phase has a Blizzard native solution; the custom code that remains is the cursor/pending state machine and the UTF-8 splitter, both pure and unit-testable with the existing lupa harness.

## Runtime State Inventory

Not a rename/refactor phase, but it changes saved-data shape:

| Category | Items Found | Action Required |
|----------|-------------|------------------|
| Stored data | `LMTYAS_DB` schema 1 (Phase 1 wrote only `schema`; probe code in dev builds wrote probe markers). No `LMTYAS_CharDB` exists yet | Code edit: new optional fields `ui`, `minimap` in `LMTYAS_DB`; new `LMTYAS_CharDB`. No migration; no schema bump (fields are additive, DB.lua only compares `schema`) |
| Live service config | None - verified: addon has no external services | None |
| OS-registered state | None - verified | None |
| Secrets/env vars | None | None |
| Build artifacts | `dist/` zips from Phase 1 are stale after TOC change | Rebuild with `tools/build.py`; new SavedVariablesPerCharacter requires a client restart (TOC change) |

## Common Pitfalls

### Pitfall 1: Echo arrives for a rolled-back line, causing a duplicate or skipped sentence
**What goes wrong:** timeout rolls back, the late echo shows the line was said, teller re-sends and repeats it.
**How to avoid:** late-echo recovery (Pattern 3); generous timeout (1.5 s); red state text says "may not have been sent" wording where uncertain; rollback only when the cursor is still right after the failed line.
**Warning signs:** red rows on a healthy connection; status flicker on high latency.

### Pitfall 2: Secret values in chat events
**What goes wrong:** comparing a secret `text`/`guid` errors or is meaningless.
**How to avoid:** `issecretvalue` guard before any comparison (the events carry `SecretInChatMessagingLockdown`) and never act when secret; in lockdown the pre-check has already blocked sending anyway.

### Pitfall 3: Listener failure silences the rest of the chain (WR-04)
**How to avoid:** call every `ns.Events` listener and every WoW event handler through `xpcall(fn, geterrorhandler())`-style wrapper in Core.lua. In `wowstub.lua` add `geterrorhandler` returning a function that records errors into `WowStub.errors`, and make each spec assert `#WowStub.errors == 0`, otherwise wrapped failures would silently pass tests.

### Pitfall 4: Row height wrong after resize or toggling edit
**How to avoid:** `FullUpdate(UpdateImmediately)` after sizing stops, after edit toggle, after a sheet toggle (the list width does not change if the sheet is docked outside, so only grip and edit require it).
**Warning signs:** overlapping or clipped wrapped rows.

### Pitfall 5: Scroll anchor fails when hidden or at load
**How to avoid:** call scroll in `OnShow` and after `SetDataProvider`; guard `ScrollToElementDataIndex` returning without effect when `GetVisibleExtent()` is 0.

### Pitfall 6: Empty or bad stories (WR-02)
**How to avoid:** `Validate` must reject a story with no sendable row (all notes or empty). `UI:Render` must tolerate `state.line == nil` (finished/empty). Test with an all-notes story and an empty one.

### Pitfall 7: Validator accepts `background` shapes that break the sheet
**How to avoid:** optional field; if present must be a list of tables with string `heading` and non-empty string `text`; reject on shape errors (bundled content) and cap total size (for example 20 KB) to keep the EditBox cheap. Stay on schema 1.

### Pitfall 8: Long single token or multi-byte at the cut
Covered by Pattern 2 tests. Also strip `|` and control bytes before measuring byte length; splitting must happen after Sanitize.

### Pitfall 9: Esc and focus handling
Esc with a focused row EditBox must cancel the edit, not close the window; with the sheet open Esc closes the whole prompter (sheet is its child). In-game verify.

### Pitfall 10: Restart confirm via keybind while hidden
`LMTYAS_Restart()` when the window is hidden: still show the StaticPopup (it is independent of the prompter) or restart silently? Decision for the plan: show the popup in both cases (D-05 says it applies to the keybind).

### Pitfall 11: TOC change not picked up
Adding `SavedVariablesPerCharacter` and files requires a full client restart, not `/reload` [CITED: CLAUDE.md dev commands].

## Code Examples

### Own-echo handler skeleton (Player or a small Echo module)
```lua
local function onEcho(event, text, _, _, _, _, _, _, _, _, _, _, guid)
  if issecretvalue and (issecretvalue(text) or issecretvalue(guid)) then return end
  if guid ~= UnitGUID("player") then return end
  local kind = (event == "CHAT_MSG_SAY") and "say" or "emote"
  Player.ConfirmEcho(kind, text)      -- pure function; unit-tested
end
ns.RegisterEvent("CHAT_MSG_SAY", onEcho)
ns.RegisterEvent("CHAT_MSG_EMOTE", onEcho)
```
Payload order per docs: `text, playerName, languageName, channelName, playerName2, specialFlags, zoneChannelID, channelIndex, channelBaseName, languageID, lineID, guid, ...` so `guid` is the 12th payload value (after the event name argument that `ns.RegisterEvent` passes first) [VERIFIED: ChatInfoDocumentation.lua:2398-2420]. Check that `CHAT_MSG_EMOTE` has the same layout.

### Restart confirm
```lua
StaticPopupDialogs["LMTYAS_RESTART"] = {
  text = "Restart from line 1?", button1 = YES, button2 = NO,
  OnAccept = function() ns.Player:Restart() end,
  timeout = 0, whileDead = true, hideOnEscape = true,
}
function LMTYAS_Restart()
  local s = ns.Player:State()
  if s.storyId and s.index > s.firstSendable and not s.finished then StaticPopup_Show("LMTYAS_RESTART")
  else ns.Player:Restart() end
end
```
Blizzard's own dialog definitions use the same fields (`text`, `button1`, `button2`, `OnAccept(dialog, data)`, `timeout`, `whileDead`) [VERIFIED: Keybindings.lua:12-23]. `YES`/`NO` are standard globals [ASSUMED present on Forever].

### Row display
Reuse `Story.BadgeFor` and `Story.DisplayText`; extend `DisplayText` to accept the override text and append `(i/n)` for split rows. Colours: current = `NORMAL_FONT_COLOR` (gold), passed = dimmed `GRAY_FONT_COLOR`, upcoming = `HIGHLIGHT_FONT_COLOR`, notes = grey + italic font object (for example `GameFontDisable` or a Font created with `CreateFont` copying `GameFontHighlight` and an italic-capable font file) [ASSUMED: stock fonts have no italic; use grey + `NOTE` badge, and treat true italics as optional polish].

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| `FauxScrollFrame`, `HybridScrollFrame` | ScrollBox + DataProvider | 10.0 | Project mandates; `HybridScrollFrame.lua` still ships but is legacy |
| `SendChatMessage` global | `C_ChatInfo.SendChatMessage` | 11.2.0 | Already used |
| `UIDropDownMenu` | `MenuUtil` | 11.0 | Not needed this phase |
| Global `SetResizeBounds` precursors (`SetMinResize`) | `Frame:SetResizeBounds` | 10.0 | Use `SetResizeBounds` only |
| Header-only `Bindings.xml` | `category` attribute drives section | Forever/12.x settings UI | Fixes missing header |

**Deprecated/outdated:** `SetMinResize/SetMaxResize` (use `SetResizeBounds`), `InterfaceOptions_*`, `UIDropDownMenu_*`.

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | `ADDON_ACTION_BLOCKED` fires before `pcall(SendChatMessage)` returns (synchronous), so the in-send flag works | Pattern 3 | If it arrives later, the backstop timeout still rolls back but without the fast reason; flag logic must be verified in-game |
| A2 | Server-added emote name prefix does not count toward the 255-byte limit | Pattern 2 | Emote lines near 255 could be rejected; mitigate by an optional safety margin (for example 250 for emotes) |
| A3 | `EditBox:SetMaxBytes(255)` counts bytes, multi-byte safe | Pattern 6 | An override could exceed 255; add a final `#text` check and split or refuse on commit |
| A4 | Esc in a focused EditBox is consumed and does not close the `UISpecialFrames` window | Pattern 6 | Edit cancel might close the prompter; verify in-game |
| A5 | OnHide may fire during logout/reload teardown | Pattern 8 | Guarded by `PLAYER_LOGOUT` flag anyway |
| A6 | Own echo text equals sent sanitized text for SAY (verified for EMOTE in probe #5 only as no-name) | Pattern 3 | Fallback FIFO match covers it |
| A7 | `ScrollingEditBoxTemplate` EditBox supports the text-revert read-only trick and selection/copy | Pattern 7 | Fall back to `UIPanelScrollFrameTemplate` + EditBox |
| A8 | Minimap collectors (OneForAll) will pick up a named Button child of `Minimap` | Pattern 10 | Owner may need the compartment entry only; verify with the owner's collector |
| A9 | Stock fonts lack italics | Row display | Cosmetic only |
| A10 | `Chat` AddOnRestrictionState is a useful pre-check outdoors campfire scenario | Pattern 3 | Harmless if never Active |
| A11 | Message text sent on Forever is limited to 255 bytes and over-limit text is truncated or rejected (STACK.md says "re-test on Forever") | Pattern 2 | Splitting is the safe choice regardless |
| A12 | `YES`/`NO` globals and `StaticPopupDialogs` fields (`whileDead`, `hideOnEscape`) work for addon dialogs on 1.60.1 | Code Examples | Confirm popup shows; fallback custom frame |

## Open Questions (RESOLVED)

1. **Does the client drop or truncate over-255-byte text silently?** Irrelevant to the design (we always split) but worth one in-game test of a 256-byte string to document behaviour.
   - RESOLVED: Not needed for the design. Every say/emote line over 255 bytes is split at load (D-21, plan 02-01 `Story.Split`/`Story.BuildPlaylist`) and an edit over 255 bytes is refused (plan 02-04), so no over-limit string is ever sent. 02-09 UAT steps 5 and 7 confirm split parts arrive without broken characters.
2. **Echo timeout under real latency.** 1.5 s chosen from probe data (max 0.56 s). Revisit after the campfire UAT; make the constant easy to change.
   - RESOLVED: Plan 02-07 ships `ns.Echo.ECHO_TIMEOUT = 1.5` as a single named constant in Echo.lua; 02-09 UAT step 4 checks that no row turns red/orange during a normal telling (no false rollbacks). Tuning after UAT is a one-line change.
3. **Does a restriction-induced drop (instance, M+) produce `ADDON_ACTION_BLOCKED` or silence?** Untested (probe: only hardware-event-less sends were blocked). The pre-check plus echo backstop cover both outcomes.
   - RESOLVED: Both outcomes are handled without knowing which one occurs: plan 02-06 adds the lockdown pre-check and synchronous `ADDON_ACTION_BLOCKED` handling, plan 02-07 adds the echo-timeout backstop that rolls the cursor back on silent drops. 02-09 UAT step 9 exercises the blocked path.
4. **Where does the Keybindings UI place `category="BINDING_HEADER_LMTYAS"`** (own section vs under "AddOns")? Human verify.
   - RESOLVED: Plan 02-02 uses `category="BINDING_HEADER_LMTYAS"` per the forever UI source; placement is confirmed in 02-09 UAT step 2.
5. **Notes preceding the cursor:** the recommended "keep the last note run undimmed" is a UX choice for the owner to confirm.
   - RESOLVED: Owner locked it as D-07a in 02-CONTEXT.md (note run before the cursor stays undimmed, auto-scroll anchors on its first row); implemented in plan 02-01 (`Player.RowPhase`, `leadStart`) and checked in 02-09 UAT step 4.
6. **Starter background text** is drafted by Claude; owner reviews (originality requirement: original text only).
   - RESOLVED: Plan 02-03 drafts the starter background; the owner approves or corrects it in 02-09 UAT step 8 (corrections applied to Stories/Starter.lua in that task).

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Python + `.venv` + lupa | Offline tests (`tools/luatest.py`) | yes | `6 specs, 0 failures` baseline | — |
| luacheck | Lint | not on PATH locally | — | CI action or skip locally (STACK.md: CI covers it) |
| WoW Forever client 1.60.1 | Human verification (bindings header, Esc behaviour, echo timing, minimap collector, sheet copy) | owner machine | build 70959 | None; list as manual UAT items |
| Gethe/wow-ui-source `forever` | API verification | cloned shallow to scratchpad | 1.60.1.70959 | warcraft.wiki.gg |

**Missing with no fallback:** none blocks coding; UAT needs the owner's client.

## Security Domain

Local single-player addon, no network. Applicable concerns:

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V5 Input validation | yes | `Story.Sanitize` (strip `\|` and control bytes), anim token whitelist, shape checks on SavedVariables and `background`, size caps |
| V2/V3/V4/V6 | no | No auth, sessions, access control or crypto |

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| Hand-edited SavedVariables with wrong types | Tampering | Type/range validation on every read (`resume`, `ui`, `minimap`) |
| `\|` escape sequences in story or background text (hyperlink/texture injection into chat or UI) | Tampering | Sanitize before send; escape `\|` as `\|\|` when displaying in EditBoxes/FontStrings |
| Automation or burst sending (policy) | — | One chat action per hardware event; timers only for rollback, never to send |

## Sources

### Primary (HIGH confidence)
- Gethe/wow-ui-source branch `forever`, version.txt `1.60.1.70959` (shallow clone): `Blizzard_SharedXML/Shared/Scroll/{ScrollBox,ScrollBoxLinearView,ScrollBoxListView,ScrollUtil,ScrollTemplates}.lua/.xml`; `Blizzard_APIDocumentationGenerated/{ChatInfo,RestrictedActions,RestrictedActionsConstants,SimpleFrameAPI,SimpleEditBoxAPI}Documentation.lua`; `Blizzard_SettingsDefinitions_Frame/Keybindings.lua`; `Blizzard_Commentator/Bindings.xml`; `Blizzard_SharedXML/Mainline/SharedUIPanelTemplates.xml`; `Blizzard_StaticPopup/SharedDialogDefs.lua`
- Project files: Phase 1 source, 01-PROBE-REPORT.md (Send Design Contract), 01-REVIEW.md, 02-CONTEXT.md, CLAUDE.md

### Secondary (MEDIUM confidence)
- https://warcraft.wiki.gg/wiki/Bindings.xml (documents `header`, not `category`)
- .planning/research/STACK.md (project research, cites warcraft.wiki.gg Patch 1.60.1 API changes)

### Tertiary (LOW confidence)
- https://www.curseforge.com/wow/addons/one-for-all-midnight-updated and other collector pages (search snippets only; detection internals not public)

## Metadata

**Confidence breakdown:**
- Standard stack / ScrollBox / resize / popup APIs: HIGH (read in the forever source)
- Send-failure design: MEDIUM (synchronous event verified in docs; ordering and non-event drop modes need in-game tests)
- Keybinding header fix: MEDIUM (UI source confirms `category`, needs in-game check)
- Minimap collector compatibility: LOW-MEDIUM
- Edit/Esc/read-only behaviours: MEDIUM (standard patterns, unverified on Forever)

**Research date:** 2026-11-20
**Valid until:** ~2026-12-20 (re-check if Forever ships a patch beyond 1.60.1.70959)
