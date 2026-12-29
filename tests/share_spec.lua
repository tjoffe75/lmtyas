local _, ns = ...

-- Stories as text (04.7 plans 02 and 03): what is written reads back as the same story, a backup
-- is planned before it is saved, and nothing is ever overwritten.
LMTYAS_DB = nil
LMTYAS_CharDB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local S, Share, Own, C = ns.Story, ns.Share, ns.Own, ns.Copy

local function sorted(t)
  local keys = {}
  for k in pairs(t) do keys[#keys + 1] = tostring(k) end
  table.sort(keys)
  return keys
end
local function flat(v)
  if type(v) ~= "table" then return tostring(v) end
  local out = {}
  for _, k in ipairs(sorted(v)) do out[#out + 1] = k .. "=" .. flat(v[k] == nil and v[tonumber(k)] or v[k]) end
  return "{" .. table.concat(out, ",") .. "}"
end
local function trimEnd(s) return s:match("^(.*%S)") or "" end

local function sameBack(record, label)
  local got = Share.Read(Share.Text(record))
  if not got or #got ~= 1 then return T.ok(false, label .. ": one story comes back") end
  T.eq(got[1].title, record.title, label .. ": title")
  T.eq(got[1].source, trimEnd(record.source), label .. ": text")
  T.eq(flat(S.CleanMeta((Share.Meta(got[1].fields)))), flat(S.CleanMeta(record.meta)), label .. ": details")
end

-- The form
T.eq(Share.Text({ title = "The Fox", source = "Hello\n\n/bow\n", meta = { zones = { "Westfall", "Duskwood" }, tone = "eerie",
  faction = "Horde", suits = { "NightElf", "Horde" }, tags = { "fox" }, summary = "A sly one." } }),
  "[Story] The Fox\n[Zone] Westfall, Duskwood\n[Tone] eerie\n[Faction] Horde\n[Suits] Night Elf, Horde\n[Tags] fox\n[About] A sly one.\n\nHello\n\n/bow",
  "title, details, empty line, text")
T.eq(Share.Text({ title = "Bare", source = "Hi" }), "[Story] Bare\n\nHi", "only filled details are written")

-- Every bundled story, as a copy
local bundled = 0
for _, id in ipairs(sorted(ns.Library)) do
  local ok, copy = Own.Duplicate(id, nil)
  T.ok(ok, id .. " is copied")
  sameBack(Own.Get(copy), id)
  bundled = bundled + 1
end
T.ok(bundled >= 9, "all bundled stories were tried")

-- Texts that could be taken for something else
for i, source in ipairs({
  "\n\nstarts empty", "[Zone] is a word here", "[Story] of old", "Hi\n[Story] of old\n  [story] two", "\\[Story] x\n\\\\[Story] y",
  "a\\b", "[Tags]\n\n[Story]", "@a\n[Story]\n@background\n## [Story]\n[Story] here", "\195\165\195\164\195\182 \226\128\148",
}) do sameBack({ title = "Odd " .. i, source = source }, "odd text " .. i) end

-- Generated texts, always the same ones
local seed = 7
local function rnd(n) seed = (seed * 16807) % 2147483647; return seed % n + 1 end
local bits = { "[Story]", "[Zone] x", "\\", " ", "\n", "\n\n", "Hello", "/bow", "@a", "# note", "\195\165", "[", "]", "Story", "[sTORY] t" }
for i = 1, 400 do
  local out = {}
  for n = 1, rnd(14) do out[n] = bits[rnd(#bits)] end
  sameBack({ title = "G" .. i, source = table.concat(out) }, "generated " .. i)
end

-- What a file or a chat program may change
local plain = "[Story] A\n[Zone] Westfall\n\none\ntwo"
for label, text in pairs({
  crlf = plain:gsub("\n", "\r\n"), cr = plain:gsub("\n", "\r"), bom = "\239\187\191" .. plain, before = "\n  \n  " .. plain,
  case = plain:gsub("Story", "STORY"):gsub("Zone", "zone"), after = plain .. "\n\n  \n", unknown = plain:gsub("%[Zone%]", "[Mood] dark\n%0"),
}) do
  local got = Share.Read(text)
  T.eq(got and #got, 1, label .. ": one story")
  T.eq(got[1].title .. "|" .. tostring(got[1].fields.zone) .. "|" .. got[1].source, "A|Westfall|one\ntwo", label .. ": the same story")
  T.eq(got[1].fields.mood, nil, label .. ": nothing unknown")
end

-- Not in this form: the old format (D-23)
for _, text in ipairs({ "", "\n", "Hello\n[Story] A", "\\[Story] A", "[Storyteller] says", "Story: A" }) do
  T.eq(Share.Read(text), nil, "not this form: " .. text)
end
T.eq(Share.Read(nil), nil, "no text")

-- Ready only with an empty line and a story
T.eq(Share.Read("[Story] A\n[Zone] B")[1].ready, false, "details only")
T.eq(Share.Read("[Story] A\n\n")[1].ready, false, "no story yet")
T.eq(Share.Read("[Story] A\nHello")[1].ready, false, "no empty line")
T.eq(Share.Read("[Story] A\n\nH")[1].ready, true, "ready")

-- Values that are not on the lists
local odd = Share.Read("[Story] A\n[Tone] purple\n[Faction] alliance\n[Suits] Murloc, Orc\n\nx")[1]
T.eq(odd.fields.tone, nil, "unknown tone is left out")
T.eq(odd.fields.faction, "Alliance", "faction as on the list")
T.eq(select(2, Share.Meta(odd.fields)), "Murloc", "unknown suits are told")

-- Many stories, in parts
do
  local records = {}
  for i = 1, 30 do records[i] = { title = "Tale " .. i, source = ("line " .. i .. "\n"):rep(500) } end
  local parts = Share.Parts(records)
  T.ok(#parts > 1, "more than one part")
  local n = 0
  for _, part in ipairs(parts) do
    T.ok(#part <= Share.PART_BYTES, "a part fits in one paste")
    for _, story in ipairs(Share.Read(part)) do
      n = n + 1
      T.eq(story.title, "Tale " .. n, "in order")
      T.eq(story.source, trimEnd(records[n].source), "whole")
    end
  end
  T.eq(n, 30, "all stories")
  T.eq(#Share.Parts({}), 0, "none gives none")
end

-- Any bytes at all
for _ = 1, 300 do
  local out = { rnd(2) == 1 and "[Story]" or "" }
  for n = 2, rnd(60) do out[n] = string.char(rnd(256) - 1) end
  local ok, err = pcall(Share.Read, table.concat(out))
  T.ok(ok, "random bytes: " .. tostring(err))
end

-- The window -----------------------------------------------------------------------
local W = ns.CopyText
local eb = W.box:GetEditBox()
local marked, focus = 0, 0
eb.HighlightText = function() marked = marked + 1 end
W.box.SetFocus = function() focus = focus + 1 end
local function changed(text)
  W.box:SetText(text)
  WowStub.FireCallback(W.box, "OnTextChanged", eb, false)
end
local ids = {}
for _, e in ipairs(Own.List()) do ids[#ids + 1] = e.id end
for _, id in ipairs(ids) do Own.Delete(id) end

W:ShowAll()
T.eq(W.frame:IsShown(), false, "nothing to copy, nothing opens")
W:ShowStory("b:starter")
T.eq(W.frame:IsShown(), false, "a bundled story is not copied")

local _, fox = Own.Save("The Fox", "Hello\n/bow", nil, { zones = { "Westfall" } })
LMTYAS_DB.stories["u:90"] = { id = "u:90", title = "Cracked", source = "Hi\n-> @nowhere", created = 1, modified = 1 }
Own.RegisterAll()
local calls = #WowStub.calls
W:ShowStory(fox)
T.eq(W.frame:IsShown(), true, "the window opens")
T.eq(W.frame.TitleText:GetText(), C.copyAsText, "title")
T.eq(W.help:GetText(), C.copyHelpOne, "help")
T.eq(W.box:GetText(), Share.Text(Own.Get(fox)), "the text")
T.ok(marked == 1 and focus == 1, "all of it selected")
T.eq(W.nextButton:IsShown(), false, "one part: no Next part")
T.eq(W.partText:GetText(), "", "and no part number")
changed("x")
T.eq(W.box:GetText(), Share.Text(Own.Get(fox)), "typing changes nothing")
T.eq(marked, 2, "and it is selected again")
WowStub.Click(W.selectButton)
T.eq(marked, 3, "Select all")
WowStub.FireCallback(W.box, "OnEscapePressed", eb)
T.eq(W.frame:IsShown(), false, "Escape closes")
T.eq(W.box:GetText(), "", "and the text is let go")
W:ShowStory("u:90")
T.ok(W.box:GetText():find("-> @nowhere", 1, true), "a story that needs fixing is copied too")
WowStub.Click(W.closeButton)
T.eq(W.frame:IsShown(), false, "Close closes")

for i = 1, 3 do Own.Save("Long " .. i, ("words " .. i .. " and more words to fill the line\n"):rep(590)) end
local frames = #WowStub.frames
W:ShowAll()
T.eq(W.frame.TitleText:GetText(), C.copyAll, "title for all")
T.eq(W.help:GetText(), C.copyHelpAll, "help for all")
T.eq(W.partText:GetText(), "Part 1 of 2", "part number")
local first, seen = W.box:GetText(), #Share.Read(W.box:GetText())
WowStub.Click(W.nextButton)
T.eq(W.partText:GetText(), "Part 2 of 2", "next part")
T.eq(seen + #Share.Read(W.box:GetText()), 5, "every story is in a part")
WowStub.Click(W.nextButton)
T.eq(W.box:GetText(), first, "round to the first")
T.eq(#WowStub.frames, frames, "no new frames")
WowStub.Click(W.closeButton)
T.eq(#WowStub.calls, calls, "nothing is sent")
local special = false
for _, name in ipairs(UISpecialFrames) do special = special or name == "LMTYASCopyTextFrame" end
T.ok(special, "Escape also works without focus")

-- From the menu
local L = ns.LibraryUI
L:Open(fox)
local function item(text)
  for _, it in ipairs(WowStub.OpenMenu(L.moreButton)) do if it.text == text then return it end end
end
item(C.copyAsText).pick()
T.eq(W.box:GetText(), Share.Text(Own.Get(fox)), "Copy as text copies the selected story")
item(C.copyAll).pick()
T.eq(W.box:GetText(), first, "Copy all my stories copies all")
W.frame:Hide()

-- The plan for a backup ------------------------------------------------------------------
local function empty()
  for _, e in ipairs(Own.List()) do Own.Delete(e.id) end
  for id in pairs(LMTYAS_DB.stories) do LMTYAS_DB.stories[id] = nil end
end
local function results(text, cut)
  local out = {}
  for i, p in ipairs(Share.Plan(Share.Read(text), cut)) do
    out[i] = p.result .. (p.saveAs and p.saveAs ~= p.title and ":" .. p.saveAs or "")
  end
  return table.concat(out, " ")
end
local function restore(text)
  for _, p in ipairs(Share.Plan(Share.Read(text))) do
    if p.saveAs then T.ok(Own.Save(p.saveAs, p.source, nil, p.meta), "saved " .. p.saveAs) end
  end
end
local function backup()
  local records = {}
  for _, e in ipairs(Own.List()) do records[#records + 1] = Own.Get(e.id) end
  return table.concat(Share.Parts(records), "\n\n")
end

empty()
local two = "[Story] A\n[Zone] Westfall\n\none\n\n[Story] B\n\ntwo"
T.eq(results(two), "new new", "all new")
T.eq(Own.Count(), 0, "a plan saves nothing")
restore(two)
T.eq(results(two), "here here", "the same again")
T.eq(results("[Story] a\n[Zone] Westfall\n\none\n\n[Story] B\n\nother"), "here renamed:B (2)", "same but for case, and another text")
T.eq(results("[Story] A\n\none"), "renamed:A (2)", "other details are another story")
T.eq(results("[Story] C\n\nx\n\n[Story] C\n\nx\n\n[Story] C\n\ny"), "new here renamed:C (2)", "equal stories in one text once")
T.eq(results("[Story] C\n\n-> @nowhere\n\n[Story]\n\nx\n\n[Story] " .. ("t"):rep(61) .. "\n\nx\n\n[Story] D\n"), "broken broken broken broken", "needs fixing")
T.eq(results("[Story] C\n\nx\n\n[Story] D\n\ny", true), "new broken", "a cut text: not the last one")

-- Saved with a number before: the same backup saves nothing more
local other = "[Story] A\n\nchanged\n\n[Story] B\n\nchanged too"
T.eq(results(other), "renamed:A (2) renamed:B (2)", "both renamed")
restore(other)
T.eq(results(other), "here here", "and found again under the new title")
T.eq(results("[Story] A\n\nchanged\n\n[Story] A (2)\n\nchanged"), "renamed:A (3) here", "a numbered story in the text itself stands for itself")
local long = ("\195\165"):rep(30)
Own.Save(long, "first")
T.ok(results("[Story] " .. long .. "\n\nsecond"):find("^renamed:"), "a long title is cut for its number")
restore("[Story] " .. long .. "\n\nsecond")
T.eq(results("[Story] " .. long .. "\n\nsecond"), "here", "and found again")

-- No room
empty()
for i = 1, 99 do Own.Save("N" .. i, "x" .. i) end
T.eq(results("[Story] N1\n\nx1\n\n[Story] P\n\n1\n\n[Story] Q\n\n2\n\n[Story] Q\n\n-> @no"), "here new full broken", "room for one")

-- 100 stories out and in again
empty()
local before = {}
for i = 1, 100 do
  local _, id = Own.Save("Tale " .. i, "line " .. i .. "\n[Story] inside\n/bow\n", nil, { zones = { "Westfall" }, tone = "eerie", tags = { "t" .. i } })
  before["Tale " .. i] = Share.Text(Own.Get(id))
end
local all = backup()
empty()
restore(all)
local equal = 0
for _, e in ipairs(Own.List()) do if before[e.title] == Share.Text(Own.Get(e.id)) then equal = equal + 1 end end
T.eq(equal, 100, "100 equal stories")
T.ok(not results(all):find("new") and not results(all):find("renamed"), "nothing new in it")
empty()

return T.failures()
