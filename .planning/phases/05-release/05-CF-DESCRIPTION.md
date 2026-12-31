# CurseForge description draft

Paste-ready text for the CurseForge project page (plan 05-04 uses it).

For v1.0.0-beta16. On the page since 2026-12-31. Paste it with the editor set to Markdown, not WYSIWYG, and always the whole text.

## Why it is written this way

- The first sentence says what the player gets. The summary is one sentence and does not repeat the description (CurseForge policy).
- A large picture comes first: `1_prompter.png` is starred (Feature Media) on the Media tab. The other four stand in the text, one for each subject, so none is shown twice.
- Two real lines from the starter story and three facts come before the features.
- One subject at a time, with the benefit first. Details that the addon itself teaches are left out.
- A first story in three steps, then limits stated openly under "Good to know".
- Links and license come last (CurseForge policy: outside links at the bottom).
- **When a picture is replaced, its address in the text must be changed too**, before the old one is deleted. Star the first picture again if it is the one replaced.

Sources: https://blog.curseforge.com/how-to-create-the-best-project-page/, https://blog.curseforge.com/how-to-pass-moderation-review-on-curseforge-2/, https://support.curseforge.com/en/support/solutions/articles/9000197279.

## Project settings

- **Name:** Let Me Tell You A Story
- **Summary:** A teleprompter for roleplayers: tell campfire stories line by line, in character, one press at a time.
- **Game:** World of Warcraft
- **Flavor:** WoW: Forever
- **Category:** Camping, with Roleplay as an additional one
- **License:** MIT (code). Story text is CC BY-NC 4.0, see `Stories/LICENSE`.
- **Source:** https://github.com/tjoffe75/lmtyas

## Description (paste into CurseForge, Markdown)

**Tell a story at the campfire without typing a word.** The whole story is in front of you, and each press of a button or key says the next line in character. You set the pace.

> *Aldren holds up a small dented lantern, and looks at every face in turn.*
>
> **Aldren says:** Somebody left me a light once. I'd like to know if it was one of you.

**75 stories included** · **Your audience needs no addon** · **Nothing is sent without your press**

---

## Tell it in your own rhythm

- **One press, one line.** Speech, yells, emotes and animations such as `/bow`. Hide the window and tell the whole story with a key, if you like.
- **Always in control.** Go back, skip, or change a line just before you say it. Your place in every story is remembered.
- **Only want to speak?** Turn the emotes off with one click, and every story is told without them.
- **Rehearse in private.** Practise from start to end. Only you see the lines.
- **Hear your audience.** What nearby players say and do shows above the buttons.

## A tale for every fire

![The Library, with a list of stories and one story's page](https://media.forgecdn.net/attachments/2567/604/2_library-png.png)

Laugh at a rocket race, or go quiet for a girl and her doll. There is a short starter story and 74 original retellings of Azeroth lore, from Hogger to Queen Azshara. Each has a teller of its own: a baker, a locksmith, a proud parent who does not see what is wrong. Some take four minutes, a few take eight.

**Waiting for the group outside a dungeon?** Most dungeons have a story to tell at the door. Fifteen of them take four or five minutes and do not give away the way through.

Find one by region, dungeon, people, mood or length, or see the stories set in the zone you are in. Put a few on your **Tonight** list, and the next one is a click away.

## Your listeners decide

![A question in a story, with three answers to pick from](https://media.forgecdn.net/attachments/2567/605/3_choice-png.png)

Some stories stop and ask. Put the question to the fire, press the answer they shout, and the story goes their way. In others they guess, vote, hold their breath, or find that they are the ones who owe the money.

## Ready when somebody asks

![The prompter with the background sheet beside it](https://media.forgecdn.net/attachments/2567/606/4_background-png.png)

Every included story has a background sheet with names, places and sources, right beside your lines.

## Add your own tales

![The Write page, with text, preview and help](https://media.forgecdn.net/attachments/2541/103/5_import-png.png)

One line of text is one line of the story:

```
Come close, friends.
*pokes the fire*
? Which tale do they want?
-> The drowned bell @bell
-> The red fox @fox
```

Help beside your text has a button for everything a story can hold, and a preview shows mistakes before you save. Give a line its own version for a dwarf, a troll or the whole Horde. Share a story with a friend by copying it as text.

---

## Your first story

1. Type `/lmtyas`, or click the minimap button.
2. Choose a story and press **Tell**.
3. Press **Send next line**. That is all.

To use a key instead, open the menu in the window (the three dots) and choose **Key bindings**.

## Good to know

- Made for WoW: Forever only. Quit the game before you install or update.
- No timer and no automation ever sends a line. One press is at most one chat message.
- Included stories and menus are in English. Your own stories can be in any language your chat can show.
- Replies from nearby players are never saved.

## Feedback and license

Found a bug, or have an idea? Tell us on [GitHub](https://github.com/tjoffe75/lmtyas/issues).

The code is MIT. The story text is CC BY-NC 4.0. Warcraft and its lore are trademarks of Blizzard Entertainment. These are original fan retellings.

## Icon

`tools/icon/curseforge.png` (512 x 512), made by `tools/icon/render.py`. The project logo since beta13.

## Pictures

Made by `tools/gallery.py` into `dist/gallery/` (1920 x 1080). They show the addon's real windows, drawn by the simulator on an empty stage, not in the game. Upload them to the Images tab in this order. All five were replaced for beta9, `2_library.png` again for beta11 and beta12, `1`, `3` and `4` for beta13, and `1` to `4` for beta14 and beta15 (beta16 kept them: only line texts differ):

| File | Title | Description |
|------|-------|-------------|
| `1_prompter.png` | Tell it line by line | One press says the next line, in character. |
| `2_library.png` | 75 stories to begin with | Funny, sad and eerie tales of Azeroth. |
| `3_choice.png` | Let the audience choose | Stories can branch, and your listeners decide. |
| `4_background.png` | Know your story | Names, places and answers beside you. |
| `5_import.png` | Write your own | Plain text in, a story out. |

One picture has to be taken in the game: people around a real campfire, with the prompter open and the chat visible. Put it first. Hide other players' names (Alt+Z hides everything, so turn names off in Options instead), or ask them.
