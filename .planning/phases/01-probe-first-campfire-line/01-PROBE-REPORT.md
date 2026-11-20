# Phase 1 Probe Report (Plan 01-03)

**Status: APPROVED by owner on 2026-11-20 (Send Design Contract approved as proposed).** Owner decisions: Key Bindings header location is verified in Plan 05 owner step; out-of-date flag, compartment, `/lmtyas` toggle and red errors are deferred to the Plan 05 campfire session; no reruns before Plan 05.

Evidence: one owner-pasted final dump (supersedes an earlier partial dump) plus the owner's verbal notes. Record ids (`#n`) refer to that dump. Action triples read `API:pcallOk/return/err`.

## Session

- Date 2026-11-20 09:53, `interface=16001`, `build=70959` (newer than the 70205 in research). The dump contains 22 player records.
- All records: `inInstance=false`, `inCombat=false`, `lockdown=false`.
- #1-#14: Hillsbrad Foothills, outdoors, **grouped** (`inGroup=true`). They were run before the owner used `/lmtyas probe tag`, so their tag is `none`.
- #15-#22: Mulgore, **solo**, outdoors. Tags `paths` (#15-17) and `outdoors` (#18-22). #21-#22 had a target selected.
- Q7 keybind path was tested (#15-#17). The owner reported the "Let Me Tell You A Story" header was **not visible** in the Key Bindings UI. The owner may have found the bindings under another section or bound them with `/run SetBinding(...)`; this is not confirmed. The bindings themselves work.
- NOT tested: Q6c, slash / editbox / compartment input paths, indoors, campfire. Not explicitly reported: addon-list out-of-date flag, compartment entry, `/lmtyas` toggle, red errors. These are marked `unverified` or `skipped` below, not guessed.
- Cold start: marker `m1795113743` persisted across `/reload` and several full restarts (cold count 1 to 6).
- Echo attribution (A2): echoes were accepted as own (`own=true`) via `ownGuid` or `ownName`; the dump does not say which matched. Every echo shown is own and within 0.56 s, so the attribution was good enough, but the arg positions are not independently confirmed.

## Results

| Q | Question | Tag(s) | Result | Evidence | Confidence |
|---|----------|--------|--------|----------|------------|
| Q1 | SAY from button press outdoors | none (grouped) | pass: SAY ok, own echo at 0.22-0.25 s | #1, #4 | HIGH |
| Q2 | EMOTE from button press outdoors | none (grouped) | pass: own CHAT_MSG_EMOTE at 0.28 s. Echo text `tests the lmtyas probe Q2.` has no name and no asterisks | #5 | HIGH |
| Q3 | PerformEmote, no target: `"none"` arg vs omitted | none (grouped) | both pass: "You talk to yourself since no one else seems interested." | #2, #6 (arg none), #7 (omit) | HIGH |
| Q3 | PerformEmote with a target selected | outdoors, `targetExists=true` | `"none"` variant stays untargeted ("You talk to yourself..."). Omitted-arg variant NAMES the target ("You want to talk things over with Windfury Matriarch.") | #21 (Q3a, arg none), #22 (Q3b, omit) | HIGH |
| Q3 | PerformEmote return value | all | **returns `false` (no error) even though the animation played and echoed.** `ret=false` is NOT a failure signal | #2, #6, #7, #10, #11, #13, #17, #21, #22 | HIGH |
| Q4 | Deferred (C_Timer) sends | none (grouped), outdoors | SAY: blocked (`ADDON_ACTION_BLOCKED` at 0.01 s, +0 and 0.50 s, no echo, pcall did NOT throw). EMOTE: blocked the same way. ANIM: **not blocked**, plays when deferred | #3, #8, #18 (say), #9 (emote), #10, #11 (anim) | HIGH |
| Q5 | PerformEmote needs a hardware event? | none (grouped) | no: deferred +0.5 s still played | #11 | HIGH |
| Q6a | say + say, one press | outdoors | pass: both echoed (0.24 s) | #19 | HIGH |
| Q6b | say + emote, one press | none (grouped) | pass: both echoed | #12 | HIGH |
| Q6c | say + anim, one press | | skipped (not run) | none | n/a |
| Q6d | anim + say, one press | none (grouped) | pass: both took effect | #13 | HIGH |
| Q6e | emote + emote, one press | outdoors | pass: both echoed | #20 | HIGH |
| Q7 | Input path: button | none | pass | #1, #2, #4-#13 | HIGH |
| Q7 | Input path: Bindings.xml body keybind | paths | pass for say, emote, anim (hidden-window state not explicitly confirmed by owner). Open UX issue: header not visible in the Key Bindings UI | #15, #16, #17 | HIGH for send, LOW for discoverability |
| Q7 | Input path: slash (`/lmtyas probe run`) | | skipped: not tested | none | n/a |
| Q7 | Input path: editbox Enter | | skipped: not tested | none | n/a |
| Q7 | Input path: AddOn Compartment click | | skipped: not tested | none | n/a |
| Q8 | Failure signal | Q4 cases | A hardware-event-less SAY/EMOTE is dropped with `ADDON_ACTION_BLOCKED` (addon `lmtyas`, `UNKNOWN()`); pcall result is `true` and there is no echo. No UI_ERROR_MESSAGE or CHAT_MSG_SYSTEM was recorded. Lockdown and other drop modes untested. Own echo is reliable (0.12-0.28 s) | #3, #8, #9, #18 | MEDIUM |
| Q9 | SavedVariables cold start | persistence across restarts | ok: each `ADDON_LOADED` first read had `present=true`, `marker=m1795113743`, `schema=1`, and the count climbed 2, 3, 4, 5 across restarts | `cold:` lines, #14 | HIGH |
| Q10 | Plain `.toc` accepted, `/lmtyas` toggle, compartment, bindings header | | partial. Build/interface = 16001 from the dump header, and the addon loaded and its probe panel and slash handler work. Out-of-date flag, `/lmtyas` toggle, compartment entry: **unverified**. Bindings header: **not visible** per owner | dump header | MEDIUM |
| Q11 | Indoors vs outdoors | | skipped (not tested) | none | n/a |
| Q12 | Grouped vs solo | none (grouped) vs paths/outdoors (solo) | no difference seen: Q1, Q2, Q6 and anim behaved the same grouped and solo. Not a controlled comparison (tags missing for #1-#14) | #1-#13 vs #15-#20 | MEDIUM |
| Campfire | Forever camping campfire | | skipped (not tested); the Plan 05 campfire step covers it | none | n/a |

Note on Q3 rows: Q3a is `PerformEmote("TALK", "none")` and Q3b is `PerformEmote("TALK")`. Records #2, #6 and #7 were run without a target; the target-selected comparison is #21 versus #22.

## Send Design Contract

```
INPUT_PATH = binding-body
ANIM_TARGET_ARG = none
ANIM_TARGET_WARNING = no
MULTI_ACTION_PER_PRESS = yes
PERFORMEMOTE_NEEDS_HW = no
FAILURE_SIGNAL = event:ADDON_ACTION_BLOCKED
COLD_START_SV = ok
EMOTE_FORMAT = server-prefixes-name
INDOORS_DIFFERS = unknown
CAMPFIRE_DIFFERS = unknown
```

- `INPUT_PATH = binding-body`: button (#1) and Bindings.xml body keybind (#15-17) both sent. Slash/editbox/compartment are untested and not needed for the decision.
- `ANIM_TARGET_ARG = none`: #21 (arg `"none"`) stayed untargeted with a target selected; #22 (omitted) named the target.
- `ANIM_TARGET_WARNING = no`: the `"none"` variant suppressed the target name (D-06 warning not needed). Keep the warning code optional or drop it.
- `MULTI_ACTION_PER_PRESS = yes`: #19, #12, #13, #20 all passed (Q6c not run). Information only; D-05 stays one action per press.
- `PERFORMEMOTE_NEEDS_HW = no`: #11 (deferred 0.5 s) played. The press path satisfies it anyway.
- `FAILURE_SIGNAL = event:ADDON_ACTION_BLOCKED`: seen only for hardware-event-less sends, which the press path cannot produce. In Phase 1 the behaviour is the same as `none`: advance when the call does not throw, status says "Sent".
- `COLD_START_SV = ok`: marker survived reloads and restarts.
- `EMOTE_FORMAT = server-prefixes-name`: the CHAT_MSG_EMOTE payload (#5) has no name or asterisks, consistent with server-side name prefixing. The owner's visual check of the chat frame is pending (covered by Plan 05 campfire step 4).
- `INDOORS_DIFFERS` and `CAMPFIRE_DIFFERS = unknown`: Q11 and the campfire case were not run.

## Decisions for Plan 05

- One action per press regardless of Q6 (D-05). `line.alsoAnim` stays a deferred option; Q6 shows multi-send per press works on this build, but Q6c was not run.
- **Bug to fix in Plan 05 Task 1 (Sender.lua lines 39-41):** the current Sender treats `ret ~= true` from `PerformEmote` as `emote_rejected`. The probe shows `PerformEmote` returns `false` on successful animations. As written, every anim line would fail and block the story. Anim success must be "pcall did not throw", and `ret` must not be used as a rejection signal (update `tests/wowstub.lua` and `tests/sender_player_spec.lua` to return `false` on success). The `emote_rejected` copy may stay as an unused or rare path.
- Anim call shape: `PerformEmote(token, "none")`. `ns.Sender.ANIM_TARGET_ARG = "none"` is already the default. No D-06 target warning is required (`ANIM_TARGET_WARNING = false`).
- Status wording: "Sent", never "delivered". Nothing is sent from timers (Q4 confirms SAY/EMOTE are blocked outside the press stack).
- Open UX issue: verify where addon bindings appear in Forever's Key Bindings UI (the header "Let Me Tell You A Story" was not visible to the owner). Plan 05 owner step 2 must check this; if hidden, document the `/run SetBinding(...)` fallback or investigate the binding header registration.
- Phase 2 flags: PLAY-07 (own echo is reliable at 0.12-0.28 s and `ADDON_ACTION_BLOCKED` exists as a drop signal). PLAY-05 not needed (`COLD_START_SV = ok`).
- Still unverified, to be covered by Plan 05 Task 3: out-of-date flag, `/lmtyas` and compartment toggle, hidden-window keybind, emote chat display, indoors, campfire.

## Rerun

After a Forever patch, rebuild the dev zip with `.venv/Scripts/python tools/build.py --dev`, install it into `<WoW>\_forever_\Interface\AddOns\` (delete the old `lmtyas` folder first), and repeat the Plan 01-03 Task 1 steps. Set a tag with `/lmtyas probe tag <label>` before each group of cases so the records are labelled.
