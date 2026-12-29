local _, ns = ...

-- The help beside the writing window: every line in it works, and a click never makes a mistake.
LMTYAS_DB = nil
LMTYAS_CharDB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local W, C, I, H = ns.Write, ns.Copy, ns.Import, ns.WriteHelp
local T1 = C.writeText

local function errorsOf(text) return table.concat(ns.Parse.FormatErrors(ns.Parse.Run(text)), " / ") end
local function warningsOf(text)
  local out = {}
  for _, w in ipairs(ns.Parse.Run(text).warnings) do out[#out + 1] = w.line .. ": " .. w.msg end
  return table.concat(out, " / ")
end
-- "|" in the text is the cursor.
local function at(marked, what, token)
  local pos = marked:find("|", 1, true) - 1
  local text, s, e = W.Apply(marked:gsub("|", ""), pos, what, token)
  return text, s, e, text and text:sub(s + 1, e) or nil
end

-- Where a line goes, and what is marked for typing over
local text, s, e, marked = at("|", "speech")
T.ok(s == 0 and e == #T1.speech, "from the first byte to the last")
T.eq(text, T1.speech, "into an empty box")
T.eq(marked, T1.speech, "the whole example is marked")
text, _, _, marked = at("One.|\nTwo.", "emote")
T.eq(text, "One.\n*pokes the fire*\nTwo.", "on its own line, after the cursor's")
T.eq(marked, "pokes the fire", "marked between the stars")
T.eq(at("O|ne.\nTwo.", "note"), "One.\n# Pause here\nTwo.", "never splits a line")
T.eq(at("One.\n|\nTwo.", "speech"), "One.\n" .. T1.speech .. "\nTwo.", "an empty line is used")
T.eq(at("One.\n|\n@a\nTwo.", "speech"), "One.\n" .. T1.speech .. "\n\n@a\nTwo.", "but not the one above a section")
text, s, e = at("One.|", "anim", "BOW")
T.eq(text, "One.\n/bow", "animation")
T.ok(s == e and e == #text, "cursor after it, nothing marked")
T.eq(at("Å, ä och ö.|", "anim", "SIT"), "Å, ä och ö.\n/sit", "positions are bytes")

-- Never after a question or a jump
local tale = "Hi.\n? Which?\n-> A @a\n-> B @b\n\n@a\nOne.\n-> @b\n\n@b\nTwo."
T.ok(at((tale:gsub("%-> B @b", "-> B| @b")), "speech"):find("Hi.\n" .. T1.speech .. "\n? Which?", 1, true), "goes above the question")
T.ok(at((tale:gsub("One%.\n%-> @b", "One.\n-> @b|")), "emote"):find("One.\n*pokes the fire*\n-> @b", 1, true), "and above a jump")
for _, what in ipairs({ "question", "jump" }) do
  local no, why = at((tale:gsub("Hi%.", "Hi.|")), what)
  T.ok(no == nil and why == "ended", what .. " is refused where one ends the part")
end
local no, why = at("Hi.\n-> @ending\n\n@ending\nBye.|", "jump")
T.ok(no == nil and why == "isEnding", "the ending cannot jump to itself")
no, why = at("Hi.|\n@Background\n## A\nb", "background")
T.ok(no == nil and why == "hasBackground", "one background is enough")
for _, key in ipairs({ "ended", "isEnding", "hasBackground", "tooLong" }) do T.ok(C.writeRefused[key] ~= nil, "a text for " .. key) end

-- A question comes last in its part, with a section for each answer
text, _, _, marked = at("Hi.|\nMore.", "question")
T.ok(text:find("Hi.\nMore.\n? What happens next?\n-> First answer @answer1\n-> Second answer @answer2\n\n@answer1\n", 1, true) == 1, "question last")
T.eq(marked, T1.question, "the question is marked")
T.eq(errorsOf(text), "", "ready to save")
text = at((text:gsub("@answer1\n" .. T1.fill, "@answer1\n" .. T1.fill .. "|")), "question")
T.ok(text:find("@answer3", 1, true) and text:find("@answer4", 1, true), "names that are free")
T.eq(errorsOf(text), "", "a question under an answer")

-- Before the background sheet, also when the cursor is in it
local sheet = "Hi.\n\n@background\n## Names\nAldren.|"
T.eq(at(sheet, "speech"), "Hi.\n" .. T1.speech .. "\n\n@background\n## Names\nAldren.", "speech is no part of the sheet")
text = at(sheet, "question")
T.ok(text:find("@answer2", 1, true) < text:find("@background", 1, true), "sections go before the sheet")
T.eq(errorsOf(text), "", "with a sheet")
T.eq(at("@background\n## Names\nAldren.|", "speech"):sub(1, #T1.speech), T1.speech, "a text that is only a sheet")

-- A line for one race goes under the line it belongs to, and stays with it
text, _, _, marked = at("Hi.|\nMore.", "race", "Dwarf")
T.eq(text, "Hi.\n[Dwarf] Hi.\nMore.", "a copy under the line")
T.eq(marked, "Hi.", "the words are marked")
T.eq(at("Hi.\n[Dwarf] Ho.|\nMore.", "race", "NightElf"), "Hi.\n[Dwarf] Ho.\n[Night Elf] Hi.\nMore.", "another one comes last")
text, _, _, marked = at("Hi.|\n[Dwarf, Orc] Ho.\nMore.", "race", "Orc")
T.eq(text, "Hi.\n[Dwarf, Orc] Ho.\nMore.", "one that is there is not made again")
T.eq(marked, "Ho.", "but marked")
text, _, _, marked = at("*a dwarf waves*|", "race", "Dwarf")
T.eq(text, "*a dwarf waves*\n[Dwarf] *a dwarf waves*", "an emote stays one")
T.eq(marked, "a dwarf waves", "marked between the stars")
T.eq(errorsOf((at("say: *Hush*|", "race", "Orc"))), "", "exact speech too")
T.eq(errorsOf((at("/yell Hey!|", "race", "Orc"))), "", "and a yell")
T.eq(at("Hi.|\n[Dwarf] Ho.", "speech"), "Hi.\n[Dwarf] Ho.\n" .. T1.speech, "nothing comes between them")
-- Not at a told line: the nearest one, above before below
local X = T1.speech
for from, want in pairs({
  ["Hi.\n|"] = "Hi.\n[Dwarf] Hi.\n",
  ["Hi.\n/bow|"] = "Hi.\n[Dwarf] Hi.\n/bow",
  ["A.\n# n|\nB."] = "A.\n[Dwarf] A.\n# n\nB.",
  ["# note|\nHi."] = "# note\nHi.\n[Dwarf] Hi.",
  ["Hi.\n-> @a|\n@a\nx"] = "Hi.\n[Dwarf] Hi.\n-> @a\n@a\nx",
  ["|"] = X .. "\n[Dwarf] " .. X,
  ["/bow|"] = "/bow\n" .. X .. "\n[Dwarf] " .. X,
  ["Hi.\n-> @a\n@a|"] = "Hi.\n-> @a\n@a\n" .. X .. "\n[Dwarf] " .. X,
  ["? Which?|\n-> A @a\n@a\nx"] = X .. "\n[Dwarf] " .. X .. "\n? Which?\n-> A @a\n@a\nx",
}) do
  text = at(from, "race", "Dwarf")
  T.eq(text, want, "race from " .. from)
end
no, why = at("Hi.\n" .. ("word "):rep(80) .. "|", "race", "Dwarf")
T.ok(no == nil and why == "tooLong", "a line in several messages has no versions")
local keys = ns.Voice.VariantKeys()
T.eq(table.concat(keys, " "), "Alliance Horde Dwarf Gnome Human NightElf Orc Skyborne Tauren Troll Scourge", "sides, then A to Z by name")
text = "Hi."
for _, key in ipairs(keys) do text = W.Apply(text, 0, "race", key) end
T.eq(errorsOf(text), "", "one for each race and faction")
T.eq(W.Apply(text, 0, "race", "Orc"), text, "and then no more")

-- Jump makes the ending when there is none
text, _, _, marked = at("Hi.|", "jump")
T.eq(text, "Hi.\n-> @ending\n\n@ending\n" .. T1.ending, "with an ending")
T.eq(marked, "ending", "the name is marked")

-- Any order of clicks, from any place: never an error once something is said
local all = { "yell", "race", "speech", "emote", "note", "exact", "question", "section", "jump", "background", "anim" }
local seed = 7
local function random(n) seed = (seed * 1103515245 + 12345) % 2147483648 return math.floor(seed / 65536) % n + 1 end
local bad
for _ = 1, 300 do
  local story, steps = T1.speech, {}
  for _ = 1, 12 do
    local what, pos = all[random(#all)], random(#story + 1) - 1
    local new, from, to = W.Apply(story, pos, what, what == "race" and keys[random(#keys)] or "WAVE")
    steps[#steps + 1] = what .. "@" .. pos
    if new then
      if from < 0 or to < from or to > #new then bad = bad or "span: " .. table.concat(steps, " ") end
      story = new
    elseif not C.writeRefused[from] then bad = bad or "refused without a reason" end
    local problems = errorsOf(story)
    if problems ~= "" then bad = bad or problems .. " after " .. table.concat(steps, " ") end
  end
end
T.eq(bad, nil, "300 random stories without a mistake")

-- Every line of the help is true: what it shows is what the parser reads
local KIND = { yell = "yell", speech = "say", emote = "emote", anim = "anim", note = "note", exact = "say", question = "choice", section = "section", jump = "goto", background = "section" }
local lines = 0
for _, entry in ipairs(C.writeHelp) do
  if entry.what then
    lines = lines + 1
    local race = entry.what == "race"
    local item = ns.Parse.Run((race and "Hi.\n" or "") .. entry.code).items[race and 2 or 1]
    T.eq(item and item.kind, race and "variant" or KIND[entry.what], entry.code)
    T.ok(H.rows[entry.what] ~= nil, "a row for " .. entry.what)
    T.ok((at("Hi.|", entry.what, race and "Orc" or "BOW")) ~= nil, entry.what .. " can be put in")
  end
end
T.eq(lines, #all, "the help has everything")

-- Mistakes say what to do, on their own line
T.ok(errorsOf("Hi\n/jump"):find("line 2: /jump is not a storyteller animation. Help shows those that work", 1, true), "what works instead")
T.ok(errorsOf("Hi\n? Q?\n-> A @a\n-> B @bb\n@a\nx\n@b\ny"):find("line 4: there is no section @bb. You have @a, @b.", 1, true), "the sections there are")
T.ok(errorsOf("Hi\n-> @end"):find("line 2: there is no section @end. Start one", 1, true), "or none")
T.ok(warningsOf("Hi\n\n@lost\nx"):find("3: nothing leads to @lost yet", 1, true), "a section nobody reaches")
T.ok(errorsOf("Hi\n-> @a\n@a\nx\n-> @b\n@b\ny\n-> @a"):find("go round in a circle", 1, true), "a circle")
local els = I:BuildPreview(ns.Parse.Run("Hi\n-> @end"))
T.eq(els[2].kind, "goto", "the line keeps its row")
T.ok(#els[2].msgs == 1 and els[2].msgs[1].sev == "error", "with the mistake under it")

-- The panel
T.eq(H.frame:IsShown(), false, "hidden with its window")
I:Open()
T.eq(H.frame:IsShown(), true, "open the first time")
local eb, cursor, span = I.box:GetEditBox(), 0, nil
eb.GetCursorPosition = function() return cursor end
eb.SetCursorPosition = function(_, pos) cursor, span = pos, nil end
eb.HighlightText = function(_, from, to) span = { from, to } end
WowStub.Click(H.rows.speech.Button)
T.eq(I.box:GetText(), T1.speech, "a click writes")
T.ok(span and span[1] == 0 and span[2] == #T1.speech and cursor == span[2], "and marks the example")
WowStub.Click(H.anims.KNEEL)
T.ok(I.box:GetText():find("\n/kneel", 1, true) ~= nil, "an animation too")
T.eq(I.insertButton:IsEnabled(), false, "Insert example follows the text")
WowStub.Click(H.rows.question.Button)
local before = I.box:GetText()
eb:SetCursorPosition(0)
WowStub.Click(H.rows.jump.Button)
T.eq(I.box:GetText(), before, "refused: the text is as it was")
T.eq(I.status:GetText(), C.writeRefused.ended, "and the reason is shown")

-- Search in the help
local function search(q)
  H.searchBox:SetText(q)
  for _, hook in ipairs(H.searchBox._hooks.OnTextChanged) do hook(H.searchBox) end
  local out = {}
  for token, b in pairs(H.anims) do if b:IsShown() and H.rows.anim:IsShown() then out[#out + 1] = token end end
  return table.concat(out, " ")
end
T.eq(search("asleep"), "SLEEP", "by what it does")
T.eq(H.rows.speech:IsShown(), false, "the rest is away")
T.eq(search("YELL"), "", "not an animation")
T.ok(H.yellButton:IsShown() and H.rows.yell:IsShown(), "but /yell is found")
search("dwarf")
T.ok(H.races.Dwarf:IsShown() and not H.races.Orc:IsShown(), "a race")
search("")
T.ok(H.rows.speech:IsShown() and H.races.Orc:IsShown() and H.anims.BOW:IsShown(), "everything is back")

-- Races: the buttons follow the cursor
I.box:SetText("Hi.\n[Dwarf] Ho.\n# note")
cursor = 1
H.UpdateRaces()
T.eq(H.raceLine:GetText(), C.raceLineFmt:format("Hi."), "says which line")
T.ok(H.races.Dwarf.lmtyasOn and not H.races.Orc.lmtyasOn, "the one that is there is lit")
WowStub.Click(H.races.Orc)
T.eq(I.box:GetText(), "Hi.\n[Dwarf] Ho.\n[Orc] Hi.\n# note", "a click makes a copy")
T.ok(H.races.Orc.lmtyasOn, "and lights it")
cursor = #I.box:GetText()
H.UpdateRaces()
T.ok(H.races.Orc:IsEnabled() ~= false, "always clickable")
T.eq(H.raceLine:GetText(), C.raceLineFmt:format("Hi."), "a note: the line above it")
I.box:SetText("")
cursor = 0
H.UpdateRaces()
T.eq(H.raceLine:GetText(), C.raceNoLine, "nothing written yet")
WowStub.Click(H.races.Dwarf)
T.eq(I.box:GetText(), T1.speech .. "\n[Dwarf] " .. T1.speech, "a click writes an example")
cursor = 0
WowStub.Click(H.yellButton)
T.ok(I.box:GetText():find("/yell " .. T1.yell, 1, true) ~= nil, "/yell is among the slash words")

-- The preview marks the version this teller tells
local function told(race)
  ns.Voice.SetTellAs(race)
  local out = {}
  for _, el in ipairs(I:BuildPreview(ns.Parse.Run("Hi.\n[Horde] Ho.\n[Dwarf, Orc] Hey.\nBye."))) do
    out[#out + 1] = (el.flagLevel == "you" and "you" or "-") .. (el.dim and "dim" or "")
  end
  return table.concat(out, " ")
end
T.eq(told("Human"), "- -dim -dim -", "the line itself")
T.eq(told("Troll"), "-dim you -dim -", "the side")
T.eq(told("Orc"), "-dim -dim you -", "the race before the side")
T.eq(told("neutral"), "- -dim -dim -", "neutral")
ns.Voice.SetTellAs("auto")

WowStub.Click(H.button)
T.eq(H.frame:IsShown(), false, "Hide help closes it")
T.eq(H.button:GetText(), C.helpShow, "and the button says how to get it back")
I.frame:Hide()
I:Open()
T.eq(H.frame:IsShown(), false, "and it stays closed")
WowStub.Click(H.button)
T.eq(H.frame:IsShown(), true, "until it is opened")
WowStub.Click(H.frame.CloseButton)
T.eq(LMTYAS_DB.ui.import.helpClosed, true, "the close button is remembered too")
WowStub.Click(H.button)

-- A backup is only read
I.box:SetText("[Story] A\nOne.\n\n[Story] B\nTwo.")
I:Refresh()
T.ok(I.plan ~= nil, "a backup is shown")
T.ok(not H.frame:IsShown() and not H.button:IsShown(), "no help for a backup")
I.box:SetText("One.")
I:Refresh()
T.ok(H.frame:IsShown() and H.button:IsShown(), "back for one story")

-- Beside the window where there is room
local function dock(left, right)
  I.frame.GetLeft, I.frame.GetRight = function() return left end, function() return right end
  rawset(UIParent, "GetRight", function() return 1366 end)
  H.Dock()
  local point, rel, relPoint = H.frame:GetPoint(1)
  return point .. " " .. relPoint .. (rel == I.frame and "" or " elsewhere")
end
T.eq(dock(300, 1060), "TOPLEFT TOPRIGHT", "right")
T.eq(dock(600, 1360), "TOPRIGHT TOPLEFT", "left")
T.eq(dock(100, 1300), "TOPRIGHT TOPRIGHT", "over the preview when neither fits")
T.eq(dock(100, 1092), "TOPLEFT TOPRIGHT", "a little closer when that makes it fit")
T.eq(select(4, H.frame:GetPoint(1)), 4, "with what room there is")

T.eq(#WowStub.errors, 0, "no Lua errors")
return T.failures()
