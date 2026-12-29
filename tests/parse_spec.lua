local _, ns = ...
local P, S = ns.Parse, ns.Story

local function has(list, needle)
  for _, e in ipairs(list) do
    if (e.msg or e):find(needle, 1, true) then return true end
  end
  return false
end
local function run(text) return P.Run(text) end
local function line1(res, kind)
  for _, it in ipairs(res.items) do if it.kind == kind then return it end end
end
local function main(res) return res.nodes.main.lines end

-- D-07 reference example
local ref = [[
say: Come close, friends.
*pokes the fire*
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
]]
do
  local r = run(ref)
  T.eq(#r.errors, 0, "reference: zero errors")
  T.eq(main(r)[1].kind, "say", "reference: main say")
  T.eq(main(r)[2].kind, "emote", "reference: main emote")
  T.eq(r.nodes.main.choice.prompt, "Which tale do they want?", "reference: prompt")
  T.eq(#r.nodes.main.choice.options, 2, "reference: 2 options")
  T.eq(r.nodes.main.choice.options[1].target, "bell", "reference: option 1 target")
  T.eq(r.nodes.main.choice.options[2].label, "The red fox", "reference: option 2 label")
  T.eq(r.nodes.bell.next, "ending", "reference: bell goto")
  T.eq(r.nodes.ending.lines[1].token, "BOW", "reference: ending anim")
  T.eq(r.stats.choices, 1, "reference: stats choices")
  T.eq(r.stats.sections, 4, "reference: stats sections")
  T.eq(r.stats.anim, 1, "reference: stats anim")
  local story, errs = P.ToStory({ id = "u:1", title = "Ref", source = ref, modified = 5 })
  T.ok(story ~= nil and errs == nil, "reference: ToStory ok")
  T.ok(S.Validate(story), "reference: validates")
  T.eq(story.meta.own, true, "reference: meta.own")
  T.eq(story.rev, 5, "reference: rev")
end

-- say / escape hatch
do
  local r = run("Hello there")
  T.eq(main(r)[1].text, "Hello there", "plain say")
  T.eq(main(run("say: *not an emote*"))[1].text, "*not an emote*", "say escape *")
  T.eq(main(run("say: *not an emote*"))[1].kind, "say", "say escape kind")
  T.eq(main(run("/s # not a note"))[1].text, "# not a note", "/s escape #")
  T.eq(main(run("SAY: x"))[1].text, "x", "SAY case-insensitive")
  T.ok(#run("say:").errors > 0, "say: empty is error")
  T.ok(has(run("/s").errors, "needs text"), "/s alone is error")
end

-- emote
do
  T.eq(main(run("*pokes the fire*"))[1].kind, "emote", "star emote kind")
  T.eq(main(run("*pokes the fire*"))[1].text, "pokes the fire", "star emote text")
  T.eq(main(run("/e nods"))[1].text, "nods", "/e emote")
  T.eq(main(run("/me nods"))[1].text, "nods", "/me emote")
  T.ok(#run("/e").errors > 0, "/e alone is error")
  local r = run("**")
  T.eq(main(r)[1].kind, "say", "** is say")
end

-- note
do
  local r = run("# remember the bell\nHi")
  T.eq(main(r)[1].kind, "note", "note kind")
  T.eq(main(r)[1].text, "remember the bell", "note text")
  T.eq(r.stats.note, 1, "stats note")
end

-- anim and slash
do
  T.eq(main(run("/bow"))[1].token, "BOW", "anim bow")
  T.eq(main(run("/BOW"))[1].token, "BOW", "anim upper")
  T.eq(main(run("  /kneel  "))[1].token, "KNEEL", "anim kneel trimmed")
  T.ok(has(run("/moonwalk").errors, "/moonwalk is not a storyteller animation"), "/moonwalk error")
  T.eq(main(run("/bow"))[1].token, "BOW", "bow")
  T.eq(main(run("/excited\n/TalkQ"))[1].token, "TALKEX", "a friendlier word")
  T.eq(main(run("/excited\n/TalkQ"))[2].token, "TALKQ", "and the client's own")
  T.ok(#run("/w Hello").errors > 0, "/w error")
  T.eq(#main(run("/w Hello")), 0, "slash never becomes say")
  T.eq(#main(run("/moonwalk")), 0, "unknown anim not stored")
end

-- yell
do
  local r = run("/yell To arms!\n/Y Now!\n/yell")
  T.eq(main(r)[1].kind .. main(r)[1].text, "yellTo arms!", "/yell")
  T.eq(main(r)[2].kind .. main(r)[2].text, "yellNow!", "/y")
  T.eq(r.stats.yell, 2, "counted")
  T.ok(has(r.errors, "/yell needs text"), "/yell alone")
end

-- a line for one race
do
  local r = run("Hi.\n[Dwarf, night elf] Ho.\n\n[horde] *Zug.*\n[Horde] Zug.\n[Murloc] Mrgl.\n*waves*\n[Undead] *waves a bony hand*\n[Orc] nods")
  local l = main(r)
  T.eq(#l, 3, "they are no lines of their own")
  T.eq(l[1].variants.Dwarf, "Ho.", "race")
  T.eq(l[1].variants.NightElf, "Ho.", "two at once")
  T.eq(l[1].variants.Horde, "Zug.", "faction")
  T.ok(has(r.errors, "the line above is spoken"), "an emote cannot stand in for speech")
  T.eq(#r.errors, 1, "that is the only mistake")
  T.eq(l[2].text, "[Murloc] Mrgl.", "no race: said as it is")
  T.ok(has(r.warnings, "brackets and all"), "with a warning")
  T.eq(l[3].variants.Scourge, "waves a bony hand", "Undead, and the stars are optional")
  T.eq(l[3].variants.Orc, "nods", "same kind as the line above")
  T.ok(has(run("[Dwarf] Ho.").errors, "right under the line"), "nothing above")
  T.ok(has(run("Hi.\n# note\n[Dwarf] Ho.").errors, "right under the line"), "a note is no line")
  T.ok(has(run("Hi.\n[Dwarf, Murloc] Ho.").errors, "no race called Murloc"), "half known")
  T.ok(has(run("Hi.\n[Dwarf] Ho.\n[Dwarf] Hu.").errors, "already a line for Dwarf"), "twice")
  T.ok(has(run("Hi.\n[Dwarf]").errors, "told instead after"), "empty")
  T.ok(has(run("Hi.\n[Dwarf] " .. string.rep("a ", 200)).errors, "too long for one race by 144"), "too long")
  T.ok(has(run(string.rep("a ", 200) .. "\n[Dwarf] Ho.").errors, "Make two lines"), "line above too long")
  T.eq(main(run("say: [Dwarf] Ho."))[1].text, "[Dwarf] Ho.", "say: keeps it as speech")
  local story = ns.Parse.ToStory({ id = "u:1", title = "T", source = "Hi.\n[Dwarf] Ho.", modified = 1 })
  T.eq(ns.Story.BuildPlaylist(story, { race = "Dwarf" })[1].text, "Ho.", "told by a dwarf")
  T.eq(ns.Story.BuildPlaylist(story, { race = "Gnome" })[1].text, "Hi.", "and by a gnome")
end

-- unclosed star
do
  local r = run("*starts but no end")
  T.eq(main(r)[1].kind, "say", "unclosed star is say")
  T.ok(#r.warnings >= 1, "unclosed star warns")
end

-- sections
do
  local r = run("Intro\n@Bell\nRing\n@bell\nAgain")
  T.ok(r.nodes.bell ~= nil, "@Bell lowercased")
  T.ok(has(r.errors, "appears twice"), "duplicate section error")
  T.ok(has(run("@bad name!\nx").errors, "not a valid section name"), "bad name error")
  local e = run("Hi\n@empty\n@other\nHo")
  T.ok(has(e.warnings, "empty"), "empty section warning")
  local m = run("@main\nHi")
  T.eq(#m.errors, 0, "explicit @main first is fine")
  T.ok(has(run("Hi\n@main\nHo").errors, "appears twice"), "@main after content duplicates")
end

-- choices
do
  T.ok(has(run("Hi\n? Which?\n-> A @a\n@a\nx").errors, "2-9 options"), "1 option error")
  local many = { "Hi", "? Pick?" }
  for i = 1, 10 do many[#many + 1] = "-> O" .. i .. " @a" end
  many[#many + 1] = "@a"
  many[#many + 1] = "x"
  T.ok(has(run(table.concat(many, "\n")).errors, "2-9 options"), "10 options error")
  local r = run("Hi\n? Which?\n-> A @a\n-> B @a\nstray text\n@a\nx")
  T.ok(has(r.errors, "unreachable"), "text after options unreachable")
  T.eq(#run("Hi\n-> @a\n@a\nx").errors, 0, "goto outside choice ok")
  T.ok(has(run("Hi\n-> Label @a\n@a\nx").errors, "stray option"), "stray option error")
  T.ok(has(run("Hi\n-> @a\nmore\n@a\nx").errors, "unreachable"), "content after goto error")
  T.ok(has(run("Hi\n? Q?\n-> A @a\n-> B @nope\n@a\nx").errors, "nope"), "missing target error from Validate")
end

-- background
do
  local r = run("Hi\n@background\n## Names\na\nb\n## Places\nc\n")
  T.eq(#r.errors, 0, "background zero errors")
  T.eq(#r.background, 2, "background 2 sections")
  T.eq(r.background[1].heading, "Names", "bg heading 1")
  T.eq(r.background[1].text, "a\nb", "bg text 1")
  T.eq(r.background[2].text, "c", "bg text 2")
  T.ok(#run("Hi\n@background\nloose\n## H\nx").errors > 0, "body before heading error")
  local h = run("Hi\n@background\n## H\n# x\n")
  T.eq(h.background[1].text, "# x", "# inside background is body")
  local after = run("Hi\n@background\n## H\nx\n@later\nMore")
  T.ok(after.nodes.later ~= nil, "section after background")
  T.eq(after.nodes.later.lines[1].text, "More", "line after background goes to section")
end

-- normalisation and line numbers
do
  local r = run("\239\187\191Hello\r\n\r\n\tWorld\rThere")
  T.eq(#main(r), 3, "CRLF/CR/BOM normalised")
  T.eq(main(r)[2].text, "World", "tab normalised")
  local e = run("Hi\n\n\n/moonwalk")
  T.eq(e.errors[1].line, 4, "physical line number counts blanks")
end

-- long lines and sanitising
do
  local long = string.rep("word ", 60)
  local r = run(long)
  T.eq(#main(r), 1, "long line not split in nodes")
  T.eq(line1(r, "say").parts, 2, "long line parts = 2")
  T.ok(has(r.warnings, "sent as 2 messages"), "long line warns")
  local p = run("|cffff0000red|r")
  T.ok(not main(p)[1].text:find("|", 1, true), "pipe stripped")
  T.ok(#p.warnings >= 1, "pipe warns")
  local q = run("Hi\n/|cffff0000xx")
  for _, e in ipairs(q.errors) do T.ok(not e.msg:find("|", 1, true), "error text has no pipe") end
end

-- caps
do
  local big = run(string.rep("a", S.MAX_SOURCE_BYTES + 1))
  T.eq(#big.errors, 1, "too long single error")
  T.ok(has(big.errors, "too long"), "too long message")
  local rows = {}
  for i = 1, S.MAX_LINES + 1 do rows[i] = "x" end
  T.ok(has(run(table.concat(rows, "\n")).errors, "too many lines"), "too many lines error")
  T.ok(has(run("# only a note\n@x\n# n").errors, "nothing to say yet"), "no sendable line from Validate")
end

-- background heading limit, the same in the parser as in the validator
do
  local function errs(n) return run("Hi\n@background\n## " .. ("h"):rep(n) .. "\nx").errors end
  T.eq(#errs(S.BG_HEADING_MAX), 0, "heading at the limit")
  T.ok(has(errs(S.BG_HEADING_MAX + 1), "the heading is too long by 1"), "heading over the limit says by how much")
end

-- stats
do
  local r = run("Hi\n*waves*\n# n\n/bow\n? Q?\n-> A @a\n-> B @a\n@a\nx")
  T.eq(r.stats.say, 2, "stats say")
  T.eq(r.stats.emote, 1, "stats emote")
  T.eq(r.stats.note, 1, "stats note")
  T.eq(r.stats.anim, 1, "stats anim")
  T.eq(r.stats.choices, 1, "stats choices")
end

return T.failures()
