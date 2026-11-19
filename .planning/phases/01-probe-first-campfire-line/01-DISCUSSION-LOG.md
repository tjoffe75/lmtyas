# Phase 1: Probe & First Campfire Line - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-11-19
**Phase:** 01-probe-first-campfire-line
**Areas discussed:** Emote line style, Animation lines, Placeholder story, Probe session (+ install/keybind follow-ups)

---

## Emote line style

| Option | Description | Selected |
|--------|-------------|----------|
| Plain /e | "Tjoff throws a branch on the fire." with the name from the server | ✓ |
| /e with asterisks | "Tjoff *throws a branch on the fire*" | |
| Asterisks in /say | Sent as speech | |

| Option (prompter display) | Description | Selected |
|--------|-------------|----------|
| With your name | Shows exactly what listeners see | ✓ |
| Stored text only | The UI-SPEC default | |
| Asterisks, display only | | |

| Option (punctuation) | Description | Selected |
|--------|-------------|----------|
| Send as written | No auto-fix | ✓ |
| Add a period if missing | | |
| You decide | | |

**User's choice:** Plain /e, the name shown in the prompter, sent exactly as written.

---

## Animation lines

| Option | Description | Selected |
|--------|-------------|----------|
| Own line, own press | One action per press | ✓ |
| Pair with speech if probe allows | | |
| Animation-only, no text | | |

| Option (target) | Selected |
|--------|----------|
| Always untargeted | ✓ |
| Targeted is fine | |
| Block and warn | |

| Option (token set) | Selected |
|--------|----------|
| Curated storyteller set | ✓ |
| Full verified list | |
| You decide | |

| Option (display) | Selected |
|--------|----------|
| Friendly name | ✓ |
| Expected chat text | |
| Raw token | |

---

## Placeholder story

| Question | Options | Selected |
|----------|---------|----------|
| What it is | Tellable mini-story / Obvious test text / First real lore story | Tellable mini-story |
| Who writes | Claude drafts, you edit / I write it / Claude drafts, no review | Claude drafts, you edit |
| Language | English / Swedish / English + one Swedish line | English |
| End of story | Stop, offer Restart / Loop to line 1 | Stop, offer Restart |
| After Phase 1 | Keep as starter / Remove before release / Decide later | Keep as starter story |

---

## Probe session

| Question | Options | Selected |
|----------|---------|----------|
| Where and with whom | Alone, quiet outdoor spot / With a friend / At a campfire with the RP group | Alone, quiet outdoor spot |
| Optional cases (multi) | Indoors/city, Grouped vs solo, Near a Forever campfire | All three |
| Probe code after Phase 1 | Keep in repo, exclude from package / Debug flag / Delete | Keep in repo, exclude from package |
| Fallback needed | Stop and ask me / Try automatically | Stop and ask me |
| How results return | Copy-paste dump / SavedVariables file / Either | Copy-paste dump |

## Install / keybind

| Question | Selected |
|----------|----------|
| WoW install path | Free text: "skapa ett paket som jag själv installerar enligt wow forever standard addon regler" ("make a package that I install myself following the standard WoW: Forever addon rules"). No junction; the user installs it themselves |
| Package form | Zip with lmtyas/ folder |
| Default keybind | No default, the user binds it |

## Claude's Discretion

- Friendly names for anim tokens, the build-script tech, the dev/release package split, the repo layout, and the starter story's title and text (with user approval).

## Deferred Ideas

- Anim and speech pairing in one press (only if the probe allows it, needs a later user decision)
- More anim tokens
- A debug-flag probe in the release build
