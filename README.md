# Let Me Tell You A Story (lmtyas)

A teleprompter for campfire storytellers on WoW: Forever. Open a story, press one button or key, and the next line is sent in character as `/say`, an `/e` emote or an animation, at your own pace.

The addon ships with original, lore-grounded stories and lets you write, import and share your own.

## Install

- **CurseForge:** install "Let Me Tell You A Story" with the CurseForge app, or download the zip from the project page.
- **Manual:** unzip so that the folder is `World of Warcraft\_forever_\Interface\AddOns\lmtyas`.
- Fully restart the game client after the first install (a `/reload` is not enough for new files).

## Quick start

1. Open lmtyas with `/lmtyas`, the minimap button or the AddOn Compartment entry. The Library opens. Choose a story and press Tell. If you have already begun it, the button says Continue and takes you back to your line.
2. Bind keys under Key Bindings -> AddOns -> Let Me Tell You A Story. There are no default keys. The menu in the window (the three dots, then Key bindings), or `/lmtyas keys`, opens Key Bindings for you.
3. Pick a story from the Library (`/lmtyas library`).
4. Press the Send next line button or your keybind. One press sends one line. The button shows your key.

You can close the window and keep telling the story with your keybinds.

The first time you log in, a welcome window offers three ways to begin: try the starter story in rehearsal, choose a story, or set a key. `/lmtyas welcome` opens it again.

## Telling a story

- A line is sent as `/say`, as an emote (`/e`), or as an animation such as `/bow`. Teller notes are for your eyes only and are never sent.
- Every line has a number and a thin rule under it, and the line to say now is larger. White is spoken, orange is an emote and pale gold is an animation.
- Back, Skip and Restart move through the story without sending anything. Restart is in the menu. They have key bindings too.
- Click a line to move there. Point at it first, and the status line tells you what the click does. A click never sends anything.
- Emotes, beside the line counter, leaves out every emote and animation when it is off. They turn grey, and Send goes to the next spoken line. The choice holds for all stories.
- You can edit a line before sending it, or improvise. Edit line changes it for this telling only. To keep a change, choose Edit in Write in the menu, or Make my own copy for a bundled story.
- Stories can branch. When a choice appears, press Choose option 1 to 9 (button or key) to pick a path.
- Your place in a story is remembered, so you can resume later.
- After the last line the Send button becomes Next: and the title of the next story on your Tonight list. Without one it says Choose next story and opens the Library. Your Send key sends nothing more until you go back, restart or load a story.

### Your audience

- What nearby players answer with `/say`, `/e` or an emote shows above the buttons for 30 seconds, at most three lines. A line with your name stands out in gold. Nothing is saved.
- A thin line in the Send button fills while your listeners read the last line. It is only a hint: press whenever you like.
- Both can be turned off in Settings.

### At the campfire

Sit down at a campfire, and after a few seconds a small box asks whether you will tell a story. Choose a story opens the Library, and nothing is sent. It asks at most once per fire, never in combat or while you are telling, and goes away by itself. You can turn it off in Settings.

### Rehearse first

Choose Rehearse in the menu to practise a story from line 1. Each line appears only in your own chat, marked `[Rehearsal]`, and nothing is sent. Choices, Back, Skip, Restart and your keys work as usual. End rehearsal takes you back to the line you were on, and your next Send is public again.

## Bundled stories

- A short starter story plus 74 original retellings of Azeroth lore, from the Barrens to the Plaguelands, each with a teller of its own. Some take four minutes, a few take eight. Many are made to be told at the door of a dungeon.
- The Library shows the list on the left and the chosen story on the right. The tabs are All, Nearby, Tonight, Favourites and Yours. Search looks in titles, places, moods, authors and the words of the stories. What is found only in the words comes last, under a heading of its own. Filter narrows the list, and Pick for me chooses a story.
- All has its stories on shelves. Sort them by Region, Dungeon, People, Mood or Length, or choose A-Z for one plain list. Click a shelf to open or close it. The Library remembers your choice, and a search looks on every shelf.
- Library, Write and Settings are pages of one window. The tabs at the top take you from one to another.
- The prompter takes the place of that window while you tell, and stays small so that you see the fire. Library at its top left takes you back, and your line is kept. A strip at the top of every page then says which story you are telling, and Return goes back to it. If you press your Send key on a page, the first press only returns to the story; the next one sends.
- Nearby shows the stories set in the zone or dungeon you are in, those of a dungeon first. Your own story belongs to a dungeon when you write its name as one of the zones.
- Click the star on a story to make it a favourite. The Favourites tab shows them. Your characters share favourites.
- Tonight is your list for the evening: add stories, put them in order, and each gets a tick when you have told its last line. Each character has its own list.
- Delete removes one of your own stories, after asking you. Hide takes a bundled story off the list, for all your characters. Filter > Show hidden stories lists the hidden ones, and Show again brings one back.
- More holds Edit text for your own stories, and Duplicate, which makes your own copy of a bundled story to change. It also copies your stories as text.
- Each story has a background sheet that cites its sources.

## Write your own story

Choose Write at the top of the window or type `/lmtyas new`, give the story a title, write or paste your text and press Save. The story is then chosen in the Library, ready to tell. What it is about, zone, tone, faction, suits and tags are optional and sit on the Details tab, beside Preview. What you have not saved is kept as a draft, also when you log out. Help, beside the window, has a button for everything you can write: click one to put it in your text. The Insert example button fills an empty box with a short story that uses it all.

One text line is one story line. This short story shows the basics:

```
say: Come close, friends.
*pokes the fire*
# Teller note: pause here for effect.
? Which tale do they want?
-> The drowned bell @bell
-> The red fox @fox

@bell
They say a bell still rings under the lake...
-> @ending

@fox
A fox once outwitted a whole village...
-> @ending

@ending
/bow

@background
## Sources
Original work.
```

- Plain text is said. Use `say:` to say a line that starts with a special character.
- `*text*`, `/e` and `/me` send emotes. `/yell` and `/y` yell.
- `[Dwarf] text` right under a line is told instead of it when you are a dwarf. Any race, `Alliance` or `Horde` works, and more than one: `[Orc, Troll]`. It follows Tell as in the settings.
- A line with a single animation command such as `/bow`, `/cheer` or `/kneel` plays that animation. Help shows all of them.
- `#` starts a teller note.
- `@name` starts a section; `->` lines offer choices.
- `@background` with `##` headings adds a background sheet.
- Errors block Save and warnings do not. A title is required. Lines over 255 bytes are split automatically.

## Share and back up your stories

- **One story:** in the Library, choose More and Copy as text. Press Ctrl+C, and send the text to a friend or keep it in a file. It holds the title, the details and the story.
- **All of them:** More and Copy all my stories. A large collection is shown in parts; copy each part.
- **Back again:** choose Write and paste the text. One story fills the fields for you. With several stories the window lists what will happen to each, and one press saves them all.
- Nothing is overwritten: a story whose title is taken is saved with a number after it, and one you already have is skipped.

## Settings

Choose Settings at the top of the window or type `/lmtyas settings`. The same settings are under Options > AddOns in the game menu.

- **Background opacity:** how much you see through the prompter and its Background sheet, 70 to 100 percent. Settings shows how it looks. The other windows are always solid.
- **Text size.**
- **Tell as:** which race or faction the stories are told as. Auto uses your character.
- **Send emotes:** off leaves out the emotes and animations of every story. The Emotes button in the prompter does the same.
- **Minimap button:** show or hide it.
- **Show replies from nearby players** and **Show reading time:** on from the start.
- **Offer a story at a campfire:** on from the start.
- **Reset all lmtyas data:** deletes everything after asking you first.

## Commands and key bindings

| Command | What it does |
|---------|--------------|
| `/lmtyas` | Open the Library, or the story you were telling. Again closes it |
| `/lmtyas library` | Open the story library |
| `/lmtyas new` | Open Write |
| `/lmtyas settings` | Open the settings |
| `/lmtyas minimap` | Show or hide the minimap button |
| `/lmtyas keys` | Open Key Bindings |
| `/lmtyas welcome` | Open the welcome window |
| `/lmtyas reset` | Delete all lmtyas data (asks first) |
| `/lmtyas help` | List the commands |

Key bindings: Show / hide prompter, Send next line, Previous line, Skip line, Restart story, Choose option 1 to Choose option 9.

## Fair play

Nothing is sent without a press. No timer and no automation ever sends a line. One press sends at most one chat message, as Blizzard's hardware-event rule requires.

## License

- Code: MIT, see [`LICENSE`](LICENSE).
- Story text: CC BY-NC 4.0, see [`Stories/LICENSE`](Stories/LICENSE).

Warcraft and its lore are trademarks of Blizzard Entertainment; these are original fan retellings, sources cited in each story's background sheet.

## Source and issues

https://github.com/tjoffe75/lmtyas
