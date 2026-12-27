# CurseForge description draft

Paste-ready text for the CurseForge project page (plan 05-04 uses it).

Updated for phases 4.3 and 4.4 on 2026-12-28. The published page still has the beta1 text: paste this version when the next beta is out, not before.

## Project settings

- **Name:** Let Me Tell You A Story
- **Summary:** Teleprompter for roleplay storytellers - send your story line by line.
- **Game:** World of Warcraft
- **Flavor:** WoW: Forever
- **Category:** Roleplay
- **License:** MIT (code). Story text is CC BY-NC 4.0, see `Stories/LICENSE`.
- **Source:** https://github.com/tjoffe75/lmtyas

## Description (paste into CurseForge, Markdown)

**Let Me Tell You A Story** is a teleprompter for campfire storytellers on WoW: Forever. Open a story, press one button or key, and the next line is sent in character as `/say`, an `/e` emote or an animation, at your own pace.

### Features

- One press sends one line. Nothing is automated, no timers.
- Original, lore-grounded stories: a starter story plus 8 retellings of Azeroth lore, each with a background sheet citing its sources.
- Library with filters and "pick for me". Under More... you can duplicate a bundled story and make it your own.
- Write or import your own stories with a simple text markup. Branching stories let the audience choose the path.
- Rehearse a story in private: the lines appear only in your own chat and nothing is sent.
- Edit or improvise lines live. Go back, skip or restart at any time. Your place is remembered.
- Point at any line to see what a click does. A click never sends anything.

### Getting started

1. Open lmtyas with `/lmtyas`, the minimap button or the AddOn Compartment entry.
2. Bind keys in Key Bindings -> AddOns -> Let Me Tell You A Story (the gear in the window or `/lmtyas keys` opens it). No default keys are set.
3. Pick a story in the Library (`/lmtyas library`) and press Send next line.

A welcome window helps you begin the first time you log in. `/lmtyas welcome` opens it again.

### Write your own

Open `/lmtyas import`. One text line is one story line. Plain text is said, `*text*` is an emote, `/bow` alone on a line is an animation, `#` is a teller note that is never sent. Sections start with `@name`, and `-> Option text @name` lines make a choice:

```
Come close, friends.
*pokes the fire*
? Which tale do they want?
-> The drowned bell @bell
-> The red fox @fox

@bell
They say a bell still rings under the lake...

@fox
A fox once outwitted a whole village...
```

Zone, tone, faction, suits and tags are optional and sit under Details. The Insert example button fills the box with a longer example. Errors block Save, warnings do not, and long lines are split at 255 bytes.

### Settings and commands

The gear in the window or `/lmtyas settings`: background opacity, text size, Tell as (race or faction), minimap button, reset. Other commands: `/lmtyas library`, `/lmtyas import`, `/lmtyas minimap`, `/lmtyas keys`, `/lmtyas welcome`, `/lmtyas reset`, `/lmtyas help`.

### License

Code is MIT. Story text is CC BY-NC 4.0.

Warcraft and its lore are trademarks of Blizzard Entertainment; these are original fan retellings, sources cited in each story's background sheet.

## Screenshot shot list

1. **Prompter mid-story at a campfire.** Stand at a campfire, open a bundled story (for example "Hogger of the Riverpaw") a few lines in, with the current line highlighted. Caption: "Tell it line by line, in your own rhythm."
2. **Chat log.** Same scene with the chat frame showing a `/say` line, an emote and an animation sent one after another. Caption: "One press, one line, in character."
3. **Library.** Library window with filters set and several stories listed. Caption: "Original lore retellings, easy to filter."
4. **Background sheet.** A story's background sheet open on the Sources section. Caption: "Every story cites its sources."
5. **Import window.** Import window with markup on the left and the live preview on the right, no errors. Caption: "Write or paste your own story."
6. **Branching choice.** A story paused at a choice with options 1 and 2 shown. Caption: "Let the audience choose the path."
7. **Settings panel.** `/lmtyas settings` showing opacity, text size, Tell as and minimap button. Caption: "Make it fit your UI."
8. **Key Bindings.** Key Bindings -> AddOns -> Let Me Tell You A Story expanded with numpad keys bound. Caption: "Bind Send next line to any key."
