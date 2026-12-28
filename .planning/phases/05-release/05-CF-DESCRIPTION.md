# CurseForge description draft

Paste-ready text for the CurseForge project page (plan 05-04 uses it).

Rewritten on 2026-12-28 for v1.0.0-beta2, following CurseForge's own advice.

## Why it is written this way

- The first sentence says what the player gets. The summary is one sentence and does not repeat the description (CurseForge policy).
- It says the most important things early: the audience needs no addon, and nine stories are included.
- Show before explaining: two real lines from the starter story come before the feature list.
- Features are short lines with the benefit in bold, not button names. No walls of text.
- A first story in three steps, then limits stated openly under "Good to know".
- Links and license come last (CurseForge policy: outside links at the bottom).
- Screenshots go in the project's Images tab, best one first.

Sources: https://blog.curseforge.com/how-to-create-the-best-project-page/, https://blog.curseforge.com/how-to-pass-moderation-review-on-curseforge-2/, https://support.curseforge.com/en/support/solutions/articles/9000197279.

## Project settings

- **Name:** Let Me Tell You A Story
- **Summary:** A teleprompter for roleplayers: tell campfire stories line by line, in character, one press at a time.
- **Game:** World of Warcraft
- **Flavor:** WoW: Forever
- **Category:** Roleplay
- **License:** MIT (code). Story text is CC BY-NC 4.0, see `Stories/LICENSE`.
- **Source:** https://github.com/tjoffe75/lmtyas

## Description (paste into CurseForge, Markdown)

**Tell a story at the campfire without typing a word.** Let Me Tell You A Story is a teleprompter for roleplayers: the whole story is in front of you, and each press of a button or key says the next line in character. You set the pace. Your audience needs no addon.

This is what the people around the fire see:

> *Aldren leans closer to the flames and warms both hands.*
> **Aldren says:** Come in close, friends. The night is long and the fire is kind.

## What you can do

- **Tell line by line.** One press sends one line as `/say`, an emote or an animation such as `/bow`. You can hide the window and tell the whole story with a key.
- **Stay in control.** Go back, skip, or change a line just before you say it. Your place in every story is remembered.
- **Rehearse in private.** Practise a story from start to end. Only you see the lines.
- **Let the audience choose.** Stories can branch, so your listeners decide what happens next.
- **Start right away.** Nine stories are included: a short starter story and eight original retellings of Azeroth lore, from Hogger to Karazhan. Each has a background sheet with names, places and sources, for when someone asks.
- **Write your own.** Type or paste a story, or duplicate an included one and change it.

## Your first story

1. Type `/lmtyas`, or click the minimap button. The first time you log in, a welcome window helps you begin.
2. Press **Library**, choose a story and press **Tell**.
3. Press **Send next line**. That is all.

To use a key instead, open the gear in the window and choose **Key bindings**. No keys are set from the start.

## Write your own story

One line of text is one line of the story. Open `/lmtyas import` and write:

```
Come close, friends.
*pokes the fire*
# A note to yourself. It is never sent.
? Which tale do they want?
-> The drowned bell @bell
-> The red fox @fox

@bell
They say a bell still rings under the lake...

@fox
A fox once outwitted a whole village...
```

Plain text is said, `*text*` is an emote, and `->` gives the audience a choice. A preview shows mistakes before you save, and long lines are split for you. **Insert example** fills in a longer story that explains the rest.

## Good to know

- Made for WoW: Forever only.
- Nothing is sent by itself. There are no timers and no automation: one press is at most one chat message.
- Bundled stories and all menus are in English. Your own stories can be in any language your chat can show.
- Quit the game before you install or update. A `/reload` is not enough.
- `/lmtyas help` lists all commands.

## Feedback and license

Found a bug, or have an idea? Tell us on [GitHub](https://github.com/tjoffe75/lmtyas/issues).

The code is MIT. The story text is CC BY-NC 4.0. Warcraft and its lore are trademarks of Blizzard Entertainment. These are original fan retellings.

## Coming in the next version

Not on the page yet, and not in `v1.0.0-beta2`. Add this only when a file with phases 4.6 and 4.7 is published.

Under "What you can do":

- **See your audience answer.** What nearby players say or do shows right above the buttons, and a line with your name stands out.
- **Feel the pace.** A thin line fills while your listeners read. It is a hint and never sends anything.
- **Find a story for the place.** Stories set in the zone you are in come first, and you can star your favourites.
- **Plan the evening.** Put stories on your Tonight list, and the next one is a click away when a story ends.
- **Be reminded at the fire.** Sit down at a campfire, and a small box asks whether you will tell a story. Once per fire, and you can turn it off.
- **Share and back up.** Copy one story, or all of them, as text. Paste it into Import to get everything back. Nothing is overwritten.

Under "Good to know", replace the line about timers, since the addon now uses timers for what it shows:

- Nothing is sent by itself. No timer and no automation ever sends a line: one press is at most one chat message.
- Replies from nearby players are shown for 30 seconds and never saved. You can turn them off in Settings.

## When the file with fifteen stories is published

Replace the **Start right away** line with:

- **Start right away.** Fifteen stories are included: a short starter story and fourteen original retellings of Azeroth lore, from Hogger to the Plaguelands. Laugh at a rocket race, or go quiet for a girl and her doll. Each has a background sheet with names, places and sources, for when someone asks.

## Pictures

Made by `tools/gallery.py` into `dist/gallery/` (1920 x 1080). They show the addon's real windows, drawn by the simulator on an empty stage, not in the game. Upload them to the Images tab in this order, once the file with fifteen stories is published, since they show the new stories:

| File | Title | Description |
|------|-------|-------------|
| `1_prompter.png` | Tell it line by line | One press says the next line, in character. |
| `2_library.png` | Fifteen stories to begin with | Funny, sad and eerie tales of Azeroth. |
| `3_choice.png` | Let the audience choose | Stories can branch, and your listeners decide. |
| `4_background.png` | Know your story | Names, places and answers beside you. |
| `5_import.png` | Write your own | Plain text in, a story out. |

One picture has to be taken in the game: people around a real campfire, with the prompter open and the chat visible. Put it first. Hide other players' names (Alt+Z hides everything, so turn names off in Options instead), or ask them.
