# Pitfalls Research

**Domain:** WoW: Forever roleplay storytelling addon (Lua/FrameXML, retail 12.x-based client, Interface 16001, CurseForge release)
**Researched:** 2026-11-19
**Confidence:** MEDIUM overall. Chat API rules are HIGH (Warcraft Wiki API pages). Forever-specific packaging is MEDIUM because the client is new and the beta notes say "may change before release". Policy details are MEDIUM because the official text is from 2009 and was not re-fetched.

Phase names below assume this roadmap shape (adjust to the real roadmap):
- **P1 Scaffold**: TOC, namespace, event bootstrap, packaging skeleton
- **P2 Send core**: teleprompter, send-next button and keybind, chat-type handling
- **P3 Persistence/Library**: SavedVariables, story format, bundled test stories
- **P4 Release**: CurseForge packaging, license, policy review
- **Later**: Editor/Import, Sharing (addon comms), Branching, Lore library, TRP3 integration

---

## Critical Pitfalls

### Pitfall 1: Assuming `/e` (EMOTE) is free to automate. On Forever it needs a hardware event too

**What goes wrong:**
The design treats `SAY` as restricted but `EMOTE` as free, for example "auto-send the trailing emote line after the say line" or a C_Timer delay that sends emote text. On Forever this silently fails or raises ADDON_ACTION_BLOCKED / FORBIDDEN outdoors.

**Why it happens:**
Older guides (8.2.5 era) list only SAY, YELL and CHANNEL as hardware-restricted. Warcraft Wiki's Patch 1.60.1 (Forever) notes say: *"EMOTE chat through SendChatMessage now requires a hardware event when called from addon code outside instances."* Retail got the same change in 12.1.7. CHANNEL is restricted indoors as well.

**How to avoid:**
- Rule: **exactly one chat-producing call per hardware event**, whatever the chat type. Never send from `C_Timer`, `OnUpdate`, event handlers (`CHAT_MSG_*`, `PLAYER_*`) or coroutine resumes.
- Send directly from `OnClick` of a button, a Bindings.xml binding handler, or `OnEnterPressed` of an EditBox. All three carry the hardware event.
- Don't chain two sends in one press (say + emote). Model a "line" as a single message. If a line needs both text and an animation, see Pitfall 2.
- Use `C_ChatInfo.SendChatMessage` with a fallback to the global `SendChatMessage`. The global is deprecated since 11.2.0 and slated for removal.

**Warning signs:**
"Interface action failed because of an AddOn" in red, ADDON_ACTION_BLOCKED in BugSack, or lines that work inside a dungeon but not at the campfire outdoors. Testing only in instances or a city inn hides this.

**Phase to address:** P2 Send core. This must be decided before any UI is built.

---

### Pitfall 2: Treating built-in emotes (`/sit`, `/point`) the same as chat text

**What goes wrong:**
`DoEmote` is deprecated (12.0.0) in favour of `C_ChatInfo.PerformEmote(emoteName, targetName, suppressMoveError)`. Emotes target your **current target by default**, so `/point` at a campfire points at whatever is selected and produces "You point at Bob" text. There's also a server throttle of about 0.25 s, and some tokens are faction-restricted (FORTHEHORDE for Alliance returns `restricted`).

**Why it happens:**
Developers copy `DoEmote("POINT")` from old snippets. The wiki marks PerformEmote with `HasRestrictions`/`AllowedWhenUntainted` but doesn't state whether a hardware event is needed. Given that EMOTE chat was just restricted, assume it may be, or will be.

**How to avoid:**
- Wrapper: `PerformEmote` → fallback `DoEmote`. Pass `"none"` as target unless the line explicitly wants a target.
- Trigger emote tokens from the same hardware press as their line, and only one action per press. Test in-game outdoors whether PerformEmote + SendChatMessage in the same press both go through. Until that's verified, make the emote its own step.
- Validate tokens against a known list at story load time, not at send time.

**Warning signs:** Emote text names your target unexpectedly. "Unknown command" printed. Second action in a press silently dropped.

**Phase to address:** P2. Add an explicit in-game test checklist item ("outdoors, no target, PerformEmote + say in one press").

---

### Pitfall 3: Cutting lines at 255 bytes with `string.sub` and breaking UTF-8 or escape sequences

**What goes wrong:**
SendChatMessage truncates or rejects anything over 255 **bytes**, not characters. Splitting a long line with `msg:sub(1,255)` can cut a multibyte character (å, ä, ö, Cyrillic, CJK) in half. That gives invalid UTF-8, and the message gets rejected or shows garbage. Splitting also creates two messages from one press, which runs straight into Pitfall 1.

**Why it happens:**
Lua 5.1 in WoW has no `utf8` library and `#s`/`string.len` count bytes. The project says "story text in any language", so Swedish and other non-ASCII text is expected from day one.

**How to avoid:**
- Enforce the limit **at authoring/import time**: the story format stores lines that are each at most 255 bytes, and the UI shows a byte counter and warns.
- Split only on UTF-8 character boundaries. Iterate with `"[%z\1-\127\194-\244][\128-\191]*"` and prefer word boundaries. Use the client's `strlenutf8` for display counts.
- For EMOTE, the server prepends your name, so the effective limit for content is still 255 bytes of *your* text. Don't add the name yourself (see UX).
- Never auto-send overflow. Overflow becomes the next line, sent on the next press.

**Warning signs:** Bundled stories are all ASCII so tests pass. The first Swedish story fails. Lines end in "?" or replacement glyphs.

**Phase to address:** P3 (story format/validator). The Import splitter (Later) must reuse the same function.

---

### Pitfall 4: Pipe characters and escape sequences in story text

**What goes wrong:**
`|` is the UI escape character (`|cff...|r`, `|H...|h`, `|T...|t`, `|n`). A story line containing a raw `|` or a malformed sequence may be rejected by the server or display incorrectly. A shared story can also embed `|T` textures or fake `|H` links that render deceptively in the teleprompter.

**Why it happens:**
Typed chat escapes `|` to `||` automatically. Addon-sent text does not. Authors paste text from Discord or the wiki that contains pipes.

**How to avoid:**
- Outgoing: strip or replace `|` in authored text (replace with `/` or `¦`), and allow no color codes or links in v1. The validator flags them at load time.
- Display: when showing untrusted text in FontStrings or EditBoxes, escape with `text:gsub("|", "||")` so nothing renders as markup.
- Strip control characters (`%c`) except where you deliberately handle newlines. A newline in a chat message isn't valid, so each line must be single-line.

**Warning signs:** Message silently not sent. Teleprompter shows icons or colored text the author didn't intend.

**Phase to address:** P3 validator; reinforced in Later/Sharing.

---

### Pitfall 5: Wrong or missing TOC for Forever ("out of date" / addon not loaded)

**What goes wrong:**
The addon appears as "Out of date", or doesn't appear at all, on Forever. Or it loads on the wrong flavor with the wrong file list.

**Why it happens:**
- Forever reports Interface **16001** (patch 1.60.1), not 120xxx, even though it runs the retail 12.x API.
- The beta notes say `Forever` is accepted as an **alias for `Camelot`**, the internal name, "to be renamed before launch". That covers TOC suffixes, the `[Game]` variable and folder lookup. Which suffix is canonical can still change.
- Install folder confusion: guides disagree (`_forever_\Interface\AddOns` vs `_classic_era_`). The CurseForge app or manual installs may put the addon in the wrong flavor folder.
- Classic Era guides look relevant (similar content era) but use a different, unrestricted API and different chat rules (for example SAY/YELL addon messages exist only on Classic).

**How to avoid:**
- Ship `lmtyas.toc` with `## Interface: 16001` as the base, and optionally add `lmtyas_Forever.toc`. Avoid relying on `_Camelot` alone.
- The folder name must equal the TOC base name (`lmtyas/lmtyas.toc`).
- Verify in-game with `/dump select(4, GetBuildInfo())` after every client patch, and bump the Interface number in the same commit.
- Use Warcraft Wiki **retail** API pages plus the 1.60.1 notes as reference. Never use Classic Era (1.15.x) snippets.

**Warning signs:** The AddOns list shows "Out of date". `/dump lmtyas` returns nil. The addon works for you but not for a tester on a different install path.

**Phase to address:** P1 Scaffold, with a re-check in P4 Release.

---

### Pitfall 6: Cross-faction and language scrambling breaks the campfire

**What goes wrong:**
Opposite-faction listeners see `/say` lines as scrambled "Common/Orcish" gibberish. EMOTE text shows to them as "makes some strange gestures." A cross-faction RP group hears nothing intelligible. If the teller has a racial language selected in their chat box, the addon may send in a different language than they expect.

**Why it happens:**
Language is a server-side concept, and the addon defaults `languageID` to nil (default language).

**How to avoid:**
- Show a clear UI note: "Listeners must be your faction (or share the language) to understand /say and /e."
- Expose a language selector using `GetNumLanguages`/`GetLanguageByIndex`, store it per story or per character, and pass it explicitly. Default to the chat frame's current language.
- Built-in emotes (PerformEmote) are understood cross-faction, which is a useful fallback for mixed groups. Verify in-game.

**Warning signs:** Bug reports saying "my friend sees gibberish".

**Phase to address:** P2 (language param), with documentation in P4.

---

### Pitfall 7: Getting the teller silenced or reported for spam

**What goes wrong:**
Long, rapid `/say` sequences in a city are reported as spam, and Blizzard's report-to-silence system squelches the account. Or the teller is already silenced, chat-disabled (parental or social settings) or on a trial account, and the addon just "does nothing".

**Why it happens:**
A storytelling addon looks exactly like a spam bot to bystanders and to the report system. Also, trial/veteran accounts can no longer send **addon** messages (Forever 1.60.1 and retail 12.1.7), and starter accounts have chat limits.

**How to avoid:**
- Keep the one press = one line design (that's the core value anyway). Show the time since the last send so tellers pace naturally. Optionally add a soft minimum interval (for example 1 s) to absorb accidental double presses.
- Before sending, check `C_SocialRestrictions` (for example `IsChatDisabled`, `IsSilenced`/`IsMuted`; exact names to verify in-game) and show a clear message instead of failing silently.
- Listen for `CHAT_MSG_SYSTEM`/`UI_ERROR_MESSAGE` after sends and surface server rejections in the teleprompter.
- Docs: recommend tellers use `/s` in quiet RP spots, and that the audience form a party so story sharing (addon comms) works.

**Warning signs:** Users say "nothing happens when I press next". There's no feedback path for failed sends.

**Phase to address:** P2 (restriction checks and feedback). Sharing phase covers the trial-account case for comms.

---

### Pitfall 8: Untrusted shared stories, meaning code execution, oversize payloads and content risk

**What goes wrong:**
- Using `loadstring`/`load` to deserialize a shared story gives remote code execution from another player.
- Unbounded reassembly of chunked messages fills memory and SavedVariables, which leads to huge `WTF` files, slow logins and possible save corruption.
- A received story contains slurs or ToS-violating text and the teller reads it aloud, so **the teller** gets actioned.
- Floods: addon messages are throttled to about 10 per prefix, regenerating at 1/s. Bursting across prefixes can **disconnect** the client.

**How to avoid:**
- Serialization: a declarative format parsed with patterns, or LibSerialize + LibDeflate if a library is justified. **Never `loadstring`.** Treat every field as a string, validate types and ranges, and cap at N lines × 255 bytes and a total of, say, 64 KB.
- Receive flow: offer, then explicit accept, then transfer, then a **preview before saving**. Never auto-import. Rate-limit offers per sender and ignore while in combat.
- Send via a queue that respects `Enum.SendAddonMessageResult` (`AddonMessageThrottle`=3, `ChannelThrottle`=8, `AddOnMessageLockdown`=11). ChatThrottleLib/AceComm or a small custom queue both work. Read the result code with a negative `select` index.
- Use `C_ChatInfo.SendAddonMessageLogged` for user-generated content (lets recipients report; text must be printable).
- Channels on the retail client: PARTY/RAID/INSTANCE_CHAT/GUILD/WHISPER/CHANNEL. **No SAY addon messages** (Classic only). Whisper outside instances isn't throttled the same way, which makes it the natural "send to the person next to me" path.
- Prefix ≤ 16 chars, registered with `C_ChatInfo.RegisterAddonMessagePrefix` in the main chunk.

**Warning signs:** Any `loadstring` in the codebase. No max-size constant. Sharing tested only between two of your own characters.

**Phase to address:** Later/Sharing. Design the story schema in P3 so it's serializable without code (pure data, no functions).

---

### Pitfall 9: SavedVariables loss, corruption and schema drift

**What goes wrong:**
- SavedVariables are written **only on clean logout/`/reload`/exit**. A client crash loses the session's edits, which hurts once the editor exists.
- Code reads SavedVariables in the main chunk (they're nil until `ADDON_LOADED` for your addon) or on `PLAYER_LOGIN` and races.
- Story schema v1 changes in v2 (branching), old data crashes the loader, and users lose stories.
- Bundled stories get copied into SavedVariables, so every user's WTF holds a stale copy and updates never reach them.
- Storing functions, frames or userdata in SV tables means they're silently dropped.

**How to avoid:**
- Initialize in `ADDON_LOADED` where `arg1 == "lmtyas"`, then unregister. Use `PLAYER_LOGIN` for UI that needs the world. `PLAYER_ENTERING_WORLD` fires on every load screen, so guard with `isInitialLogin`/`isReloadingUi`.
- `lmtyasDB = { schemaVersion = 1, ... }`, with a migrations table run in order at load. Wrap each migration in `pcall` and keep a backup of the pre-migration table until the next successful load.
- Separate **bundled** stories (Lua files in the addon, read-only, referenced by stable ID) from **user** stories and **progress** (SV). Progress stores `{storyId, contentHash/version, lineIndex}` so a changed bundled story doesn't resume at the wrong line.
- Account-wide `SavedVariables` for the library. Optional `SavedVariablesPerCharacter` for UI position.
- Keep the editor's "Save" honest: tell users that data is written to disk on `/reload` or logout.

**Warning signs:** `attempt to index nil` on first install. Resume goes to the wrong line after an addon update. WTF file grows each version.

**Phase to address:** P3, with the migration framework in place before the first public release (P4). Retrofitting schemaVersion after release is painful.

---

### Pitfall 10: Global namespace pollution and taint of Blizzard UI

**What goes wrong:**
Globals like `frame`, `Story`, `_`, `L` or `DB` collide with other addons or Blizzard code and cause taint. Hooking `ChatEdit_*`/`ChatFrame` functions by replacement taints the chat box, so protected actions get blamed on lmtyas ("lmtyas has been blocked from an action only available to the Blizzard UI"). In 12.x, tainted code that touches **secret values** (chat events during encounters/M+/PvP or on communication-restricted maps) errors on comparisons or `#`.

**How to avoid:**
- `local addonName, ns = ...` in every file. Only `lmtyasDB` and named frames (`lmtyasTeleprompterFrame`) are global. Run luacheck with a globals allowlist.
- Never overwrite Blizzard functions. Use `hooksecurefunc` if a hook is needed at all (v1 shouldn't need one).
- Don't call `SetBinding`/`SetOverrideBinding*`, show or hide secure frames, or create secure templates in combat. Check `InCombatLockdown()` and defer via `PLAYER_REGEN_ENABLED`.
- If you ever read `CHAT_MSG_*` (for example for TRP3 or audience features), guard with `issecretvalue`/`canaccessvalue`. Test with `/console addonChatRestrictionsForced 1`.

**Warning signs:** BugSack "blocked action" reports that blame lmtyas. Errors only inside dungeons.

**Phase to address:** P1 (namespace, luacheck); P2 (keybind and combat rules).

---

### Pitfall 11: Copyright and licensing of bundled lore stories

**What goes wrong:**
- Bundled stories are close paraphrases of quest text or in-game books, which is derivative and risky for public distribution.
- Text copied from **Warcraft Wiki** is CC BY-SA. Pasting it puts share-alike obligations on that content, and mixing it under an "All rights reserved" or MIT label is a license violation.
- There's no LICENSE file, or code and story text are under one license with no thought given, so CurseForge forks and reuploads become ambiguous.

**How to avoid:**
- Write original retellings in the character's voice. Cite sources as *references* (URLs/titles) in story metadata, but don't copy wording.
- Two licenses: code under MIT or GPL-3.0 (state it in the TOC `## X-License` and LICENSE file). Story text under CC BY-SA 4.0 or CC BY 4.0, explicitly in `stories/LICENSE`. That also makes community-contributed stories legally clean.
- Keep a contributor note: "submitted stories must be your own text".
- Avoid Blizzard art or assets beyond what the client provides at runtime.

**Warning signs:** Story lines matching wiki or quest sentences. No source field in the story schema.

**Phase to address:** P3 (schema has `sources`, `author`, `license` fields). P4 (LICENSE files). Lore library phase (authoring guidelines).

---

### Pitfall 12: Violating the UI Add-On Development Policy or CurseForge rules

**What goes wrong:**
The addon gets pulled from CurseForge or flagged by Blizzard.

**Policy points (2009 text, still referenced; MEDIUM confidence that it hasn't changed):**
- Free. No paywalled features.
- Code must not be obfuscated or minified, and must be publicly viewable.
- **No in-game donation requests or ads.** No Patreon/Ko-fi popups or "sponsored by". Links on the CurseForge or GitHub page are fine.
- Must not harm realm performance (comms flooding) or violate the ToS (automation, which is what Pitfall 1 prevents).
- No offensive content, which matters for bundled stories and is relevant to shared ones.

**How to avoid:** Keep the "About" panel to name, version, author and source URL. Ship readable Lua only. Mention policy compliance in the release checklist.

**Phase to address:** P4.

---

## Technical Debt Patterns

| Shortcut | Immediate Benefit | Long-term Cost | When Acceptable |
|----------|-------------------|----------------|-----------------|
| Bundled stories as hand-written Lua tables with no validator | Fast to start | Byte limits, pipes and bad emote tokens surface only at the campfire | Only in the first P2 spike; validator required in P3 |
| No `schemaVersion` in SavedVariables | Simpler code | Breaking user libraries when branching arrives | Never |
| Global `SendChatMessage` only | One line | Breaks when the deprecated global is removed | Never; wrap with fallback from day one |
| Embedding full Ace3 | Familiar patterns | Weight, against project constraint | Only AceComm/ChatThrottleLib for Sharing, if a custom queue proves buggy |
| Storing progress as raw line index | Trivial | Wrong resume after a story edit or update | MVP only if the story version/hash is stored next to it |
| Copying wiki text "temporarily" into test stories | Quick test content | Gets shipped by accident | Never; use lorem-style placeholders |

## Integration Gotchas

| Integration | Common Mistake | Correct Approach |
|-------------|----------------|------------------|
| Chat API (Forever 1.60.1) | Assuming only SAY/YELL need hardware events | SAY/YELL/CHANNEL/**EMOTE** all need one outdoors; one send per press |
| Emote API | `DoEmote("POINT")` with a target selected | `C_ChatInfo.PerformEmote(token, "none")` with DoEmote fallback |
| Addon comms | Using `SAY` channel (Classic-only) for nearby players | WHISPER or PARTY/RAID; handle trial accounts that can't send |
| Addon comms | Ignoring return codes | Check `Enum.SendAddonMessageResult`, queue on throttle, stop on Lockdown (11) |
| Keybinds | `SetOverrideBindingClick` called in combat | Bindings.xml binding or set the override out of combat only |
| Total RP 3 / MSP | Reading TRP3 internals or the MSP protocol directly | Use TRP3's public API/events only, optional dependency (`## OptionalDeps`), nil-checked |
| CurseForge packaging | Zip contains `lmtyas-main/` or loose files | Zip top level is `lmtyas/` containing `lmtyas.toc`; use the BigWigs packager + `.pkgmeta`, and tag the Forever game version |

## Performance Traps

| Trap | Symptoms | Prevention | When It Breaks |
|------|----------|------------|----------------|
| Rebuilding the whole story list/FontStrings on each line advance | Stutter on "next" | Reuse frames or ScrollBox data provider; update only the current/next labels | Stories above ~200 lines |
| OnUpdate polling for state | Constant CPU | Event-driven; no OnUpdate needed for a teleprompter | Always |
| All bundled stories loaded and parsed at login | Login delay, memory | Store as data and parse lazily on select; LoadOnDemand sub-addon for a large lore library | Library above ~100 stories / ~1 MB |
| Comms burst on share | Disconnect, throttle errors | Queue with ≤ 1 msg/s sustained per prefix | Stories above ~10 chunks |

## Security Mistakes

| Mistake | Risk | Prevention |
|---------|------|------------|
| `loadstring` on received data or imports | Arbitrary code execution from another player | Pure-data parser only |
| Rendering received text without escaping `\|` | Spoofed links/textures, misleading UI | `gsub("\|","\|\|")` before display |
| Auto-accepting shared stories | Spam, harassment, SV bloat | Explicit accept + preview + size caps + per-sender rate limit |
| Sending a received story verbatim to `/say` without preview | Teller is reported for content they didn't write | Mandatory preview; mark "received from X" in the library |

## UX Pitfalls

| Pitfall | User Impact | Better Approach |
|---------|-------------|-----------------|
| EMOTE lines written as "Name walks over…" | Shows "Name Name walks over…" | Validator warns when a line starts with the character name; the author writes "walks over…" |
| Keybind that also triggers when typing in chat or the editor | Accidental sends mid-sentence | Bind only while the teleprompter is shown; EditBox focus swallows keys; no default key that collides (avoid Space/Enter) |
| Silent failure on blocked or rejected send | Teller thinks the addon is broken mid-story | Don't advance the line index until the send call returned without error; show red status on failure |
| Advancing the index on press even if the send failed | Lost lines | Advance after a successful call; offer "resend" |
| Edit-before-send overwrites the stored story | Improvisation permanently mutates the story | Edits are one-shot by default; "save edit to story" is explicit |
| Window blocks the view of the campfire and audience | Breaks immersion | Compact mode, movable, alpha slider, hide in combat |
| No indication of `/say` vs `/e` vs emote per line | Wrong channel sent | Line-type badge plus color in the teleprompter |

## "Looks Done But Isn't" Checklist

- [ ] **Send next:** tested **outdoors** (not instance, not inn-only), with SAY, EMOTE and a PerformEmote token, with and without a target selected
- [ ] **Send next:** tested via button, keybind **and** EditBox Enter; and verified that a `C_Timer` send fails (proves you understand the boundary)
- [ ] **Non-ASCII:** a Swedish story with lines near 255 bytes sends correctly
- [ ] **Pipes:** a line containing `|` doesn't break send or display
- [ ] **Cross-faction:** behavior documented
- [ ] **Resume:** survives `/reload`, relog, and an addon update that edits a bundled story
- [ ] **Fresh install:** works with no SavedVariables (first-run nil paths)
- [ ] **Combat:** opening or closing the window and changing keybinds in combat throws no errors
- [ ] **Restricted accounts:** chat-disabled/silenced/trial give a readable message
- [ ] **TOC:** not "Out of date" on the current Forever build; `## Version` matches the release tag
- [ ] **Package:** zip extracts to `Interface/AddOns/lmtyas/lmtyas.toc` in the `_forever_` folder
- [ ] **Policy:** no donation or ad text in game; LICENSE files for code and stories present
- [ ] **Lockdown sim:** `/console addonChatRestrictionsForced 1` produces no Lua errors

## Recovery Strategies

| Pitfall | Recovery Cost | Recovery Steps |
|---------|---------------|----------------|
| Shipped without schemaVersion | MEDIUM | Treat a missing version as v0 and write a heuristic migration; keep the old table under `lmtyasDB._backup` |
| Automated send path discovered post-release | LOW | Hotfix to one-send-per-press; release quickly to avoid user bans |
| Copyright complaint on a bundled story | LOW–MEDIUM | Remove the story in a patch release, rewrite originally; stable story IDs keep user progress safe |
| TOC out of date after a Forever patch | LOW | Bump Interface, re-tag, CurseForge auto-packager republishes |
| Users' SV corrupted by bad migration | HIGH | Restore from `_backup`; that's why backups must exist before the first migration |

## Pitfall-to-Phase Mapping

| Pitfall | Prevention Phase | Verification |
|---------|------------------|--------------|
| 1 EMOTE/SAY hardware events | P2 | Outdoor in-game test matrix; grep: no send outside OnClick/binding/OnEnterPressed |
| 2 Emote API/targeting | P2 | Test with a target selected and none; PerformEmote fallback works |
| 3 255 bytes / UTF-8 | P3 (reused in Import) | Unit test the splitter offline with a Lua 5.1 interpreter on multibyte strings |
| 4 Pipes/escapes | P3, Sharing | Validator test cases; display escape check |
| 5 TOC/flavor | P1, P4 | `/dump select(4, GetBuildInfo())` equals the TOC Interface; AddOns list clean |
| 6 Language/faction | P2, P4 docs | Cross-faction test with a friend; language dropdown sends correct language |
| 7 Spam/silence/restrictions | P2 | Feedback shown on forced failure |
| 8 Untrusted shares | Sharing | No `loadstring` (grep/luacheck); size caps tested with oversized payload |
| 9 SavedVariables | P3, before P4 | Fresh-install test; migration test from fixture SV file |
| 10 Globals/taint/secrets | P1, P2 | luacheck globals; `addonChatRestrictionsForced` test; no taint blame in `/console taintLog 1` |
| 11 Copyright/licensing | P3 schema, P4, Lore library | Sources field filled; two LICENSE files; spot-check text against wiki |
| 12 Policy | P4 | Release checklist |

## Sources

- [Warcraft Wiki: Patch 1.60.1 (Forever) API changes notes](https://warcraft.wiki.gg/wiki/Patch_1.60.1/API_changes/notes): EMOTE hardware event, Forever/Camelot alias, trial accounts can't send addon messages (HIGH, beta notes may change)
- [Warcraft Wiki: API SendChatMessage](https://warcraft.wiki.gg/wiki/API:SendChatMessage): HW table, 255-char truncation, deprecated in 11.2.0, EMOTE HW since 12.1.7 (HIGH)
- [Warcraft Wiki: API C_ChatInfo.SendChatMessage](https://warcraft.wiki.gg/wiki/API:C_ChatInfo.SendChatMessage): predicates incl. RestrictedForMacroChatMessages (HIGH)
- [Warcraft Wiki: API DoEmote](https://warcraft.wiki.gg/wiki/API:DoEmote) and [C_ChatInfo.PerformEmote](https://warcraft.wiki.gg/wiki/API:C_ChatInfo.PerformEmote): deprecation, target default, about 0.25 s throttle (HIGH; HW requirement for PerformEmote unverified)
- [Warcraft Wiki: API C_ChatInfo.SendAddonMessage](https://warcraft.wiki.gg/wiki/API:C_ChatInfo.SendAddonMessage): limits, throttle, result codes, channel list, Logged variant (HIGH)
- [Warcraft Wiki: Secret aspects](https://warcraft.wiki.gg/wiki/Secret_aspects): chat messaging lockdown conditions, `addonChatRestrictionsForced` (HIGH)
- [Warcraft Wiki: Patch 12.0.0 API changes](https://warcraft.wiki.gg/wiki/Patch_12.0.0/API_changes)
- [kami-labs: WoW Forever addons restricted like Midnight](https://kami-labs.fr/en/wow-classic/wow-forever-addons-restreints-comme-sur-midnight/): Forever shares Midnight restrictions, 1:1 API (MEDIUM)
- [Gfinity: WoW Forever UI & addons setup](https://www.gfinityesports.com/article/world-of-warcraft-forever-ui-addons-setup-guide), [Icy Veins Forever addons](https://www.icy-veins.com/wow-forever/news/set-up-your-wow-forever-ui-before-launch-with-these-9-addons/): Interface 16001, `_forever_` folder (MEDIUM, conflicting install-path claims exist)
- [Blizzard forums: UI Add-On Development Policy](https://us.forums.blizzard.com/en/wow/t/ui-add-on-development-policy/24534), [Engadget 2009 coverage](https://www.engadget.com/2009/03/20/new-add-on-policy-makes-selling-add-ons-against-the-rules/): free, no obfuscation, no in-game donations/ads (MEDIUM, 2009 text)
- Training knowledge (LOW–MEDIUM, verify in-game): cross-faction language scrambling and "strange gestures" emote behavior, C_SocialRestrictions function names, SavedVariables write-on-logout semantics, ADDON_LOADED/PLAYER_LOGIN ordering, Warcraft Wiki CC BY-SA licensing

---
*Pitfalls research for: WoW: Forever RP storytelling addon (lmtyas)*
*Researched: 2026-11-19*
