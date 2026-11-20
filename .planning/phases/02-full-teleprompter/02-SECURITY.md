---
phase: 02
slug: full-teleprompter
status: verified
threats_open: 0
asvs_level: 1
created: 2026-11-20
---

# Phase 02 - Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

---

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| story data -> public chat | Bundled (later imported) story text and teller overrides sent as /say or /e | Chat text, sanitized (no pipe or control bytes), <= 255 bytes |
| story/background data -> FontString/EditBox | Text rendered where the pipe character starts escape sequences | Display text |
| SavedVariables -> frame/cursor | User-editable LMTYAS_DB / LMTYAS_CharDB restored into geometry, minimap, cursor | Numbers, strings, tables (untrusted) |
| keyboard/mouse -> navigation/send | Hardware events; navigation must never send, one press = one send | Input events |
| addon -> client chat API / chat events | Blocked-action events, own-echo events from any nearby player (may be secret values) | Event payloads |
| dev build -> release build | Dev-only stories, probe bindings and slash commands must not ship | Packaging |

---

## Threat Register

| Threat ID | Category | Component | Disposition | Mitigation / Evidence | Status |
|-----------|----------|-----------|-------------|-----------------------|--------|
| T-02-01 | Tampering | Story.Sanitize / BuildPlaylist / Split | mitigate | Story.lua:30-32 Sanitize strips pipe and bytes 0-31,127; applied in Split (:99), BuildPlaylist note (:215), Sender.lua:65, Player.lua:216,248. Specs: ui_spec.lua:167-176 (no pipe in FontStrings), story_spec.lua:27,54 | closed |
| T-02-02 | Denial of Service | Story.Split | mitigate | Story.lua:97-121 each pass consumes >= 1 byte, empty parts dropped, UTF-8 boundary backoff. story_spec.lua:103,120-123 (300-byte token, no loss) | closed |
| T-02-03 | Denial of Service | UI:Refresh with empty/all-note story | mitigate | Story.lua:164-170 Validate rejects no-sendable story. WR-02 fix 8b66820: Player.lua:173-180 Resume with missing default sets story=nil; UI.lua:277-286 renders "No story loaded" without touching state.line; Player.Next returns no_story (:193-195). Specs: resume_spec.lua:12-21, ui_spec.lua:156-158 | closed |
| T-02-04 | Elevation of Privilege (automation) | Player.Next | mitigate | Player.lua:203 single Sender.Send per call; no C_Timer/OnUpdate in Story/Player/Sender (check_static.py:8-11,64-68, passes) | closed |
| T-02-05 | Elevation of Privilege (accidental send) | Prev/Skip/JumpTo/row OnClick | mitigate | Player.lua:270-300 moveTo never calls Sender; the only Send call is Player.lua:203. nav_spec.lua:15-73,108-115,148-175 assert WowStub.calls unchanged | closed |
| T-02-06 | Tampering | Bindings.xml packaging | mitigate | Bindings.xml:47-57 probe bindings inside do-not-package; test_build.py:99 asserts no PROBE_A in release, :114 present in dev; passes | closed |
| T-02-07 | Denial of Service | Player.JumpTo out-of-range | mitigate | Player.lua:293-299 floored, clamped 1..#rows, resolved to sendable via NextSendable/PrevSendable | closed |
| T-02-08 | Spoofing | StaticPopup restart dialog | accept | Entry.lua:101-109 local dialog; see AR-02-01 | closed |
| T-02-09 | Tampering | Story.Validate background | mitigate | Story.lua:37-79 validateBackground; Validate :152-155 rejects pipe/control bytes; UI_Sheet.lua:214,216 escapes pipe as double pipe. sheet_spec.lua bad() cases (:29) | closed |
| T-02-10 | Denial of Service | Large background | mitigate | Story.lua:37-38 BG_MAX_SECTIONS=20, BG_MAX_BYTES=20000, enforced :46-47,76-77; sheet_spec.lua:29 | closed |
| T-02-11 | Tampering | Read-only sheet | mitigate | UI_Sheet.lua:242-244 OnTextChanged(userInput) restores fullText upvalue; nothing persisted. sheet_spec.lua:96-103 | closed |
| T-02-12 | Information Disclosure | Background content | accept | UI_Sheet.lua has no Sender/SendChatMessage/C_Timer reference (grep verified); see AR-02-02 | closed |
| T-02-13 | Tampering | Player.SetOverride | mitigate | Player.lua:248-249 Sanitize+strtrim, empty refused; Sender.lua:65-68 re-sanitizes; Player.lua:216 pending text sanitized. edit_spec.lua | closed |
| T-02-14 | Denial of Service | Over-long override | mitigate | Player.lua:250 #text > MAX_BYTES -> too_long; UI.lua:410 SetMaxBytes(256), UI.lua:65-66 editTooLong status | closed |
| T-02-15 | Elevation of Privilege (automation) | EditBox OnEnterPressed | mitigate | UI.lua:55-84 commitEdit calls only Player:SetOverride/EndEdit; edit_spec.lua:22,158,168 zero chat calls | closed |
| T-02-16 | Tampering | Saved story data | mitigate | Player.lua:12 overrides is a local session table; saveResume (:24-32) stores row.text not overrides; ns.Library never written. edit_spec.lua library-unchanged assertions | closed |
| T-02-17 | Tampering | Window:Restore | mitigate | UI_Window.lua:7-10 whitelist, :21-23 finite(), :66-80 validates points/x/y, clamps size to [MIN, UIParent], defaults otherwise. window_spec.lua | closed |
| T-02-18 | Tampering | Minimap angle/hide | mitigate | Minimap.lua:131-135 validAngle finite else 225; :178 hide only when == true. window_spec.lua:122,125 (string/inf angle) | closed |
| T-02-19 | Denial of Service | Off-screen/huge window | mitigate | UI.lua:43 SetClampedToScreen(true); UI_Window.lua:74-75 size clamped to UIParent | closed |
| T-02-20 | Elevation of Privilege (policy) | Minimap OnUpdate allowlist | mitigate | check_static.py:10 allows only OnUpdate in Minimap.lua; :11,60-63 forbids SendChatMessage/PerformEmote there; Minimap.lua:159-167 OnUpdate only calls place(); check_static passes | closed |
| T-02-21 | Tampering | Newer-schema SavedVariables | mitigate | DB.lua:149-157 attach only when schema <= SCHEMA; window_spec.lua:19-22 | closed |
| T-02-22 | Spoofing | ADDON_ACTION_BLOCKED handler | mitigate | Sender.lua:15-17 requires inSend and addon == "lmtyas"; function string unused. blocked_spec.lua:20-30 | closed |
| T-02-23 | Denial of Service | Restriction APIs | mitigate | Sender.lua:21-32 existence checks + pcall (WR-03). blocked_spec.lua:33-40 | closed |
| T-02-24 | Denial of Service | Listener error | mitigate | Core.lua:300-304 SafeCall xpcall; used at :322 and :342 (WR-04) | closed |
| T-02-25 | Repudiation | Silent skipped line | mitigate | Player.lua:225-227 failed send does not advance, rowStatus "failed", SEND_FAILED; Entry.lua:59-70 hidden window prints reason; Entry.lua:34-43 copy | closed |
| T-02-26 | Elevation of Privilege (retry automation) | Sender | mitigate | Sender.lua has no timers/retry; check_static forbids C_Timer/OnUpdate there (ALLOWED has no Sender entry) | closed |
| T-02-27 | Spoofing | Echo handler | mitigate | Echo.lua:111-119 own GUID compare, name fallback only when guid absent/empty; echo_spec.lua:236-241 foreign GUID | closed |
| T-02-28 | Spoofing | Improvised /say masking a drop | mitigate | Player.lua:319-336 findPending exact or normalised match only, no FIFO fallback; echo_spec.lua | closed |
| T-02-29 | Denial of Service | Secret values | mitigate | Echo.lua:109 issecretvalue guard before any comparison; echo_spec.lua:236+ | closed |
| T-02-30 | Elevation of Privilege (echo timer) | Echo timer | mitigate | Echo.lua:101-105 timer only calls Player:EchoTimeout (bookkeeping, Player.lua:359-381, no Sender). ECHO_TIMEOUT raised to 3.0 s in f1ddd6a (Echo.lua:94); no send path added. check_static.py:10-11 allows C_Timer only in Echo.lua and forbids Send/Emote there; echo_spec.lua:188-266 RunTimers | closed |
| T-02-31 | Denial of Service | Unbounded pending list | mitigate | Player.lua:20,220 MAX_PENDING=20 trimmed; cleared at :121,235. echo_spec.lua:159-177 | closed |
| T-02-32 | Tampering | Player:Resume | mitigate | Player.lua:135-144 validRecord (types, integer index >= 1, kind whitelist, storyId in ns.Library); :151-182 invalid -> default story; resume_spec.lua:160-198 | closed |
| T-02-33 | Tampering | Stale position | mitigate | Player.lua:154-171 fingerprint compare, text/kind/token remap, else "changed" reset; resume_spec.lua | closed |
| T-02-34 | Repudiation | Silent position change | mitigate | Player.lua:186-188 RESUME_NOTICE; Entry.lua:46-52 prints; UI.lua:317-326 status copy | closed |
| T-02-35 | Denial of Service | Non-table LMTYAS_CharDB | mitigate | DB.lua:142-144 replaced with {} before DB_READY (:158); resume_spec.lua:40-42 | closed |
| T-02-36 | Information Disclosure / Tampering | Dev/TestStories.lua in release | mitigate | lmtyas.toc:27-30 inside #@do-not-package@; test_build.py:94-95 asserts absence from zip; passes | closed |
| T-02-37 | Elevation of Privilege (policy) | /run C_Timer test | accept | Owner's one-off test; see AR-02-03. Addon never schedules sends (check_static) | closed |

*Status: open - closed*
*Disposition: mitigate (implementation required) - accept (documented risk) - transfer (third-party)*

Post-phase review fix notes: T-02-03 now relies on WR-02 fix 8b66820 (Player.Resume guard for a missing default story) in addition to Validate; T-02-23 / T-02-24 reflect WR-03 / WR-04; T-02-30 echo timeout raised to 3.0 s in f1ddd6a (bookkeeping only). Commits 2404c63 and 32eb43f (edit-discard handling, slash lowercasing) touch no mitigation location.

Suite run 2026-11-20 from repo root: luatest (13 specs, 0 failures), luatest --release (13 specs, 0 failures), check_static.py clean, test_build.py (3 tests OK).

---

## Accepted Risks Log

| Risk ID | Threat Ref | Rationale | Accepted By | Date |
|---------|------------|-----------|-------------|------|
| AR-02-01 | T-02-08 | StaticPopup restart dialog is a local UI dialog; no data crosses a boundary; worst consequence is a cursor reset | Project owner (plan 02-02) | 2026-11-20 |
| AR-02-02 | T-02-12 | Story background is teller-only local display, never sent to chat; UI_Sheet.lua contains no Sender/chat/timer reference | Project owner (plan 02-03) | 2026-11-20 |
| AR-02-03 | T-02-37 | Owner's deliberate one-off `/run C_Timer.After(1, LMTYAS_SendNext)` test of the block path; the addon itself never schedules sends | Project owner (plan 02-09) | 2026-11-20 |

---

## Unregistered Flags

None. The 02-03 SUMMARY Threat Flags maps to T-02-09..T-02-12; no other summary declares new attack surface.

---

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-11-20 | 37 | 37 | 0 | gsd-security-auditor (Claude) |

---

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-11-20
